/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';

import { LANGUAGES } from '@hashicorp/design-system-components/components/hds/code-block/index';
import {
  encodeCode,
  getPrism,
  loadPrism,
  normalizeWhitespace,
} from '@hashicorp/design-system-components/components/hds/code-block/prism';

type Prism = Parameters<typeof normalizeWhitespace>[0];

module('Unit | Component | hds/code-block/prism', function () {
  test('`loadPrism` returns the same promise when called repeatedly', function (assert) {
    assert.strictEqual(loadPrism(), loadPrism());
  });

  test('`loadPrism` registers a grammar for every supported language', async function (assert) {
    const prism = await loadPrism();

    [...LANGUAGES, 'handlebars'].forEach((language) => {
      assert.ok(
        prism.languages[language],
        `a grammar is registered for "${language}"`,
      );
    });
  });

  test('`loadPrism` registers the line numbers and line highlight plugins', async function (assert) {
    const prism = await loadPrism();

    assert.ok(prism.plugins['lineNumbers'], 'lineNumbers is registered');
    assert.ok(prism.plugins['lineHighlight'], 'lineHighlight is registered');
  });

  test('`loadPrism` disables automatic highlighting of the page', async function (assert) {
    const prism = await loadPrism();

    assert.true(prism.manual);
  });

  test('`getPrism` returns the loaded instance once `loadPrism` has resolved', async function (assert) {
    const prism = await loadPrism();

    assert.strictEqual(getPrism(), prism);
  });

  test('`encodeCode` escapes HTML in the same way as `Prism.util.encode`', async function (assert) {
    const prism = await loadPrism();
    const code = "<a href='#'>Tom &amp; Jerry</a>\u00a0";

    assert.strictEqual(
      encodeCode(code),
      "&lt;a href='#'>Tom &amp;amp; Jerry&lt;/a> ",
    );
    assert.strictEqual(encodeCode(code), prism.util.encode(code) as string);
  });

  test('`normalizeWhitespace` uses the normalize-whitespace plugin when it is loaded', function (assert) {
    const prism = {
      plugins: {
        NormalizeWhitespace: { normalize: (code: string) => code.trim() },
      },
    } as unknown as Prism;

    assert.strictEqual(normalizeWhitespace(prism, '  foo  '), 'foo');
  });

  test('`normalizeWhitespace` returns the code unchanged when the normalize-whitespace plugin is not loaded', function (assert) {
    const prism = { plugins: {} } as unknown as Prism;

    assert.strictEqual(normalizeWhitespace(prism, '  foo  '), '  foo  ');
  });
});
