/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import {
  click,
  find,
  findAll,
  getRootElement,
  render,
  resetOnerror,
  settled,
  setupOnerror,
} from '@ember/test-helpers';
import { TrackedObject } from 'tracked-built-ins';
import sinon from 'sinon';

import { HdsCodeBlock } from '@hashicorp/design-system-components/components';

import { setupRenderingTest } from 'showcase/tests/helpers';

module('Integration | Component | hds/code-block/index', function (hooks) {
  setupRenderingTest(hooks);

  hooks.afterEach(() => {
    resetOnerror();
  });

  test('it should render the component with a CSS class that matches the component name', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').hasClass('hds-code-block');
  });

  // CONTENT

  test('it renders the passed in code text content', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert
      .dom('#test-code-block pre code')
      .containsText("console.log('Hello world');");
  });

  // DYNAMIC CONTENT

  test('it renders the passed in dynamic content', async function (assert) {
    const context = new TrackedObject({
      value: "console.log('Hello world');",
    });

    await render(
      <template>
        <HdsCodeBlock @value={{context.value}} id="test-code-block" />
      </template>,
    );
    assert
      .dom('#test-code-block pre code')
      .hasText("console.log('Hello world');");

    context.value = "console.log('Lorem ipsum');";
    await settled();

    assert
      .dom('#test-code-block pre code')
      .hasText("console.log('Lorem ipsum');");
  });

  // CONTEXTUAL COMPONENTS

  test('it renders the contextual components', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
          as |CB|
        >
          <CB.Title>Title</CB.Title>
          <CB.Description>Description</CB.Description>
        </HdsCodeBlock>
      </template>,
    );
    const title = find('.hds-code-block__title');
    const titleId = title?.id ?? '';

    assert.dom('.hds-code-block__code').hasAria('labelledby', titleId);
    assert.dom('.hds-code-block__title').hasText('Title');

    const description = find('.hds-code-block__description');
    const descriptionId = description?.id ?? '';

    assert.dom('.hds-code-block__code').hasAria('describedby', descriptionId);
    assert.dom('.hds-code-block__description').hasText('Description');
  });

  test('it renders the title as a p when the @tag argument is not provided', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
          as |CB|
        >
          <CB.Title>Title</CB.Title>
        </HdsCodeBlock>
      </template>,
    );
    assert.dom('.hds-code-block__title').hasTagName('p');
  });

  test('it renders the title as the custom title tag when the @tag argument is provided', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
          as |CB|
        >
          <CB.Title @tag="h2">Title</CB.Title>
        </HdsCodeBlock>
      </template>,
    );
    assert.dom('.hds-code-block__title').hasTagName('h2');
  });

  // OPTIONS

  // ariaLabel
  test('it sets the aria-label property to the value provided', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @ariaLabel="test"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('.hds-code-block__code').hasAria('label', 'test');
  });

  // ariaLabelledBy
  test('it sets the aria-labelledby property to the value provided', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @ariaLabelledBy="test-id"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('.hds-code-block__code').hasAria('labelledby', 'test-id');
  });
  test('it does not set the aria-labelledby property to the value provided if an ariaLabel argument is set', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @ariaLabel="test"
          @ariaLabelledBy="test-id"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('.hds-code-block__code').doesNotHaveAria('labelledby');
  });

  // ariaDescribedBy
  test('it sets the aria-describedby property to the value provided', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @ariaDescribedBy="test-id"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('.hds-code-block__code').hasAria('describedby', 'test-id');
  });

  // isStandalone
  test('it has rounded corners by default', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').hasClass('hds-code-block--is-standalone');
  });

  test('it does not have rounded corners if `isStandalone` is set to false', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @isStandalone={{false}}
          id="test-code-block"
        />
      </template>,
    );
    assert
      .dom('#test-code-block')
      .doesNotHaveClass('hds-code-block--is-standalone');
  });

  // language
  test('it has no default language for syntax highlighting', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').doesNotHaveClass(/language-*/);
  });

  test('it uses the passed in language value for syntax highlighting', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @language="go"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').hasClass('language-go');
  });

  test('syntax highlighting fails gracefully if an invalid language is specified', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          {{! @glint-expect-error - assertion testing invalid value }}
          @language="foo"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').hasClass('language-foo');
    assert.dom('#test-code-block .token').doesNotExist();
  });

  test('it highlights the code with the grammar of the passed in language', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="echo 'Hello world'"
          @language="bash"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block .token.builtin').hasText('echo');
    assert.dom('#test-code-block .token.string').hasText("'Hello world'");
  });

  test('it highlights the updated code when the value changes', async function (assert) {
    const context = new TrackedObject({
      value: '{ "foo": 1 }',
    });

    await render(
      <template>
        <HdsCodeBlock
          @value={{context.value}}
          @language="json"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block .token.property').hasText('"foo"');

    context.value = '{ "bar": 2 }';
    await settled();

    assert.dom('#test-code-block .token.property').hasText('"bar"');
    assert.dom('#test-code-block .token.number').hasText('2');
  });

  test('it renders the unhighlighted code before the code is highlighted', async function (assert) {
    let initialCodeElement: Element | undefined;
    const observer = new MutationObserver(() => {
      initialCodeElement ??= getRootElement()
        .querySelector('#test-code-block pre code')
        ?.cloneNode(true) as Element | undefined;
    });
    observer.observe(getRootElement(), { childList: true, subtree: true });

    await render(
      <template>
        <HdsCodeBlock
          @value="echo '<b>Hello world</b>'"
          @language="bash"
          id="test-code-block"
        />
      </template>,
    );
    observer.disconnect();

    assert.strictEqual(
      initialCodeElement?.textContent,
      "echo '<b>Hello world</b>'",
    );
    assert.strictEqual(initialCodeElement?.querySelector('.token'), null);
    assert.strictEqual(initialCodeElement?.querySelector('b'), null);
    assert.dom('#test-code-block .token.builtin').hasText('echo');
  });

  test('it escapes HTML in the code when no language is passed in', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="<script>alert('Hello world')</script>"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block script').doesNotExist();
    assert
      .dom('#test-code-block pre code')
      .hasText("<script>alert('Hello world')</script>");
  });

  // hasCopyButton
  test('it does not display a Copy button by default', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" />
      </template>,
    );
    assert.dom('.hds-code-block__copy-button').doesNotExist();
  });

  test(`it displays a Copy button if hasCopyButton is set to true`, async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @hasCopyButton={{true}}
        />
      </template>,
    );

    assert
      .dom('.hds-code-block__copy-button')
      .exists()
      .hasAria('label', 'Copy');
  });

  test('it renders a Copy button with custom text', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @hasCopyButton={{true}}
          @copyButtonText="Foo"
        />
      </template>,
    );

    assert.dom('.hds-code-block__copy-button').exists().hasAria('label', 'Foo');
  });

  test('it calls the onCopy action when the Copy button is clicked', async function (assert) {
    sinon.stub(window.navigator.clipboard, 'writeText').resolves();

    const copySpy = sinon.spy();

    await render(
      <template>
        <HdsCodeBlock
          @value="test"
          @hasCopyButton={{true}}
          @onCopy={{copySpy}}
        />
      </template>,
    );

    await click('.hds-code-block__copy-button');
    assert.ok(copySpy.calledOnce, 'onCopy action was called');

    sinon.restore();
  });

  // copySuccessMessageText
  test('it should set the default success message in the aria-live region when the copy button is clicked', async function (assert) {
    sinon.stub(window.navigator.clipboard, 'writeText').resolves();
    const copySpy = sinon.spy();

    await render(
      <template>
        <HdsCodeBlock
          @value="test"
          @hasCopyButton={{true}}
          @onCopy={{copySpy}}
        />
      </template>,
    );

    assert
      .dom('.hds-code-block__copy-button + .sr-only')
      .doesNotContainText('Copied to clipboard');

    await click('.hds-code-block__copy-button');

    assert
      .dom('.hds-code-block__copy-button + .sr-only')
      .hasText('Copied to clipboard');

    sinon.restore();
  });

  test('it should set a custom success message in the aria-live region when the copy button is clicked', async function (assert) {
    sinon.stub(window.navigator.clipboard, 'writeText').resolves();
    const copySpy = sinon.spy();

    await render(
      <template>
        <HdsCodeBlock
          @value="test"
          @hasCopyButton={{true}}
          @copySuccessMessageText="Custom success message"
          @onCopy={{copySpy}}
        />
      </template>,
    );

    assert
      .dom('.hds-code-block__copy-button + .sr-only')
      .doesNotContainText('Custom success message');

    await click('.hds-code-block__copy-button');

    assert
      .dom('.hds-code-block__copy-button + .sr-only')
      .hasText('Custom success message');

    sinon.restore();
  });

  // hasLineNumbers
  test('it displays line numbers by default', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').hasClass('line-numbers');
  });

  test('it renders a line number for each line of code', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="first line
second line
third line"
          id="test-code-block"
        />
      </template>,
    );
    assert
      .dom('#test-code-block .line-numbers-rows > span')
      .exists({ count: 3 });
  });

  test('it does not display line numbers if hasLineNumbers is set to false', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @hasLineNumbers={{false}}
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block').doesNotHaveClass('line-numbers');
    assert.dom('#test-code-block .line-numbers-rows').doesNotExist();
  });

  // hasLineWrapping
  test('it does not wrap code line by default', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          id="test-code-block"
        />
      </template>,
    );
    assert
      .dom('#test-code-block')
      .doesNotHaveClass('hds-code-block--has-line-wrapping');
  });

  test('it wraps code lines if hasLineWrapping is set to true', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          @value="console.log('Hello world');"
          @hasLineWrapping={{true}}
          id="test-code-block"
        />
      </template>,
    );
    assert
      .dom('#test-code-block')
      .hasClass('hds-code-block--has-line-wrapping');
  });

  // highlightLines
  test('it highlights and places the `sr-only` markers on the correct lines', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          id="test-code-block-highlight"
          @language="go"
          @highlightLines="2-4"
          @value="package main
  import 'fmt'
  func main() {
    fmt.Println('hello world')
  }"
        />
      </template>,
    );

    assert
      .dom('#test-code-block-highlight [data-range="2-4"]')
      .exists()
      .hasClass('line-highlight');

    const highlightLabels = findAll(
      '#test-code-block-highlight .hds-code-block__code .sr-only',
    );
    const highlightStart = highlightLabels[0];
    const highlightEnd = highlightLabels[1];

    assert.dom(highlightStart).hasText('highlight start');
    assert.dom(highlightEnd).hasText('highlight end');

    const startRange = document.createRange();
    const endRange = document.createRange();
    const codeElement = find('.hds-code-block__code code');

    if (codeElement && highlightStart && highlightEnd) {
      startRange.setStartBefore(codeElement);
      startRange.setEndAfter(highlightStart);

      endRange.setStartBefore(codeElement);
      endRange.setEndAfter(highlightEnd);
    }

    // Note: We add 1 after counting the # of newlines because line numbers are 1-based
    const startLine = (startRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;
    const endLine = (endRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;

    assert.strictEqual(startLine, 2);
    assert.strictEqual(endLine, 4);
  });

  test('it places the `sr-only` markers correctly for a multi-line highlight when `@lineNumberStart` is defined', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          id="test-code-block-highlight"
          @language="ruby"
          @highlightLines="14-17"
          @lineNumberStart={{2}}
          @value="def convert_object_to_array(obj)
  arr = obj.keys
           .map { |key| [key, obj[key]] }
           .flatten
           .sort
  return arr
end

def assert_objects_equal(actual, expected, test_name)
  actual_str = convert_object_to_array(actual).to_s
  expected_str = convert_object_to_array(expected).to_s
  puts 'ACTUAL: #{actual_str}  EXPECTED: #{expected_str}'
  if actual_str == expected_str
    puts 'passed'
  else
    puts 'FAILED [#{test_name}] Expected #{expected}, but got #{actual}'
  end
end"
        />
      </template>,
    );

    const startRange = document.createRange();
    const endRange = document.createRange();

    const highlightLabels = findAll(
      '#test-code-block-highlight .hds-code-block__code .sr-only',
    );
    const highlightStart = highlightLabels[0];
    const highlightEnd = highlightLabels[1];

    const codeElement = find('.hds-code-block__code code');

    if (codeElement && highlightStart && highlightEnd) {
      startRange.setStartBefore(codeElement);
      startRange.setEndAfter(highlightStart);

      endRange.setStartBefore(codeElement);
      endRange.setEndAfter(highlightEnd);
    }

    const startLine = (startRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;
    const endLine = (endRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;

    // Note: Expected number of newlines have been subtracted by (lineNumberStart - 1)
    assert.strictEqual(startLine, 13);
    assert.strictEqual(endLine, 16);
  });

  test('it places the `sr-only` markers correctly for a single line highlight when `@lineNumberStart` is defined', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock
          id="test-code-block-highlight"
          @language="go"
          @highlightLines="3"
          @lineNumberStart={{2}}
          @value="package main
  import 'fmt'
  func main() {
    fmt.Println('hello world')
  }"
        />
      </template>,
    );

    const startRange = document.createRange();
    const endRange = document.createRange();

    const highlightLabels = findAll(
      '#test-code-block-highlight .hds-code-block__code .sr-only',
    );
    const highlightStart = highlightLabels[0];
    const highlightEnd = highlightLabels[1];

    const codeElement = find('.hds-code-block__code code');

    if (codeElement && highlightStart && highlightEnd) {
      startRange.setStartBefore(codeElement);
      startRange.setEndAfter(highlightStart);

      endRange.setStartBefore(codeElement);
      endRange.setEndAfter(highlightEnd);
    }

    const startLine = (startRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;
    const endLine = (endRange.toString().match(/\r?\n/g)?.length ?? 0) + 1;

    // Note: Expected number of newlines have been subtracted by (lineNumberStart - 1)
    assert.strictEqual(startLine, 2);
    assert.strictEqual(endLine, 2);
  });

  // maxHeight
  test('it uses the passed in maxHeight value', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" @maxHeight="100px" />
      </template>,
    );
    assert
      .dom('.hds-code-block__code')
      .hasAttribute('style', 'max-height: 100px;');
  });

  test('it displays a "Show more" button if the height of the code content is greater than the maxHeight', async function (assert) {
    // Note: We set a very small maxHeight to ensure the code block is scrollable
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" @maxHeight="1em" />
      </template>,
    );
    assert
      .dom('.hds-code-block__height-toggle-button')
      .exists()
      .hasText('Show more code');
  });

  test('it does not display a height toggle button if the height of the code content is less than the maxHeight', async function (assert) {
    // Note: We use ems since if they were incorrectly interpreted as pixels, the test would fail)
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" @maxHeight="5em" />
      </template>,
    );
    assert.dom('.hds-code-block__height-toggle-button').doesNotExist();
  });

  test('it expands to show all content and displays a "Show less" button when "Show more" is clicked', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" @maxHeight="1em" />
      </template>,
    );

    assert
      .dom('.hds-code-block')
      .hasClass('hds-code-block--has-overlay-footer');

    await click('.hds-code-block__height-toggle-button');

    assert.dom('.hds-code-block').hasClass('hds-code-block--is-expanded');
    assert
      .dom('.hds-code-block__code')
      .hasAttribute('style', 'max-height: none;');
    assert
      .dom('.hds-code-block__height-toggle-button')
      .exists()
      .hasText('Show less code');
  });

  test('it collapses to show less content and displays a "Show more" button when "Show less" is clicked', async function (assert) {
    await render(
      <template>
        <HdsCodeBlock @value="console.log('Hello world');" @maxHeight="1em" />
      </template>,
    );

    await click('.hds-code-block__height-toggle-button');

    assert
      .dom('.hds-code-block__height-toggle-button')
      .exists()
      .hasText('Show less code');

    await click('.hds-code-block__height-toggle-button');

    assert
      .dom('.hds-code-block__code')
      .hasAttribute('style', 'max-height: 1em;');
    assert
      .dom('.hds-code-block__height-toggle-button')
      .exists()
      .hasText('Show more code');
  });

  // ASSERTION

  test('it should throw an assertion if no value for @value is provided', async function (assert) {
    const errorMessage = '@value for "Hds::CodeBlock" must have a valid value';
    assert.expect(2);
    setupOnerror(function (error) {
      assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
    });
    await render(
      <template>
        {{! @glint-expect-error - assertion testing invalid value }}
        <HdsCodeBlock />
      </template>,
    );
    assert.throws(function () {
      throw new Error(errorMessage);
    });
  });

  test('it should throw an assertion if @value is null', async function (assert) {
    const errorMessage = '@value for "Hds::CodeBlock" must have a valid value';
    assert.expect(1);
    setupOnerror(function (error) {
      assert.strictEqual(error.message, `Assertion Failed: ${errorMessage}`);
    });
    await render(
      <template>
        {{! @glint-expect-error - assertion testing null value }}
        <HdsCodeBlock @value={{null}} />
      </template>,
    );
  });

  test('it renders an empty block when @value is an empty string and clears code when updated to an empty string', async function (assert) {
    const context = new TrackedObject({ value: '' });

    await render(
      <template>
        <HdsCodeBlock
          @value={{context.value}}
          @language="json"
          @highlightLines="1"
          id="test-code-block"
        />
      </template>,
    );
    assert.dom('#test-code-block pre code').hasText('');
    assert.dom('#test-code-block .line-numbers-rows').doesNotExist();
    assert.dom('#test-code-block .line-highlight').doesNotExist();

    context.value = '{ "foo": 1 }';
    await settled();
    assert.dom('#test-code-block .token.property').hasText('"foo"');
    assert.dom('#test-code-block .line-numbers-rows').exists();
    assert.dom('#test-code-block .line-highlight').exists();

    context.value = '';
    await settled();
    assert.dom('#test-code-block pre').doesNotHaveAttribute('data-line');
    assert.dom('#test-code-block pre code').hasText('');
    assert.dom('#test-code-block .token').doesNotExist();
    assert.dom('#test-code-block .line-numbers-rows').doesNotExist();
    assert.dom('#test-code-block .line-highlight').doesNotExist();

    window.dispatchEvent(new Event('resize'));
    await settled();
    assert.dom('#test-code-block .line-highlight').doesNotExist();
  });
});
