/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { click, fillIn, render } from '@ember/test-helpers';
import { on } from '@ember/modifier';
import { TrackedObject } from 'tracked-built-ins';

import { HdsFormMaskedInputBase } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';

module(
  'Integration | Component | hds/form/masked-input/base',
  function (hooks) {
    setupRenderingTest(hooks);

    test('it should render the component with a specific CSS class', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('#test-form-masked-input')
        .hasClass('hds-form-masked-input__control');
    });

    test('it should set aria-describedby and id arguments if pass @id or @ariaDescribedBy', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            @id="custom-id"
            @ariaDescribedBy="custom-description-id"
          />
        </template>,
      );
      assert
        .dom('#custom-id')
        .exists()
        .hasAria('describedby', 'custom-description-id');
    });

    // MASKING

    test('it should render the text masked by default', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('.hds-form-masked-input__control')
        .hasStyle({ '-webkit-text-security': 'disc' });
      assert.dom('.hds-form-visibility-toggle .hds-icon-eye').exists();
    });

    test('it should render readable text when `isContentMasked` is false', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            id="test-form-masked-input"
            @isContentMasked={{false}}
          />
        </template>,
      );
      assert
        .dom('.hds-form-masked-input__control')
        .hasStyle({ '-webkit-text-security': 'none' });
      assert.dom('.hds-form-visibility-toggle .hds-icon-eye-off').exists();
    });

    test('it should toggle the masking when button is pressed', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase id="test-form-masked-input" />
        </template>,
      );
      await click('.hds-form-visibility-toggle');
      assert
        .dom('.hds-form-masked-input__control')
        .hasStyle({ '-webkit-text-security': 'none' });
      assert.dom('.hds-form-visibility-toggle .hds-icon-eye-off').exists();
    });

    // ACCESSIBILITY

    test('it automatically provides the ID relations between the elements', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase @id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-controls', 'test-form-masked-input');
    });

    test('it should render a default aria-label', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase @id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-label', 'Toggle content visibility');
    });

    test('it should support a custom aria-label', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            @id="test-form-masked-input"
            @visibilityToggleAriaLabel="Toggle my masked content"
          />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-label', 'Toggle my masked content');
    });

    test('it should render aria-pressed="false" by default', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase @id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-pressed', 'false');
    });

    test('it should update the aria-pressed state on toggle', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase @id="test-form-masked-input" />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-pressed', 'false');
      await click('.hds-form-visibility-toggle');
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-pressed', 'true');
      await click('.hds-form-visibility-toggle');
      assert
        .dom('.hds-form-visibility-toggle')
        .hasAttribute('aria-pressed', 'false');
    });

    test('it informs the user about visibility change on toggle', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase @id="test-form-masked-input" />
        </template>,
      );
      await click('.hds-form-visibility-toggle');
      assert.dom('.hds-form-visibility-toggle').hasText('Content is visible');
      await click('.hds-form-visibility-toggle');
      assert.dom('.hds-form-visibility-toggle').hasText('Content is hidden');
    });

    test('it renders a custom message for the hidden state when only @visibilityToggleAriaMessageText is provided', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            @id="test-form-masked-input"
            @visibilityToggleAriaMessageText="My input content is hidden"
          />
        </template>,
      );
      assert
        .dom('.hds-form-visibility-toggle')
        .hasText('My input content is hidden');
      await click('.hds-form-visibility-toggle');
      assert.dom('.hds-form-visibility-toggle').hasText('Content is visible');
    });

    test('it renders a custom message for the visible state when only @visibilityToggleAriaMessageTextWhenVisible is provided', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            @id="test-form-masked-input"
            @visibilityToggleAriaMessageTextWhenVisible="My input content is visible"
          />
        </template>,
      );
      await click('.hds-form-visibility-toggle');
      assert
        .dom('.hds-form-visibility-toggle')
        .hasText('My input content is visible');
      await click('.hds-form-visibility-toggle');
      assert.dom('.hds-form-visibility-toggle').hasText('Content is hidden');
    });

    // MULTILINE

    test('it should render an `<input>` element by default', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase id="test-form-masked-input" />
        </template>,
      );
      assert.dom('input#test-form-masked-input').exists();
    });

    test('it should render a `<textarea>` element when `@isMultiline` is true', async function (assert) {
      await render(
        <template>
          <HdsFormMaskedInputBase
            @isMultiline={{true}}
            id="test-form-masked-input"
          />
        </template>,
      );
      assert.dom('textarea#test-form-masked-input').exists();
    });

    test('it updates the caller value when an explicit input handler is provided', async function (assert) {
      const state = new TrackedObject({ value: 'initial' });
      const updateValue = (event: Event) => {
        const target = event.target;
        if (target instanceof HTMLTextAreaElement) {
          state.value = target.value;
        }
      };

      await render(
        <template>
          <HdsFormMaskedInputBase
            @isMultiline={{true}}
            @value={{state.value}}
            {{on "input" updateValue}}
          />
        </template>,
      );

      await fillIn('textarea', 'updated');
      assert.strictEqual(state.value, 'updated');
      assert.dom('textarea').hasValue('updated');
    });
  },
);
