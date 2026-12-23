import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import { eq } from 'ember-truth-helpers';

import {
  HdsButton,
  HdsDropdown,
  HdsLayoutFlex,
} from '@hashicorp/design-system-components/components';
import type { HdsDropdownSignature } from '@hashicorp/design-system-components/components/hds/dropdown/index';

export default class LocalComponent extends Component {
  @tracked dropdownState: HdsDropdownSignature['Args']['forceState'] = 'close';

  toggleDropdownState = () => {
    this.dropdownState = this.dropdownState === 'open' ? 'close' : 'open';
  };

  onOpen = () => {
    this.dropdownState = 'open';
  };

  onClose = () => {
    this.dropdownState = 'close';
  };

  <template>
    <HdsLayoutFlex @gap="16" @align="center">
      <HdsDropdown
        @forceState={{this.dropdownState}}
        @onOpen={{this.onOpen}}
        @onClose={{this.onClose}}
        as |D|
      >
        <D.ToggleButton @text="Text Toggle" />
        <D.Interactive @route="components">Item One</D.Interactive>
        <D.Interactive @route="components">Item Two</D.Interactive>
        <D.Interactive @route="components">Item Three</D.Interactive>
      </HdsDropdown>
      <HdsButton
        @text={{if
          (eq this.dropdownState "open")
          "Close Dropdown"
          "Open Dropdown"
        }}
        @color="secondary"
        {{on "click" this.toggleDropdownState}}
      />
    </HdsLayoutFlex>
  </template>
}
