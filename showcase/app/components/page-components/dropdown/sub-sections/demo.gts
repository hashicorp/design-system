/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';

import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwGrid from 'showcase/components/shw/grid';

import { HdsDropdown } from '@hashicorp/design-system-components/components';

import CodeFragmentWithExternalControl from 'showcase/components/page-components/dropdown/code-fragments/with-external-control';
import CodeFragmentWithReturnFocus from 'showcase/components/page-components/dropdown/code-fragments/with-return-focus';
import CodeFragmentWithNestedRichTooltip from 'showcase/components/page-components/dropdown/code-fragments/with-nested-rich-tooltip';
import CodeFragmentWithNestedReturnFocus from 'showcase/components/page-components/dropdown/code-fragments/with-nested-return-focus';

const SubSectionDemo: TemplateOnlyComponent = <template>
  <ShwTextH2>Demo</ShwTextH2>

  <ShwGrid @columns={{3}} @gap="2rem" as |SG|>
    <SG.Item @label="With @preserveContentInDom">
      <div class="shw-component-dropdown-fixed-height-container">
        <HdsDropdown
          @listPosition="bottom-left"
          @preserveContentInDom={{true}}
          as |D|
        >
          <D.ToggleButton @color="secondary" @text="Menu" />
          <D.Header @hasDivider={{true}}>
            This header should always be present in the DOM, regardless of
            whether the dropdown is open or closed
          </D.Header>
          <D.Interactive @href="#">
            This item should always be present in the DOM, regardless of whether
            the dropdown is open or closed
          </D.Interactive>
          <D.Footer @hasDivider={{true}}>
            This footer should always be present in the DOM, regardless of
            whether the dropdown is open or closed
          </D.Footer>
        </HdsDropdown>
      </div>
    </SG.Item>
    <SG.Item @label="External control with @forceState">
      <div class="shw-component-dropdown-fixed-height-container">
        <CodeFragmentWithExternalControl />
      </div>
    </SG.Item>
    <SG.Item @label="With @returnFocusTo">
      <div class="shw-component-dropdown-fixed-height-container">
        <CodeFragmentWithReturnFocus />
      </div>
    </SG.Item>
    <SG.Item
      @label="External control with @forceState on a nested rich tooltip"
    >
      <div class="shw-component-dropdown-fixed-height-container">
        <CodeFragmentWithNestedRichTooltip />
      </div>
    </SG.Item>
    <SG.Item
      @label="With @returnFocusTo on a nested rich tooltip that gets removed by @onClose"
    >
      <div class="shw-component-dropdown-fixed-height-container">
        <CodeFragmentWithNestedReturnFocus />
      </div>
    </SG.Item>
  </ShwGrid>
</template>;

export default SubSectionDemo;
