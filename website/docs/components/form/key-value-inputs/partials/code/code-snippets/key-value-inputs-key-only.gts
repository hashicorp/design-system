import type { TemplateOnlyComponent } from '@ember/component/template-only';
import { array, hash } from '@ember/helper';

import { HdsFormKeyValueInputs } from '@hashicorp/design-system-components/components';

const LocalComponent: TemplateOnlyComponent = <template>
  <!--  Note: this is a non-interactive example -->

  <HdsFormKeyValueInputs
    @data={{array (hash path="foo/**/*" isDisabled=true) (hash path="")}}
  >
    <:header as |H|>
      <H.Legend>Trigger patterns</H.Legend>
      <H.HelperText>
        Run this workspace when changes match these file paths.
      </H.HelperText>
    </:header>
    <:row as |R|>
      <R.Field as |F|>
        <F.Label>
          Path
        </F.Label>
        <F.HelperText>
          Pattern example: foo/**/*
        </F.HelperText>
        <F.TextInput
          @value={{R.rowData.path}}
          disabled={{R.rowData.isDisabled}}
          placeholder="e.g., /modules"
        />
      </R.Field>
      {{#unless R.rowData.isDisabled}}
        <R.DeleteRowButton />
      {{/unless}}
    </:row>
    <:footer as |F|>
      <F.AddRowButton @text="Add pattern" />
    </:footer>
  </HdsFormKeyValueInputs>
</template>;

export default LocalComponent;
