/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwTextH4 from 'showcase/components/shw/text/h4';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwFlex from 'showcase/components/shw/flex';
import ShwDivider from 'showcase/components/shw/divider';

import {
  HdsButtonSet,
  HdsButton,
} from '@hashicorp/design-system-components/components';

import CodeFragmentWithDropdownGenericContent from 'showcase/components/page-components/button-set/code-fragments/with-generic-content';

const SubSectionContentMaxWidth: TemplateOnlyComponent = <template>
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
          <CodeFragmentWithDropdownGenericContent />
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <CodeFragmentWithDropdownGenericContent
            @text="This button has long text and should wrap to multiple lines"
          />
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
          <CodeFragmentWithDropdownGenericContent />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <CodeFragmentWithDropdownGenericContent @text="Filter" />
          <CodeFragmentWithDropdownGenericContent @text="Sort by" />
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
          <CodeFragmentWithDropdownGenericContent />
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <CodeFragmentWithDropdownGenericContent
            @text="This button has long text and should wrap to multiple lines"
          />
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
          <CodeFragmentWithDropdownGenericContent />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet @hasEqualWidths={{true}}>
          <CodeFragmentWithDropdownGenericContent @text="Filter" />
          <CodeFragmentWithDropdownGenericContent @text="Sort by" />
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
          <CodeFragmentWithDropdownGenericContent @isFullWidth={{true}} />
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Dropdown with long text and Button with short text">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <CodeFragmentWithDropdownGenericContent
            @isFullWidth={{true}}
            @text="This button has long text and should wrap to multiple lines"
          />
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
          <CodeFragmentWithDropdownGenericContent @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Two Dropdowns">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <CodeFragmentWithDropdownGenericContent
            @isFullWidth={{true}}
            @text="Filter"
          />
          <CodeFragmentWithDropdownGenericContent
            @isFullWidth={{true}}
            @text="Sort by"
          />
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
          <CodeFragmentWithDropdownGenericContent @text="Select option" />
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Full width Button and default width Dropdown">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <HdsButton @text="Submit" type="submit" @isFullWidth={{true}} />
          <CodeFragmentWithDropdownGenericContent @text="Select option" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
    <SF.Item @label="Full width Dropdown and default width Button">
      <ShwOutliner {{style width="393px"}}>
        <HdsButtonSet>
          <CodeFragmentWithDropdownGenericContent @isFullWidth={{true}} />
          <HdsButton @text="Submit" type="submit" />
        </HdsButtonSet>
      </ShwOutliner>
    </SF.Item>
  </ShwFlex>

  <ShwDivider />
</template>;

export default SubSectionContentMaxWidth;
