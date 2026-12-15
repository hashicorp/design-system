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
} from 'showcase/instance-initializers/body-class';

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

  test('initialize updates body classes across route transitions and cleans up on destroy', async function (assert) {
    const body = document.createElement('div');
    body.classList.add('showcase-app');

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
    const accordion = makeRouteInfo('page-components.accordion', application);
    const alert = makeRouteInfo('page-components.alert', application);

    listener?.({ to: accordion } as Transition);
    assert.true(body.classList.contains('showcase-app'));
    assert.true(body.classList.contains('application'));
    assert.true(body.classList.contains('page-components-accordion'));

    listener?.({ to: alert } as Transition);
    assert.false(body.classList.contains('page-components-accordion'));
    assert.true(body.classList.contains('page-components-alert'));

    destroy(fakeAppInstance);
    await settled();

    assert.true(offCalled);
    assert.true(body.classList.contains('showcase-app'));
    assert.false(body.classList.contains('application'));
    assert.false(body.classList.contains('page-components-alert'));
  });
});
