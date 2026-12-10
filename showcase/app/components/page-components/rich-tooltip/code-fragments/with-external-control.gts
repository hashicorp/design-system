/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';

import ShwPlaceholder from 'showcase/components/shw/placeholder';

import { HdsRichTooltip } from '@hashicorp/design-system-components/components';
import type { HdsPopoverPrimitiveForceStates } from '@hashicorp/design-system-components/components/hds/popover-primitive/types';

export interface CodeFragmentWithExternalControlSignature {
  Args: {
    enableSoftEvents?: boolean;
  };
}

export default class CodeFragmentWithExternalControl extends Component<CodeFragmentWithExternalControlSignature> {
  @tracked state: HdsPopoverPrimitiveForceStates = 'close';

  get buttonLabel(): string {
    return this.state === 'open' ? 'Close rich tooltip' : 'Open rich tooltip';
  }

  onToggle = () => {
    this.state = this.state === 'open' ? 'close' : 'open';
  };

  // use callbacks to keep consumer tracked state in sync with internal component state
  onOpen = () => {
    this.state = 'open';
  };

  onClose = () => {
    this.state = 'close';
  };

  <template>
    <button
      type="button"
      {{style padding=".25rem" marginBottom="1rem"}}
      {{on "click" this.onToggle}}
    >
      {{this.buttonLabel}}
    </button>
    <p>
      Rich tooltip state:
      {{this.state}}
    </p>
    <HdsRichTooltip
      @enableClickEvents={{if @enableSoftEvents false true}}
      @forceState={{this.state}}
      @onOpen={{this.onOpen}}
      @onClose={{this.onClose}}
      as |RT|
    >
      <RT.Toggle @text="Rich tooltip" @icon="info" />
      <RT.Bubble>
        <ShwPlaceholder @text="generic content" @height="40" />
      </RT.Bubble>
    </HdsRichTooltip>
  </template>
}
