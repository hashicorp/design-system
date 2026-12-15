/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { visit, currentURL } from '@ember/test-helpers';
import { setupApplicationTest } from 'website/tests/helpers';
import { a11yAudit } from 'ember-a11y-testing/test-support';

module('Acceptance | theming/theme-context', function (hooks) {
  setupApplicationTest(hooks);

  test('visiting /theming/theme-context', async function (assert) {
    await visit('/theming/theme-context');

    assert.strictEqual(currentURL(), '/theming/theme-context');
  });

  test('theming/theme-context page passes automated a11y checks', async function (assert) {
    // HdsAppFrame contains a <main> landmark, which is why we disable certain a11y rules related to landmarks
    let axeOptions = {
      rules: {
        'landmark-unique': {
          enabled: false,
        },
        'landmark-no-duplicate-main': {
          enabled: false,
        },
        'landmark-main-is-top-level': {
          enabled: false,
        },
      },
    };

    await visit('/theming/theme-context');

    await a11yAudit(axeOptions);

    assert.ok(true, 'a11y automation audit passed');
  });
});
