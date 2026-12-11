/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { render, settled, waitUntil } from '@ember/test-helpers';
import { TrackedObject } from 'tracked-built-ins';

import {
  HdsAppSideNavPortal,
  HdsAppSideNavPortalTarget,
} from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';

// NOTICE: we combine the tests for `PortalTarget` and `Portal` in a single file, because the two components are strictly interconnected
module('Integration | Component | hds/app-side-nav/portal', function (hooks) {
  setupRenderingTest(hooks);

  test('it should render the component with a CSS class that matches the component name', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget id="test-app-side-nav-portal-target" />
      </template>,
    );
    assert
      .dom('#test-app-side-nav-portal-target')
      .hasClass('hds-app-side-nav__content');
  });

  // CONTENT

  test('it renders the content provided via portal', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget />
        <HdsAppSideNavPortal>
          <div id="test-app-side-nav-content-portaled" />
        </HdsAppSideNavPortal>
      </template>,
    );
    assert.dom('#test-app-side-nav-content-portaled').exists();
  });

  test('we can use custom a custom name for the target portal', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget
          @targetName="test-app-side-nav-portal-target"
        />
        <HdsAppSideNavPortal @targetName="test-app-side-nav-portal-target">
          <div id="test-app-side-nav-content-portaled" />
        </HdsAppSideNavPortal>
      </template>,
    );
    assert.dom('#test-app-side-nav-content-portaled').exists();
  });

  test('it renders the panel items provided via portal, in the right DOM location', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget id="test-app-side-nav-content" />
        <HdsAppSideNavPortal as |Nav|>
          <Nav.BackLink
            @text="Back-link"
            @href="#"
            id="test-app-side-nav-list-backlink"
          />
          <Nav.Title id="test-app-side-nav-list-title">Title</Nav.Title>
          <Nav.Item id="test-app-side-nav-list-item">Item</Nav.Item>
          <Nav.Link
            @icon="hexagon"
            @text="Link"
            @href="#"
            id="test-app-side-nav-list-link"
          />
        </HdsAppSideNavPortal>
      </template>,
    );
    assert
      .dom(
        '#test-app-side-nav-content .hds-app-side-nav__content-panels .hds-app-side-nav__content-panel',
      )
      .exists();
    assert
      .dom('#test-app-side-nav-list-backlink')
      .hasClass('hds-app-side-nav__list-item-link--back-link');
    assert.dom('#test-app-side-nav-list-backlink').hasText('Back-link');
    assert
      .dom('#test-app-side-nav-list-title')
      .hasClass('hds-app-side-nav__list-title');
    assert.dom('#test-app-side-nav-list-title').hasText('Title');
    assert
      .dom('#test-app-side-nav-list-item')
      .hasClass('hds-app-side-nav__list-item');
    assert.dom('#test-app-side-nav-list-item').hasText('Item');
    assert
      .dom('#test-app-side-nav-list-link')
      .hasClass('hds-app-side-nav__list-item-link');
    assert.dom('#test-app-side-nav-list-link').hasText('Link');
  });

  // A11Y

  test('it should render with the correct aria-label attribute passed down to the "list" parent', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget />
        <HdsAppSideNavPortal @ariaLabel="test">
          <div />
        </HdsAppSideNavPortal>
      </template>,
    );
    assert
      .dom('.hds-app-side-nav__list-wrapper')
      .hasAttribute('aria-label', 'test');
  });

  // DOM MANIPULATION

  test('it marks inactive subnavs', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget />
        <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
          <Nav.Link @text="Some link content" @href="#" />
        </HdsAppSideNavPortal>
        <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
          <Nav.Link @text="Some other link content" @href="#" />
        </HdsAppSideNavPortal>
        <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
          <Nav.Link @text="The last link content" @href="#" />
        </HdsAppSideNavPortal>
      </template>,
    );

    assert.dom('[data-test-app-side-nav-panel]').exists({ count: 3 });
    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(1)')
      .hasStyle({ visibility: 'hidden' });
    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(2)')
      .hasStyle({ visibility: 'hidden' });
    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(3)')
      .hasStyle({ visibility: 'visible' });
  });

  test('it shows the previous subnav again when the last one is removed', async function (assert) {
    const state = new TrackedObject({ hasLastSubnav: true });

    await render(
      <template>
        <HdsAppSideNavPortalTarget />
        <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
          <Nav.Link @text="Some link content" @href="#" />
        </HdsAppSideNavPortal>
        <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
          <Nav.Link @text="Some other link content" @href="#" />
        </HdsAppSideNavPortal>
        {{#if state.hasLastSubnav}}
          <HdsAppSideNavPortal data-test-app-side-nav-panel as |Nav|>
            <Nav.Link @text="The last link content" @href="#" />
          </HdsAppSideNavPortal>
        {{/if}}
      </template>,
    );

    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(2)')
      .hasStyle({ visibility: 'hidden' });

    state.hasLastSubnav = false;
    await settled();

    assert.dom('[data-test-app-side-nav-panel]').exists({ count: 2 });
    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(1)')
      .hasStyle({ visibility: 'hidden' });
    assert
      .dom('[data-test-app-side-nav-panel]:nth-child(2)')
      .hasStyle({ visibility: 'visible' })
      .hasAttribute('aria-hidden', 'false');

    await waitUntil(() => {
      const panels = document.querySelector(
        '.hds-app-side-nav__content-panels',
      );
      return (
        panels !== null &&
        getComputedStyle(panels).transform === 'matrix(1, 0, 0, 1, -280, 0)'
      );
    });
    assert
      .dom('.hds-app-side-nav__content-panels')
      .hasStyle({ transform: 'matrix(1, 0, 0, 1, -280, 0)' });
  });

  test('it sets transform on the container', async function (assert) {
    await render(
      <template>
        <HdsAppSideNavPortalTarget id="test-app-side-nav-content" />
        <HdsAppSideNavPortal as |Nav|>
          <Nav.Link
            @text="Some link content"
            @href="#"
            id="test-app-side-nav-list-link-1"
            data-test-app-side-nav-link-2
          />
        </HdsAppSideNavPortal>
        <HdsAppSideNavPortal as |Nav|>
          <Nav.Link
            @text="Some other link content"
            @href="#"
            id="test-app-side-nav-list-link-2"
            data-test-app-side-nav-link-2
          />
        </HdsAppSideNavPortal>
        <HdsAppSideNavPortal as |Nav|>
          <Nav.Link
            @text="The last link content"
            @href="#"
            id="test-app-side-nav-list-link-3"
            data-test-app-side-nav-link-3
          />
        </HdsAppSideNavPortal>
      </template>,
    );

    //   // we need to wait for
    let animationDone = false;
    await waitUntil(function () {
      setTimeout(() => {
        animationDone = true;
      }, 1000);
      return animationDone;
    });

    // element.animate() API, converts transforms into matricies so
    // 'matrix(1, 0, 0, 1, -560, 0)' is the same as translateX('-560px')
    assert
      .dom('.hds-app-side-nav__content-panels')
      .hasStyle({ transform: 'matrix(1, 0, 0, 1, -560, 0)' });
  });
});
