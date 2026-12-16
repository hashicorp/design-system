/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { visit, currentURL } from '@ember/test-helpers';
import { setupApplicationTest } from 'website/tests/helpers';
import { a11yAudit } from 'ember-a11y-testing/test-support';

module('Acceptance | tooling/ai-skills/theming-readiness-audit', function (hooks) {
  setupApplicationTest(hooks);

  test('visiting /tooling/ai-skills/theming-readiness-audit', async function (assert) {
    await visit('/tooling/ai-skills/theming-readiness-audit');

    assert.strictEqual(currentURL(), '/tooling/ai-skills/theming-readiness-audit');
  });

  test('tooling/ai-skills/theming-readiness-audit page passes automated a11y checks', async function (assert) {
    await visit('/tooling/ai-skills/theming-readiness-audit');

    await a11yAudit();

    assert.ok(true, 'a11y automation audit passed');
  });
});
