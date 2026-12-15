/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';

export default class DesignToolingFigmaPlugin extends Component {
  @service router;

  // the TOC is the model of the `application` route (parent of the `show` route)
  get tools() {
    const toc = this.router.currentRoute?.parent?.attributes?.toc;

    if (!toc) {
      return [];
    }

    return toc.flat
      .filter(
        (page) =>
          page.pageParents.join('/') ===
            'tooling/design-tooling-figma-plugin' &&
          !page.pageAttributes?.navigation?.hidden,
      )
      .map((page) => ({
        title:
          page.pageAttributes?.navigation?.label || page.pageAttributes?.title,
        caption: page.pageAttributes?.caption,
        pageURL: page.pageURL,
      }));
  }
}
