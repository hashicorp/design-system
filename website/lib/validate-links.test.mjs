import { promises as fs } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterEach, beforeEach, describe, it, expect, vi } from 'vitest';
import {
  appRouteToFilePath,
  extractLinks,
  reportValidationResults,
  validateLinks,
} from './validate-links.mjs';

describe('extractLinks', () => {
  it('extracts basic markdown links', () => {
    const content = 'Check [this link](/components/button)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/components/button',
      type: 'app-route',
      raw: '/components/button',
    });
  });

  it('extracts multiple links from content', () => {
    const content =
      'See [button](/components/button) and [icon](/components/button-set)';
    const links = extractLinks(content);
    expect(links).toHaveLength(2);
    expect(links[0].link).toBe('/components/button');
    expect(links[1].link).toBe('/components/button-set');
  });

  it('extracts links with query parameters', () => {
    const content = 'Read [the guide](/components/button?tab=code)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/components/button',
      type: 'app-route',
      raw: '/components/button?tab=code',
    });
  });

  it('extracts links with fragments', () => {
    const content = 'Jump to [section](/page#my-section)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/page',
      type: 'app-route',
      raw: '/page#my-section',
    });
  });

  it('extracts links with query params and fragments', () => {
    const content = 'See [example](/docs/guide?tab=api#section)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/docs/guide',
      type: 'app-route',
      raw: '/docs/guide?tab=api#section',
    });
  });

  it('extracts image links', () => {
    const content = '![alt text](/assets/image.png)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/assets/image.png',
      type: 'asset',
      raw: '/assets/image.png',
    });
  });

  it('extracts image links with dimension syntax', () => {
    const content = '![alt](/path/to/image.png =295x*)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0].link).toBe('/path/to/image.png');
  });

  it('extracts image links with title attribute', () => {
    const content = '![alt](/image.png "title")';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0].link).toBe('/image.png');
  });

  it('extracts reference-style markdown links and images', () => {
    const content = `
[guide][guide]
![kitten][kitten]

[guide]: /about/contribution/
[kitten]: /assets/testing/small_cat.png =250x250 "Optional title"
`;
    const links = extractLinks(content);

    expect(links).toEqual([
      {
        link: '/about/contribution/',
        type: 'app-route',
        raw: '/about/contribution/',
      },
      {
        link: '/assets/testing/small_cat.png',
        type: 'asset',
        raw: '/assets/testing/small_cat.png',
      },
    ]);
  });

  it('extracts destinations from HTML links and images', () => {
    const content =
      '<a href="/about/contribution/">Contribution</a>\n<img src="/assets/testing/small_cat.png">';
    const links = extractLinks(content);

    expect(links).toEqual([
      {
        link: '/about/contribution/',
        type: 'app-route',
        raw: '/about/contribution/',
      },
      {
        link: '/assets/testing/small_cat.png',
        type: 'asset',
        raw: '/assets/testing/small_cat.png',
      },
    ]);
  });

  it('rejects same-origin absolute URLs but skips other origins', () => {
    const content =
      '[internal](https://helios.hashicorp.design/about/contribution/?tab=guide#start) [external](https://example.com/about)';
    const links = extractLinks(content);

    expect(links).toEqual([
      {
        link: 'https://helios.hashicorp.design/about/contribution/?tab=guide#start',
        type: 'absolute-internal',
        raw: 'https://helios.hashicorp.design/about/contribution/?tab=guide#start',
      },
      {
        link: 'https://example.com/about',
        type: 'external',
        raw: 'https://example.com/about',
      },
    ]);
  });

  it('extracts root link', () => {
    const content = '[Home](/)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/',
      type: 'app-route',
      raw: '/',
    });
  });

  it('extracts external links', () => {
    const content = 'Visit [Google](https://google.com)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: 'https://google.com',
      type: 'external',
      raw: 'https://google.com',
    });
  });

  it('extracts http links', () => {
    const content = 'Visit [page](http://example.com)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: 'http://example.com',
      type: 'external',
      raw: 'http://example.com',
    });
  });

  it('skips fragment-only links', () => {
    const content = 'Jump to [section](#my-section)';
    const links = extractLinks(content);
    expect(links).toHaveLength(0);
  });

  it('skips mailto links', () => {
    const content = 'Email us at [support](mailto:support@example.com)';
    const links = extractLinks(content);
    expect(links).toHaveLength(0);
  });

  it('handles mixed content with links and no-links', () => {
    const content = `
# Heading
Some text without links.
[Link 1](/page1)
More text with [Link 2](/page2#fragment)
Email: test@example.com (not a link)
[Link 3](https://external.com)
    `;
    const links = extractLinks(content);
    expect(links).toHaveLength(3);
    expect(links[0].link).toBe('/page1');
    expect(links[1].link).toBe('/page2');
    expect(links[1].raw).toBe('/page2#fragment');
    expect(links[2].link).toBe('https://external.com');
  });

  it('extracts links with inline-code labels', () => {
    const content = 'See [`button`](/components/button)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/components/button',
      type: 'app-route',
      raw: '/components/button',
    });
  });

  it('extracts angle-bracketed link and image destinations', () => {
    const content = [
      '[button](</components/button?tab=code#example> "title")',
      '[external](<https://example.com>)',
      '![image](</assets/logo.png>)',
    ].join('\n');

    expect(extractLinks(content)).toEqual([
      {
        link: '/components/button',
        type: 'app-route',
        raw: '/components/button?tab=code#example',
      },
      {
        link: 'https://example.com',
        type: 'external',
        raw: 'https://example.com',
      },
      { link: '/assets/logo.png', type: 'asset', raw: '/assets/logo.png' },
    ]);
  });

  it('handles empty content', () => {
    const links = extractLinks('');
    expect(links).toHaveLength(0);
  });

  it('handles content with no links', () => {
    const links = extractLinks('Just plain text with no links at all.');
    expect(links).toHaveLength(0);
  });

  it('extracts links with equals sign in query params', () => {
    // Regression test for the fix: allow = in URLs
    const content = '[Button](/components/button?tab=code&size=large)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '/components/button',
      type: 'app-route',
      raw: '/components/button?tab=code&size=large',
    });
  });

  it('classifies relative links separately from app-relative routes', () => {
    const content = `
[app route](/components/button)
[relative file](../related.md)
[extensionless relative](../related)
    `;
    const links = extractLinks(content);
    expect(links).toHaveLength(3);
    expect(links[0].type).toBe('app-route');
    expect(links[1].type).toBe('relative');
    expect(links[1].link).toBe('../related.md');
    expect(links[2].type).toBe('relative');
    expect(links[2].link).toBe('../related');
  });
});

describe('appRouteToFilePath', () => {
  it('normalizes trailing slashes on standalone pages', async () => {
    const result = await appRouteToFilePath('/about/contribution/');

    expect(result.exists).toBe(true);
    expect(result.path).toMatch(/website\/docs\/about\/contribution\.md$/);
  });

  it('rejects routes that resolve outside the docs directory', async () => {
    const result = await appRouteToFilePath('/../README');

    expect(result.exists).toBe(false);
  });

  it('rejects source-only partials', async () => {
    const result = await appRouteToFilePath(
      '/components/button/partials/guidelines/guidelines',
    );

    expect(result.exists).toBe(false);
  });
});

describe('validateLinks', () => {
  let fixtureDir;
  let docsDirectory;
  let assetsDirectory;

  beforeEach(async () => {
    fixtureDir = await fs.mkdtemp(path.join(os.tmpdir(), 'hds-link-test-'));
    docsDirectory = path.join(fixtureDir, 'docs');
    assetsDirectory = path.join(fixtureDir, 'assets');
    await fs.mkdir(docsDirectory);
    await fs.mkdir(assetsDirectory);
  });

  afterEach(async () => {
    vi.restoreAllMocks();
    await fs.rm(fixtureDir, { recursive: true, force: true });
  });

  it('returns an empty result when there are no Markdown files', async () => {
    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result).toEqual({
      fileCount: 0,
      totalLinks: 0,
      deadLinks: 0,
      errors: [],
    });
    vi.spyOn(console, 'warn').mockImplementation(() => {});
    expect(reportValidationResults(result)).toBe(0);
  });

  it('validates routes and assets while rejecting relative and same-origin links', async () => {
    await fs.mkdir(path.join(docsDirectory, 'guide'));
    await fs.writeFile(
      path.join(docsDirectory, 'guide', 'index.md'),
      '# Guide',
    );
    await fs.writeFile(path.join(assetsDirectory, 'logo.png'), '');
    await fs.writeFile(
      path.join(docsDirectory, 'source.md'),
      `
[valid route](/guide)
[home](/)
![valid asset](/assets/logo.png)
[missing route](/missing?tab=code#example)
![missing asset](/assets/missing.png)
[relative file](../guide.md)
[relative route](../guide)
[absolute internal](https://helios.hashicorp.design/guide)
[external](https://example.com)
`,
    );

    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result.fileCount).toBe(2);
    expect(result.totalLinks).toBe(8);
    expect(result.deadLinks).toBe(5);
    expect(result.errors).toEqual([
      expect.objectContaining({
        file: 'source.md',
        link: '/missing',
        line: 5,
        raw: '/missing?tab=code#example',
        type: 'app-route',
        reason: expect.stringContaining('Route does not exist'),
      }),
      expect.objectContaining({
        file: 'source.md',
        link: '/assets/missing.png',
        line: 6,
        type: 'asset',
        reason: expect.stringContaining('Asset does not exist'),
      }),
      expect.objectContaining({
        file: 'source.md',
        link: '../guide.md',
        line: 7,
        type: 'relative',
        reason: expect.stringContaining('Relative link not allowed'),
      }),
      expect.objectContaining({
        file: 'source.md',
        link: '../guide',
        line: 8,
        type: 'relative',
        reason: expect.stringContaining('Relative link not allowed'),
      }),
      expect.objectContaining({
        file: 'source.md',
        link: 'https://helios.hashicorp.design/guide',
        line: 9,
        type: 'absolute-internal',
        reason: expect.stringContaining(
          'Absolute internal links are not allowed',
        ),
      }),
    ]);

    vi.spyOn(console, 'log').mockImplementation(() => {});
    const error = vi.spyOn(console, 'error').mockImplementation(() => {});
    expect(reportValidationResults(result)).toBe(1);
    expect(error).toHaveBeenCalledWith(expect.stringContaining('source.md:5'));
    expect(error).toHaveBeenCalledWith(expect.stringContaining('/missing'));
  });

  it('reports the source line for inline, reference, and HTML links', async () => {
    await fs.writeFile(
      path.join(docsDirectory, 'source.md'),
      [
        '```md',
        '[ignored](/missing-in-code)',
        '```',
        '[inline](/missing-inline)',
        '[reference][guide]',
        '<img src="/assets/missing.png">',
        '[guide]: /missing-reference',
      ].join('\n'),
    );

    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result.errors).toEqual([
      expect.objectContaining({ link: '/missing-inline', line: 4 }),
      expect.objectContaining({ link: '/missing-reference', line: 5 }),
      expect.objectContaining({ link: '/assets/missing.png', line: 6 }),
    ]);
  });

  it('reports success for valid links and ignores external links', async () => {
    await fs.writeFile(
      path.join(docsDirectory, 'source.md'),
      '[home](/) [external](https://example.com) [fragment](#section)',
    );
    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result).toEqual({
      fileCount: 1,
      totalLinks: 1,
      deadLinks: 0,
      errors: [],
    });
    vi.spyOn(console, 'log').mockImplementation(() => {});
    expect(reportValidationResults(result)).toBe(0);
  });

  it('rejects directories as asset destinations', async () => {
    await fs.mkdir(path.join(assetsDirectory, 'images'));
    await fs.writeFile(
      path.join(docsDirectory, 'source.md'),
      '![image](/assets/images)',
    );

    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result.deadLinks).toBe(1);
    expect(result.errors).toEqual([
      expect.objectContaining({
        file: 'source.md',
        link: '/assets/images',
        type: 'asset',
        reason: expect.stringContaining('Asset does not exist'),
      }),
    ]);
  });

  it('reports read failures without treating them as successful validation', async () => {
    const file = path.join(docsDirectory, 'unreadable.md');
    await fs.writeFile(file, '# Content');
    await fs.writeFile(path.join(docsDirectory, 'readable.md'), '[home](/)');
    const readFile = fs.readFile.bind(fs);
    vi.spyOn(fs, 'readFile').mockImplementation((filePath, ...args) => {
      if (filePath === file) {
        return Promise.reject(new Error('Cannot read file'));
      }
      return readFile(filePath, ...args);
    });

    const result = await validateLinks(docsDirectory, assetsDirectory);

    expect(result.fileCount).toBe(2);
    expect(result.totalLinks).toBe(1);
    expect(result.errors).toEqual([{ file, error: 'Cannot read file' }]);
    vi.spyOn(console, 'log').mockImplementation(() => {});
    const error = vi.spyOn(console, 'error').mockImplementation(() => {});
    expect(reportValidationResults(result)).toBe(1);
    expect(error).toHaveBeenCalledWith(
      expect.stringContaining('Cannot read file'),
    );
  });
});
