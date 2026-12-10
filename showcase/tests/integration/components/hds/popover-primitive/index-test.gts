/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import {
  blur,
  click,
  find,
  focus,
  render,
  settled,
  setupOnerror,
  triggerEvent,
} from '@ember/test-helpers';
import { on } from '@ember/modifier';
import { TrackedObject } from 'tracked-built-ins';
import sinon from 'sinon';

import { HdsPopoverPrimitive } from '@hashicorp/design-system-components/components';
import type { HdsPopoverPrimitiveForceStates } from '@hashicorp/design-system-components/components/hds/popover-primitive/types';
import type { HdsAnchoredPositionOptions } from '@hashicorp/design-system-components/modifiers/hds-anchored-position';

import { setupRenderingTest } from 'showcase/tests/helpers';

module(
  'Integration | Component | hds/popover-primitive/index',
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.afterEach(function () {
      sinon.restore();
    });

    // NOTICE: the PopoverPrimitive is a headless component

    // IDs

    test('it should generate IDs provided and connect them with the popover attributes', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button {{PP.setupPrimitiveToggle}} type="button" />
              <main {{PP.setupPrimitivePopover}} />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      // the popover ID is dynamically generated
      const popover = find('main');
      const popoverId = popover?.id ?? '';
      assert.dom('button').hasAttribute('popovertarget', popoverId);
      assert.dom('button').hasAttribute('aria-controls', popoverId);
      assert.dom('main').hasAttribute('popover', 'auto');
    });

    test('it should use the IDs provided and connect them with the popover attributes', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-toggle')
        .hasAttribute('popovertarget', 'test-popover-primitive-content');
      assert
        .dom('#test-popover-primitive-content')
        .hasAttribute('popover', 'auto');
    });

    // INTERACTIONS

    test('it should toggle the popover visibility on focus in/out', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableSoftEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      // it's hidden by default
      assert.dom('#test-popover-primitive-content').isNotVisible();
      // focus the toggle to show the popover
      await focus('#test-popover-primitive-toggle');
      // now it should be visible
      assert.dom('#test-popover-primitive-content').isVisible();
      // extra test to check that the the content goes on the top layer
      assert.strictEqual(
        document.querySelectorAll('[popover]:popover-open').length,
        1,
      );
      // unfocus the toggle to hide the popover
      await blur('#test-popover-primitive-toggle');
      // should go back to hidden
      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it should not reopen when the browser returns focus to the toggle on close with soft events enabled', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableSoftEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-close-button"
                  type="button"
                  {{on "click" PP.hidePopover}}
                >Close</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
      await click('#test-popover-primitive-close-button');
      assert.dom('#test-popover-primitive-content').isNotVisible();
      assert.dom('#test-popover-primitive-toggle').isFocused();
    });

    test('it should still open on focus after the popover is opened and closed in the same task with soft events enabled', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableSoftEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      // the browser coalesces these into a single closed -> closed toggle event
      const popover = find('#test-popover-primitive-content') as HTMLElement;
      popover.showPopover();
      popover.hidePopover();
      await settled();
      assert.dom('#test-popover-primitive-content').isNotVisible();

      await focus('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
    });

    test('it should toggle the popover visibility on click', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      // it's hidden by default
      assert.dom('#test-popover-primitive-content').isNotVisible();
      // focus the toggle to show the popover
      await click('#test-popover-primitive-toggle');
      // now it should be visible
      assert.dom('#test-popover-primitive-content').isVisible();
      // extra test to check that the the content goes on the top layer
      assert.strictEqual(
        document.querySelectorAll('[popover]:popover-open').length,
        1,
      );
      // click again the toggle to hide the content
      await click('#test-popover-primitive-toggle');
      // should go back to hidden
      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it should continue to work when the toggle element is dynamically swapped', async function (assert) {
      const context = new TrackedObject({
        isSwapped: false,
      });

      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              {{#if context.isSwapped}}
                <button
                  data-test-id="replacement-toggle"
                  type="button"
                  {{PP.setupPrimitiveToggle}}
                >
                  Replacement
                </button>
              {{else}}
                <button
                  data-test-id="original-toggle"
                  type="button"
                  {{PP.setupPrimitiveToggle}}
                >
                  Original
                </button>
              {{/if}}
              <div data-test-id="popover-content" {{PP.setupPrimitivePopover}}>
                Content
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      // verify the initial toggle works as expected
      assert
        .dom('[data-test-id="original-toggle"]')
        .exists('The original toggle is rendered');
      assert
        .dom('[data-test-id="popover-content"]')
        .isNotVisible('The popover is initially hidden');

      await click('[data-test-id="original-toggle"]');
      assert
        .dom('[data-test-id="popover-content"]')
        .isVisible('The popover becomes visible after the first click');

      await click('[data-test-id="original-toggle"]');
      assert
        .dom('[data-test-id="popover-content"]')
        .isNotVisible('The popover is hidden again');

      // swap the toggle element
      context.isSwapped = true;
      await settled();

      assert
        .dom('[data-test-id="original-toggle"]')
        .doesNotExist('The original toggle is removed');
      assert
        .dom('[data-test-id="replacement-toggle"]')
        .exists('The replacement toggle is rendered');

      // verify the *new* toggle now controls the popover
      assert
        .dom('[data-test-id="popover-content"]')
        .isNotVisible('The popover remains hidden after the swap');

      await click('[data-test-id="replacement-toggle"]');
      assert
        .dom('[data-test-id="popover-content"]')
        .isVisible(
          'The popover becomes visible when the new toggle is clicked',
        );

      await click('[data-test-id="replacement-toggle"]');
      assert
        .dom('[data-test-id="popover-content"]')
        .isNotVisible('The popover is hidden again by the new toggle');
    });

    test('it keeps the same popover open when its position options change', async function (assert) {
      const context = new TrackedObject<{
        positionOptions: HdsAnchoredPositionOptions;
      }>({ positionOptions: { placement: 'bottom' } });

      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover
                  anchoredPositionOptions=context.positionOptions
                }}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      const popover = find('#test-popover-primitive-content');
      assert
        .dom('#test-popover-primitive-content')
        .isVisible('The popover is open before changing its position');

      context.positionOptions = { placement: 'top' };
      await settled();
      assert.strictEqual(find('#test-popover-primitive-content'), popover);
      assert
        .dom('#test-popover-primitive-content')
        .isVisible('The popover stays open after changing its position');
    });

    // CALLBACKS

    test('it should invoke the `onOpen/onClose` callbacks', async function (assert) {
      const context = new TrackedObject({
        status: '',
      });

      const onOpen = () => {
        context.status = 'opened';
      };

      const onClose = () => {
        context.status = 'closed';
      };

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div {{PP.setupPrimitivePopover}} />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      // toggle the visibility
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.status, 'opened');
      // toggle it again
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.status, 'closed');
    });

    test('it should invoke the `onFocusOut` callback if focus is lost, and not close the popover', async function (assert) {
      const context = new TrackedObject({
        status: '',
        showButton: true,
      });

      const onFocusOut = () => {
        context.status = 'focus-out';
      };

      const onClickDemoButton = () => {
        context.showButton = false;
      };

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @onFocusOut={{onFocusOut}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                {{#if context.showButton}}
                  <button
                    type="button"
                    id="test-popover-primitive-demo-button"
                    {{on "click" onClickDemoButton}}
                  >
                    Hide me
                  </button>
                {{/if}}
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();

      // trigger the dynamic template change that will cause the popover content to lose focus
      await click('#test-popover-primitive-demo-button');
      assert.strictEqual(context.showButton, false);
      assert.strictEqual(context.status, 'focus-out');
      assert.dom('#test-popover-primitive-content').isVisible();
    });

    test('it should not invoke the `onFocusOut` callback if focus is moved outside of the popover to another element', async function (assert) {
      const context = new TrackedObject({
        status: '',
        showButton: true,
      });

      const onFocusOut = () => {
        context.status = 'focus-out';
      };

      const onClickDemoButton = () => {
        context.showButton = false;
      };

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @onFocusOut={{onFocusOut}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  type="button"
                  id="test-popover-primitive-demo-button"
                  {{on "click" onClickDemoButton}}
                >
                  Demo button
                </button>
              </div>
            </div>
          </HdsPopoverPrimitive>
          <button type="button" id="test-popover-primitive-external-button">
            External button
          </button>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();

      // focus on the button inside the popover
      await focus('#test-popover-primitive-demo-button');
      // move focus to the button outside of the popover
      await focus('#test-popover-primitive-external-button');
      // the popover should be closed, and the `onFocusOut` callback should not be invoked
      assert.dom('#test-popover-primitive-content').isNotVisible();
      assert.strictEqual(context.status, '');
    });

    // ANCHORED POSITION OPTIONS

    // notice: since these options are forwarded to the `hds-anchored-position` modifier and there are specific tests for it, we're not going to test them here
    // plus, since the content elements are moved to the top layer, thery're not scaled like the `ember-testing` container, all the sizes/positions are out of sync

    // POPOVER API (HTML ATTRIBUTES)

    test('the toggle does not have a `popovertarget` attribute by default', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div {{PP.setupPrimitivePopover}} />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-toggle')
        .doesNotHaveAttribute('popovertarget');
    });

    test('the toggle has a `popovertarget` attribute if `@enableClickEvents` is `true`', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-popover"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-toggle')
        .hasAttribute('popovertarget', 'test-popover-primitive-popover');
    });

    test('the popover has a `popover` attribute by default', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-content')
        .hasAttribute('popover', 'auto');
    });

    test('the popover has a `popover` attribute set to `manual` if `@isOpen` is `true` and it reverts to `auto` after "soft" interacting with it', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @isOpen={{true}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      // focus the toggle to show the popover
      await focus('#test-popover-primitive-toggle');
      // unfocus the toggle to hide the popover
      await blur('#test-popover-primitive-toggle');
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('the popover has a `popover` attribute set to `manual` if `@isOpen` is `true` and it reverts to `auto` after "click" interacting with it', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @isOpen={{true}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert
        .dom('#test-popover-primitive-content')
        .hasAttribute('popover', 'manual');
      // this will change back the `popover` attribute to `auto`
      await click('#test-popover-primitive-toggle');
      assert
        .dom('#test-popover-primitive-content')
        .hasAttribute('popover', 'auto');
    });

    test('the popover is open when `isOpen` is true', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @isOpen={{true}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert.dom('#test-popover-primitive-content').isVisible();
    });

    test('the popover opens and closes when `isOpen` changes and `@forceState` is not set', async function (assert) {
      const context = new TrackedObject({ isOpen: false });

      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{context.isOpen}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
      context.isOpen = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      context.isOpen = false;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('the popover switches to open + manual when `isOpen` is set to true after the user manually opens a popover (open + auto) with no `@forceState` defined', async function (assert) {
      const context = new TrackedObject({ isOpen: false });

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @isOpen={{context.isOpen}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
      context.isOpen = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      context.isOpen = false;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    // forceState

    test('it displays the correct state based on `@forceState`', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates | undefined;
      }>({ forceState: undefined });

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isNotVisible();
      context.forceState = 'open';
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
      context.forceState = 'close';
      await settled();
      assert.dom('#test-popover-primitive-content').isNotVisible();
      // popover state and forceState fall out of sync without using onClose/onOpen
      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
      assert.strictEqual(context.forceState, 'close');
    });

    test('it keeps `@forceState` in sync using `@onOpen` and `@onClose`', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ forceState: 'close' });

      const onOpen = () => {
        context.forceState = 'open';
      };
      const onClose = () => {
        context.forceState = 'close';
      };

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @forceState={{context.forceState}}
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      // starts closed
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();

      // external open
      context.forceState = 'open';
      await settled();
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // internal close
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();

      // internal open
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // external close
      context.forceState = 'close';
      await settled();
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it closes when an external toggle controlling @forceState is clicked while focus is inside the popover', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ forceState: 'close' });

      const onToggle = () => {
        context.forceState = context.forceState === 'open' ? 'close' : 'open';
      };
      const onOpen = () => {
        context.forceState = 'open';
      };
      const onClose = () => {
        context.forceState = 'close';
      };

      await render(
        <template>
          <button
            id="test-popover-primitive-external-toggle"
            type="button"
            {{on "click" onToggle}}
          >External toggle</button>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @forceState={{context.forceState}}
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      // simulate mouse interaction:
      // 1. press button 2. focus moves 3. release button + click events 4. button click handler 5. toggle event + onOpen/onClose

      const externalToggle = find('#test-popover-primitive-external-toggle');

      // external open
      await triggerEvent(
        '#test-popover-primitive-external-toggle',
        'pointerdown',
      );
      await focus('#test-popover-primitive-external-toggle');
      externalToggle?.dispatchEvent(
        new PointerEvent('pointerup', { bubbles: true }),
      );
      externalToggle?.dispatchEvent(new MouseEvent('click', { bubbles: true }));
      await settled();
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // native close
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();

      // native open, focus is inside the container
      await click('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // external close
      await triggerEvent(
        '#test-popover-primitive-external-toggle',
        'pointerdown',
      );
      await focus('#test-popover-primitive-external-toggle');
      externalToggle?.dispatchEvent(
        new PointerEvent('pointerup', { bubbles: true }),
      );
      externalToggle?.dispatchEvent(new MouseEvent('click', { bubbles: true }));
      await settled();
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it still closes a manual @isOpen=true popover when focus moves outside the container via a pointer press', async function (assert) {
      await render(
        <template>
          <button id="test-popover-primitive-outside" type="button">
            Outside
          </button>
          <HdsPopoverPrimitive
            @isOpen={{true}}
            @enableClickEvents={{true}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-toggle');
      assert
        .dom('#test-popover-primitive-content')
        .hasAttribute('popover', 'manual');
      assert.dom('#test-popover-primitive-content').isVisible();

      // the browser doesn't light dismiss `manual` popovers, so focus out handling must still close it
      await triggerEvent('#test-popover-primitive-outside', 'pointerdown');
      await focus('#test-popover-primitive-outside');
      await triggerEvent('#test-popover-primitive-outside', 'pointerup');

      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it closes when focus moves outside on a pointer press that is released inside the popover', async function (assert) {
      await render(
        <template>
          <button id="test-popover-primitive-outside" type="button">
            Outside
          </button>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();

      // press outside, then release inside the popover
      await triggerEvent('#test-popover-primitive-outside', 'pointerdown');
      await focus('#test-popover-primitive-outside');
      await triggerEvent('#test-popover-primitive-content', 'pointerup');

      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it closes when focus moves outside on a pointer press that is cancelled', async function (assert) {
      await render(
        <template>
          <button id="test-popover-primitive-outside" type="button">
            Outside
          </button>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();

      // e.g. a native drag: the browser fires `pointercancel` instead of `pointerup`
      await triggerEvent('#test-popover-primitive-outside', 'pointerdown');
      await focus('#test-popover-primitive-outside');
      await triggerEvent('#test-popover-primitive-outside', 'pointercancel');

      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it stays open when focus moves back inside before a pointer press ends', async function (assert) {
      await render(
        <template>
          <button id="test-popover-primitive-outside" type="button">
            Outside
          </button>
          <HdsPopoverPrimitive @enableClickEvents={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle</button>
              <div
                id="test-popover-primitive-content"
                {{PP.setupPrimitivePopover}}
              >Content</div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();

      await triggerEvent('#test-popover-primitive-outside', 'pointerdown');
      await focus('#test-popover-primitive-outside');
      await focus('#test-popover-primitive-toggle');
      await triggerEvent('#test-popover-primitive-outside', 'pointerup');

      assert.dom('#test-popover-primitive-content').isVisible();
    });

    test('it renders open as auto when `@forceState` is initially open', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it updates the internal `isOpen` state when another auto popover with `@forceState` open hides it on render', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle-1"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle 1</button>
              <div
                id="test-popover-primitive-content-1"
                {{PP.setupPrimitivePopover}}
              >Content 1</div>
              <span id="test-popover-primitive-is-open-1">{{if
                  PP.isOpen
                  "open"
                  "closed"
                }}</span>
            </div>
          </HdsPopoverPrimitive>
          <HdsPopoverPrimitive @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                id="test-popover-primitive-toggle-2"
                type="button"
                {{PP.setupPrimitiveToggle}}
              >Toggle 2</button>
              <div
                id="test-popover-primitive-content-2"
                {{PP.setupPrimitivePopover}}
              >Content 2</div>
              <span id="test-popover-primitive-is-open-2">{{if
                  PP.isOpen
                  "open"
                  "closed"
                }}</span>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content-1').isNotVisible();
      assert.dom('#test-popover-primitive-is-open-1').hasText('closed');
      assert.dom('#test-popover-primitive-content-2').isVisible();
      assert.dom('#test-popover-primitive-is-open-2').hasText('open');
    });

    test('it keeps the current state when @forceState changes to undefined', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates | undefined;
      }>({ forceState: 'open' });

      await render(
        <template>
          <HdsPopoverPrimitive @forceState={{context.forceState}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isVisible();
      context.forceState = undefined;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    // isOpen + forceState

    test('it renders closed + auto when `@isOpen` is true and `@forceState` is initially close', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{true}} @forceState="close" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders open + auto when `@isOpen` is false and `@forceState` is initially open', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{false}} @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders open + auto when `@isOpen` is true and `@forceState` is initially open', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{true}} @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders closed + auto when `@isOpen` is false and `@forceState` is initially close', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{false}} @forceState="close" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it stays closed when only `@isOpen` changes to true while `@forceState` is close', async function (assert) {
      const context = new TrackedObject({ isOpen: false });

      await render(
        <template>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState="close"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isNotVisible();
      context.isOpen = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it stays open when only `@isOpen` changes to false while `@forceState` is open', async function (assert) {
      const context = new TrackedObject({ isOpen: true });

      await render(
        <template>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState="open"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isVisible();
      context.isOpen = false;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it applies `@isOpen` changes after `@forceState` changes to undefined', async function (assert) {
      const context = new TrackedObject<{
        isOpen: boolean;
        forceState: HdsPopoverPrimitiveForceStates | undefined;
      }>({ isOpen: false, forceState: 'close' });

      await render(
        <template>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isNotVisible();
      context.forceState = undefined;
      await settled();
      context.isOpen = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
    });

    test('it closes a popover set to `@isOpen` true as auto when `@forceState` changes to close', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates | undefined;
        status: string;
      }>({ forceState: undefined, status: '' });

      const onClose = () => {
        context.status = 'closed';
      };

      await render(
        <template>
          <button
            id="test-popover-primitive-return-focus-button"
            type="button"
          >Return focus here</button>
          <HdsPopoverPrimitive
            @isOpen={{true}}
            @forceState={{context.forceState}}
            @returnFocusTo="test-popover-primitive-return-focus-button"
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-inner-button"
                  type="button"
                >Inner</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      await focus('#test-popover-primitive-inner-button');
      context.forceState = 'close';
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
      assert.dom('#test-popover-primitive-return-focus-button').isFocused();
      assert.strictEqual(context.status, 'closed');
    });

    test('it renders closed + auto when `@isOpen` changes to true and `@forceState` changes to close at the same time', async function (assert) {
      const context = new TrackedObject<{
        isOpen: boolean;
        forceState: HdsPopoverPrimitiveForceStates | undefined;
      }>({ isOpen: false, forceState: undefined });

      await render(
        <template>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isNotVisible();
      context.forceState = 'close';
      context.isOpen = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders open + auto when `@isOpen` changes to false and `@forceState` changes to open at the same time', async function (assert) {
      const context = new TrackedObject<{
        isOpen: boolean;
        forceState: HdsPopoverPrimitiveForceStates | undefined;
      }>({ isOpen: true, forceState: undefined });

      await render(
        <template>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      context.forceState = 'open';
      context.isOpen = false;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it does not run close handling when `@isOpen` changes to false and `@forceState` changes to open at the same time', async function (assert) {
      const context = new TrackedObject<{
        isOpen: boolean;
        forceState: HdsPopoverPrimitiveForceStates | undefined;
        status: string;
      }>({ isOpen: true, forceState: undefined, status: '' });

      const onOpen = () => {
        context.status = 'opened';
      };
      const onClose = () => {
        context.status = 'closed';
      };

      await render(
        <template>
          <button
            id="test-popover-primitive-return-focus-button"
            type="button"
          >Return focus here</button>
          <HdsPopoverPrimitive
            @isOpen={{context.isOpen}}
            @forceState={{context.forceState}}
            @returnFocusTo="test-popover-primitive-return-focus-button"
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-inner-button"
                  type="button"
                >Inner</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-inner-button');
      context.status = '';
      context.forceState = 'open';
      context.isOpen = false;
      await settled();

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
      assert.dom('#test-popover-primitive-inner-button').isFocused();
      assert.strictEqual(context.status, '');
    });

    test('it changes to auto + does not run close handling when `@forceState` is changed from undefined to open on an open `@isOpen` popover', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates | undefined;
        status: string;
      }>({ forceState: undefined, status: '' });

      const onOpen = () => {
        context.status = 'opened';
      };
      const onClose = () => {
        context.status = 'closed';
      };

      await render(
        <template>
          <button
            id="test-popover-primitive-return-focus-button"
            type="button"
          >Return focus here</button>
          <HdsPopoverPrimitive
            @isOpen={{true}}
            @forceState={{context.forceState}}
            @returnFocusTo="test-popover-primitive-return-focus-button"
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-inner-button"
                  type="button"
                >Inner</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-inner-button');
      context.status = '';
      context.forceState = 'open';
      await settled();

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
      assert.dom('#test-popover-primitive-inner-button').isFocused();
      assert.strictEqual(context.status, '');
    });

    // forceState + element lifecycle

    test('it renders a replacement popover element as open when `@forceState` changes to open, even if the user manually closed the original', async function (assert) {
      const context = new TrackedObject<{
        isSwapped: boolean;
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ isSwapped: false, forceState: 'close' });

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              {{#if context.isSwapped}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                >Replacement</div>
              {{else}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                >Original</div>
              {{/if}}
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      context.forceState = 'open';
      await settled();
      assert.dom('#test-popover-primitive-content').isVisible();
      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isNotVisible();
      context.isSwapped = true;
      await settled();
      // @forceState is still open because there is no @onClose to sync the tracked forceState value with the user's manual close
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto')
        .hasText('Replacement');
    });

    test('it renders a replacement popover element as closed when `@forceState` changes to close, even if the user manually opened the original', async function (assert) {
      const context = new TrackedObject<{
        isSwapped: boolean;
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ isSwapped: false, forceState: 'open' });

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <span id="test-popover-primitive-state">{{if
                PP.isOpen
                "open"
                "closed"
              }}</span>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              {{#if context.isSwapped}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                >Replacement</div>
              {{else}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                >Original</div>
              {{/if}}
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      context.forceState = 'close';
      await settled();
      assert.dom('#test-popover-primitive-content').isNotVisible();
      await click('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
      assert.dom('#test-popover-primitive-state').hasText('open');
      // swap in an new element that starts with the current forceState value
      context.isSwapped = true;
      await settled();
      // @forceState is still closed bc there is no @onOpen to sync the tracked forceState value with the user's manual open
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto')
        .hasText('Replacement');
      // a newly swapped in element that starts closed fires no toggle event
      // prev element had isOpen = true, so make sure isOpen state was properly updated to closed for new element
      assert.dom('#test-popover-primitive-state').hasText('closed');
    });

    test('it renders open + auto using the latest `@forceState` value when the popover element is rendered later', async function (assert) {
      const context = new TrackedObject<{
        isRendered: boolean;
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ isRendered: false, forceState: 'close' });

      await render(
        <template>
          <HdsPopoverPrimitive @forceState={{context.forceState}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              {{#if context.isRendered}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                />
              {{/if}}
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      context.forceState = 'open';
      await settled();
      assert.dom('#test-popover-primitive-content').doesNotExist();
      context.isRendered = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders closed + auto using the latest `@forceState` value when the popover element is rendered later', async function (assert) {
      const context = new TrackedObject<{
        isRendered: boolean;
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ isRendered: false, forceState: 'open' });

      await render(
        <template>
          <HdsPopoverPrimitive @forceState={{context.forceState}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              {{#if context.isRendered}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                />
              {{/if}}
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      context.forceState = 'close';
      await settled();
      context.isRendered = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isNotVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it renders open + auto when `@forceState` changes to open in the same render that inserts the popover element', async function (assert) {
      const context = new TrackedObject<{
        isRendered: boolean;
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ isRendered: false, forceState: 'close' });

      await render(
        <template>
          <HdsPopoverPrimitive @forceState={{context.forceState}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              {{#if context.isRendered}}
                <div
                  {{PP.setupPrimitivePopover}}
                  id="test-popover-primitive-content"
                />
              {{/if}}
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      context.forceState = 'open';
      context.isRendered = true;
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it stays open as auto when its position options change while `@forceState` is open', async function (assert) {
      const context = new TrackedObject<{
        positionOptions: HdsAnchoredPositionOptions;
      }>({ positionOptions: { placement: 'bottom' } });

      await render(
        <template>
          <HdsPopoverPrimitive @forceState="open" as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover
                  anchoredPositionOptions=context.positionOptions
                }}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isVisible();
      context.positionOptions = { placement: 'top' };
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'auto');
    });

    test('it stays open as manual when its position options change while `@isOpen` is true', async function (assert) {
      const context = new TrackedObject<{
        positionOptions: HdsAnchoredPositionOptions;
      }>({ positionOptions: { placement: 'bottom' } });

      await render(
        <template>
          <HdsPopoverPrimitive @isOpen={{true}} as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover
                  anchoredPositionOptions=context.positionOptions
                }}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
      context.positionOptions = { placement: 'top' };
      await settled();
      assert
        .dom('#test-popover-primitive-content')
        .isVisible()
        .hasAttribute('popover', 'manual');
    });

    // forceState + soft events

    test('it can still open on focus when `@forceState` is close and soft events are enabled', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive
            @enableSoftEvents={{true}}
            @forceState="close"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      assert.dom('#test-popover-primitive-content').isNotVisible();
      await focus('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
    });

    test('it keeps `@forceState` in sync using `@onOpen` and `@onClose` with soft events enabled', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ forceState: 'close' });

      const onOpen = () => {
        context.forceState = 'open';
      };
      const onClose = () => {
        context.forceState = 'close';
      };

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableSoftEvents={{true}}
            @forceState={{context.forceState}}
            @onOpen={{onOpen}}
            @onClose={{onClose}}
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      // starts closed
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();

      // internal open
      await focus('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // internal close
      await blur('#test-popover-primitive-toggle');
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();

      // external open
      context.forceState = 'open';
      await settled();
      assert.strictEqual(context.forceState, 'open');
      assert.dom('#test-popover-primitive-content').isVisible();

      // external close
      context.forceState = 'close';
      await settled();
      assert.strictEqual(context.forceState, 'close');
      assert.dom('#test-popover-primitive-content').isNotVisible();
    });

    test('it does not reopen when `@returnFocusTo` moves focus to the toggle with soft events enabled', async function (assert) {
      await render(
        <template>
          <HdsPopoverPrimitive
            @enableSoftEvents={{true}}
            @returnFocusTo="test-popover-primitive-toggle"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-close-button"
                  type="button"
                  {{on "click" PP.hidePopover}}
                >Close</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-toggle');
      assert.dom('#test-popover-primitive-content').isVisible();
      await click('#test-popover-primitive-close-button');
      assert.dom('#test-popover-primitive-content').isNotVisible();
      assert.dom('#test-popover-primitive-toggle').isFocused();
    });

    test('it stays open when `@forceState` is set to open during the mouse leave delay', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ forceState: 'close' });

      await render(
        <template>
          <HdsPopoverPrimitive
            @enableSoftEvents={{true}}
            @forceState={{context.forceState}}
            as |PP|
          >
            <div
              {{PP.setupPrimitiveContainer}}
              id="test-popover-primitive-container"
            >
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await triggerEvent('#test-popover-primitive-container', 'mouseenter');
      assert.dom('#test-popover-primitive-content').isVisible();
      await triggerEvent('#test-popover-primitive-container', 'mouseleave');
      context.forceState = 'open';
      await settled();
      // the leave delay uses a plain timeout, which `settled` does not wait for
      await new Promise((resolve) => setTimeout(resolve, 600));
      assert.dom('#test-popover-primitive-content').isVisible();
    });

    // returnFocusTo

    test('it moves focus to the `@returnFocusTo` element when closed from inside', async function (assert) {
      await render(
        <template>
          <button
            id="test-popover-primitive-return-focus-button"
            type="button"
          >Return focus here</button>
          <HdsPopoverPrimitive
            @enableClickEvents={{true}}
            @returnFocusTo="test-popover-primitive-return-focus-button"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-close-button"
                  type="button"
                  {{on "click" PP.hidePopover}}
                >Close</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await click('#test-popover-primitive-toggle');
      await click('#test-popover-primitive-close-button');
      assert.dom('#test-popover-primitive-content').isNotVisible();
      assert.dom('#test-popover-primitive-return-focus-button').isFocused();
    });

    test('it moves focus to the `@returnFocusTo` element when `@forceState` changes to close with focus inside', async function (assert) {
      const context = new TrackedObject<{
        forceState: HdsPopoverPrimitiveForceStates;
      }>({ forceState: 'open' });

      await render(
        <template>
          <button
            id="test-popover-primitive-return-focus-button"
            type="button"
          >Return focus here</button>
          <HdsPopoverPrimitive
            @forceState={{context.forceState}}
            @returnFocusTo="test-popover-primitive-return-focus-button"
            as |PP|
          >
            <div {{PP.setupPrimitiveContainer}}>
              <button
                {{PP.setupPrimitiveToggle}}
                id="test-popover-primitive-toggle"
                type="button"
              />
              <div
                {{PP.setupPrimitivePopover}}
                id="test-popover-primitive-content"
              >
                <button
                  id="test-popover-primitive-inner-button"
                  type="button"
                >Inner</button>
              </div>
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );

      await focus('#test-popover-primitive-inner-button');
      context.forceState = 'close';
      await settled();
      assert.dom('#test-popover-primitive-content').isNotVisible();
      assert.dom('#test-popover-primitive-return-focus-button').isFocused();
    });

    // TEARDOWN

    test('it should remove the anchored position listeners when destroyed', async function (assert) {
      const addSpy = sinon.spy(window, 'addEventListener');
      const removeSpy = sinon.spy(window, 'removeEventListener');
      const countScrollCalls = (spy: sinon.SinonSpy) =>
        spy.getCalls().filter((call) => call.args[0] === 'scroll').length;
      const context = new TrackedObject({ isRendered: true });

      await render(
        <template>
          {{#if context.isRendered}}
            <HdsPopoverPrimitive as |PP|>
              <div {{PP.setupPrimitiveContainer}}>
                <button {{PP.setupPrimitiveToggle}} type="button" />
                <div {{PP.setupPrimitivePopover}} />
              </div>
            </HdsPopoverPrimitive>
          {{/if}}
        </template>,
      );
      assert.true(countScrollCalls(addSpy) > 0, 'scroll listeners are added');

      context.isRendered = false;
      await settled();
      assert.strictEqual(
        countScrollCalls(removeSpy),
        countScrollCalls(addSpy),
        'scroll listeners are removed',
      );
    });

    test('it should replace the anchored position listeners when the toggle element is swapped', async function (assert) {
      const addSpy = sinon.spy(window, 'addEventListener');
      const removeSpy = sinon.spy(window, 'removeEventListener');
      const countScrollCalls = (spy: sinon.SinonSpy) =>
        spy.getCalls().filter((call) => call.args[0] === 'scroll').length;
      const countActiveScrollListeners = () =>
        countScrollCalls(addSpy) - countScrollCalls(removeSpy);
      const context = new TrackedObject({ isSwapped: false });

      await render(
        <template>
          <HdsPopoverPrimitive as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              {{#if context.isSwapped}}
                <button {{PP.setupPrimitiveToggle}} type="button" />
              {{else}}
                <button {{PP.setupPrimitiveToggle}} type="button" />
              {{/if}}
              <div {{PP.setupPrimitivePopover}} />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      const activeBeforeSwap = countActiveScrollListeners();
      assert.true(activeBeforeSwap > 0, 'scroll listeners are added');

      context.isSwapped = true;
      await settled();
      assert.strictEqual(
        countActiveScrollListeners(),
        activeBeforeSwap,
        'swapping the toggle does not add more scroll listeners',
      );
    });

    // ASSERTIONS

    test('it should throw an assertion if the toggle element is not a button', async function (assert) {
      const errorMessage =
        'The toggle element of "Hds::PopoverPrimitive" must be a <button>; element received: <div>';
      assert.expect(2);
      setupOnerror(function (error) {
        assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
      });
      await render(
        <template>
          <HdsPopoverPrimitive as |PP|>
            <div {{PP.setupPrimitiveContainer}}>
              {{! @glint-expect-error - testing invalid component usage }}
              <div {{PP.setupPrimitiveToggle}} />
              <div {{PP.setupPrimitivePopover}} />
            </div>
          </HdsPopoverPrimitive>
        </template>,
      );
      assert.throws(function () {
        throw new Error(errorMessage);
      });
    });
  },
);
