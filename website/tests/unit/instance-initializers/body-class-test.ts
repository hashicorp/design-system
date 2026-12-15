/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import type RouteInfo from '@ember/routing/route-info';

import {
  getRouteBodyClasses,
  updateBodyClasses,
} from 'website/instance-initializers/body-class';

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

  test('getRouteBodyClasses includes application and child route classes', function (assert) {
    const application = makeRouteInfo('application');
    const index = makeRouteInfo('index', application);

    const classes = getRouteBodyClasses(index);

    assert.true(classes.includes('application'));
    assert.true(classes.includes('index'));
  });

  test('updateBodyClasses handles FastBoot SimpleDOM elements without classList', function (assert) {
    let attr = 'custom';
    const simpleBody = {
      getAttribute: () => attr,
      setAttribute: (_name: string, value: string) => {
        attr = value;
      },
    };

    updateBodyClasses(simpleBody, [], ['application', 'index']);
    assert.strictEqual(attr, 'custom application index');

    updateBodyClasses(
      simpleBody,
      ['application', 'index'],
      ['application', 'error'],
    );
    assert.strictEqual(attr, 'custom application error');
  });
});
