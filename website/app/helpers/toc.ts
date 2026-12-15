/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import type RouterService from '@ember/routing/router-service';
import type { RouteInfoWithAttributes } from '@ember/routing/router-service';

// These types describe the `toc.json` file generated at build time by `lib/markdown/table-of-contents.js`
// (see the `flatPageList` items and the `toc` object).
export interface TocPage {
  pageURL: string;
  pageName?: string;
  pageParents: string[];
  pageAttributes?: {
    title?: string;
    caption?: string;
    status?: string;
    previewImage?: string;
    navigation?: {
      hidden?: boolean;
      label?: string;
    };
  };
}

export interface Toc {
  flat: TocPage[];
}

const isVisible = (page: TocPage): boolean =>
  !page.pageAttributes?.navigation?.hidden;

// the TOC is the model of the `application` route (parent of the `show` route)
export const getTocFromRouter = (router: RouterService): Toc | undefined => {
  const parent = router.currentRoute?.parent as
    | RouteInfoWithAttributes
    | null
    | undefined;
  const attributes = parent?.attributes as { toc?: Toc } | undefined;

  return attributes?.toc;
};

// the visible pages nested directly under a page (eg. `tooling/ai-skills` => `tooling/ai-skills/helios-to-carbon`)
export const getChildPages = (
  toc: Toc | undefined,
  parentPageURL: string,
): TocPage[] => {
  if (!toc) {
    return [];
  }

  return toc.flat.filter(
    (page) => page.pageParents.join('/') === parentPageURL && isVisible(page),
  );
};

// the visible pages of a section, excluding the ones nested under another page
export const getTopLevelPages = (toc: Toc, section: string): TocPage[] => {
  const pageURLs = new Set(toc.flat.map((page) => page.pageURL));

  return toc.flat.filter(
    (page) =>
      page.pageParents[0] === section &&
      !pageURLs.has(page.pageParents.join('/')) &&
      isVisible(page),
  );
};

export const getPageTitle = (page: TocPage): string | undefined =>
  page.pageAttributes?.navigation?.label || page.pageAttributes?.title;
