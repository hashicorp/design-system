/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';

import {
  getChildPages,
  getPageTitle,
  getTocFromRouter,
} from 'website/helpers/toc';

export default class DesignToolingFigmaPlugin extends Component {
  @service router;

  get tools() {
    return getChildPages(
      getTocFromRouter(this.router),
      'tooling/design-tooling-figma-plugin',
    ).map((page) => ({
      title: getPageTitle(page),
      caption: page.pageAttributes?.caption,
      pageURL: page.pageURL,
    }));
  }
}
