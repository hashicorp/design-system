#!/usr/bin/env node

/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 *
 * Checks links in the website's Markdown documentation.
 *
 * Flow: extract common Markdown/HTML destinations, classify them, validate local
 * routes and assets, and report failures by source file and line.
 *
 * App routes map to docs files where applicable; the homepage and known top-level
 * category routes (e.g., /components, /patterns) are recognized without files. Assets map to website/public/assets.
 * Relative paths and same-origin absolute URLs are invalid; fragment-only and
 * mailto links are ignored, and external URLs are skipped.
 *
 * Examples of app-route mappings:
 * - /components/button → docs/components/button/index.md
 * - /about/support → docs/about/support.md
 */

import { promises as fs } from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import { glob } from 'glob';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const docsDir = path.resolve(__dirname, '../docs');
const assetsDir = path.resolve(__dirname, '../public/assets');
const siteOrigin = 'https://helios.hashicorp.design';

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

export {
  INDEX_ROUTES,
  extractLinks,
  appRouteToFilePath,
  validateLinks,
  reportValidationResults,
};

async function fileExists(filePath) {
  try {
    return (await fs.stat(filePath)).isFile();
  } catch (error) {
    if (error.code === 'ENOENT' || error.code === 'ENOTDIR') {
      return false;
    }
    throw error;
  }
}

function resolveDocsPath(route, docsDirectory) {
  const filePath = path.resolve(docsDirectory, `.${route}`);
  const relativePath = path.relative(docsDirectory, filePath);

  // Never let a route resolve to a file outside the docs tree.
  if (
    relativePath === '..' ||
    relativePath.startsWith(`..${path.sep}`) ||
    path.isAbsolute(relativePath)
  ) {
    return null;
  }

  return filePath;
}

/**
 * Validate an app route by mapping it to a docs file when one exists.
 */
async function appRouteToFilePath(route, docsDirectory = docsDir) {
  // Drop URL-only suffixes and trailing slashes before resolving the route.
  const cleanRoute =
    route.split('?')[0].split('#')[0].replace(/\/+$/, '') || '/';

  // The homepage is valid without a corresponding docs file.
  if (cleanRoute === '/' || cleanRoute === '') {
    return { path: '/ (homepage)', exists: true };
  }

  // First, try directory-based route: /components/button → docs/components/button/index.md
  const dirBasedPath = resolveDocsPath(`${cleanRoute}/index.md`, docsDirectory);
  if (!dirBasedPath) {
    return { path: 'outside docs directory', exists: false };
  }

  const routeParts = cleanRoute.split('/').filter(Boolean);
  // Partials are source fragments, not published routes.
  if (routeParts.includes('partials')) {
    return { path: dirBasedPath, exists: false };
  }

  // Top-level Ember routes are valid even without a Markdown source file.
  if (routeParts.length > 0 && INDEX_ROUTES.has(routeParts[0])) {
    if (routeParts.length === 1) {
      return { path: `/${routeParts[0]} (Ember route)`, exists: true };
    }
  }

  if (await fileExists(dirBasedPath)) {
    return { path: dirBasedPath, exists: true };
  }

  // Then try standalone .md file: /about/support → docs/about/support.md
  const fileBasedPath = resolveDocsPath(`${cleanRoute}.md`, docsDirectory);
  if (fileBasedPath && (await fileExists(fileBasedPath))) {
    return { path: fileBasedPath, exists: true };
  }

  // If neither exists, return the most likely path (directory-based is more common)
  return { path: dirBasedPath, exists: false };
}

/**
 * Extract destinations from inline/reference Markdown and basic HTML links/images.
 * This handles common documentation forms without rendering full Markdown.
 * Each destination is classified for validation as app-route, asset, relative,
 * external, or absolute-internal.
 *
 * Also accepts image size syntax and optional titles:
 * ![alt](/path/to/image.png =295x*)
 * ![alt](/path/to/image.png "title")
 */
function extractLinks(content) {
  return extractLinksWithLines(content).map(({ line, ...link }) => link);
}

function extractLinksWithLines(content) {
  const links = [];

  function addLink(destination, sourceIndex) {
    const url = destination.trim();
    const line = content.slice(0, sourceIndex).split('\n').length;

    // Site-origin absolute URLs must not be skipped as external links.
    if (/^https?:\/\//i.test(url)) {
      try {
        const parsedUrl = new URL(url);
        if (parsedUrl.origin === siteOrigin) {
          links.push({
            link: url,
            type: 'absolute-internal',
            raw: destination,
            line,
          });
          return;
        }
      } catch {
        // The scheme check below will still classify malformed URLs as external.
      }
    }

    if (url.startsWith('#') || url.startsWith('mailto:')) {
      return;
    }

    const basePath = url.split('?')[0].split('#')[0];

    if (basePath.startsWith('/assets/')) {
      links.push({ link: basePath, type: 'asset', raw: destination, line });
    } else if (basePath.startsWith('/')) {
      links.push({ link: basePath, type: 'app-route', raw: destination, line });
    } else if (/^https?:\/\//i.test(basePath)) {
      links.push({ link: basePath, type: 'external', raw: destination, line });
    } else if (basePath.length > 0) {
      links.push({ link: basePath, type: 'relative', raw: destination, line });
    }
  }

  // Ignore code examples so their sample URLs are not treated as documentation links.
  const markdown = content
    .replace(
      /^ {0,3}(`{3,}|~{3,})[^\n]*\n[\s\S]*?^ {0,3}\1[ \t]*$/gm,
      (match) => match.replace(/[^\n]/g, ' '),
    )
    .replace(/(`+)[^\n]*?\1/g, (match) => match.replace(/[^\n]/g, ' '));
  const definitions = new Map();
  // Collect reference definitions before scanning their uses.
  const definitionPattern =
    /^[ \t]{0,3}\[([^\]]+)\]:[ \t]*(?:<([^>\n]+)>|(\S+))(?:[ \t]+.*)?$/gm;

  const markdownWithoutDefinitions = markdown.replace(
    definitionPattern,
    (_match, label, bracketedUrl, bareUrl) => {
      const key = label.trim().replace(/\s+/g, ' ').toLowerCase();
      if (!definitions.has(key)) {
        definitions.set(key, bracketedUrl ?? bareUrl);
      }
      return _match.replace(/[^\n]/g, ' ');
    },
  );

  // Extract inline Markdown links and image destinations.
  const linkPattern =
    /(!?\[[^\]]*\])\((?:<([^<>\n]*)>|([^)"\s]+))(\s+[^)]*?)?\)/g;
  let match;
  while ((match = linkPattern.exec(markdownWithoutDefinitions)) !== null) {
    addLink(match[2] ?? match[3], match.index);
  }

  // Resolve reference-style links using the definitions collected above.
  const referencePattern = /(!?)\[([^\]]*)\](?:\[([^\]]*)\])?/g;
  while ((match = referencePattern.exec(markdownWithoutDefinitions)) !== null) {
    // Inline links were handled above; don't interpret their labels as references.
    if (markdownWithoutDefinitions[referencePattern.lastIndex] === '(') {
      continue;
    }

    const label = (match[3] || match[2])
      .trim()
      .replace(/\s+/g, ' ')
      .toLowerCase();
    const destination = definitions.get(label);
    if (destination) {
      addLink(destination, match.index);
    }
  }

  // Support basic HTML anchors and images without parsing arbitrary HTML.
  const htmlTagPattern = /<(a|img)\b([^>]*)>/gi;
  let tagMatch;

  while (
    (tagMatch = htmlTagPattern.exec(markdownWithoutDefinitions)) !== null
  ) {
    const expectedAttribute =
      tagMatch[1].toLowerCase() === 'a' ? 'href' : 'src';
    const attributePattern = new RegExp(
      `\\b${expectedAttribute}\\s*=\\s*(?:"([^"]*)"|'([^']*)'|([^\\s"'=<>\\x60]+))`,
      'i',
    );
    const attributeMatch = attributePattern.exec(tagMatch[2]);
    const destination =
      attributeMatch?.[1] ?? attributeMatch?.[2] ?? attributeMatch?.[3];

    if (destination) {
      addLink(destination, tagMatch.index);
    }
  }

  return links;
}

async function validateLinks(
  docsDirectory = docsDir,
  assetsDirectory = assetsDir,
) {
  const mdFiles = await glob(`${docsDirectory}/**/*.md`, {
    ignore: 'node_modules/**',
  });

  let totalLinks = 0;
  let deadLinks = 0;
  const errors = [];

  for (const file of mdFiles) {
    try {
      const content = await fs.readFile(file, 'utf8');
      const relativePath = path.relative(docsDirectory, file);
      const links = extractLinksWithLines(content);

      if (links.length === 0) {
        continue;
      }

      for (const { link, type, raw, line } of links) {
        if (type === 'external') {
          // Avoid network requests; external URLs are outside this checker's scope.
          continue;
        }

        totalLinks++;
        let exists = false;
        let reason = '';

        if (type === 'asset') {
          // Assets are served from website/public/assets, not docs/assets
          const assetPath = path.join(
            assetsDirectory,
            link.slice('/assets/'.length),
          );
          if (await fileExists(assetPath)) {
            exists = true;
          } else {
            reason = `Asset does not exist or is not a file. Expected: website/public/assets/${link.slice('/assets/'.length)}`;
          }
        } else if (type === 'app-route') {
          const result = await appRouteToFilePath(link, docsDirectory);
          exists = result.exists;
          if (!exists) {
            reason = `Route does not exist. Tried: ${result.path}`;
          }
        } else if (type === 'relative') {
          reason = `Relative link not allowed. Use app-relative route instead, e.g., /components/button instead of ../button`;
        } else if (type === 'absolute-internal') {
          reason = `Absolute internal links are not allowed. Use an app-relative route instead.`;
        }

        if (!exists) {
          deadLinks++;
          errors.push({
            file: relativePath,
            link,
            raw,
            type,
            reason,
            line,
          });
        }
      }
    } catch (err) {
      errors.push({ file, error: err.message });
    }
  }

  return { fileCount: mdFiles.length, totalLinks, deadLinks, errors };
}

function reportValidationResults({ fileCount, totalLinks, deadLinks, errors }) {
  if (fileCount === 0) {
    console.warn('⚠️  No markdown files found');
    return 0;
  }

  console.log(`📄 Found ${fileCount} markdown files\n`);

  if (errors.length === 0) {
    console.log(
      `✅ All links validated successfully!\n   Checked: ${totalLinks} internal links across ${fileCount} markdown files\n`,
    );
    return 0;
  }

  console.error(`\n❌ Found ${deadLinks} dead link(s):\n`);

  // Group errors by source file so the output points back to each document.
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
        console.error(`   ❌ ${file}:${err.line} ${err.link}`);
        console.error(
          `      (${err.type}${err.reason ? ': ' + err.reason : ''})`,
        );
      } else if (err.error) {
        console.error(`   ❌ ${err.error}`);
      }
    });
    console.error();
  });

  return 1;
}

// Keep imports side-effect-free so tests can use the exported helpers.
if (import.meta.url === `file://${process.argv[1]}`) {
  console.log('🔍 Validating markdown links in', docsDir);
  validateLinks()
    .then((result) => {
      process.exitCode = reportValidationResults(result);
    })
    .catch((err) => {
      console.error('Fatal error:', err);
      process.exitCode = 1;
    });
}
