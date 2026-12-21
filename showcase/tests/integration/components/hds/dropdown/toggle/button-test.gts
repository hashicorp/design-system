/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { render, resetOnerror, setupOnerror } from '@ember/test-helpers';

import { HdsDropdownToggleButton } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';

module(
  'Integration | Component | hds/dropdown/toggle/button',
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.afterEach(() => {
      resetOnerror();
    });

    // notice: "toggle-button" is a wrapper around the "hds::button" so we test only very specific things

    test('it should render the component with a CSS class that matches the component name', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="toggle text"
            id="test-toggle-button"
          />
        </template>,
      );
      assert.dom('#test-toggle-button').hasClass('hds-dropdown-toggle-button');
    });

    // TEXT

    test('it should render the text passed as @text prop', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="toggle text"
            id="test-toggle-button"
          />
        </template>,
      );
      assert.dom('#test-toggle-button').hasText('toggle text');
    });

    // CHEVRON

    test('it should render the chevron "down" by default', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            id="test-toggle-button"
          />
        </template>,
      );
      assert.dom('.hds-icon.hds-icon-chevron-down').exists();
    });

    // ICON

    test('it should render an icon if @icon is defined', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton @text="text toggle" @icon="hexagon" />
        </template>,
      );
      assert.dom('.hds-icon.hds-icon-hexagon').exists();
    });

    // BADGE

    test('it should render a badge if @badge is defined', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="Lorem ipsum"
            @badge="badge"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button .hds-dropdown-toggle-button__badge')
        .hasText('badge');
      assert.dom('.hds-dropdown-toggle-button__badge .hds-icon').doesNotExist();
    });

    test('it should render a badge with icon if @badge and @badgeIcon is defined', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="Lorem ipsum"
            @badge="badge"
            @badgeIcon="hexagon"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button .hds-dropdown-toggle-button__badge')
        .hasText('badge');
      assert
        .dom('.hds-dropdown-toggle-button__badge .hds-icon.hds-icon-hexagon')
        .exists();
    });

    // COUNT

    test('it should render a badge count if @count is defined', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="Lorem ipsum"
            @count="3"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button .hds-dropdown-toggle-button__count')
        .hasText('3');
    });

    // COLOR

    test('it should render the primary color as the default if no color is declared', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--color-primary');
    });

    test('it should render the correct CSS color class if the @color prop is set to secondary', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            @color="secondary"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--color-secondary');
    });

    test('it should render the correct CSS color class if the @color prop is set to secondary-muted', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            @color="secondary-muted"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--color-secondary-muted');
    });

    // SIZE

    test('it should render the medium size as the default if no size is declared', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--size-medium');
    });

    test('it should render the correct CSS size class if the @size prop is declared', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            @size="small"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--size-small');
    });

    // FULL WIDTH

    test('it should not add the full-width class to the ToggleButton by default', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .doesNotHaveClass('hds-dropdown-toggle-button--width-full');
    });

    test('it should add the full-width class to the ToggleButton if @isFullWidth is true', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            @isFullWidth={{true}}
            id="test-toggle-button"
          />
        </template>,
      );
      assert
        .dom('#test-toggle-button')
        .hasClass('hds-dropdown-toggle-button--width-full');
    });

    // A11Y

    test('it should render with the correct aria-expanded attribute on the toggle element', async function (assert) {
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            @isOpen={{true}}
            id="test-toggle-button"
          />
        </template>,
      );
      assert.dom('#test-toggle-button').hasAttribute('aria-expanded', 'true');
    });

    // ASSERTIONS

    test('it should throw an assertion if @text is not defined', async function (assert) {
      const errorMessage = `@text for "Hds::Dropdown::Toggle::Button" must have a valid value`;
      assert.expect(2);
      setupOnerror(function (error) {
        assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
      });
      await render(
        <template>
          {{! @glint-expect-error - assertion testing invalid value }}
          <HdsDropdownToggleButton id="test-toggle-button" />
        </template>,
      );
      assert.throws(function () {
        throw new Error(errorMessage);
      });
    });

    test('it should throw an assertion if an incorrect value for @color is provided', async function (assert) {
      const errorMessage =
        '@color for "Hds::Dropdown::Toggle::Button" must be one of the following: primary, secondary, secondary-muted; received: foo';
      assert.expect(2);
      setupOnerror(function (error) {
        assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
      });
      await render(
        <template>
          <HdsDropdownToggleButton
            @text="text toggle"
            {{! @glint-expect-error - assertion testing invalid value }}
            @color="foo"
            id="test-toggle-button"
          />
        </template>,
      );
      assert.throws(function () {
        throw new Error(errorMessage);
      });
    });

    test('it should throw an assertion if an incorrect value for @size is provided', async function (assert) {
      const errorMessage =
        '@size for "Hds::Dropdown::Toggle::Button" must be one of the following: small, medium; received: foo';
      assert.expect(2);
      setupOnerror(function (error) {
        assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
      });
      await render(
        <template>
          {{! @glint-expect-error - assertion testing invalid value }}
          <HdsDropdownToggleButton @text="text toggle" @size="foo" />
        </template>,
      );
      assert.throws(function () {
        throw new Error(errorMessage);
      });
    });
  },
);
