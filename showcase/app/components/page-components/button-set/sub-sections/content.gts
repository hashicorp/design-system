/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwTextH4 from 'showcase/components/shw/text/h4';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwFlex from 'showcase/components/shw/flex';
import ShwDivider from 'showcase/components/shw/divider';

import {
  HdsButtonSet,
  HdsButton,
  HdsDropdown,
} from '@hashicorp/design-system-components/components';

import CodeFragmentWithLoadingState from 'showcase/components/page-components/button-set/code-fragments/with-loading-state';

const SubSectionContent: TemplateOnlyComponent = <template>
  <ShwTextH2>Content</ShwTextH2>

  <ShwTextH3>Default widths</ShwTextH3>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item @label="Two Buttons">
      <HdsButtonSet>
        <HdsButton @text="Submit" type="submit" />
        <HdsButton
          @text="Cancel"
          @color="secondary"
          @href="https://hashicorp.com"
        />
      </HdsButtonSet>
    </SF.Item>
    <SF.Item @label="Various length Buttons">
      <HdsButtonSet>
        <HdsButton @text="First" type="submit" />
        <HdsButton @text="Second button" @color="secondary" @href="#" />
        <HdsButton
          @text="Yet one more button example with even longer text"
          @href="#"
        />
      </HdsButtonSet>
    </SF.Item>
    <SF.Item @label="Button and Dropdown">
      <HdsButtonSet>
        <HdsDropdown as |D|>
          <D.ToggleButton @color="secondary" @text="Actions" />
          <D.Title @text="Title Text" />
          <D.Description @text="Descriptive text goes here." />
          <D.Interactive @href="#">Add</D.Interactive>
          <D.Interactive @href="#">Add More</D.Interactive>
          <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
          <D.Separator />
          <D.Interactive
            @route="components"
            @icon="trash"
            @color="critical"
          >Delete</D.Interactive>
        </HdsDropdown>
        <HdsButton @text="Submit" type="submit" />
      </HdsButtonSet>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />

  <ShwTextH3>Parent with max-width</ShwTextH3>

  <ShwTextH4>Default width children</ShwTextH4>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item @label="Two Buttons">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="Submit" />
          <HdsButton @text="Cancel" @color="secondary" @href="#" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Buttons, one with long text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
          />
          <HdsButton @text="Cancel" @color="secondary" @href="#" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown and Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown as |D|>
            <D.ToggleButton
              @color="secondary"
              @text="This toggle has long text which should wrap to multiple lines"
            />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Button with long text and Dropdown with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
          />
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Filter" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Sort by" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Various length Buttons">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="First" type="submit" />
          <HdsButton @text="Second button" @color="secondary" @href="#" />
          <HdsButton
            @text="Yet one more button example with even longer text"
            @href="#"
          />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />

  <ShwTextH4>Equal widths (@hasEqualWidths on parent)</ShwTextH4>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item @label="Two Buttons">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsButton @text="Submit" />
          <HdsButton @text="Cancel" @color="secondary" @href="#" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Buttons, one with long text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
          />
          <HdsButton @text="Cancel" @color="secondary" @href="#" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown and Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsDropdown as |D|>
            <D.ToggleButton
              @color="secondary"
              @text="This toggle has long text which should wrap to multiple lines"
            />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Button with long text and Dropdown with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
          />
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Filter" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Sort by" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />

  <ShwTextH4>Full width children (@isFullWidth on children)</ShwTextH4>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item @label="Two Buttons">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="Submit" @isFullWidth={{true}} />
          <HdsButton
            @text="Cancel"
            @isFullWidth={{true}}
            @color="secondary"
            @href="#"
          />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Buttons, one with long text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
            @isFullWidth={{true}}
          />
          <HdsButton
            @text="Cancel"
            @isFullWidth={{true}}
            @color="secondary"
            @href="#"
          />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown and Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton
              @color="secondary"
              @text="This toggle has long text which should wrap to multiple lines"
            />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Button with long text and Dropdown with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
            @isFullWidth={{true}}
          />
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton @color="secondary" @text="Filter" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton @color="secondary" @text="Sort by" />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />

  <ShwTextH4>Mixed width children</ShwTextH4>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item
      @label="Default width Button with long text and full width Button with short text"
    >
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton
            @text="This button has long text which should wrap to multiple lines"
            type="submit"
          />
          <HdsButton
            @text="Cancel"
            @isFullWidth={{true}}
            @color="secondary"
            @href="#"
          />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Default width Button and full width Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="Select option" @color="secondary" />
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Default width Dropdown and full width Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Select option" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Full width Button and default width Dropdown">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
          <HdsDropdown as |D|>
            <D.ToggleButton @color="secondary" @text="Select option" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Full width Dropdown and default width Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsDropdown @isFullWidth={{true}} as |D|>
            <D.ToggleButton @color="secondary" @text="Actions" />
            <D.Title @text="Title Text" />
            <D.Description @text="Descriptive text goes here." />
            <D.Interactive @href="#">Add</D.Interactive>
            <D.Interactive @href="#">Add More</D.Interactive>
            <D.Interactive @href="#">Add Another Thing Too</D.Interactive>
            <D.Separator />
            <D.Interactive
              @route="components"
              @icon="trash"
              @color="critical"
            >Delete</D.Interactive>
          </HdsDropdown>
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>

  <ShwDivider />

  <ShwTextH2>Demos</ShwTextH2>

  <ShwTextH3>Idle/Loading states (click 'Save' to toggle)</ShwTextH3>

  <ShwFlex @direction="column" as |SF|>
    <SF.Item @label="with default width Buttons">
      <CodeFragmentWithLoadingState @hasEqualWidths={{false}} />
    </SF.Item>
    <SF.Item @label="with equal width Buttons">
      <ShwOutliner {{style width="393px"}}>
        <CodeFragmentWithLoadingState />
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>
</template>;

export default SubSectionContent;
