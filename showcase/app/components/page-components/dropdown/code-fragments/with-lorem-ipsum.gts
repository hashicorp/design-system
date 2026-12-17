/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';

import { HdsDropdown } from '@hashicorp/design-system-components/components';
import type { HdsDropdownSignature } from '@hashicorp/design-system-components/components/hds/dropdown/index';

interface CodeFragmentWithLoremIpsumSignature {
  Args: {
    isFullWidth?: HdsDropdownSignature['Args']['isFullWidth'];
    matchToggleWidth?: HdsDropdownSignature['Args']['matchToggleWidth'];
    width?: HdsDropdownSignature['Args']['width'];
  };
}

const CodeFragmentWithLoremIpsum: TemplateOnlyComponent<CodeFragmentWithLoremIpsumSignature> =
  <template>
    <HdsDropdown
      @isFullWidth={{@isFullWidth}}
      @isOpen={{true}}
      @listPosition="bottom-left"
      @width={{@width}}
      @matchToggleWidth={{@matchToggleWidth}}
      as |D|
    >
      <D.ToggleButton @color="secondary" @text="Menu" />
      <D.Interactive @href="#">
        Lorem ipsum dolor sit amet
      </D.Interactive>
      <D.Interactive @href="#">
        Consectetur adipisicing elit
      </D.Interactive>
    </HdsDropdown>
  </template>;

export default CodeFragmentWithLoremIpsum;
