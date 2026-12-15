/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import type RouteInfo from '@ember/routing/route-info';

import {
  getRouteBodyClasses,
  updateBodyClasses,
} from 'showcase/instance-initializers/body-class';

function makeRouteInfo(
  name: string,
  parent: RouteInfo | null = null,
): RouteInfo {
  return { name, parent } as RouteInfo;
}

module('Unit | Instance Initializer | body-class', function () {
  test('getRouteBodyClasses returns empty array for null routeInfo', function (assert) {
    assert.deepEqual(getRouteBodyClasses(null), []);
  });

  test('getRouteBodyClasses includes segments and cumulative hyphenated names across parent routes', function (assert) {
    const application = makeRouteInfo('application');
    const form = makeRouteInfo('page-components.form', application);
    const frameless = makeRouteInfo('page-components.form.frameless', form);

    const classes = getRouteBodyClasses(frameless);

    assert.true(classes.includes('application'));
    assert.true(classes.includes('page-components'));
    assert.true(classes.includes('form'));
    assert.true(classes.includes('page-components-form'));
    assert.true(classes.includes('frameless'));
    assert.true(classes.includes('page-components-form-frameless'));
  });

  test('updateBodyClasses updates classList and preserves unrelated classes', function (assert) {
    const el = document.createElement('div');
    el.classList.add('unrelated');

    updateBodyClasses(el, [], ['application', 'page-components-button']);
    assert.true(el.classList.contains('unrelated'));
    assert.true(el.classList.contains('application'));
    assert.true(el.classList.contains('page-components-button'));

    updateBodyClasses(
      el,
      ['application', 'page-components-button'],
      ['application', 'page-components-alert'],
    );
    assert.true(el.classList.contains('unrelated'));
    assert.true(el.classList.contains('application'));
    assert.false(el.classList.contains('page-components-button'));
    assert.true(el.classList.contains('page-components-alert'));
  });

  test('updateBodyClasses handles SimpleDOM-like elements without classList', function (assert) {
    let attr = 'existing';
    const simpleBody = {
      getAttribute: () => attr,
      setAttribute: (_name: string, value: string) => {
        attr = value;
      },
    };

    updateBodyClasses(simpleBody, [], ['application', 'index']);
    assert.strictEqual(attr, 'existing application index');

    updateBodyClasses(
      simpleBody,
      ['application', 'index'],
      ['application', 'error'],
    );
    assert.strictEqual(attr, 'existing application error');
  });
});
