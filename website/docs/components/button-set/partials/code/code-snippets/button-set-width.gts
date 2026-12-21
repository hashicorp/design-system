import type { TemplateOnlyComponent } from '@ember/component/template-only';
import style from 'ember-style-modifier';

import {
  HdsButton,
  HdsButtonSet,
} from '@hashicorp/design-system-components/components';

const LocalComponent: TemplateOnlyComponent = <template>
  <HdsButtonSet @hasEqualWidths={{true}} {{style maxWidth="15rem"}}>
    <HdsButton @text="Save" />
    <HdsButton
      @text="Cancel"
      @color="secondary"
      @href="https://hashicorp.com"
    />
  </HdsButtonSet>
</template>;

export default LocalComponent;
