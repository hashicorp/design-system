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

export default class AiSkills extends Component {
  @service router;

  get skills() {
    return getChildPages(getTocFromRouter(this.router), 'tooling/ai-skills')
      .map((page) => ({
        title: getPageTitle(page),
        caption: page.pageAttributes?.caption,
        pageUrl: page.pageURL,
        // TODO: Handle versioning for the download URL
        // the zip files follow the `<skill-name>-skill-v1.zip` naming convention
        downloadUrl: `/assets/tooling/ai-skills/${page.pageName}-skill-v1.zip`,
      }))
      .sort((a, b) => a.title.localeCompare(b.title));
  }
}
