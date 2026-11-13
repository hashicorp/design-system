/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import type { TemplateOnlyComponent } from '@ember/component/template-only';
import { pageTitle } from 'ember-page-title';
import { capitalize } from '@ember/string';
import { array } from '@ember/helper';
import { on } from '@ember/modifier';
import HexagonSolid24 from '@carbon/icons/es/hexagon--solid/24.js';

import '@carbon/web-components/es/components/icon/index.js';
import '@carbon/web-components/es/components/tile/index.js';

import ShwTextH1 from 'showcase/components/shw/text/h1';
import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwFlex from 'showcase/components/shw/flex';
import ShwDivider from 'showcase/components/shw/divider';
import ShwCarbonizationComparisonGrid from 'showcase/components/shw/carbonization/comparison-grid';

import {
  HdsBadge,
  HdsFormRadioCard,
  HdsFormRadioCardGroup,
  HdsTextBody,
  HdsTextDisplay,
} from '@hashicorp/design-system-components/components';
import setCdsIcon from 'showcase/modifiers/set-cds-icon';

import {
  CONTROL_POSITIONS,
  ALIGNMENTS,
} from '@hashicorp/design-system-components/components/hds/form/radio-card/index';

import { LAYOUT_TYPES } from '@hashicorp/design-system-components/components/hds/form/fieldset/index';

const STATES = ['default', 'hover', 'focus'];

export interface CdsRadioTileContentSignature {
  Args: {
    alignment?: string;
    showIcon?: boolean;
    showBadge?: boolean;
    label?: string;
    description?: string;
    badgeText?: string;
  };
}

const CdsRadioTileContent: TemplateOnlyComponent<CdsRadioTileContentSignature> =
  <template>
    <div
      class="shw-carbonization-form-radio-card-mock-radio-tile-content shw-carbonization-form-radio-card-mock-radio-tile-content--align-{{if
          @alignment
          @alignment
          'left'
        }}"
    >
      {{#if @showIcon}}
        <cds-icon {{setCdsIcon HexagonSolid24}} />
      {{/if}}
      <HdsTextDisplay @tag="span" @size="300" @weight="bold">{{if
          @label
          @label
          "Label"
        }}</HdsTextDisplay>
      {{#if @showBadge}}
        <HdsBadge @text="Badge" />
      {{/if}}
      <HdsTextBody @tag="span" @size="100">{{if
          @description
          @description
          "Description"
        }}</HdsTextBody>
    </div>
  </template>;

export default class FormRadioCardCarbonizationIndex extends Component {
  onChange = (event: Event) => {
    const control = event.target as HTMLInputElement;
    const group = control.closest('.hds-form-group__control-fields-wrapper');
    group?.querySelectorAll('.hds-form-radio-card').forEach((radioCard) => {
      radioCard.classList.remove('hds-form-radio-card--checked');
    });
    control
      ?.closest('.hds-form-radio-card')
      ?.classList.add('hds-form-radio-card--checked');
  };

  <template>
    {{pageTitle "RadioCard - Carbonization"}}

    <ShwTextH1>RadioCard - Carbonization</ShwTextH1>

    <section>
      <ShwTextH2>“Base” control</ShwTextH2>

      <ShwTextH3>States</ShwTextH3>

      {{#each STATES as |state|}}
        <ShwCarbonizationComparisonGrid @label={{capitalize state}}>
          <:theming>
            <ShwFlex @direction="column" as |SF|>
              <SF.Item @label="Not checked">
                <div mock-state-value={{state}} mock-state-selector="label">
                  <HdsFormRadioCard as |R|>
                    <R.Icon @name="hexagon" />
                    <R.Label>Label</R.Label>
                    <R.Description>Description</R.Description>
                  </HdsFormRadioCard>
                </div>
              </SF.Item>

              <SF.Item @label="Checked">
                <div mock-state-value={{state}} mock-state-selector="label">
                  <HdsFormRadioCard @checked={{true}} as |R|>
                    <R.Icon @name="hexagon" />
                    <R.Label>Label</R.Label>
                    <R.Description>Description</R.Description>
                  </HdsFormRadioCard>
                </div>
              </SF.Item>
            </ShwFlex>
          </:theming>
          <:reference>
            <ShwFlex @direction="column" as |SF|>
              <SF.Item>
                <cds-radio-tile>
                  <CdsRadioTileContent @showIcon={{true}} />
                </cds-radio-tile>
              </SF.Item>

              <SF.Item>
                <cds-radio-tile selected>
                  <CdsRadioTileContent @showIcon={{true}} />
                </cds-radio-tile>
              </SF.Item>
            </ShwFlex>
          </:reference>
        </ShwCarbonizationComparisonGrid>
      {{/each}}
      {{#each (array "default" "hover") as |state|}}
        <ShwCarbonizationComparisonGrid
          @label="Disabled / {{capitalize state}}"
        >
          <:theming>
            <ShwFlex @direction="column" as |SF|>
              <SF.Item @label="Not checked">
                <div mock-state-value={{state}} mock-state-selector="label">
                  <HdsFormRadioCard @disabled={{true}} as |R|>
                    <R.Icon @name="hexagon" />
                    <R.Label>Label</R.Label>
                    <R.Description>Description</R.Description>
                  </HdsFormRadioCard>
                </div>
              </SF.Item>

              <SF.Item @label="Checked">
                <div mock-state-value={{state}} mock-state-selector="label">
                  <HdsFormRadioCard @disabled={{true}} @checked={{true}} as |R|>
                    <R.Icon @name="hexagon" />
                    <R.Label>Label</R.Label>
                    <R.Description>Description</R.Description>
                  </HdsFormRadioCard>
                </div>
              </SF.Item>
            </ShwFlex>
          </:theming>
          <:reference>
            <ShwFlex @direction="column" as |SF|>
              <SF.Item>
                <cds-radio-tile disabled>
                  <CdsRadioTileContent @showIcon={{true}} />
                </cds-radio-tile>
              </SF.Item>

              <SF.Item>
                <cds-radio-tile selected disabled>
                  <CdsRadioTileContent @showIcon={{true}} />
                </cds-radio-tile>
              </SF.Item>
            </ShwFlex>
          </:reference>
        </ShwCarbonizationComparisonGrid>
      {{/each}}

      <ShwDivider />

      <ShwTextH2>“Group” of controls</ShwTextH2>

      <ShwTextH3>Card content</ShwTextH3>

      <ShwCarbonizationComparisonGrid
        @label="With standard content"
        @layout="side-by-side"
      >
        <:theming as |T|>
          <HdsFormRadioCardGroup
            @name="radio-card-group-default--{{T.context}}"
            as |G|
          >
            <G.Legend>This is the group legend</G.Legend>
            <G.RadioCard
              @checked={{true}}
              @value="1"
              {{on "change" this.onChange}}
              as |R|
            >
              <R.Icon @name="hexagon" />
              <R.Label>Radio card label 1</R.Label>
              <R.Badge @text="Badge" />
              <R.Description>Radio card description 1</R.Description>
            </G.RadioCard>
            <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
              <R.Icon @name="hexagon" />
              <R.Label>Radio card label 2</R.Label>
              <R.Badge @text="Badge" />
              <R.Description>Radio card description 2</R.Description>
            </G.RadioCard>
          </HdsFormRadioCardGroup>
        </:theming>
        <:reference>
          <cds-tile-group>
            <legend slot="legend">This is the group legend</legend>
            <cds-radio-tile selected="selected">
              <CdsRadioTileContent
                @showIcon={{true}}
                @showBadge={{true}}
                @label="Radio tile label 1"
                @description="Radio tile description 1"
              />
            </cds-radio-tile>
            <cds-radio-tile>
              <CdsRadioTileContent
                @showIcon={{true}}
                @showBadge={{true}}
                @label="Radio tile label 2"
                @description="Radio tile description 1"
              />
            </cds-radio-tile>
          </cds-tile-group>
        </:reference>
      </ShwCarbonizationComparisonGrid>

      <ShwCarbonizationComparisonGrid
        @label="With helper text, required, error"
        @layout="side-by-side"
      >
        <:theming as |T|>
          <HdsFormRadioCardGroup
            @name="radio-card-group-with-extra-elements--{{T.context}}"
            @isRequired={{true}}
            as |G|
          >
            <G.Legend>This is the group legend</G.Legend>
            <G.HelperText>This is the group helper text</G.HelperText>
            <G.RadioCard
              @checked={{true}}
              @value="1"
              {{on "change" this.onChange}}
              as |R|
            >
              <R.Icon @name="hexagon" />
              <R.Label>Radio card label 1</R.Label>
              <R.Badge @text="Badge" />
              <R.Description>Radio card description 1</R.Description>
            </G.RadioCard>
            <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
              <R.Icon @name="hexagon" />
              <R.Label>Radio card label 2</R.Label>
              <R.Badge @text="Badge" />
              <R.Description>Radio card description 2</R.Description>
            </G.RadioCard>
            <G.Error>This is the group error message</G.Error>
          </HdsFormRadioCardGroup>
        </:theming>
        <:reference>
          <cds-tile-group>
            <legend slot="legend">This is the group legend</legend>
            <cds-radio-tile selected="selected">
              <CdsRadioTileContent
                @showIcon={{true}}
                @showBadge={{true}}
                @label="Radio tile label 1"
                @description="Radio tile description 1"
              />
            </cds-radio-tile>
            <cds-radio-tile>
              <CdsRadioTileContent
                @showIcon={{true}}
                @showBadge={{true}}
                @label="Radio tile label 2"
                @description="Radio tile description 1"
              />
            </cds-radio-tile>
          </cds-tile-group>
        </:reference>
      </ShwCarbonizationComparisonGrid>

      <ShwCarbonizationComparisonGrid
        @layout="side-by-side"
        @label="Required and optional"
      >
        <:theming as |T|>
          <ShwFlex @direction="column" as |SF|>
            <SF.Item>
              <HdsFormRadioCardGroup
                @name="radio-card-required--{{T.context}}"
                @isRequired={{true}}
                as |G|
              >
                <G.Legend>Group legend</G.Legend>
                <G.RadioCard
                  @checked={{true}}
                  @value="1"
                  {{on "change" this.onChange}}
                  as |R|
                >
                  <R.Icon @name="hexagon" />
                  <R.Label>Radio card label 1</R.Label>
                  <R.Description>Radio card description 1</R.Description>
                </G.RadioCard>
                <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
                  <R.Icon @name="hexagon" />
                  <R.Label>Radio card label 2</R.Label>
                  <R.Description>Radio card description 2</R.Description>
                </G.RadioCard>
              </HdsFormRadioCardGroup>
            </SF.Item>
            <SF.Item>
              <HdsFormRadioCardGroup
                @name="radio-card-optional--{{T.context}}"
                @isOptional={{true}}
                as |G|
              >
                <G.Legend>Group legend</G.Legend>
                <G.RadioCard
                  @checked={{true}}
                  @value="1"
                  {{on "change" this.onChange}}
                  as |R|
                >
                  <R.Icon @name="hexagon" />
                  <R.Label>Radio card label 1</R.Label>
                  <R.Description>Radio card description 1</R.Description>
                </G.RadioCard>
                <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
                  <R.Icon @name="hexagon" />
                  <R.Label>Radio card label 2</R.Label>
                  <R.Description>Radio card description 2</R.Description>
                </G.RadioCard>
              </HdsFormRadioCardGroup>
            </SF.Item>
          </ShwFlex>
        </:theming>
        <:reference>
          <ShwFlex @direction="column" as |SF|>
            <SF.Item>
              <cds-tile-group>
                <legend slot="legend">Group legend (required)</legend>
                <cds-radio-tile selected="selected">
                  <CdsRadioTileContent
                    @showIcon={{true}}
                    @label="Radio tile label 1"
                    @description="Radio tile description 1"
                  />
                </cds-radio-tile>
                <cds-radio-tile>
                  <CdsRadioTileContent
                    @showIcon={{true}}
                    @label="Radio tile label 2"
                    @description="Radio tile description 2"
                  />
                </cds-radio-tile>
              </cds-tile-group>
            </SF.Item>
            <SF.Item>
              <cds-tile-group>
                <legend slot="legend">Group legend (optional)</legend>
                <cds-radio-tile selected="selected">
                  <CdsRadioTileContent
                    @showIcon={{true}}
                    @label="Radio tile label 1"
                    @description="Radio tile description 1"
                  />
                </cds-radio-tile>
                <cds-radio-tile>
                  <CdsRadioTileContent
                    @showIcon={{true}}
                    @label="Radio tile label 2"
                    @description="Radio tile description 2"
                  />
                </cds-radio-tile>
              </cds-tile-group>
            </SF.Item>
          </ShwFlex>
        </:reference>
      </ShwCarbonizationComparisonGrid>

      <ShwDivider @level={{2}} />

      <ShwTextH3>Control position</ShwTextH3>

      {{#each CONTROL_POSITIONS as |position|}}
        <ShwCarbonizationComparisonGrid
          @label="Position = {{position}}"
          @layout="side-by-side"
        >
          <:theming as |T|>
            <HdsFormRadioCardGroup
              @name="radio-card-position-{{position}}--{{T.context}}"
              @controlPosition={{position}}
              as |G|
            >
              <G.RadioCard
                @checked={{true}}
                @value="1"
                {{on "change" this.onChange}}
                as |R|
              >
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 1</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 1</R.Description>
              </G.RadioCard>
              <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 2</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 2</R.Description>
              </G.RadioCard>
            </HdsFormRadioCardGroup>
          </:theming>
          <:reference>
            <cds-tile-group>
              <cds-radio-tile selected="selected">
                <CdsRadioTileContent
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 1"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
              <cds-radio-tile>
                <CdsRadioTileContent
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 2"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
            </cds-tile-group>
          </:reference>
        </ShwCarbonizationComparisonGrid>
      {{/each}}

      <ShwDivider @level={{2}} />

      <ShwTextH3>Card alignment</ShwTextH3>

      {{#each ALIGNMENTS as |alignment|}}
        <ShwCarbonizationComparisonGrid
          @label="Alignment = {{alignment}}"
          @layout="side-by-side"
        >
          <:theming as |T|>
            <HdsFormRadioCardGroup
              @name="radio-card-alignment-{{alignment}}--{{T.context}}"
              @alignment={{alignment}}
              as |G|
            >
              <G.RadioCard
                @checked={{true}}
                @value="1"
                {{on "change" this.onChange}}
                as |R|
              >
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 1</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 1</R.Description>
              </G.RadioCard>
              <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 2</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 2</R.Description>
              </G.RadioCard>
            </HdsFormRadioCardGroup>
          </:theming>
          <:reference>
            <cds-tile-group>
              <cds-radio-tile selected="selected">
                <CdsRadioTileContent
                  @alignment={{alignment}}
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 1"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
              <cds-radio-tile>
                <CdsRadioTileContent
                  @alignment={{alignment}}
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 2"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
            </cds-tile-group>
          </:reference>
        </ShwCarbonizationComparisonGrid>
      {{/each}}

      <ShwDivider @level={{2}} />

      <ShwTextH3>Group layout</ShwTextH3>

      {{#each LAYOUT_TYPES as |layout|}}
        <ShwCarbonizationComparisonGrid
          @label="Layout = {{layout}}"
          @layout="side-by-side"
        >
          <:theming as |T|>
            <HdsFormRadioCardGroup
              @name="radio-card-layout-{{layout}}--{{T.context}}"
              @controlPosition="left"
              @layout={{layout}}
              as |G|
            >
              <G.RadioCard
                @checked={{true}}
                @value="1"
                {{on "change" this.onChange}}
                as |R|
              >
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 1</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 1</R.Description>
              </G.RadioCard>
              <G.RadioCard @value="2" {{on "change" this.onChange}} as |R|>
                <R.Icon @name="hexagon" />
                <R.Label>Radio card label 2</R.Label>
                <R.Badge @text="Badge" />
                <R.Description>Radio card description 2</R.Description>
              </G.RadioCard>
            </HdsFormRadioCardGroup>
          </:theming>
          <:reference>
            <cds-tile-group>
              <cds-radio-tile selected="selected">
                <CdsRadioTileContent
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 1"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
              <cds-radio-tile>
                <CdsRadioTileContent
                  @showIcon={{true}}
                  @showBadge={{true}}
                  @label="Radio tile label 2"
                  @description="Radio tile description 1"
                />
              </cds-radio-tile>
            </cds-tile-group>
          </:reference>
        </ShwCarbonizationComparisonGrid>
      {{/each}}

    </section>
  </template>
}
