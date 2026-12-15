/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { destroy } from '@ember/destroyable';
import { settled } from '@ember/test-helpers';
import type ApplicationInstance from '@ember/application/instance';
import type RouteInfo from '@ember/routing/route-info';
import type Transition from '@ember/routing/transition';
import { module, test } from 'qunit';

import {
  getRouteBodyClasses,
  initialize,
  updateBodyClasses,
} from 'website/instance-initializers/body-class';

function makeRouteInfo(
  name: string,
  parent: RouteInfo | null = null,
): RouteInfo {
  return { name, parent } as RouteInfo;
}

module('Unit | Instance Initializer | body-class', function () {
  test('getRouteBodyClasses returns empty array for null or undefined routeInfo', function (assert) {
    assert.deepEqual(getRouteBodyClasses(null), []);
    assert.deepEqual(getRouteBodyClasses(undefined), []);
  });

  test('getRouteBodyClasses includes application and child route classes', function (assert) {
    const application = makeRouteInfo('application');
    const index = makeRouteInfo('index', application);

    const classes = getRouteBodyClasses(index);

    assert.true(classes.includes('application'));
    assert.true(classes.includes('index'));
  });

  test('updateBodyClasses updates browser classList and preserves unrelated classes', function (assert) {
    const el = document.createElement('div');
    el.classList.add('doc-page-wrapper');

    updateBodyClasses(el, [], ['application', 'index']);
    assert.true(el.classList.contains('doc-page-wrapper'));
    assert.true(el.classList.contains('application'));
    assert.true(el.classList.contains('index'));

    updateBodyClasses(el, ['application', 'index'], ['application', 'error']);
    assert.true(el.classList.contains('doc-page-wrapper'));
    assert.true(el.classList.contains('application'));
    assert.false(el.classList.contains('index'));
    assert.true(el.classList.contains('error'));
  });

  test('updateBodyClasses handles FastBoot SimpleDOM elements without classList', function (assert) {
    let attr: string | null = 'custom';
    const simpleBody = {
      getAttribute: () => attr,
      setAttribute: (_name: string, value: string) => {
        attr = value;
      },
      removeAttribute: () => {
        attr = null;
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

  test('initialize cleans up browser classes on destroy and removes listener', async function (assert) {
    const body = document.createElement('div');
    body.classList.add('doc-page-wrapper');

    let listener: ((transition: Transition) => void) | undefined;
    let offCalled = false;

    const fakeRouter = {
      on(event: string, fn: (transition: Transition) => void) {
        if (event === 'routeDidChange') {
          listener = fn;
        }
      },
      off(event: string, fn: (transition: Transition) => void) {
        if (event === 'routeDidChange' && fn === listener) {
          offCalled = true;
          listener = undefined;
        }
      },
    };

    const fakeAppInstance = {
      lookup(name: string) {
        if (name === 'service:router') {
          return fakeRouter;
        }
        if (name === 'service:-document') {
          return { body };
        }
        return undefined;
      },
    } as unknown as ApplicationInstance;

    initialize(fakeAppInstance);

    const application = makeRouteInfo('application');
    const index = makeRouteInfo('index', application);
    listener?.({ to: index } as Transition);

    assert.true(body.classList.contains('application'));
    assert.true(body.classList.contains('index'));

    destroy(fakeAppInstance);
    await settled();

    assert.true(offCalled);
    assert.true(body.classList.contains('doc-page-wrapper'));
    assert.false(body.classList.contains('application'));
    assert.false(body.classList.contains('index'));
  });

  test('initialize preserves SimpleDOM body classes on FastBoot teardown', async function (assert) {
    let attr: string | null = 'doc-page-wrapper';
    const simpleBody = {
      getAttribute: () => attr,
      setAttribute: (_name: string, value: string) => {
        attr = value;
      },
    };

    let listener: ((transition: Transition) => void) | undefined;
    let offCalled = false;

    const fakeRouter = {
      on(event: string, fn: (transition: Transition) => void) {
        if (event === 'routeDidChange') {
          listener = fn;
        }
      },
      off(event: string, fn: (transition: Transition) => void) {
        if (event === 'routeDidChange' && fn === listener) {
          offCalled = true;
          listener = undefined;
        }
      },
    };

    const fakeAppInstance = {
      lookup(name: string) {
        if (name === 'service:router') {
          return fakeRouter;
        }
        if (name === 'service:-document') {
          return { body: simpleBody };
        }
        return undefined;
      },
    } as unknown as ApplicationInstance;

    initialize(fakeAppInstance);

    const application = makeRouteInfo('application');
    const index = makeRouteInfo('index', application);
    listener?.({ to: index } as Transition);

    assert.strictEqual(attr, 'doc-page-wrapper index application');

    destroy(fakeAppInstance);
    await settled();

    assert.true(offCalled);
    assert.strictEqual(attr, 'doc-page-wrapper index application');
  });
});
