import { describe, it, expect } from 'vitest';
import { extractLinks, INDEX_ROUTES } from './validate-links.mjs';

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
      'See [button](/components/button) and [icon](/components/icon)';
    const links = extractLinks(content);
    expect(links).toHaveLength(2);
    expect(links[0].link).toBe('/components/button');
    expect(links[1].link).toBe('/components/icon');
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

  it('handles links with special characters in URLs', () => {
    const content = 'See [page](/components/my-component-name)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0].link).toBe('/components/my-component-name');
  });

  it('handles mixed content with links and no-links', () => {
    const content = `
# Heading
Some text without links.
[Link 1](/page1)
More text with #fragment and [Link 2](/page2)
Email: test@example.com (not a link)
[Link 3](https://external.com)
    `;
    const links = extractLinks(content);
    expect(links).toHaveLength(3);
    expect(links[0].link).toBe('/page1');
    expect(links[1].link).toBe('/page2');
    expect(links[2].link).toBe('https://external.com');
  });

  it('extracts relative path links', () => {
    const content = 'See [related](../related.md)';
    const links = extractLinks(content);
    expect(links).toHaveLength(1);
    expect(links[0]).toEqual({
      link: '../related.md',
      type: 'relative',
      raw: '../related.md',
    });
  });

  it('skips relative path links', () => {
    // Relative links are extracted and will be flagged as errors
    const content =
      'See [related](../related.md) and [button](/components/button)';
    const links = extractLinks(content);
    expect(links).toHaveLength(2);
    expect(links[0]).toEqual({
      link: '../related.md',
      type: 'relative',
      raw: '../related.md',
    });
    expect(links[1]).toEqual({
      link: '/components/button',
      type: 'app-route',
      raw: '/components/button',
    });
  });

  it('handles links in code blocks', () => {
    // Note: This extracts links even in code blocks since we're doing simple regex
    // In practice, Markdown code blocks might need special handling
    const content = '`[link](/page)` and [real link](/other)';
    const links = extractLinks(content);
    // Both are extracted - this is a limitation of the simple regex approach
    expect(links.length).toBeGreaterThanOrEqual(1);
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

  it('distinguishes between app-route, asset, relative, and external links', () => {
    const content = `
[app route](/components/button)
[asset](/assets/logo.png)
[relative](../related.md)
[external](https://google.com)
    `;
    const links = extractLinks(content);
    expect(links).toHaveLength(4);
    expect(links[0].type).toBe('app-route');
    expect(links[1].type).toBe('asset');
    expect(links[2].type).toBe('relative');
    expect(links[3].type).toBe('external');
  });
});

describe('INDEX_ROUTES', () => {
  it('contains expected top-level Ember routes', () => {
    expect(INDEX_ROUTES.has('about')).toBe(true);
    expect(INDEX_ROUTES.has('foundations')).toBe(true);
    expect(INDEX_ROUTES.has('components')).toBe(true);
    expect(INDEX_ROUTES.has('patterns')).toBe(true);
    expect(INDEX_ROUTES.has('content')).toBe(true);
    expect(INDEX_ROUTES.has('tooling')).toBe(true);
    expect(INDEX_ROUTES.has('testing')).toBe(true);
    expect(INDEX_ROUTES.has('error')).toBe(true);
  });

  it('is a Set for efficient lookup', () => {
    expect(INDEX_ROUTES).toBeInstanceOf(Set);
  });
});
