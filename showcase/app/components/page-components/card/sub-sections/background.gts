/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwGrid from 'showcase/components/shw/grid';
import ShwPlaceholder from 'showcase/components/shw/placeholder';

import {
  HdsCardContainer,
  HdsFormTextInputField,
} from '@hashicorp/design-system-components/components';
import { BACKGROUNDS } from '@hashicorp/design-system-components/components/hds/card/container';

const SubSectionBackground: TemplateOnlyComponent = <template>
  <ShwTextH2>Background</ShwTextH2>

  <div class="shw-component-card-wrapper">
    <ShwGrid @columns={{2}} {{style width="fit-content"}} as |SG|>
      {{#each BACKGROUNDS as |background|}}
        <SG.Item>
          <HdsCardContainer
            @level="mid"
            @hasBorder={{true}}
            @background={{background}}
          >
            <ShwPlaceholder
              @text={{background}}
              @width="200"
              @height="200"
              @background="transparent"
            />
          </HdsCardContainer>
        </SG.Item>
      {{/each}}
    </ShwGrid>
  </div>

  <ShwTextH3>Nested Cards</ShwTextH3>

  <div class="shw-component-card-wrapper">
    <ShwGrid @columns={{2}} {{style width="fit-content"}} as |SG|>
      <SG.Item>
        <HdsCardContainer
          @level="mid"
          @hasBorder={{true}}
          @background="neutral-primary"
        >
          <div {{style padding="1.5rem"}}>
            <ShwPlaceholder
              @text="Primary card"
              @width="150"
              @height="100"
              @background="transparent"
            />
            <HdsCardContainer
              @level="mid"
              @hasBorder={{true}}
              @background="neutral-secondary"
            >
              <ShwPlaceholder
                @text="Secondary card (nested)"
                @width="150"
                @height="100"
                @background="transparent"
              />
            </HdsCardContainer>
          </div>
        </HdsCardContainer>
      </SG.Item>

      <SG.Item>
        <HdsCardContainer
          @level="mid"
          @hasBorder={{true}}
          @background="neutral-secondary"
        >
          <div {{style padding="1.5rem"}}>
            <ShwPlaceholder
              @text="Secondary card"
              @width="150"
              @height="100"
              @background="transparent"
            />
            <HdsCardContainer
              @level="mid"
              @hasBorder={{true}}
              @background="neutral-primary"
            >
              <ShwPlaceholder
                @text="Primary card (nested)"
                @width="150"
                @height="100"
                @background="transparent"
              />
            </HdsCardContainer>
          </div>
        </HdsCardContainer>
      </SG.Item>
    </ShwGrid>
  </div>

  <ShwTextH3>Cards with Form Elements</ShwTextH3>

  <div class="shw-component-card-wrapper">
    <ShwGrid @columns={{2}} {{style width="fit-content"}} as |SG|>
      <SG.Item>
        <HdsCardContainer
          @level="mid"
          @hasBorder={{true}}
          @background="neutral-primary"
        >
          <div {{style padding="1.5rem"}}>
            <HdsFormTextInputField @type="email" @value="" as |F|>
              <F.Label>Email</F.Label>
            </HdsFormTextInputField>
          </div>
        </HdsCardContainer>
      </SG.Item>

      <SG.Item>
        <HdsCardContainer
          @level="mid"
          @hasBorder={{true}}
          @background="neutral-secondary"
        >
          <div {{style padding="1.5rem"}}>
            <HdsFormTextInputField @type="text" @value="" as |F|>
              <F.Label>Message</F.Label>
            </HdsFormTextInputField>
          </div>
        </HdsCardContainer>
      </SG.Item>
    </ShwGrid>
  </div>
</template>;

export default SubSectionBackground;
