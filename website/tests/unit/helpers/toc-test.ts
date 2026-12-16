/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';

import {
  getChildPages,
  getPageTitle,
  getTopLevelPages,
} from 'website/helpers/toc';
import type { Toc, TocPage } from 'website/helpers/toc';

const page = (
  pageURL: string,
  navigation: { hidden?: boolean; label?: string } = {},
  title: string = pageURL,
): TocPage => {
  const parts = pageURL.split('/');
  const pageName = parts.pop();
  return {
    pageURL,
    pageName,
    pageParents: parts,
    pageAttributes: { title, navigation },
  };
};

const toc: Toc = {
  flat: [
    page('tooling/mcp-server'),
    page('tooling/ai-skills'),
    page('tooling/ai-skills/one'),
    page('tooling/ai-skills/two', { hidden: true }),
    page('tooling/ai-skills/three', { label: 'Third' }, 'Three'),
    page('foundations/colors'),
  ],
};

module('Unit | Helper | toc', function () {
  test('getChildPages returns the visible pages nested directly under a page', function (assert) {
    assert.deepEqual(
      getChildPages(toc, 'tooling/ai-skills').map((p) => p.pageURL),
      ['tooling/ai-skills/one', 'tooling/ai-skills/three'],
    );
    assert.deepEqual(getChildPages(toc, 'tooling/mcp-server'), []);
  });

  test('getChildPages returns an empty list if the TOC is not available', function (assert) {
    assert.deepEqual(getChildPages(undefined, 'tooling/ai-skills'), []);
  });

  test('getTopLevelPages excludes the pages nested under another page', function (assert) {
    assert.deepEqual(
      getTopLevelPages(toc, 'tooling').map((p) => p.pageURL),
      ['tooling/mcp-server', 'tooling/ai-skills'],
    );
  });

  test('getPageTitle prefers the navigation label over the title', function (assert) {
    assert.strictEqual(getPageTitle(toc.flat[4] as TocPage), 'Third');
    assert.strictEqual(
      getPageTitle(toc.flat[1] as TocPage),
      'tooling/ai-skills',
    );
  });
});
