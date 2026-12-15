/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { visit, currentURL } from '@ember/test-helpers';
import { setupApplicationTest } from 'website/tests/helpers';
import { a11yAudit } from 'ember-a11y-testing/test-support';

module('Acceptance | tooling/mcp-server', function (hooks) {
  setupApplicationTest(hooks);

  test('visiting /tooling/mcp-server', async function (assert) {
    await visit('/tooling/mcp-server');

    assert.strictEqual(currentURL(), '/tooling/mcp-server');
  });

  test('tooling/mcp-server page passes automated a11y checks', async function (assert) {
    await visit('/tooling/mcp-server');

    await a11yAudit();

    assert.ok(true, 'a11y automation audit passed');
  });
});
