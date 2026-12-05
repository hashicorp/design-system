/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import { on } from '@ember/modifier';

import { HdsDropdown } from '@hashicorp/design-system-components/components';

<template>
  <p
    id="dropdown-return-focus-target"
    tabindex="-1"
    class="shw-component-dropdown-return-focus-target"
  >
    Focus will return here when the dropdown closes
  </p>
  <HdsDropdown @returnFocusTo="dropdown-return-focus-target" as |D|>
    <D.ToggleButton @color="secondary" @text="Menu" />
    <D.Interactive {{on "click" D.close}}>Close</D.Interactive>
  </HdsDropdown>
</template>
