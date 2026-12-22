/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { setupRenderingTest } from 'showcase/tests/helpers';
import { render, click, focus, triggerKeyEvent } from '@ember/test-helpers';

import { HdsFilterBarTabs } from '@hashicorp/design-system-components/components';

const createTabs = async (options: { selectedTabIndex?: number }) => {
  return await render(
    <template>
      <HdsFilterBarTabs @selectedTabIndex={{options.selectedTabIndex}} as |T|>
        <T.Tab>Tab 1</T.Tab>
        <T.Tab>Tab 2</T.Tab>
        <T.Panel />
        <T.Panel />
      </HdsFilterBarTabs>
    </template>,
  );
};

module('Integration | Component | hds/filter-bar/tabs/index', function (hooks) {
  setupRenderingTest(hooks);

  test('it should render the component with a CSS class that matches the component name', async function (assert) {
    await render(<template><HdsFilterBarTabs id="test-tabs" /></template>);
    assert.dom('#test-tabs').hasClass('hds-filter-bar__tabs');
  });

  // SELECTED TAB

  test('it sets the first tab to selected by default', async function (assert) {
    await createTabs({});
    assert
      .dom('.hds-filter-bar__tabs .hds-filter-bar__tabs__tab')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');
  });

  test('it sets the tab number provided to the @selectedTabIndex argument as selected', async function (assert) {
    await createTabs({ selectedTabIndex: 1 });
    assert
      .dom('.hds-filter-bar__tabs .hds-filter-bar__tabs__tab:nth-of-type(2)')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');
  });

  test('it sets the tab provided to the @selectedTabIndex argument as the tab stop', async function (assert) {
    await createTabs({ selectedTabIndex: 1 });
    assert
      .dom(
        '.hds-filter-bar__tabs__tab:nth-of-type(1) .hds-filter-bar__tabs__tab__button',
      )
      .hasAttribute('tabindex', '-1');
    assert
      .dom(
        '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button',
      )
      .hasAttribute('tabindex', '0');
  });

  // TAB SELECTION

  test('it should select a tab when clicked', async function (assert) {
    await createTabs({});

    await click(
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button',
    );
    assert
      .dom('.hds-filter-bar__tabs .hds-filter-bar__tabs__tab:nth-of-type(2)')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');
  });

  // KEYBOARD CONTROLS

  test('it should select the focused tab when triggered with the enter key', async function (assert) {
    const enterKey = 13;
    await createTabs({});

    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 2nd tab:
    assert.dom(secondTabButtonSelector).exists();
    await focus(secondTabButtonSelector);

    // select 2nd tab:
    await triggerKeyEvent(secondTabButtonSelector, 'keydown', enterKey);

    assert
      .dom('.hds-filter-bar__tabs .hds-filter-bar__tabs__tab:nth-of-type(2)')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');
  });

  test('it should select the focused tab when triggered with the spacebar', async function (assert) {
    const spacebarKey = 32;
    await createTabs({});

    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 2nd tab:
    assert.dom(secondTabButtonSelector).exists();
    await focus(secondTabButtonSelector);

    // select 2nd tab:
    await triggerKeyEvent(secondTabButtonSelector, 'keydown', spacebarKey);

    assert
      .dom('.hds-filter-bar__tabs .hds-filter-bar__tabs__tab:nth-of-type(2)')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');
  });

  test('it should focus interactive tabs and navigate through them using left and right arrow keys', async function (assert) {
    const leftArrowKey = 37;
    const rightArrowKey = 39;
    await createTabs({});

    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 2nd tab:
    assert.dom(secondTabButtonSelector).exists();
    await focus(secondTabButtonSelector);
    // test that the navigated to tab is now focused:
    assert.dom(secondTabButtonSelector).isFocused();

    // navigate to the previous (1st) tab using right arrow key:
    await triggerKeyEvent(secondTabButtonSelector, 'keydown', rightArrowKey);
    // test that the navigated to tab is now focused:
    assert
      .dom('.hds-filter-bar__tabs__tab .hds-filter-bar__tabs__tab__button')
      .isFocused();

    // navigate back to the next (2nd) tab using left arrow key:
    await triggerKeyEvent(
      '.hds-filter-bar__tabs__tab .hds-filter-bar__tabs__tab__button',
      'keydown',
      leftArrowKey,
    );
    // test that the navigated to tab is now focused:
    assert.dom(secondTabButtonSelector).isFocused();
  });

  test('it should focus interactive tabs and navigate through them using up and down arrow keys', async function (assert) {
    const upArrowKey = 38;
    const downArrowKey = 40;
    await createTabs({});

    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 2nd tab:
    assert.dom(secondTabButtonSelector).exists();
    await focus(secondTabButtonSelector);
    // test that the navigated to tab is now focused:
    assert.dom(secondTabButtonSelector).isFocused();

    // navigate to the previous (1st) tab using right arrow key:
    await triggerKeyEvent(secondTabButtonSelector, 'keydown', downArrowKey);
    // test that the navigated to tab is now focused:
    assert
      .dom('.hds-filter-bar__tabs__tab .hds-filter-bar__tabs__tab__button')
      .isFocused();

    // navigate back to the next (2nd) tab using left arrow key:
    await triggerKeyEvent(
      '.hds-filter-bar__tabs__tab .hds-filter-bar__tabs__tab__button',
      'keydown',
      upArrowKey,
    );
    // test that the navigated to tab is now focused:
    assert.dom(secondTabButtonSelector).isFocused();
  });

  test('it should focus the first and last tabs using the Home and End keys', async function (assert) {
    const homeKey = 'Home';
    const endKey = 'End';
    await createTabs({});

    const firstTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(1) .hds-filter-bar__tabs__tab__button';
    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 1st tab:
    await focus(firstTabButtonSelector);

    // navigate to the last (2nd) tab using the end key:
    await triggerKeyEvent(firstTabButtonSelector, 'keydown', endKey);
    // test that last tab is now focused:
    assert.dom(secondTabButtonSelector).isFocused();
    // test that the selected tab did not change (last tab is not active, just focused):
    assert
      .dom('.hds-filter-bar__tabs__tab:nth-of-type(1)')
      .hasClass('hds-filter-bar__tabs__tab--is-selected');

    // navigate back to the first (1st) tab using the home key:
    await triggerKeyEvent(secondTabButtonSelector, 'keydown', homeKey);
    // test that the first tab is now focused:
    assert.dom(firstTabButtonSelector).isFocused();
  });

  test('it should make the selected tab the tab stop when focus leaves the tablist', async function (assert) {
    const downArrowKey = 40;
    await render(
      <template>
        <HdsFilterBarTabs as |T|>
          <T.Tab>Tab 1</T.Tab>
          <T.Tab>Tab 2</T.Tab>
          <T.Panel />
          <T.Panel />
        </HdsFilterBarTabs>
        <button id="outside-button" type="button">Outside</button>
      </template>,
    );

    const firstTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(1) .hds-filter-bar__tabs__tab__button';
    const secondTabButtonSelector =
      '.hds-filter-bar__tabs__tab:nth-of-type(2) .hds-filter-bar__tabs__tab__button';

    // focus 1st tab:
    await focus(firstTabButtonSelector);
    // navigate to the 2nd tab using down arrow key, without selecting it:
    await triggerKeyEvent(firstTabButtonSelector, 'keydown', downArrowKey);
    // with composite roving tabindex, focused second tab gets 0 temporarily
    assert.dom(firstTabButtonSelector).hasAttribute('tabindex', '-1');
    assert.dom(secondTabButtonSelector).hasAttribute('tabindex', '0');
    // move focus outside the tablist:
    await focus('#outside-button');

    // test that focus stayed outside and the selected (1st) tab is the tab stop again:
    assert.dom('#outside-button').isFocused();
    assert.dom(firstTabButtonSelector).hasAttribute('tabindex', '0');
    assert.dom(secondTabButtonSelector).hasAttribute('tabindex', '-1');
  });
});
