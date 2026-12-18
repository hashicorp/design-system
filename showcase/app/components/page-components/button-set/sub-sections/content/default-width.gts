/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';

import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwFlex from 'showcase/components/shw/flex';
import ShwDivider from 'showcase/components/shw/divider';

import {
  HdsButtonSet,
  HdsButton,
} from '@hashicorp/design-system-components/components';

import CodeFragmentWithDropdownGenericContent from 'showcase/components/page-components/button-set/code-fragments/with-generic-content';

const SubSectionContentDefaultWidth: TemplateOnlyComponent = <template>
  <ShwTextH3>Parent with default width and default width children</ShwTextH3>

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
        <CodeFragmentWithDropdownGenericContent />
        <HdsButton @text="Submit" type="submit" />
      </HdsButtonSet>
    </SF.Item>
  </ShwFlex>

  <ShwDivider @level={{2}} />
</template>;

export default SubSectionContentDefaultWidth;
