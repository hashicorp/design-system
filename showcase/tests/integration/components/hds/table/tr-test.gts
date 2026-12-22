/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { render, click, settled, setupOnerror } from '@ember/test-helpers';
import { tracked } from 'tracked-built-ins';

import { HdsTableTr } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';
import NOOP from 'showcase/utils/noop';

module('Integration | Component | hds/table/tr', function (hooks) {
  setupRenderingTest(hooks);

  test('it should render with a CSS class that matches the component name', async function (assert) {
    await render(<template><HdsTableTr id="data-test-table-tr" /></template>);
    assert.dom('#data-test-table-tr').hasClass('hds-table__tr');
  });

  // CONTENT

  test('it should render the yielded content', async function (assert) {
    await render(
      <template>
        <HdsTableTr id="data-test-table-tr"><td></td></HdsTableTr>
      </template>,
    );
    assert.dom('#data-test-table-tr > td').exists();
  });

  // SELECTABLE

  const checkboxSelector =
    '#data-test-table-tr > .hds-table__th--is-selectable input.hds-table__checkbox';

  test('it should not render a checkbox if `@isSelectable` is not set', async function (assert) {
    await render(<template><HdsTableTr id="data-test-table-tr" /></template>);
    assert.dom(checkboxSelector).doesNotExist();
  });

  test('it should render a checkbox if `@isSelectable` is `true`', async function (assert) {
    await render(
      <template>
        <HdsTableTr id="data-test-table-tr" @isSelectable={{true}} />
      </template>,
    );
    assert.dom(checkboxSelector).exists();
  });

  test('the checkbox should be checked if `@isSelected` is `true`', async function (assert) {
    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @isSelected={{true}}
        />
      </template>,
    );
    assert.dom(checkboxSelector).isChecked();
  });

  test('it should toggle the selected row class when the checkbox is clicked', async function (assert) {
    await render(
      <template>
        <HdsTableTr id="data-test-table-tr" @isSelectable={{true}} />
      </template>,
    );

    assert
      .dom('#data-test-table-tr')
      .doesNotHaveClass('hds-table__tr--is-selected');

    await click(checkboxSelector);
    assert.dom('#data-test-table-tr').hasClass('hds-table__tr--is-selected');

    await click(checkboxSelector);
    assert
      .dom('#data-test-table-tr')
      .doesNotHaveClass('hds-table__tr--is-selected');
  });

  test('it should toggle the selected row class when @isSelected is provided', async function (assert) {
    const context = tracked<{ selectionChangeCount: number }>({
      selectionChangeCount: 0,
    });

    const onSelectionChange = () => {
      context.selectionChangeCount += 1;
    };

    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @isSelected={{false}}
          @onSelectionChange={{onSelectionChange}}
        />
      </template>,
    );

    assert
      .dom('#data-test-table-tr')
      .doesNotHaveClass('hds-table__tr--is-selected');

    await click(checkboxSelector);
    assert.strictEqual(context.selectionChangeCount, 1);
    assert.dom('#data-test-table-tr').hasClass('hds-table__tr--is-selected');

    await click(checkboxSelector);
    assert.strictEqual(context.selectionChangeCount, 2);
    assert
      .dom('#data-test-table-tr')
      .doesNotHaveClass('hds-table__tr--is-selected');
  });

  test('the checkbox contains the `@selectionAriaLabelSuffix` suffix', async function (assert) {
    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @selectionAriaLabelSuffix="row 123"
        />
      </template>,
    );
    assert.dom(checkboxSelector).hasAria('label', 'Select row 123');
  });

  test('the `th` element has the correct `scope` attribute value provided via `@selectionScope`', async function (assert) {
    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @selectionScope="row"
        />
      </template>,
    );
    assert
      .dom('#data-test-table-tr > .hds-table__th--is-selectable')
      .hasAttribute('scope', 'row');
  });

  test('it should invoke the `onSelectionChange` callback when the checkbox is selected', async function (assert) {
    let key;
    const onSelectionChange = (
      _checkbox?: HTMLInputElement,
      selectionKey?: string,
    ) => {
      key = selectionKey;
    };

    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @selectionScope="row"
          @selectionKey="row123"
          @onSelectionChange={{onSelectionChange}}
        />
      </template>,
    );
    await click(checkboxSelector);
    assert.strictEqual(key, 'row123');
  });

  test('it should render a sort button in the checkbox cell if `@onClickSortBySelected` is provided and `@isSelectable` is `true`', async function (assert) {
    await render(
      <template>
        <HdsTableTr
          id="data-test-table-tr"
          @isSelectable={{true}}
          @onClickSortBySelected={{NOOP}}
        />
      </template>,
    );

    assert.dom(checkboxSelector + ' ~ .hds-table__th-button--sort').exists();
  });

  test('it should not render a sort button in the checkbox cell if `@isSelectable` is `true`, and `@onClickSortBySelected` is undefined', async function (assert) {
    await render(
      <template>
        <HdsTableTr id="data-test-table-tr" @isSelectable={{true}} />
      </template>,
    );

    assert
      .dom(checkboxSelector + ' + .hds-table__th-button--sort')
      .doesNotExist();
  });

  // ATTRIBUTES

  test('it should support splattributes', async function (assert) {
    await render(
      <template><HdsTableTr id="data-test-table-tr" lang="es" /></template>,
    );
    assert.dom('#data-test-table-tr').hasAttribute('lang', 'es');
  });

  test('it should call `@willDestroy` once per `@didInsert`, even when the callbacks are removed', async function (assert) {
    const calls: string[] = [];
    const didInsert = (_checkbox: HTMLInputElement, selectionKey?: string) =>
      calls.push(`insert ${selectionKey}`);
    const willDestroy = (selectionKey?: string) =>
      calls.push(`destroy ${selectionKey}`);
    const state = tracked<{
      didInsert?: typeof didInsert;
      willDestroy?: typeof willDestroy;
      isVisible: boolean;
    }>({ didInsert, willDestroy, isVisible: true });

    await render(
      <template>
        {{#if state.isVisible}}
          <HdsTableTr
            @isSelectable={{true}}
            @selectionScope="row"
            @selectionKey="row1"
            @didInsert={{state.didInsert}}
            @willDestroy={{state.willDestroy}}
          />
        {{/if}}
      </template>,
    );

    assert.deepEqual(calls, ['insert row1']);

    state.didInsert = undefined;
    state.willDestroy = undefined;
    await settled();

    assert.deepEqual(calls, ['insert row1', 'destroy row1']);

    state.isVisible = false;
    await settled();

    assert.deepEqual(calls, ['insert row1', 'destroy row1']);
  });

  // ASSERTIONS

  test('it should throw an error if @selectionKey is not defined when @isSelectable is `true` and @selectionScope is `row`', async function (assert) {
    const errorMessage =
      '@selectionKey must be defined on Table::Tr or B.Tr when @isSelectable is true';
    assert.expect(1);
    setupOnerror(function (error) {
      assert.strictEqual(error.message, errorMessage);
    });
    await render(
      <template>
        <HdsTableTr @isSelectable={{true}} @selectionScope="row" />
      </template>,
    );
    assert.throws(function () {
      throw new Error(errorMessage);
    });
  });
});
