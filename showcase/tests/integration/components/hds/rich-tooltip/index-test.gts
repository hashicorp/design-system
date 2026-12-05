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
  resetOnerror,
  settled,
} from '@ember/test-helpers';
import { on } from '@ember/modifier';
import { TrackedObject } from 'tracked-built-ins';

import { HdsRichTooltip } from '@hashicorp/design-system-components/components';
import type { HdsPopoverPrimitiveForceStates } from '@hashicorp/design-system-components/components/hds/popover-primitive/types';

import { setupRenderingTest, wait } from 'showcase/tests/helpers';

module('Integration | Component | hds/rich-tooltip/index', function (hooks) {
  setupRenderingTest(hooks);

  hooks.afterEach(() => {
    resetOnerror();
  });

  test('it should render the component with a CSS class that matches the component name', async function (assert) {
    await render(
      <template><HdsRichTooltip id="test-rich-tooltip" /></template>,
    );
    assert.dom('#test-rich-tooltip').hasClass('hds-rich-tooltip');
  });

  // CONTENT + VISIBILITY

  test('it should render the toggle (visible) and bubble (not visible) but not the yielded content by default', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip as |RT|>
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );
    assert.dom('.hds-rich-tooltip__toggle').isVisible();
    assert.dom('.hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('.hds-rich-tooltip__bubble-arrow').isNotVisible();
    // because `hds-rich-tooltip__bubble-inner-content` has `display: contents` we can't use `.isVisible` so we need to test that a child is not visible
    assert
      .dom('.hds-rich-tooltip__bubble-inner-content #test-rich-tooltip-content')
      .isNotVisible();
  });

  test('it should render the toggle (visible) and bubble (visible) and the yielded content (visible) if `@isOpen` is `true`', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip @isOpen={{true}} as |RT|>
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );
    assert.dom('.hds-rich-tooltip__toggle').isVisible();
    assert.dom('.hds-rich-tooltip__bubble').isVisible();
    assert.dom('.hds-rich-tooltip__bubble-arrow').isVisible();
    // because `hds-rich-tooltip__bubble-inner-content` has `display: contents` we can't use `.isVisible` so we need to test that a child is visible
    assert
      .dom('.hds-rich-tooltip__bubble-inner-content #test-rich-tooltip-content')
      .isVisible();
  });

  // INTERACTIONS

  test('it should toggle the content visibility on focus in/out by default', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip as |RT|>
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble>Content</RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );
    // it's hidden when closed
    assert.dom('.hds-rich-tooltip__bubble').isNotVisible();
    // focus the toggle to show the content
    await focus('button.hds-rich-tooltip__toggle');
    await wait(500); // wait for the opacity animation to complete
    // now it should be visible
    assert.dom('.hds-rich-tooltip__bubble').isVisible();
    // unfocus the toggle to hide the content
    await blur('button.hds-rich-tooltip__toggle');
    // it's hidden when closed
    assert.dom('.hds-rich-tooltip__bubble').isNotVisible();
  });
  test('it should toggle the content visibility on click', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip @enableClickEvents={{true}} as |RT|>
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble>Content</RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );
    // it's hidden when closed
    assert.dom('.hds-rich-tooltip__bubble').isNotVisible();
    // click the toggle to show the content
    await click('button.hds-rich-tooltip__toggle');
    // now it should be visible
    assert.dom('.hds-rich-tooltip__bubble').isVisible();
    // click again the toggle to hide the content
    await click('button.hds-rich-tooltip__toggle');
    // it's hidden when closed
    assert.dom('.hds-rich-tooltip__bubble').isNotVisible();
  });

  // CALLBACKS

  test('it should invoke the `onOpen/onClose` callbacks', async function (assert) {
    let status;
    const onOpen = () => {
      status = 'opened';
    };
    const onClose = () => {
      status = 'closed';
    };

    await render(
      <template>
        <HdsRichTooltip
          @enableClickEvents={{true}}
          @onOpen={{onOpen}}
          @onClose={{onClose}}
          as |RT|
        >
          <RT.Toggle />
          <RT.Bubble />
        </HdsRichTooltip>
      </template>,
    );
    // toggle the visibility
    await click('button.hds-rich-tooltip__toggle');
    assert.strictEqual(status, 'opened');
    // toggle it again
    await click('button.hds-rich-tooltip__toggle');
    assert.strictEqual(status, 'closed');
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
        <HdsRichTooltip
          @enableClickEvents={{true}}
          @onFocusOut={{onFocusOut}}
          as |RT|
        >
          <RT.Toggle />
          <RT.Bubble>
            {{#if context.showButton}}
              <button
                type="button"
                id="test-rich-tooltip-demo-button"
                {{on "click" onClickDemoButton}}
              >
                Hide me
              </button>
            {{/if}}
          </RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    await click('button.hds-rich-tooltip__toggle');
    assert.dom('.hds-rich-tooltip__bubble').isVisible();

    // trigger the dynamic template change that will cause the tooltip bubble content to lose focus
    await click('#test-rich-tooltip-demo-button');
    assert.strictEqual(context.showButton, false);
    assert.strictEqual(context.status, 'focus-out');
    assert.dom('.hds-rich-tooltip__bubble').isVisible();
  });

  // ANCHORED POSITION OPTIONS
  // unfortunately there is no easy/reliable way to test them here

  // forceState

  test('it displays the correct state when `@forceState` changes', async function (assert) {
    const context = new TrackedObject<{
      forceState: HdsPopoverPrimitiveForceStates;
    }>({
      forceState: 'close',
    });

    await render(
      <template>
        <HdsRichTooltip
          id="test-rich-tooltip"
          @enableClickEvents={{true}}
          @forceState={{context.forceState}}
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    context.forceState = 'open';
    await settled();
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();
    context.forceState = 'close';
    await settled();
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();
  });

  test('it renders the correct state when `@forceState` is initially open', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip
          id="test-rich-tooltip"
          @enableClickEvents={{true}}
          @forceState="open"
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    assert
      .dom('#test-rich-tooltip .hds-rich-tooltip__bubble')
      .isVisible()
      .hasAttribute('popover', 'auto');
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();
  });

  test('it keeps `@forceState` in sync using `@onOpen` and `@onClose` when clicked', async function (assert) {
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
        <HdsRichTooltip
          id="test-rich-tooltip"
          @enableClickEvents={{true}}
          @forceState={{context.forceState}}
          @onOpen={{onOpen}}
          @onClose={{onClose}}
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    // starts closed
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();

    // external open
    context.forceState = 'open';
    await settled();
    assert.strictEqual(context.forceState, 'open');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();

    // internal close
    await click('button.hds-rich-tooltip__toggle');
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();

    // internal open
    await click('button.hds-rich-tooltip__toggle');
    assert.strictEqual(context.forceState, 'open');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();

    // external close
    context.forceState = 'close';
    await settled();
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();
  });

  test('it keeps `@forceState` in sync using `@onOpen` and `@onClose` with the default soft events', async function (assert) {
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
        <HdsRichTooltip
          id="test-rich-tooltip"
          @forceState={{context.forceState}}
          @onOpen={{onOpen}}
          @onClose={{onClose}}
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    // starts closed
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();

    // internal open
    await focus('button.hds-rich-tooltip__toggle');
    await wait(500); // wait for the opacity animation to complete
    assert.strictEqual(context.forceState, 'open');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();

    // internal close
    await blur('button.hds-rich-tooltip__toggle');
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();

    // external open
    context.forceState = 'open';
    await settled();
    await wait(500); // wait for the opacity animation to complete
    assert.strictEqual(context.forceState, 'open');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').exists();

    // external close
    context.forceState = 'close';
    await settled();
    assert.strictEqual(context.forceState, 'close');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();
  });

  test('it renders closed when `@isOpen` is true and `@forceState` is close', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip
          id="test-rich-tooltip"
          @isOpen={{true}}
          @forceState="close"
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble><span
              id="test-rich-tooltip-content"
            >Content</span></RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    assert
      .dom('#test-rich-tooltip .hds-rich-tooltip__bubble')
      .isNotVisible()
      .hasAttribute('popover', 'auto');
    assert.dom('#test-rich-tooltip #test-rich-tooltip-content').doesNotExist();
  });

  test('it returns focus to the element specified by `@returnFocusTo` when closed from inside', async function (assert) {
    await render(
      <template>
        <button id="test-rich-tooltip-return-focus-button" type="button">Return
          focus here</button>
        <HdsRichTooltip
          id="test-rich-tooltip"
          @enableClickEvents={{true}}
          @returnFocusTo="test-rich-tooltip-return-focus-button"
          as |RT|
        >
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble>
            <button
              id="test-rich-tooltip-close-button"
              type="button"
              {{on "click" RT.close}}
            >Close</button>
          </RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );

    await click('button.hds-rich-tooltip__toggle');
    await focus('#test-rich-tooltip-close-button');
    await click('#test-rich-tooltip-close-button');
    assert.dom('#test-rich-tooltip .hds-rich-tooltip__bubble').isNotVisible();
    assert.dom('#test-rich-tooltip-return-focus-button').isFocused();
  });

  // A11Y

  test('it displays the correct aria attributes for the "toggle" and "bubble" elements', async function (assert) {
    await render(
      <template>
        <HdsRichTooltip @enableClickEvents={{true}} as |RT|>
          <RT.Toggle>Toggle</RT.Toggle>
          <RT.Bubble>Content</RT.Bubble>
        </HdsRichTooltip>
      </template>,
    );
    const bubbleElement = find('.hds-rich-tooltip__bubble');
    const bubbleId = bubbleElement?.id ?? '';
    // when closed
    assert.dom('.hds-rich-tooltip__toggle').hasAttribute('type', 'button');
    assert.dom('.hds-rich-tooltip__toggle').hasAria('controls', bubbleId);
    assert.dom('.hds-rich-tooltip__toggle').hasAria('describedby', bubbleId);
    assert.dom('.hds-rich-tooltip__toggle').hasAria('expanded', 'false');
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('id', bubbleId);
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('tabindex', '-1');
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('role', 'tooltip');
    assert.dom('.hds-rich-tooltip__bubble').hasAria('hidden', '');
    // click the toggle to show the content
    await click('button.hds-rich-tooltip__toggle');
    // when opened
    assert.dom('.hds-rich-tooltip__toggle').hasAria('controls', bubbleId);
    assert.dom('.hds-rich-tooltip__toggle').hasAria('describedby', bubbleId);
    assert.dom('.hds-rich-tooltip__toggle').hasAria('expanded', 'true');
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('id', bubbleId);
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('tabindex', '-1');
    assert.dom('.hds-rich-tooltip__bubble').hasAttribute('role', 'tooltip');
    assert.dom('.hds-rich-tooltip__bubble').doesNotHaveAria('hidden');
  });
});
