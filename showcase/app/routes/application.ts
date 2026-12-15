/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { getOwner } from '@ember/owner';
import Route from '@ember/routing/route';
import type RouterService from '@ember/routing/router-service';
import { service } from '@ember/service';
import type IntlService from 'ember-intl/services/intl';
import type ShwThemingService from 'showcase/services/shw-theming';
import { setupBodyClass, type DocumentLike } from 'showcase/utils/body-class';

export default class ApplicationRoute extends Route {
  @service declare readonly intl: IntlService;
  @service declare readonly router: RouterService;
  @service declare readonly shwTheming: ShwThemingService;

  beforeModel(): void {
    this.intl.setLocale(['en-us']);
    this.shwTheming.initialize();
    setupBodyClass(
      this,
      this.router,
      getOwner(this)?.lookup('service:-document') as DocumentLike | undefined,
    );
  }
}
