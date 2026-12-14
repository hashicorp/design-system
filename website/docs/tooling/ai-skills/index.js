/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';

export default class AiSkills extends Component {
  @service router;

  // the TOC is the model of the `application` route (parent of the `show` route)
  get skills() {
    const toc = this.router.currentRoute?.parent?.attributes?.toc;

    if (!toc) {
      return [];
    }

    return toc.flat
      .filter(
        (page) =>
          page.pageParents.length === 2 &&
          page.pageParents[0] === 'tooling' &&
          page.pageParents[1] === 'ai-skills' &&
          !page.pageAttributes?.navigation?.hidden,
      )
      .map((page) => ({
        title:
          page.pageAttributes?.navigation?.label || page.pageAttributes?.title,
        caption: page.pageAttributes?.caption,
        url: `/${page.pageURL}`,
      }))
      .sort((a, b) => a.title.localeCompare(b.title));
  }
}
