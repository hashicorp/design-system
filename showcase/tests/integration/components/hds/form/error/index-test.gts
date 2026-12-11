/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { find, render, settled } from '@ember/test-helpers';
import sinon from 'sinon';
import { TrackedObject } from 'tracked-built-ins';

import { HdsFormError } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';

module('Integration | Component | hds/form/error/index', function (hooks) {
  setupRenderingTest(hooks);

  test('it should render with a CSS class that matches the component name', async function (assert) {
    await render(<template><HdsFormError id="test-form-error" /></template>);
    assert.dom('#test-form-error').hasClass('hds-form-error');
  });
  test('it should render with a CSS class provided via the @contextualClass argument', async function (assert) {
    await render(
      <template>
        <HdsFormError @contextualClass="my-class" id="test-form-error" />
      </template>,
    );
    assert.dom('#test-form-error').hasClass('my-class');
  });

  // CONTENT

  test('it renders an error with the defined text', async function (assert) {
    await render(
      <template>
        <HdsFormError id="test-form-error">This is the error</HdsFormError>
      </template>,
    );
    assert.dom('#test-form-error').hasText('This is the error');
  });
  test('it renders an error with the yielded content', async function (assert) {
    await render(
      <template>
        <HdsFormError id="test-form-error"><pre
          >This is an HTML element inside the error</pre></HdsFormError>
      </template>,
    );
    assert.dom('#test-form-error pre').exists();
    assert
      .dom('#test-form-error pre')
      .hasText('This is an HTML element inside the error');
  });
  test('it renders multiple error messages as contextual components', async function (assert) {
    await render(
      <template>
        <HdsFormError id="test-form-error" as |E|><E.Message>First error message</E.Message><E.Message
          >Second error message</E.Message></HdsFormError>
      </template>,
    );
    assert
      .dom('#test-form-error .hds-form-error__message')
      .exists({ count: 2 });
    assert
      .dom('#test-form-error .hds-form-error__message')
      .hasText('First error message');
  });

  // ID

  test('it renders an error with the correct "id" attribute if the @controlId argument is provided', async function (assert) {
    await render(
      <template>
        <HdsFormError @controlId="my-control-id">This is the error</HdsFormError>
      </template>,
    );
    assert.dom('#error-my-control-id').exists();
  });

  // ON INSERT / ON REMOVE

  test('it calls the @onInsert callback once with the element when it is inserted', async function (assert) {
    const onInsert = sinon.spy();

    await render(
      <template>
        <HdsFormError id="test-form-error" @onInsert={{onInsert}}>This is the
          error</HdsFormError>
      </template>,
    );

    assert.true(onInsert.calledOnce);
    assert.strictEqual(onInsert.firstCall.args[0], find('#test-form-error'));
  });

  test('it calls the @onRemove callback with the element when it is removed', async function (assert) {
    const state = new TrackedObject({ isVisible: true });
    const onInsert = sinon.spy();
    const onRemove = sinon.spy();

    await render(
      <template>
        {{#if state.isVisible}}
          <HdsFormError
            id="test-form-error"
            @onInsert={{onInsert}}
            @onRemove={{onRemove}}
          >This is the error</HdsFormError>
        {{/if}}
      </template>,
    );

    const element = find('#test-form-error');
    assert.true(onRemove.notCalled);

    state.isVisible = false;
    await settled();

    assert.true(onInsert.calledOnce);
    assert.true(onRemove.calledOnce);
    assert.strictEqual(onRemove.firstCall.args[0], element);
  });

  test('it does not throw when it is removed without the @onInsert and @onRemove callbacks', async function (assert) {
    const state = new TrackedObject({ isVisible: true });

    await render(
      <template>
        {{#if state.isVisible}}
          <HdsFormError id="test-form-error">This is the error</HdsFormError>
        {{/if}}
      </template>,
    );

    state.isVisible = false;
    await settled();

    assert.dom('#test-form-error').doesNotExist();
  });
});
