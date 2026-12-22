/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { render, focus, settled, triggerKeyEvent } from '@ember/test-helpers';
import { run } from '@ember/runloop';
import { setupRenderingTest } from 'showcase/tests/helpers';
import { TrackedObject } from 'tracked-built-ins';
import { eq } from 'ember-truth-helpers';

import {
  HdsButton,
  HdsComposite,
} from '@hashicorp/design-system-components/components';

module('Integration | Component | hds/composite/index', function (hooks) {
  setupRenderingTest(hooks);

  test('it sets the first enabled item as active by default', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite as |composite|>
          <div {{composite.composite}}>
            <HdsButton {{composite.item}} @text="Item 1" id="item-1" />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
    assert.dom('#item-1').hasAttribute('tabindex', '0');
    assert.dom('#item-2').hasAttribute('tabindex', '-1');
  });

  test('it sets aria-disabled and the disabled attribute on disabled items', async function (assert) {
    assert.expect(5);

    await render(
      <template>
        <HdsComposite as |composite|>
          <div {{composite.composite}}>
            <HdsButton
              {{composite.item disabled=true}}
              @text="Item 1"
              id="item-1"
            />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    assert.dom('#item-1').hasAttribute('aria-disabled', 'true');
    assert.dom('#item-2').doesNotHaveAttribute('disabled');

    assert.dom('#item-1').hasAttribute('disabled', '');
    assert.dom('#item-2').doesNotHaveAttribute('aria-disabled');
  });

  test('it moves focus with arrow keys (horizontal)', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |composite|>
          <div {{composite.composite}} id="composite-root">
            <HdsButton {{composite.item}} @text="Item 1" id="item-1" />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
  });

  test('it moves focus with arrow keys (vertical)', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="vertical" as |composite|>
          <div {{composite.composite}} id="composite-root">
            <HdsButton {{composite.item}} @text="Item 1" id="item-1" />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
  });

  test('in a horizontal orientation it wraps focus if @loop is true', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" @loop={{true}} as |composite|>
          <div {{composite.composite}} id="composite-root">
            <HdsButton {{composite.item}} @text="Item 1" id="item-1" />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('in a vertical orientation it wraps focus if @loop is true', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="vertical" @loop={{true}} as |composite|>
          <div {{composite.composite}} id="composite-root">
            <HdsButton {{composite.item}} @text="Item 1" id="item-1" />
            <HdsButton {{composite.item}} @text="Item 2" id="item-2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('it loops only horizontally in a 2D grid when @loop="horizontal"', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @loop="horizontal" as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="A1" id="A1" />
              <HdsButton {{c.item}} @text="A2" id="A2" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="B1" id="B1" />
              <HdsButton {{c.item}} @text="B2" id="B2" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'A1');

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'B2');

    // should not loop vertically
    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'B1');
  });

  test('it loops only vertically in a 2D grid when @loop="vertical"', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @loop="vertical" as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="A1" id="A1" />
              <HdsButton {{c.item}} @text="A2" id="A2" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="B1" id="B1" />
              <HdsButton {{c.item}} @text="B2" id="B2" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'A1');

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'B2');

    // should not loop horizontally
    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'A2');
  });

  test('it wraps to the next/prev row in a 2D grid when @wrap="horizontal"', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @wrap="horizontal" as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="A1" id="A1" />
              <HdsButton {{c.item}} @text="A2" id="A2" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="B1" id="B1" />
              <HdsButton {{c.item}} @text="B2" id="B2" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'B1', 'wraps to start of next row');

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowLeft');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'A2', 'wraps to end of previous row');

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'B1', 'does not wrap vertically');
  });

  test('it wraps to the next/prev column in a 2D grid when @wrap="vertical"', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @wrap="vertical" as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="A1" id="A1" />
              <HdsButton {{c.item}} @text="A2" id="A2" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="B1" id="B1" />
              <HdsButton {{c.item}} @text="B2" id="B2" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'A2', 'wraps to top of next column');

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowUp');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'B1', 'wraps to bottom of prev column');

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert
      .dom('[data-active-item]')
      .hasAttribute('id', 'A2', 'does not wrap horizontally');
  });

  test('it wraps both horizontally and vertically when @wrap={{true}}', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @wrap={{true}} as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="A1" id="A1" />
              <HdsButton {{c.item}} @text="A2" id="A2" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} @text="B1" id="B1" />
              <HdsButton {{c.item}} @text="B2" id="B2" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'B1');

    await focus('#B1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'A2');
  });

  test('it skips multiple consecutive disabled items', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} @text="Enabled 1" id="item-1" />
            <HdsButton {{c.item disabled=true}} @text="Disabled" id="item-2" />
            <HdsButton {{c.item disabled=true}} @text="Disabled" id="item-3" />
            <HdsButton {{c.item}} @text="Enabled 2" id="item-4" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-4');

    await focus('#item-4');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
  });

  test('it does nothing if all items are disabled', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton
              {{c.item disabled=true}}
              @text="Disabled 1"
              id="item-1"
            />
            <HdsButton
              {{c.item disabled=true}}
              @text="Disabled 2"
              id="item-2"
            />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').doesNotExist();

    await focus('#composite-root');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').doesNotExist();
  });

  test('Home and End skip disabled items', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton
              {{c.item disabled=true}}
              @text="Disabled 1"
              id="item-1"
            />
            <HdsButton {{c.item}} @text="First enabled" id="item-2" />
            <HdsButton {{c.item}} @text="Middle" id="item-3" />
            <HdsButton {{c.item}} @text="Last enabled" id="item-4" />
            <HdsButton
              {{c.item disabled=true}}
              @text="Disabled 2"
              id="item-5"
            />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-3');
    await triggerKeyEvent('#composite-root', 'keydown', 'Home');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await triggerKeyEvent('#composite-root', 'keydown', 'End');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-4');
  });

  test('it skips disabled items in a 2D grid', async function (assert) {
    assert.expect(4);

    await render(
      <template>
        <HdsComposite as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} id="A1" @text="A1" />
              <HdsButton
                {{c.item disabled=true}}
                id="A2"
                @text="A2 (disabled)"
              />
              <HdsButton {{c.item}} id="A3" @text="A3" />
            </div>
            <div role="row" {{c.group}}>
              <HdsButton
                {{c.item disabled=true}}
                id="B1"
                disabled
                @text="B1 (disabled)"
              />
              <HdsButton {{c.item}} id="B2" @text="B2" />
              <HdsButton {{c.item}} id="B3" @text="B3" />
            </div>
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#A1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'A3');

    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'B3');

    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'B2');

    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'A3');
  });

  test('it activates the item matching @defaultCurrentId', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @defaultCurrentId="item-2" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
    assert.dom('#item-2').hasAttribute('tabindex', '0');
  });

  test('it activates the first enabled item if @defaultCurrentId does not match (fallback)', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @defaultCurrentId="does-not-exist" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
    assert.dom('#item-1').hasAttribute('tabindex', '0');
  });

  test('with no orientation and no groups, all arrow keys navigate linearly', async function (assert) {
    assert.expect(4);

    await render(
      <template>
        <HdsComposite as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
  });

  test('horizontal orientation ignores vertical arrow keys', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('vertical orientation ignores horizontal arrow keys', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite @orientation="vertical" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('it sets tabindex=0 on composite when no item is active', async function (assert) {
    assert.expect(1);

    await render(
      <template>
        <HdsComposite @defaultCurrentId={{null}} as |composite|>
          <div {{composite.composite}} id="composite-root">
            <HdsButton {{composite.item}} id="item-1" @text="Item 1" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('#composite-root').hasAttribute('tabindex', '0');
  });

  test('it updates active item when an item is removed', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showSecond: boolean }>({
      showSecond: true,
    });

    await render(
      <template>
        <HdsComposite as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            {{#if context.showSecond}}
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            {{/if}}
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    context.showSecond = false;
    await settled();
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
  });

  test('it sets no active item when all items are removed', async function (assert) {
    assert.expect(3);

    const context = new TrackedObject<{ showFirst: boolean }>({
      showFirst: true,
    });

    await render(
      <template>
        <HdsComposite as |c|>
          <div {{c.composite}} id="composite-root">
            {{#if context.showFirst}}
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            {{/if}}
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    context.showFirst = false;
    await settled();
    assert.dom('[data-active-item]').doesNotExist();
    assert.dom('#composite-root').hasAttribute('tabindex', '0');
  });

  test('it registers and navigates to a newly added item', async function (assert) {
    assert.expect(1);

    const context = new TrackedObject<{ showExtra: boolean }>({
      showExtra: true,
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            {{#if context.showExtra}}
              <HdsButton {{c.item}} id="item-3" @text="Item 3" />
            {{/if}}
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');

    context.showExtra = true;
    await settled();
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');
  });

  test('it updates navigation when a group is added or removed', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showSecondRow: boolean }>({
      showSecondRow: true,
    });

    await render(
      <template>
        <HdsComposite as |c|>
          <div role="grid" {{c.composite}} id="composite-grid">
            <div role="row" {{c.group}}>
              <HdsButton {{c.item}} id="A1" @text="A1" />
              <HdsButton {{c.item}} id="A2" @text="A2" />
            </div>
            {{#if context.showSecondRow}}
              <div role="row" {{c.group}}>
                <HdsButton {{c.item}} id="B1" @text="B1" />
                <HdsButton {{c.item}} id="B2" @text="B2" />
              </div>
            {{/if}}
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#A2');
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    assert.dom('[data-active-item]').hasAttribute('id', 'B2');

    context.showSecondRow = false;
    await settled();
    await triggerKeyEvent('#composite-grid', 'keydown', 'ArrowDown');
    // the removed B2 hands over to the item at its position, the same column in the remaining row
    assert.dom('[data-active-item]').hasAttribute('id', 'A2');
  });

  test('it updates navigation when an item disabled state is toggled', async function (assert) {
    const context = new TrackedObject<{ isDisabled: boolean }>({
      isDisabled: false,
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton
              {{c.item disabled=context.isDisabled}}
              id="item-2"
              @text="Item 2"
            />
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    context.isDisabled = true;
    await settled();
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');

    context.isDisabled = false;
    await settled();
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('focus moves to the newly active item after navigation', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.strictEqual(
      document.activeElement && document.activeElement.id,
      'item-2',
    );

    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    assert.strictEqual(
      document.activeElement && document.activeElement.id,
      'item-1',
    );
  });

  test('it prevents default browser behavior for managed keys', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <div id="wrapper-root">
          <HdsComposite @orientation="horizontal" as |c|>
            <div {{c.composite}} id="composite-root">
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            </div>
          </HdsComposite>
        </div>
      </template>,
    );

    const wrapperRoot = document.getElementById('wrapper-root')!;

    // listen for the event after the component handles it
    const keydownHandler = (event: KeyboardEvent) => {
      if (event.key === 'ArrowRight') {
        assert.true(
          event.defaultPrevented,
          'ArrowRight prevented default even though there is no next item',
        );
      }
      if (event.key === 'Tab') {
        assert.false(
          event.defaultPrevented,
          'Tab key did not prevent default, allowing normal browser focus flow',
        );
      }
    };

    wrapperRoot.addEventListener('keydown', keydownHandler);

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    await triggerKeyEvent('#composite-root', 'keydown', 'Tab');

    wrapperRoot.removeEventListener('keydown', keydownHandler);
  });

  test('it preserves an explicitly set tabindex on the composite container', async function (assert) {
    assert.expect(3);

    await render(
      <template>
        <HdsComposite as |c|>
          <div {{c.composite}} id="composite-root" tabindex="0">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('#composite-root').hasAttribute('tabindex', '0');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('#composite-root').hasAttribute('tabindex', '0');
  });

  test('when the active item is removed, it deterministically falls back to the first enabled item', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showFirst: boolean }>({
      showFirst: true,
    });

    await render(
      <template>
        <HdsComposite as |c|>
          <div {{c.composite}} id="composite-root">
            {{#if context.showFirst}}
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            {{/if}}
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-1');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');

    context.showFirst = false;
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
  });

  test('it keeps the active item when its disabled argument re-evaluates to the same value', async function (assert) {
    assert.expect(4);

    const context = new TrackedObject<{ row: { isHidden: boolean } }>({
      row: { isHidden: false },
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton
              {{c.item disabled=context.row.isHidden}}
              id="item-2"
              @text="Item 2"
            />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');

    // a new object with the same value invalidates the argument without changing it
    context.row = { isHidden: false };
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
    assert.dom('#item-1').hasAttribute('tabindex', '-1');
    assert.dom('#item-2').hasAttribute('tabindex', '0').isFocused();
  });

  test('when the focused active item is removed, it focuses the item at the same position', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showSecond: boolean }>({
      showSecond: true,
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            {{#if context.showSecond}}
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            {{/if}}
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');

    context.showSecond = false;
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');
    assert.dom('#item-3').isFocused();
  });

  test('when the active item is removed while focus is outside the composite, it does not move focus', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showSecond: boolean }>({
      showSecond: true,
    });

    await render(
      <template>
        <HdsButton id="outside" @text="Outside" />
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            {{#if context.showSecond}}
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            {{/if}}
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-2');
    await focus('#outside');

    context.showSecond = false;
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');
    assert.dom('#outside').isFocused();
  });

  test('it keeps the position of the active item up to date when other items are removed', async function (assert) {
    assert.expect(2);

    const context = new TrackedObject<{ showA: boolean; showC: boolean }>({
      showA: true,
      showC: true,
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            {{#if context.showA}}
              <HdsButton {{c.item}} id="item-a" @text="A" />
            {{/if}}
            <HdsButton {{c.item}} id="item-b" @text="B" />
            {{#if context.showC}}
              <HdsButton {{c.item}} id="item-c" @text="C" />
            {{/if}}
            <HdsButton {{c.item}} id="item-d" @text="D" />
            <HdsButton {{c.item}} id="item-e" @text="E" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-c');

    context.showA = false;
    await settled();

    context.showC = false;
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-d');
    assert.dom('#item-d').isFocused();
  });

  test('when the item matching @defaultCurrentId is removed, it falls back to the item at its position', async function (assert) {
    assert.expect(1);

    const context = new TrackedObject<{ showC: boolean }>({ showC: true });

    await render(
      <template>
        <HdsComposite
          @orientation="horizontal"
          @defaultCurrentId="item-c"
          as |c|
        >
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-a" @text="A" />
            <HdsButton {{c.item}} id="item-b" @text="B" />
            {{#if context.showC}}
              <HdsButton {{c.item}} id="item-c" @text="C" />
            {{/if}}
            <HdsButton {{c.item}} id="item-d" @text="D" />
          </div>
        </HdsComposite>
      </template>,
    );

    context.showC = false;
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-d');
  });

  test('it does not take focus back if focus moved outside the composite element while the active item was removed', async function (assert) {
    assert.expect(3);

    const context = new TrackedObject<{ showC: boolean; showD: boolean }>({
      showC: true,
      showD: true,
    });

    await render(
      <template>
        <HdsButton id="outside" @text="Outside" />
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-a" @text="A" />
            {{#if context.showC}}
              <HdsButton {{c.item}} id="item-c" @text="C" />
            {{/if}}
            {{#if context.showD}}
              <HdsButton {{c.item}} id="item-d" @text="D" />
            {{/if}}
            <HdsButton {{c.item}} id="item-e" @text="E" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-c');

    // focus leaves and the active item is removed in the same task
    // eslint-disable-next-line ember/no-runloop
    run(() => {
      document.getElementById('outside')?.focus();
      context.showC = false;
    });
    await settled();

    assert.dom('#outside').isFocused();
    assert.dom('[data-active-item]').hasAttribute('id', 'item-d');

    (document.activeElement as HTMLElement | null)?.blur();

    context.showD = false;
    await settled();

    assert.dom('#item-e').isNotFocused();
  });

  test('it keeps the position of the active item up to date when items are reordered', async function (assert) {
    assert.expect(3);

    const createItems = (ids: string[]) =>
      ids.map((id) => ({ id, isHidden: false }));

    const context = new TrackedObject<{
      items: { id: string; isHidden: boolean }[];
    }>({
      items: createItems(['item-a', 'item-b', 'item-c', 'item-d']),
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            {{#each context.items key="id" as |item|}}
              <HdsButton
                {{c.item disabled=item.isHidden}}
                id={{item.id}}
                @text={{item.id}}
              />
            {{/each}}
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-c');

    // new objects with the same values move the other items without changing their disabled state
    context.items = createItems(['item-b', 'item-c', 'item-a', 'item-d']);
    await settled();

    assert.dom('#item-c').isFocused();

    context.items = createItems(['item-b', 'item-a', 'item-d']);
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-a');
    assert.dom('#item-a').isFocused();
  });

  test('it keeps the position of the active item up to date when items without arguments are reordered', async function (assert) {
    assert.expect(3);

    const context = new TrackedObject<{ items: string[] }>({
      items: ['item-a', 'item-b', 'item-c', 'item-d'],
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            {{#each context.items key="@identity" as |id|}}
              <HdsButton {{c.item}} id={{id}} @text={{id}} />
            {{/each}}
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-c');

    // without arguments the item modifiers don't re-run, the elements are only moved
    context.items = ['item-b', 'item-c', 'item-a', 'item-d'];
    await settled();

    assert.dom('#item-c').isFocused();

    context.items = ['item-b', 'item-a', 'item-d'];
    await settled();

    assert.dom('[data-active-item]').hasAttribute('id', 'item-a');
    assert.dom('#item-a').isFocused();
  });

  test('it sets the selected item as active by default', async function (assert) {
    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item selected=true}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
    assert.dom('#item-1').hasAttribute('tabindex', '-1');
    assert.dom('#item-2').hasAttribute('tabindex', '0');
  });

  test('when focus leaves the composite, it sets the selected item as active without moving focus', async function (assert) {
    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item selected=true}} id="item-1" @text="Item 1" />
            <HdsButton {{c.item}} id="item-2" @text="Item 2" />
          </div>
        </HdsComposite>
        <HdsButton id="outside" @text="Outside" />
      </template>,
    );

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');

    await focus('#outside');

    assert.dom('#outside').isFocused();
    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
    assert.dom('#item-1').hasAttribute('tabindex', '0');
    assert.dom('#item-2').hasAttribute('tabindex', '-1');
  });

  test('when an item becomes selected while focus is outside the composite, it sets it as active without moving focus', async function (assert) {
    const context = new TrackedObject<{ selectedId: string }>({
      selectedId: 'item-1',
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton
              {{c.item selected=(eq context.selectedId "item-1")}}
              id="item-1"
              @text="Item 1"
            />
            <HdsButton
              {{c.item selected=(eq context.selectedId "item-2")}}
              id="item-2"
              @text="Item 2"
            />
          </div>
        </HdsComposite>
        <HdsButton id="outside" @text="Outside" />
      </template>,
    );

    await focus('#outside');

    context.selectedId = 'item-2';
    await settled();

    assert.dom('#outside').isFocused();
    assert.dom('[data-active-item]').hasAttribute('id', 'item-2');
    assert.dom('#item-2').hasAttribute('tabindex', '0');
  });

  test('when an item becomes selected while focus is inside the composite, it keeps the focused item active', async function (assert) {
    const context = new TrackedObject<{ selectedId: string }>({
      selectedId: 'item-1',
    });

    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton
              {{c.item selected=(eq context.selectedId "item-1")}}
              id="item-1"
              @text="Item 1"
            />
            <HdsButton
              {{c.item selected=(eq context.selectedId "item-2")}}
              id="item-2"
              @text="Item 2"
            />
            <HdsButton {{c.item}} id="item-3" @text="Item 3" />
          </div>
        </HdsComposite>
      </template>,
    );

    await focus('#item-3');

    // because focus is inside composite, active element is not set to whatever item is selected
    context.selectedId = 'item-2';
    await settled();

    assert.dom('#item-3').isFocused();
    assert.dom('[data-active-item]').hasAttribute('id', 'item-3');
  });

  test('when the selected item is disabled, it falls back to the first enabled item as active', async function (assert) {
    await render(
      <template>
        <HdsComposite @orientation="horizontal" as |c|>
          <div {{c.composite}} id="composite-root">
            <HdsButton {{c.item}} id="item-1" @text="Item 1" />
            <HdsButton
              {{c.item selected=true disabled=true}}
              id="item-2"
              @text="Item 2"
            />
          </div>
        </HdsComposite>
      </template>,
    );

    assert.dom('[data-active-item]').hasAttribute('id', 'item-1');
    assert.dom('#item-2').hasAttribute('tabindex', '-1');
  });

  test('in a horizontal orientation it does not prevent default browser behavior for up and down arrow keys', async function (assert) {
    assert.expect(4);

    await render(
      <template>
        <div id="wrapper-root">
          <HdsComposite @orientation="horizontal" as |c|>
            <div {{c.composite}} id="composite-root">
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            </div>
          </HdsComposite>
        </div>
      </template>,
    );

    const wrapperRoot = document.getElementById('wrapper-root')!;
    const navigationKeys = ['ArrowRight', 'ArrowLeft'];

    const keydownHandler = (event: KeyboardEvent) => {
      if (navigationKeys.includes(event.key)) {
        assert.true(
          event.defaultPrevented,
          `${event.key} prevented default for navigation`,
        );
      } else {
        assert.false(
          event.defaultPrevented,
          `${event.key} did not prevent default, allowing native scrolling`,
        );
      }
    };

    wrapperRoot.addEventListener('keydown', keydownHandler);

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');

    wrapperRoot.removeEventListener('keydown', keydownHandler);
  });

  test('in a vertical orientation it does not prevent default browser behavior for left and right arrow keys', async function (assert) {
    assert.expect(4);

    await render(
      <template>
        <div id="wrapper-root">
          <HdsComposite @orientation="vertical" as |c|>
            <div {{c.composite}} id="composite-root">
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            </div>
          </HdsComposite>
        </div>
      </template>,
    );

    const wrapperRoot = document.getElementById('wrapper-root')!;
    const navigationKeys = ['ArrowDown', 'ArrowUp'];

    const keydownHandler = (event: KeyboardEvent) => {
      if (navigationKeys.includes(event.key)) {
        assert.true(
          event.defaultPrevented,
          `${event.key} prevented default for navigation`,
        );
      } else {
        assert.false(
          event.defaultPrevented,
          `${event.key} did not prevent default, allowing native scrolling`,
        );
      }
    };

    wrapperRoot.addEventListener('keydown', keydownHandler);

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowDown');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowUp');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowLeft');
    await triggerKeyEvent('#composite-root', 'keydown', 'ArrowRight');

    wrapperRoot.removeEventListener('keydown', keydownHandler);
  });

  test('without groups it does not prevent default browser behavior for PageUp and PageDown', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <div id="wrapper-root">
          <HdsComposite as |c|>
            <div {{c.composite}} id="composite-root">
              <HdsButton {{c.item}} id="item-1" @text="Item 1" />
              <HdsButton {{c.item}} id="item-2" @text="Item 2" />
            </div>
          </HdsComposite>
        </div>
      </template>,
    );

    const wrapperRoot = document.getElementById('wrapper-root')!;

    const keydownHandler = (event: KeyboardEvent) => {
      assert.false(
        event.defaultPrevented,
        `${event.key} did not prevent default, allowing native scrolling`,
      );
    };

    wrapperRoot.addEventListener('keydown', keydownHandler);

    await focus('#item-1');
    await triggerKeyEvent('#composite-root', 'keydown', 'PageUp');
    await triggerKeyEvent('#composite-root', 'keydown', 'PageDown');

    wrapperRoot.removeEventListener('keydown', keydownHandler);
  });

  test('in a 2D grid it prevents default browser behavior for PageUp and PageDown', async function (assert) {
    assert.expect(2);

    await render(
      <template>
        <div id="wrapper-root">
          <HdsComposite as |c|>
            <div role="grid" {{c.composite}} id="composite-grid">
              <div role="row" {{c.group}}>
                <HdsButton {{c.item}} id="A1" @text="A1" />
              </div>
              <div role="row" {{c.group}}>
                <HdsButton {{c.item}} id="B1" @text="B1" />
              </div>
            </div>
          </HdsComposite>
        </div>
      </template>,
    );

    const wrapperRoot = document.getElementById('wrapper-root')!;

    const keydownHandler = (event: KeyboardEvent) => {
      assert.true(
        event.defaultPrevented,
        `${event.key} prevented default for grid navigation`,
      );
    };

    wrapperRoot.addEventListener('keydown', keydownHandler);

    await focus('#A1');
    await triggerKeyEvent('#composite-grid', 'keydown', 'PageDown');
    await triggerKeyEvent('#composite-grid', 'keydown', 'PageUp');

    wrapperRoot.removeEventListener('keydown', keydownHandler);
  });
});
