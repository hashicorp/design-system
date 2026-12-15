/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Controller from '@ember/controller';

export default class ToolingController extends Controller {
  get cards() {
    const tocTree = this.model.toc.flat;
    const sections = ['tooling'];
    // the pages nested under another page are not listed as cards
    const pageURLs = new Set(tocTree.map((page) => page.pageURL));
    const cards = {};
    sections.forEach((section) => {
      cards[section] = tocTree
        .filter(
          (page) =>
            page.pageParents[0] === section &&
            !pageURLs.has(page.pageParents.join('/')) &&
            !page.pageAttributes?.navigation?.hidden,
        )
        .map((page) => {
          return {
            image: page.pageAttributes.previewImage,
            title:
              page.pageAttributes?.navigation?.label ||
              page.pageAttributes?.title,
            caption: page.pageAttributes.caption,
            status: page.pageAttributes.status,
            route: 'show',
            model: page.pageURL,
          };
        });
    });
    return cards;
  }
}
