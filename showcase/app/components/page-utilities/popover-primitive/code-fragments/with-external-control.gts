import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';
import { eq } from 'ember-truth-helpers';

import { HdsPopoverPrimitive } from '@hashicorp/design-system-components/components';
import type { HdsPopoverPrimitiveForceStates } from '@hashicorp/design-system-components/components/hds/popover-primitive/types';

export interface CodeFragmentWithExternalControlSignature {
  Args: {
    enableSoftEvents?: boolean;
  };
}

export default class CodeFragmentWithExternalControl extends Component<CodeFragmentWithExternalControlSignature> {
  @tracked state: HdsPopoverPrimitiveForceStates = 'close';

  onToggle = () => {
    this.state = this.state === 'open' ? 'close' : 'open';
  };

  onOpen = () => {
    this.state = 'open';
  };

  onClose = () => {
    this.state = 'close';
  };

  <template>
    <div class="shw-utilities-popover-primitive-external-control-wrapper">
      <button
        type="button"
        class="shw-utilities-popover-primitive-highlight-focused-element"
        {{on "click" this.onToggle}}
      >
        {{if (eq this.state "open") "Close popover" "Open popover"}}
      </button>
      <p>Popover state: {{this.state}}</p>
    </div>
    <HdsPopoverPrimitive
      @enableSoftEvents={{@enableSoftEvents}}
      @enableClickEvents={{if @enableSoftEvents false true}}
      @forceState={{this.state}}
      @onOpen={{this.onOpen}}
      @onClose={{this.onClose}}
      as |PP|
    >
      <div
        class="shw-utilities-popover-primitive-fake-container"
        {{PP.setupPrimitiveContainer}}
      >
        <button
          type="button"
          class="shw-utilities-popover-primitive-fake-toggle shw-utilities-popover-primitive-highlight-focused-element"
          {{style marginBottom="150px"}}
          {{PP.setupPrimitiveToggle}}
        >Toggle</button>
        <div
          class="shw-utilities-popover-primitive-fake-popover shw-utilities-popover-primitive-fake-popover-highlighted"
          {{PP.setupPrimitivePopover}}
        >
          <div class="shw-utilities-popover-primitive-generic-main-content">
            <strong>Generic content</strong>
            <span>This is some generic content for the popover</span>
          </div>
        </div>
      </div>
    </HdsPopoverPrimitive>
  </template>
}
