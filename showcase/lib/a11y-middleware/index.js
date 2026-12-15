/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

'use strict';

const { a11yMiddleware } = require('ember-a11y-testing/middleware');

module.exports = {
  name: require('./package').name,

  isDevelopingAddon() {
    return true;
  },

  testemMiddleware(app) {
    a11yMiddleware(app, { root: this.project.root });
  },
};
