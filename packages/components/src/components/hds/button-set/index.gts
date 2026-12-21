/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';

export interface HdsButtonSetSignature {
  Args: {
    hasEqualWidths?: boolean;
  };
  Blocks: { default: [] };
  Element: HTMLDivElement;
}

export default class HdsButtonSet extends Component<HdsButtonSetSignature> {
  get classNames(): string {
    const classes = ['hds-button-set'];

    // add a class based on the @hasEqualWidths argument
    if (this.args.hasEqualWidths) {
      classes.push('hds-button-set--has-equal-widths');
    }

    return classes.join(' ');
  }

  <template>
    <div class={{this.classNames}} ...attributes>
      {{yield}}
    </div>
  </template>
}
