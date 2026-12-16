/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Controller from '@ember/controller';

import { getPageTitle, getTopLevelPages } from 'website/helpers/toc';

export default class ToolingController extends Controller {
  get cards() {
    const sections = ['tooling'];
    const cards = {};
    sections.forEach((section) => {
      // the pages nested under another page are not listed as cards
      cards[section] = getTopLevelPages(this.model.toc, section).map((page) => {
        return {
          image: page.pageAttributes.previewImage,
          title: getPageTitle(page),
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
