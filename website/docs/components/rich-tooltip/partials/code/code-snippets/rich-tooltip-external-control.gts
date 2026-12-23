import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import { tracked } from '@glimmer/tracking';
import { eq } from 'ember-truth-helpers';

import {
  HdsButton,
  HdsLayoutFlex,
  HdsRichTooltip,
  HdsTextBody,
  HdsTextDisplay,
} from '@hashicorp/design-system-components/components';
import type { HdsRichTooltipSignature } from '@hashicorp/design-system-components/components/hds/rich-tooltip/index';

export default class LocalComponent extends Component {
  @tracked tooltipState: HdsRichTooltipSignature['Args']['forceState'] =
    'close';

  toggleTooltipState = () => {
    this.tooltipState = this.tooltipState === 'open' ? 'close' : 'open';
  };

  onOpen = () => {
    this.tooltipState = 'open';
  };

  onClose = () => {
    this.tooltipState = 'close';
  };

  <template>
    <HdsLayoutFlex @gap="16" @align="center">
      <HdsRichTooltip
        @enableClickEvents={{true}}
        @forceState={{this.tooltipState}}
        @onOpen={{this.onOpen}}
        @onClose={{this.onClose}}
        as |RT|
      >
        <RT.Toggle @size="medium" @text="More info" @icon="info" />
        <RT.Bubble>
          <HdsTextDisplay @tag="h4" @size="200">Some title</HdsTextDisplay>
          <HdsTextBody @tag="p" @size="200">Some descriptive information</HdsTextBody>
        </RT.Bubble>
      </HdsRichTooltip>
      <HdsButton
        @text={{if
          (eq this.tooltipState "open")
          "Close Rich Tooltip"
          "Open Rich Tooltip"
        }}
        @color="primary"
        {{on "click" this.toggleTooltipState}}
      />
    </HdsLayoutFlex>
  </template>
}
