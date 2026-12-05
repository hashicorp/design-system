/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';

import { HdsPopoverPrimitive } from '@hashicorp/design-system-components/components';
import type { HdsAnchoredPositionOptions } from '@hashicorp/design-system-components/modifiers/hds-anchored-position';

export interface CodeFragmentWithFocusOutSignature {
  Element: HTMLDivElement;
}

export default class CodeFragmentWithFocusOut extends Component<CodeFragmentWithFocusOutSignature> {
  @tracked showExtraContent = false;

  private _anchoredPositionOptions: HdsAnchoredPositionOptions = {
    enableCollisionDetection: false,
    placement: 'bottom',
  };

  demoShowContent = () => {
    this.showExtraContent = true;
  };

  demoHideContent = () => {
    this.showExtraContent = false;
  };

  demoOnFocusOut = () => {
    console.log('Popover focus out detected');
    const demoBtn = document.getElementById('demo-btn');
    demoBtn?.focus();
  };

  <template>
    <HdsPopoverPrimitive
      @enableClickEvents={{true}}
      @onFocusOut={{this.demoOnFocusOut}}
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
          {{PP.setupPrimitivePopover
            anchoredPositionOptions=this._anchoredPositionOptions
          }}
        >
          <div class="shw-utilities-popover-primitive-generic-main-content">
            <strong>Generic content</strong>
            <span>This is some generic content for the popover</span>
            <button
              type="button"
              id="demo-btn"
              class="shw-utilities-popover-primitive-highlight-focused-element"
              {{on "click" this.demoShowContent}}
            >Show extra content</button>
          </div>
          {{#if this.showExtraContent}}
            <div
              class="shw-utilities-popover-primitive-with-onfocus-fake-extra-content"
            >
              <strong>Extra content</strong>
              <span>On click of the button, this extra content block will be
                removed, and focus will be set back on the previous button. The
                popover should not close.</span>
              <button
                type="button"
                id="demo-btn-2"
                class="shw-utilities-popover-primitive-highlight-focused-element"
                {{on "click" this.demoHideContent}}
              >Hide extra content</button>
            </div>
          {{/if}}
        </div>
      </div>
    </HdsPopoverPrimitive>
  </template>
}
