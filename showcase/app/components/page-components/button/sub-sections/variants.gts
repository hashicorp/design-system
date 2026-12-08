/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */
import type { TemplateOnlyComponent } from '@ember/component/template-only';
import { capitalize } from '@ember/string';
import style from 'ember-style-modifier';

import ShwFlex from 'showcase/components/shw/flex';
import ShwGrid from 'showcase/components/shw/grid';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwDivider from 'showcase/components/shw/divider';

import { HdsButton } from '@hashicorp/design-system-components/components';
import {
  COLORS,
  SIZES,
} from '@hashicorp/design-system-components/components/hds/button/index';

const SubSectionVariants: TemplateOnlyComponent = <template>
  <ShwTextH2>Sizes</ShwTextH2>

  <ShwFlex as |SF|>
    {{#each SIZES as |size|}}
      <SF.Item @label={{capitalize size}}>
        <HdsButton @text="Lorem ipsum" @size={{size}} @isFullWidth={{true}} />
        <br />
        <HdsButton @icon="plus" @text="Lorem ipsum" @size={{size}} />
        <br />
        <HdsButton
          @icon="plus"
          @text="Lorem ipsum"
          @isIconOnly={{true}}
          @size={{size}}
        />
      </SF.Item>
    {{/each}}
  </ShwFlex>

  <ShwDivider @level={{2}} />

  <ShwTextH2>Full width</ShwTextH2>

   <ShwGrid @columns={{2}} as |SG|>
    <SG.Item @label="isFullWidth=false">
      <ShwOutliner {{style width="300px"}}>
        <HdsButton @text="Lorem ipsum" />
        <br />
        <HdsButton @icon="plus" @text="Lorem ipsum" />
        <br />
        <HdsButton
          @icon="plus"
          @text="Lorem ipsum"
          @isIconOnly={{true}}
        />
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="isFullWidth=true">
      <ShwOutliner {{style width="300px"}}>
        <HdsButton @text="Lorem ipsum" @isFullWidth={{true}} />
        <br />
        <HdsButton @icon="plus" @text="Lorem ipsum" @isFullWidth={{true}} />
        <br />
        <HdsButton
          @icon="plus"
          @text="Lorem ipsum"
          @isIconOnly={{true}}
          @isFullWidth={{true}}
        />
      </ShwOutliner>
    </SG.Item>

    <SG.Item @label="isFullWidth=false + long text">
      <ShwOutliner {{style width="300px"}}>
        <HdsButton @text="This is a very long text that should go on multiple lines" />
        <br />
        <HdsButton @icon="plus" @text="This is a very long text that should go on multiple lines" />
        <br />
        <HdsButton
          @icon="plus"
          @text="Lorem ipsum"
          @isIconOnly={{true}}
        />
      </ShwOutliner>
    </SG.Item>
    <SG.Item @label="isFullWidth=true + long text">
      <ShwOutliner {{style width="300px"}}>
        <HdsButton @text="This is a very long text that should go on multiple lines" @isFullWidth={{true}} />
        <br />
        <HdsButton @icon="plus" @text="This is a very long text that should go on multiple lines" @isFullWidth={{true}} />
        <br />
        <HdsButton
          @icon="plus"
          @text="Lorem ipsum"
          @isIconOnly={{true}}
          @isFullWidth={{true}}
        />
      </ShwOutliner>
    </SG.Item>
  </ShwGrid>

  <ShwDivider @level={{2}} />

  <ShwTextH2>Colors</ShwTextH2>

  <ShwFlex as |SF|>
    {{#each COLORS as |color|}}
      <SF.Item @label={{capitalize color}}>
        <HdsButton @icon="plus" @text="Lorem ipsum" @color={{color}} />
      </SF.Item>
    {{/each}}
  </ShwFlex>

  <ShwDivider @level={{2}} />
</template>;

export default SubSectionVariants;
