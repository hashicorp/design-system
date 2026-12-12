/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import ShwDivider from 'showcase/components/shw/divider';
import ShwFlex from 'showcase/components/shw/flex';
import ShwGrid from 'showcase/components/shw/grid';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwTextH3 from 'showcase/components/shw/text/h3';

import { HdsDropdown } from '@hashicorp/design-system-components/components';

const SubSectionFullWidth: TemplateOnlyComponent = <template>
  <ShwTextH2>Full width</ShwTextH2>

  <ShwTextH3>Toggles</ShwTextH3>

  <ShwGrid @columns={{2}} as |SG|>
    <SG.Item @label="Default width">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown as |D|>
          <D.ToggleButton @color="secondary" @text="Menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Full width">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown @isFullWidth={{true}} as |D|>
          <D.ToggleButton @color="secondary" @text="Menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Default width with long text">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown as |D|>
          <D.ToggleButton
            @color="secondary"
            @text="This toggle has very long text which should wrap to multiple lines"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Full width with long text">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown @isFullWidth={{true}} as |D|>
          <D.ToggleButton
            @color="secondary"
            @text="This toggle has very long text which should wrap to multiple lines"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Default width with icon toggle + chevron">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown as |D|>
          <D.ToggleIcon @icon="user" @text="user menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Full width with icon toggle + chevron">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown @isFullWidth={{true}} as |D|>
          <D.ToggleIcon @icon="user" @text="user menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Default width with icon-only toggle">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown as |D|>
          <D.ToggleIcon
            @icon="more-horizontal"
            @hasChevron={{false}}
            @text="overflow menu"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Full width with icon-only toggle">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown @isFullWidth={{true}} as |D|>
          <D.ToggleIcon
            @icon="more-horizontal"
            @hasChevron={{false}}
            @text="overflow menu"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Default width with avatar toggle + chevron">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown as |D|>
          <D.ToggleIcon
            @imageSrc="/assets/images/avatar.png"
            @text="user menu"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="Full width with avatar toggle + chevron">
      <ShwOutliner {{style width="300px"}}>
        <HdsDropdown @isFullWidth={{true}} as |D|>
          <D.ToggleIcon
            @imageSrc="/assets/images/avatar.png"
            @text="user menu"
          />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </ShwOutliner>
    </SG.Item>
  </ShwGrid>

  <ShwDivider @level={{2}} />

  <ShwTextH3>Open list</ShwTextH3>

  <ShwFlex as |SF|>
    <SF.Item @label="Full width without @matchToggleWidth">
      <div
        class="shw-component-dropdown-fixed-height-container"
        {{style width="300px"}}
      >
        <HdsDropdown
          @isFullWidth={{true}}
          @isOpen={{true}}
          @listPosition="bottom-left"
          as |D|
        >
          <D.ToggleButton @color="secondary" @text="Menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </div>
    </SF.Item>
    <SF.Item @label="Full width with @matchToggleWidth">
      <div
        class="shw-component-dropdown-fixed-height-container"
        {{style width="300px"}}
      >
        <HdsDropdown
          @isFullWidth={{true}}
          @isOpen={{true}}
          @matchToggleWidth={{true}}
          @listPosition="bottom-left"
          as |D|
        >
          <D.ToggleButton @color="secondary" @text="Menu" />
          <D.Interactive @href="#">Create</D.Interactive>
          <D.Interactive @href="#">Edit</D.Interactive>
        </HdsDropdown>
      </div>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />
</template>;

export default SubSectionFullWidth;
