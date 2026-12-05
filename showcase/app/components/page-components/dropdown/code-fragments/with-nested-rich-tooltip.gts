/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';

import {
  HdsDropdown,
  HdsRichTooltip,
} from '@hashicorp/design-system-components/components';
import type { HdsPopoverPrimitiveForceStates } from '@hashicorp/design-system-components/components/hds/popover-primitive/types';

export default class CodeFragmentWithNestedRichTooltip extends Component {
  @tracked dropdownState: HdsPopoverPrimitiveForceStates = 'close';
  @tracked tooltipState: HdsPopoverPrimitiveForceStates = 'close';

  openBoth = () => {
    this.dropdownState = 'open';
    this.tooltipState = 'open';
  };

  onDropdownOpen = () => {
    this.dropdownState = 'open';
  };

  onDropdownClose = () => {
    this.dropdownState = 'close';
    // the tooltip is removed with the dropdown content, so it can't report its own close
    this.tooltipState = 'close';
  };

  get tooltipLabel(): string {
    return this.tooltipState === 'open' ? 'Close tooltip' : 'Open tooltip';
  }

  onTooltipOpen = () => {
    this.tooltipState = 'open';
  };

  onTooltipClose = () => {
    this.tooltipState = 'close';
  };

  <template>
    <button
      type="button"
      {{style padding=".25rem" marginBottom="1rem"}}
      {{on "click" this.openBoth}}
    >
      Open dropdown + tooltip
    </button>
    <p>
      Dropdown state:
      {{this.dropdownState}}
      <br />
      Tooltip state:
      {{this.tooltipState}}
    </p>
    <HdsDropdown
      @listPosition="bottom-left"
      @forceState={{this.dropdownState}}
      @onOpen={{this.onDropdownOpen}}
      @onClose={{this.onDropdownClose}}
      as |D|
    >
      <D.ToggleButton @color="secondary" @text="Menu" />
      <D.Interactive>Create</D.Interactive>
      <D.Interactive>Edit</D.Interactive>
      <D.Separator />
      <D.Generic>
        <HdsRichTooltip
          @enableClickEvents={{true}}
          @forceState={{this.tooltipState}}
          @onOpen={{this.onTooltipOpen}}
          @onClose={{this.onTooltipClose}}
          as |RT|
        >
          <RT.Toggle @text={{this.tooltipLabel}} @size="medium" />
          <RT.Bubble @placement="left-start">
            Closing this tooltip keeps the dropdown open
          </RT.Bubble>
        </HdsRichTooltip>
      </D.Generic>
    </HdsDropdown>
  </template>
}
