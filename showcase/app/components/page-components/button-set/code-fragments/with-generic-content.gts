/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';

import { HdsDropdown } from '@hashicorp/design-system-components/components';
import type { HdsDropdownSignature } from '@hashicorp/design-system-components/components/hds/dropdown/index';

interface CodeFragmentWithGenericContentSignature {
  Args: {
    text?: string;
    isFullWidth?: HdsDropdownSignature['Args']['isFullWidth'];
  };
}

const CodeFragmentDropdownWithGenericContent: TemplateOnlyComponent<CodeFragmentWithGenericContentSignature> =
  <template>
    <HdsDropdown @isFullWidth={{@isFullWidth}} as |D|>
      <D.ToggleButton @color="secondary" @text={{if @text @text "Actions"}} />
      <D.Title @text="Title Text" />
      <D.Description @text="Descriptive text goes here." />
      <D.Interactive @href="#">Add</D.Interactive>
      <D.Interactive @href="#">Add More</D.Interactive>
      <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
      <D.Separator />
      <D.Interactive
        @route="components"
        @icon="trash"
        @color="critical"
      >Delete</D.Interactive>
    </HdsDropdown>
  </template>;

export default CodeFragmentDropdownWithGenericContent;
