/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { visit, currentURL } from '@ember/test-helpers';
import { setupApplicationTest } from 'website/tests/helpers';
import { a11yAudit } from 'ember-a11y-testing/test-support';

module('Acceptance | tooling/design-tooling-figma-plugin/update-service-icon-colors', function (hooks) {
  setupApplicationTest(hooks);

  test('visiting /tooling/design-tooling-figma-plugin/update-service-icon-colors', async function (assert) {
    await visit('/tooling/design-tooling-figma-plugin/update-service-icon-colors');

    assert.strictEqual(currentURL(), '/tooling/design-tooling-figma-plugin/update-service-icon-colors');
  });

  test('tooling/design-tooling-figma-plugin/update-service-icon-colors page passes automated a11y checks', async function (assert) {
    await visit('/tooling/design-tooling-figma-plugin/update-service-icon-colors');

    await a11yAudit();

    assert.ok(true, 'a11y automation audit passed');
  });
});
