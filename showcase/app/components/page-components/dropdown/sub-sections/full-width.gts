/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import { array } from '@ember/helper';
import style from 'ember-style-modifier';

import ShwDivider from 'showcase/components/shw/divider';
import ShwFlex from 'showcase/components/shw/flex';
import ShwGrid from 'showcase/components/shw/grid';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwTextH2 from 'showcase/components/shw/text/h2';

import { HdsDropdown } from '@hashicorp/design-system-components/components';

const SubSectionFullWidth: TemplateOnlyComponent = <template>
  <ShwTextH2>Full width</ShwTextH2>

  <ShwGrid @columns={{2}} as |SG|>
    {{#let (array false true) as |options|}}
      {{#each options as |isFullWidth|}}
        <SG.Item>
          <ShwFlex @direction="column" as |SF|>
            <SF.Item @label="{{if isFullWidth 'Full' 'Default'}} width">
              <ShwOutliner {{style width="300px"}}>
                <HdsDropdown @isFullWidth={{isFullWidth}} as |D|>
                  <D.ToggleButton @color="secondary" @text="Menu" />
                  <D.Interactive @href="#">Create</D.Interactive>
                  <D.Interactive @href="#">Edit</D.Interactive>
                </HdsDropdown>
              </ShwOutliner>
            </SF.Item>
            <SF.Item
              @label="{{if isFullWidth 'Full' 'Default'}} width with long text"
            >
              <ShwOutliner {{style width="300px"}}>
                <HdsDropdown @isFullWidth={{isFullWidth}} as |D|>
                  <D.ToggleButton
                    @color="secondary"
                    @text="This toggle has very long text which should wrap to multiple lines"
                  />
                  <D.Interactive @href="#">Create</D.Interactive>
                  <D.Interactive @href="#">Edit</D.Interactive>
                </HdsDropdown>
              </ShwOutliner>
            </SF.Item>
            <SF.Item
              @label="{{if
                isFullWidth
                'Full'
                'Default'
              }} width with icon toggle + chevron"
            >
              <ShwOutliner {{style width="300px"}}>
                <HdsDropdown @isFullWidth={{isFullWidth}} as |D|>
                  <D.ToggleIcon @icon="user" @text="user menu" />
                  <D.Interactive @href="#">Create</D.Interactive>
                  <D.Interactive @href="#">Edit</D.Interactive>
                </HdsDropdown>
              </ShwOutliner>
            </SF.Item>
            <SF.Item
              @label="{{if
                isFullWidth
                'Full'
                'Default'
              }} width with icon-only toggle"
            >
              <ShwOutliner {{style width="300px"}}>
                <HdsDropdown @isFullWidth={{isFullWidth}} as |D|>
                  <D.ToggleIcon
                    @icon="more-horizontal"
                    @hasChevron={{false}}
                    @text="overflow menu"
                  />
                  <D.Interactive @href="#">Create</D.Interactive>
                  <D.Interactive @href="#">Edit</D.Interactive>
                </HdsDropdown>
              </ShwOutliner>
            </SF.Item>
            <SF.Item
              @label="{{if
                isFullWidth
                'Full'
                'Default'
              }} width with avatar toggle + chevron"
            >
              <ShwOutliner {{style width="300px"}}>
                <HdsDropdown @isFullWidth={{isFullWidth}} as |D|>
                  <D.ToggleIcon
                    @imageSrc="/assets/images/avatar.png"
                    @text="user menu"
                  />
                  <D.Interactive @href="#">Create</D.Interactive>
                  <D.Interactive @href="#">Edit</D.Interactive>
                </HdsDropdown>
              </ShwOutliner>
            </SF.Item>
          </ShwFlex>
        </SG.Item>
      {{/each}}
    {{/let}}
  </ShwGrid>

  <ShwDivider @level={{2}} />
</template>;

export default SubSectionFullWidth;
