/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { visit, currentURL } from '@ember/test-helpers';
import { setupApplicationTest } from 'website/tests/helpers';
import { a11yAudit } from 'ember-a11y-testing/test-support';

module('Acceptance | theming/hds-theming', function (hooks) {
  setupApplicationTest(hooks);

  test('visiting /theming/hds-theming', async function (assert) {
    await visit('/theming/hds-theming');

    assert.strictEqual(currentURL(), '/theming/hds-theming');
  });

  test('theming/hds-theming page passes automated a11y checks', async function (assert) {
    await visit('/theming/hds-theming');

    await a11yAudit();

    assert.ok(true, 'a11y automation audit passed');
  });
});
