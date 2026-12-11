/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';

import {
  HdsButtonSet,
  HdsButton,
} from '@hashicorp/design-system-components/components';

interface CodeFragmentWithLoadingStateSignature {
  Args: {
    hasFullWidthButtons?: boolean;
  };
}

export default class CodeFragmentWithLoadingState extends Component<CodeFragmentWithLoadingStateSignature> {
  @tracked isLoading = false;
  timer: ReturnType<typeof setTimeout> | undefined;

  get hasFullWidthButtons() {
    return this.args.hasFullWidthButtons ?? true;
  }

  toggleIsLoading = () => {
    this.isLoading = !this.isLoading;

    if (this.timer) {
      clearTimeout(this.timer);
    }
    // make it go back to the idle state
    this.timer = setTimeout(() => {
      this.isLoading = false;
    }, 4000);
  };

  <template>
    <HdsButtonSet>
      <HdsButton
        @text={{if this.isLoading "Loading" "Save"}}
        @icon={{if this.isLoading "loading"}}
        @isFullWidth={{this.hasFullWidthButtons}}
        {{on "click" this.toggleIsLoading}}
      />
      <HdsButton
        @text="Cancel"
        @isFullWidth={{this.hasFullWidthButtons}}
        @color="secondary"
        @href="#"
      />
    </HdsButtonSet>
  </template>
}
