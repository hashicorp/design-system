#!/usr/bin/env node

/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 *
 * Validates internal links in markdown documentation files.
 * Handles both relative file paths and app-relative routes (starting with /).
 *
 * App-relative routes are validated by converting them to file paths:
 * - /components/button → docs/components/button/index.md
 * - /about/support → docs/about/support.md
 */

import { promises as fs } from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { glob } from 'glob';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const docsDir = path.resolve(__dirname, '../docs');

// Top-level routes that don't have index.md files
const INDEX_ROUTES = new Set([
  'about',
  'foundations',
  'components',
  'patterns',
  'content',
  'tooling',
  'testing',
  'error',
]);

/**
 * Check if a file exists
 */
async function fileExists(filePath) {
  try {
    await fs.access(filePath);
    return true;
  } catch {
    return false;
  }
}

/**
 * Convert app-relative routes to file paths
 * Handles both directory-based routes and standalone .md files:
 * - /components/button → docs/components/button/index.md
 * - /about/support → docs/about/support.md
 * - /components/button?tab=code → docs/components/button/index.md (strips query params/fragments)
 *
 * Also recognizes top-level Ember routes that may not have index files
 */
async function appRouteToFilePath(route) {
  // Strip query params and fragments
  const cleanRoute = route.split('?')[0].split('#')[0];

  // Handle root route
  if (cleanRoute === '/' || cleanRoute === '') {
    return { path: '/ (homepage)', exists: true };
  }

  // Check if it's a top-level Ember route (like /foundations, /about)
  const routeParts = cleanRoute.split('/').filter(Boolean);
  if (routeParts.length > 0 && INDEX_ROUTES.has(routeParts[0])) {
    // If it's just the top-level route (e.g., /foundations), it's valid
    if (routeParts.length === 1) {
      return { path: `/${routeParts[0]} (Ember route)`, exists: true };
    }
  }

  // First, try directory-based route: /components/button → docs/components/button/index.md
  const dirBasedPath = path.join(docsDir, cleanRoute, 'index.md');
  if (await fileExists(dirBasedPath)) {
    return { path: dirBasedPath, exists: true };
  }

  // Then try standalone .md file: /about/support → docs/about/support.md
  const fileBasedPath = path.join(docsDir, `${cleanRoute}.md`);
  if (await fileExists(fileBasedPath)) {
    return { path: fileBasedPath, exists: true };
  }

  // If neither exists, return the most likely path (directory-based is more common)
  return { path: dirBasedPath, exists: false };
}

/**
 * Extract all links from markdown content
 * Returns array of {link, type, raw} where type is 'app-route', 'relative', 'asset', or 'external'
 *
 * Note: Handles Markdown image syntax extensions like:
 * ![alt](/path/to/image.png =295x*)
 * ![alt](/path/to/image.png "title")
 */
function extractLinks(content) {
  const links = [];

  // Pattern: [text](url) or ![alt](url)
  // Captures URL up to whitespace, which separates it from Markdown image extensions like "title" or =size
  // This allows = in URLs for query parameters like ?tab=code
  const linkPattern = /(!?\[[^\]]*\])\(([^)"\s]+)(\s+[^)]*?)?\)/g;
  let match;

  while ((match = linkPattern.exec(content)) !== null) {
    // match[2] is the actual URL without extensions
    let url = match[2].trim();

    // Skip if it's a fragment-only link or mailto
    if (url.startsWith('#') || url.startsWith('mailto:')) {
      continue;
    }

    // Strip fragments and query params for routing/file checking
    const basePath = url.split('?')[0].split('#')[0];

    if (basePath.startsWith('/assets/')) {
      links.push({ link: basePath, type: 'asset', raw: url });
    } else if (basePath.startsWith('/')) {
      links.push({ link: basePath, type: 'app-route', raw: url });
    } else if (
      basePath.startsWith('http://') ||
      basePath.startsWith('https://')
    ) {
      links.push({ link: basePath, type: 'external', raw: url });
    } else if (basePath.length > 0) {
      links.push({ link: basePath, type: 'relative', raw: url });
    }
  }

  return links;
}

/**
 * Check if a relative path exists
 */
async function checkRelativeLink(linkPath, fromFile) {
  const baseDir = path.dirname(fromFile);
  const resolvedPath = path.resolve(baseDir, linkPath);

  // Normalize path to avoid directory traversal beyond docsDir
  const normalized = path.normalize(resolvedPath);
  if (!normalized.startsWith(docsDir)) {
    return { exists: false, reason: 'outside docs directory' };
  }

  if (await fileExists(resolvedPath)) {
    return { exists: true };
  }

  // Try adding .md extension
  if (await fileExists(`${resolvedPath}.md`)) {
    return { exists: true };
  }

  // Try as directory with index.md
  if (await fileExists(path.join(resolvedPath, 'index.md'))) {
    return { exists: true };
  }

  return {
    exists: false,
    tried: [
      resolvedPath,
      `${resolvedPath}.md`,
      path.join(resolvedPath, 'index.md'),
    ],
  };
}

async function validateLinks() {
  console.log('🔍 Validating markdown links in', docsDir);

  // Find all markdown files
  const mdFiles = await glob(`${docsDir}/**/*.md`, {
    ignore: 'node_modules/**',
  });

  if (mdFiles.length === 0) {
    console.warn('⚠️  No markdown files found');
    process.exit(0);
  }

  console.log(`📄 Found ${mdFiles.length} markdown files\n`);

  let totalLinks = 0;
  let deadLinks = 0;
  const errors = [];

  // Check each file
  for (const file of mdFiles) {
    try {
      const content = await fs.readFile(file, 'utf8');
      const relativePath = path.relative(docsDir, file);
      const links = extractLinks(content);

      if (links.length === 0) {
        continue;
      }

      // Check each link
      for (const { link, type, raw } of links) {
        if (type === 'external') {
          // Skip external links for now
          continue;
        }

        totalLinks++;
        let exists = false;
        let reason = '';

        if (type === 'asset') {
          // Assets are served from website/public/assets, not docs/assets
          const assetPath = path.join(
            __dirname,
            '../public/assets',
            link.slice('/assets/'.length),
          );
          if (await fileExists(assetPath)) {
            exists = true;
          } else {
            reason = `Asset file not found in website/public/assets/`;
          }
        } else if (type === 'app-route') {
          const result = await appRouteToFilePath(link);
          exists = result.exists;
          if (!exists) {
            reason = `Route does not map to any docs file. Tried: ${result.path}`;
          }
        } else if (type === 'relative') {
          const result = await checkRelativeLink(link, file);
          exists = result.exists;
          if (!exists) {
            reason = `File not found. Tried: ${result.tried?.join(', ') || 'unknown'}`;
          }
        }

        if (!exists) {
          deadLinks++;
          errors.push({
            file: relativePath,
            link,
            raw,
            type,
            reason,
          });
        }
      }
    } catch (err) {
      errors.push({ file, error: err.message });
    }
  }

  // Report results
  if (errors.length === 0) {
    console.log(
      `✅ All links validated successfully!\n   Checked: ${totalLinks} internal links across ${mdFiles.length} markdown files\n`,
    );
    process.exit(0);
  }

  console.error(`\n❌ Found ${deadLinks} dead link(s):\n`);

  const errorsByFile = {};
  errors.forEach((err) => {
    if (!errorsByFile[err.file]) {
      errorsByFile[err.file] = [];
    }
    errorsByFile[err.file].push(err);
  });

  Object.entries(errorsByFile).forEach(([file, fileErrors]) => {
    console.error(`📄 ${file}`);
    fileErrors.forEach((err) => {
      if (err.link) {
        console.error(`   ❌ ${err.link}`);
        console.error(
          `      (${err.type}${err.reason ? ': ' + err.reason : ''})`,
        );
      } else if (err.error) {
        console.error(`   ❌ ${err.error}`);
      }
    });
    console.error();
  });

  process.exit(1);
}

validateLinks().catch((err) => {
  console.error('Fatal error:', err);
  process.exit(1);
});
