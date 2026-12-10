import { on } from '@ember/modifier';
import style from 'ember-style-modifier';

import { HdsPopoverPrimitive } from '@hashicorp/design-system-components/components';

<template>
  <p
    id="return-focus-target"
    tabindex="-1"
    class="shw-utilities-popover-primitive-highlight-focused-element"
  >
    Focus will return here when the popover closes
  </p>
  <HdsPopoverPrimitive
    @enableClickEvents={{true}}
    @returnFocusTo="return-focus-target"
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
          <span>When you close the popover, the focus will be returned to the
            targeted element.</span>
          <button
            type="button"
            {{on "click" PP.hidePopover}}
            class="shw-utilities-popover-primitive-highlight-focused-element"
          >Close popover</button>
        </div>
      </div>
    </div>
  </HdsPopoverPrimitive>
</template>
