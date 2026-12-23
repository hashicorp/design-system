/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { render, settled } from '@ember/test-helpers';
import sinon from 'sinon';
import { TrackedObject } from 'tracked-built-ins';

import { HdsCodeEditorDescription } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';
import NOOP from 'showcase/utils/noop';

module(
  'Integration | Component | hds/code-editor/description',
  function (hooks) {
    setupRenderingTest(hooks);

    test('it should render the component with a CSS class that matches the component name', async function (assert) {
      await render(
        <template>
          <HdsCodeEditorDescription @editorId="test" @onInsert={{NOOP}} />
        </template>,
      );

      assert.dom('.hds-code-editor__description').exists();
    });

    // @onInsert
    test('it should call the `@onInsert` action when the description is inserted', async function (assert) {
      const onInsert = sinon.spy();

      await render(
        <template>
          <HdsCodeEditorDescription @editorId="test" @onInsert={{onInsert}}>Test
            description</HdsCodeEditorDescription>
        </template>,
      );

      assert.true(onInsert.calledOnce);
    });

    // @onRemove
    test('it should call the `@onRemove` action with the element when the description is removed', async function (assert) {
      const onRemove = sinon.spy();
      const context = new TrackedObject({ isRendered: true });

      await render(
        <template>
          {{#if context.isRendered}}
            <HdsCodeEditorDescription
              id="test-description"
              @editorId="test"
              @onInsert={{NOOP}}
              @onRemove={{onRemove}}
            >Test</HdsCodeEditorDescription>
          {{/if}}
        </template>,
      );
      assert.true(onRemove.notCalled);

      context.isRendered = false;
      await settled();
      assert.true(
        onRemove.calledOnceWith(sinon.match.has('id', 'test-description')),
      );
    });
  },
);
