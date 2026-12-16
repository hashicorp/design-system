/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import type { TemplateOnlyComponent } from '@ember/component/template-only';
import { concat } from '@ember/helper';

import DocLinkWithIcon from 'website/components/doc/link-with-icon';

export interface DocAiSkillSignature {
  Args: {
    title: string;
    caption?: string;
    // the URL path of the skill page, used as the model of the `show` route (eg. `tooling/ai-skills/helios-to-carbon`)
    pageUrl: string;
    downloadUrl: string;
  };
  Element: HTMLLIElement;
}

const DocAiSkill: TemplateOnlyComponent<DocAiSkillSignature> = <template>
  <li class="doc-ai-skill" ...attributes>
    <h3 class="doc-ai-skill__title">{{@title}}</h3>
    {{#if @caption}}
      <p class="doc-ai-skill__caption">{{@caption}}</p>
    {{/if}}
    <div class="doc-ai-skill__links">
      <DocLinkWithIcon
        @route="show"
        @model={{@pageUrl}}
        @label="Learn more"
        @icon="arrow-right"
        @eventName={{concat "AI skills - " @title " - Learn more"}}
        aria-label={{concat "Learn more about " @title}}
      />
      <DocLinkWithIcon
        @href={{@downloadUrl}}
        @label="Download"
        @icon="download"
        @eventName={{concat "AI skills - " @title " - Download"}}
        aria-label={{concat "Download " @title " skill"}}
        download
      />
    </div>
  </li>
</template>;

export default DocAiSkill;
