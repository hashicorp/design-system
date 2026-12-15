/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

const isVisible = (page) => !page.pageAttributes?.navigation?.hidden;

// the TOC is the model of the `application` route (parent of the `show` route)
export const getTocFromRouter = (router) =>
  router.currentRoute?.parent?.attributes?.toc;

// the visible pages nested directly under a page (eg. `tooling/ai-skills` => `tooling/ai-skills/helios-to-carbon`)
export const getChildPages = (toc, parentPageURL) => {
  if (!toc) {
    return [];
  }

  return toc.flat.filter(
    (page) => page.pageParents.join('/') === parentPageURL && isVisible(page),
  );
};

// the visible pages of a section, excluding the ones nested under another page
export const getTopLevelPages = (toc, section) => {
  const pageURLs = new Set(toc.flat.map((page) => page.pageURL));

  return toc.flat.filter(
    (page) =>
      page.pageParents[0] === section &&
      !pageURLs.has(page.pageParents.join('/')) &&
      isVisible(page),
  );
};

export const getPageTitle = (page) =>
  page.pageAttributes?.navigation?.label || page.pageAttributes?.title;
