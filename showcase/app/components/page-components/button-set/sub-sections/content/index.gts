/**
 * Copyright IBM Corp. 2021, 2025
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';

import ShwTextH2 from 'showcase/components/shw/text/h2';

import SubSectionContentDefaultWidth from 'showcase/components/page-components/button-set/sub-sections/content/default-width';
import SubSectionContentMaxWidth from 'showcase/components/page-components/button-set/sub-sections/content/max-width';

const SubSectionContent: TemplateOnlyComponent = <template>
  <ShwTextH2>Content</ShwTextH2>

  <SubSectionContentDefaultWidth />
  <SubSectionContentMaxWidth />
</template>;

export default SubSectionContent;
