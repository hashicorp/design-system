/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { tracked } from '@glimmer/tracking';
import style from 'ember-style-modifier';

import {
  HdsButton,
  HdsDropdown,
  HdsLayoutFlex,
  HdsRichTooltip,
  HdsTextBody,
} from '@hashicorp/design-system-components/components';

export default class CodeFragmentWithNestedReturnFocus extends Component {
  @tracked tooltipRemoved = false;

  private _isDone = false;

  reset = () => {
    this._isDone = false;
    this.tooltipRemoved = false;
  };

  onCloseClick = (close: () => void) => {
    this._isDone = true;
    close();
  };

  onTooltipClose = () => {
    // remove the tooltip only once it has closed, so @returnFocusTo can move focus first
    if (this._isDone) {
      this.tooltipRemoved = true;
    }
  };

  <template>
    <button
      type="button"
      {{style padding=".25rem" marginBottom="1rem"}}
      {{on "click" this.reset}}
    >
      Reset
    </button>
    <p>
      Tooltip removed:
      {{this.tooltipRemoved}}
    </p>
    <HdsDropdown @listPosition="bottom-left" as |D|>
      <D.ToggleButton @color="secondary" @text="Menu" />
      {{#unless this.tooltipRemoved}}
        <D.Generic>
          <HdsRichTooltip
            @enableClickEvents={{true}}
            @returnFocusTo="tooltip-return-focus-target"
            @onClose={{this.onTooltipClose}}
            as |RT|
          >
            <RT.Toggle @text="Start here" @size="medium" />
            <RT.Bubble @placement="left-start">
              <HdsLayoutFlex @direction="column" @gap="8">
                <HdsTextBody @color="primary">Clicking close will remove the
                  tooltip and its toggle. To prevent focus being lost,
                  @returnFocusTo moves focus to another element.</HdsTextBody>
                <HdsButton
                  @text="Close"
                  @size="small"
                  {{on "click" (fn this.onCloseClick RT.close)}}
                />
              </HdsLayoutFlex>
            </RT.Bubble>
          </HdsRichTooltip>
        </D.Generic>
      {{/unless}}
      <D.Interactive id="tooltip-return-focus-target">Focus returns here</D.Interactive>
    </HdsDropdown>
  </template>
}
