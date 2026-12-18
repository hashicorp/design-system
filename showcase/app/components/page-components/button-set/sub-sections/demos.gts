/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwTextH3 from 'showcase/components/shw/text/h3';
import ShwOutliner from 'showcase/components/shw/outliner';
import ShwFlex from 'showcase/components/shw/flex';

import CodeFragmentWithLoadingState from 'showcase/components/page-components/button-set/code-fragments/with-loading-state';

const SubSectionDemos: TemplateOnlyComponent = <template>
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

export default SubSectionDemos;
