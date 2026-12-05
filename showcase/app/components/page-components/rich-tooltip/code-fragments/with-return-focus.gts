/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import { on } from '@ember/modifier';

import {
  HdsButton,
  HdsRichTooltip,
} from '@hashicorp/design-system-components/components';

<template>
  <p
    id="rich-tooltip-return-focus-target"
    tabindex="-1"
    class="shw-component-rich-tooltip-return-focus-target"
  >
    Focus will return here when the rich tooltip closes
  </p>
  <HdsRichTooltip
    @enableClickEvents={{true}}
    @returnFocusTo="rich-tooltip-return-focus-target"
    as |RT|
  >
    <RT.Toggle @text="Rich tooltip" @icon="info" />
    <RT.Bubble>
      <HdsButton @text="Close" @size="small" {{on "click" RT.close}} />
    </RT.Bubble>
  </HdsRichTooltip>
</template>
