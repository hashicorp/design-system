/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */
import type { TemplateOnlyComponent } from '@ember/component/template-only';

import ShwTextH2 from 'showcase/components/shw/text/h2';
import ShwGrid from 'showcase/components/shw/grid';

import CodeFragmentWithFocusOut from 'showcase/components/page-utilities/popover-primitive/code-fragments/with-focus-out';
import CodeFragmentWithExternalControl from 'showcase/components/page-utilities/popover-primitive/code-fragments/with-external-control';
import CodeFragmentWithReturnFocus from 'showcase/components/page-utilities/popover-primitive/code-fragments/with-return-focus';

const SubSectionBase: TemplateOnlyComponent = <template>
  <ShwTextH2>Demos</ShwTextH2>

  <ShwGrid @columns={{4}} @gap="4rem" as |SG|>
    <SG.Item @label="With @onFocusOut">
      <CodeFragmentWithFocusOut />
    </SG.Item>
    <SG.Item @label="External control with @forceState">
      <CodeFragmentWithExternalControl />
    </SG.Item>
    <SG.Item
      @label="External control with @forceState + @enableSoftEvents=true"
    >
      <CodeFragmentWithExternalControl @enableSoftEvents={{true}} />
    </SG.Item>
    <SG.Item @label="With @returnFocusTo">
      <CodeFragmentWithReturnFocus />
    </SG.Item>
  </ShwGrid>
</template>;

export default SubSectionBase;
