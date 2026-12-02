/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

export type HdsPrism = typeof import('prismjs');

let prismPromise: Promise<HdsPrism> | undefined;
let loadedPrism: HdsPrism | undefined;

// prism's language and plugin files are plain scripts that read a global `Prism`,
// so each phase only starts once the files it depends on have executed
const loadCore = async (): Promise<HdsPrism> => {
  // stops prism from highlighting every `language-*` element on the page, including ones Ember renders
  (globalThis as { Prism?: Partial<HdsPrism> }).Prism ??= { manual: true };

  const { default: prism } = await import('prismjs');

  return prism;
};

const loadPlugins = async (): Promise<void> => {
  // line-highlight's `complete` hook expects line-numbers' hook to have run before it
  await import('prismjs/plugins/line-numbers/prism-line-numbers');
  await import('prismjs/plugins/line-highlight/prism-line-highlight');
};

const loadLanguages = async (): Promise<void> => {
  await Promise.all([
    import('prismjs/components/prism-bash'),
    import('prismjs/components/prism-go'),
    import('prismjs/components/prism-hcl'),
    import('prismjs/components/prism-json'),
    import('prismjs/components/prism-log'),
    import('prismjs/components/prism-ruby'),
    import('prismjs/components/prism-yaml'),
    // not a public language, but the Helios website renders handlebars snippets
    import('prismjs/components/prism-markup-templating'),
  ]);

  await Promise.all([
    import('prismjs/components/prism-shell-session'),
    import('prismjs/components/prism-handlebars'),
  ]);
};

const load = async (): Promise<HdsPrism> => {
  const prism = await loadCore();
  await Promise.all([loadPlugins(), loadLanguages()]);

  loadedPrism = prism;

  return prism;
};

export const loadPrism = (): Promise<HdsPrism> => {
  prismPromise ??= load().catch((error: unknown) => {
    // allows the next code block to retry, e.g. after a chunk failed to download
    prismPromise = undefined;
    throw error;
  });

  return prismPromise;
};

export const getPrism = (): HdsPrism | undefined => loadedPrism;

// matches `Prism.util.encode`, so code can still be shown if prism fails to load
export const encodeCode = (code: string): string =>
  code
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/\u00a0/g, ' ');

// the normalize-whitespace plugin is only present if the consuming app loads it
export const normalizeWhitespace = (prism: HdsPrism, code: string): string => {
  const plugin = prism.plugins['NormalizeWhitespace'] as
    | { normalize: (code: string) => string }
    | undefined;

  return plugin !== undefined ? plugin.normalize(code) : code;
};
