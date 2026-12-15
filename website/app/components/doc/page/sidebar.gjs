/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { restartableTask, timeout } from 'ember-concurrency';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { LinkTo } from '@ember/routing';
import { or } from 'ember-truth-helpers';

import DocFormFilter from 'website/components/doc/form/filter';
import DocTableOfContents from 'website/components/doc/table-of-contents';

const DEBOUNCE_MS = 250;

// we want to limit the content of the sidebar navigation to only the links related to the current "section".
// notice: super hacky way to do it, but... it works™ !
const getTocSectionsBundle = (section) => {
  const ABOUT = ['about', 'whats-new', 'getting-started', 'carbonization'];
  const FOUNDATIONS = ['foundations', 'icons'];
  const COMPONENTS = [
    'components',
    'layouts',
    'theming',
    'overrides',
    'utilities',
  ];
  const CONTENT = ['content'];
  const PATTERNS = ['patterns'];
  const TOOLING = ['tooling'];
  // this will be removed later
  const TESTING = ['testing'];

  if (ABOUT.includes(section)) {
    return ABOUT;
  } else if (FOUNDATIONS.includes(section)) {
    return FOUNDATIONS;
  } else if (COMPONENTS.includes(section)) {
    return COMPONENTS;
  } else if (PATTERNS.includes(section)) {
    return PATTERNS;
  } else if (CONTENT.includes(section)) {
    return CONTENT;
  } else if (TOOLING.includes(section)) {
    return TOOLING;
  } else if (TESTING.includes(section)) {
    return TESTING;
  } else {
    // eg. the website "root" index page
    return [];
  }
};

// the properties of a TOC page, any other key is a page nested under it
const TOC_PAGE_KEYS = [
  'filePath',
  'pageURL',
  'pageName',
  'pageParents',
  'pageAttributes',
];

const getChildPages = (page) => {
  const childPages = {};
  Object.keys(page).forEach((key) => {
    if (!TOC_PAGE_KEYS.includes(key) && page[key]?.pageURL) {
      childPages[key] = page[key];
    }
  });
  return childPages;
};

const isFilterMatch = (item, filterQuery) => {
  const fq = filterQuery.toLowerCase();
  const labelMatch =
    item.pageAttributes.navigation.label &&
    item.pageAttributes.navigation.label.toLowerCase().includes(fq);
  const titleMatch =
    item.pageAttributes.title &&
    item.pageAttributes.title.toLowerCase().includes(fq);
  const keywordsMatch =
    item.pageAttributes.navigation.keywords &&
    item.pageAttributes.navigation.keywords.some((k) =>
      k.toLowerCase().includes(fq),
    );
  return labelMatch || titleMatch || keywordsMatch;
};

const getSidebarStructuredTree = (subTree, filterQuery, currentURL) => {
  let sidebarStructuredTree = {};
  const isFiltered = filterQuery !== '';
  Object.keys(subTree).forEach((key) => {
    const item = subTree[key];
    if (item.pageURL) {
      // a hidden page is hidden together with all its nested pages, even the ones that are not hidden
      if (!item.pageAttributes?.navigation?.hidden) {
        const isMatch = !isFiltered || isFilterMatch(item, filterQuery);
        // a page with nested pages is shown as a link, with the nested pages under it
        // if the parent matches the filter we show all its children, otherwise only the ones that match
        const childPages = getChildPages(item);
        const children =
          Object.keys(childPages).length > 0
            ? getSidebarStructuredTree(
                childPages,
                isMatch ? '' : filterQuery,
                currentURL,
              )
            : {};
        if (Object.keys(children).length > 0) {
          sidebarStructuredTree[key] = {
            pageURL: item.pageURL,
            pageAttributes: item.pageAttributes,
            children,
            // the children are visible only if the parent or one of them is the current page
            isOpen:
              isFiltered ||
              currentURL === item.pageURL ||
              currentURL?.startsWith(`${item.pageURL}/`),
          };
        } else if (isMatch) {
          sidebarStructuredTree[key] = item;
        }
      }
    } else {
      const subSubTree = getSidebarStructuredTree(
        item,
        filterQuery,
        currentURL,
      );
      if (Object.keys(subSubTree).length > 0) {
        sidebarStructuredTree[key] = {
          children: subSubTree,
          isOpen: isActiveTree(subSubTree, currentURL) || isFiltered,
        };
      }
    }
  });
  return sidebarStructuredTree;
};

const isActiveTree = (subTree, currentURL) => {
  return Object.values(subTree).some(
    (item) =>
      (item.pageURL && item.pageURL === currentURL) ||
      (item.children && isActiveTree(item.children, currentURL)),
  );
};

export default class DocPageSidebarComponent extends Component {
  @service router;

  @tracked filterQuery = '';

  constructor() {
    super(...arguments);

    // used to detect changes in top-route navigation
    this._currentTopRoute = this.args.currentTopRoute;
    this.router.on('routeDidChange', this.onRouteDidChange);
  }

  get isFiltered() {
    return this.filterQuery !== '';
  }

  get hasTableOfContents() {
    return (
      this.structuredPageTree && Object.keys(this.structuredPageTree).length > 0
    );
  }

  get structuredPageTree() {
    const { currentPath, currentRoute } = this.args;

    let currentSection;
    if (currentRoute.localName === 'show') {
      // eg. "foundations/tokens/"
      currentSection = currentRoute.params.path.split('/')[0];
    } else if (currentPath) {
      // eg. "foundations/"
      currentSection = currentPath;
    }

    const subSectionTree = {};
    getTocSectionsBundle(currentSection).forEach((section) => {
      const sectionTocTree = this.args.toc.tree[section];
      // the section may exist (eg. because it has an index page) but be without children,
      // so we need to check if it has an entry in the TOC file
      if (sectionTocTree) {
        // the `getSidebarStructuredTree` function changes shape to the tree to
        // adapt it to the sidebar implementation needs (eg adding a `isOpen` to the groups)
        // and filter the items if a non-empty `filterQuery` parameter is provided
        const sidebarSubTree = getSidebarStructuredTree(
          sectionTocTree,
          this.filterQuery,
          currentRoute.params.path,
        );

        // this check avoids that we show in the sidebar empty "containers" (eg. when filtered)
        if (Object.keys(sidebarSubTree).length > 0) {
          subSectionTree[section] = sidebarSubTree;
        }
      }
    });

    // if there are no sections with non-empty subtrees, we return false
    // so the template will not show at all the "table of contents" block
    return Object.keys(subSectionTree).length > 0 ? subSectionTree : false;
  }

  filterPageTree = restartableTask(async (filterQuery) => {
    await timeout(DEBOUNCE_MS);

    this.filterQuery = filterQuery.trim();
  });

  onRouteDidChange = () => {
    if (this._currentTopRoute !== this.args.currentTopRoute) {
      this.filterQuery = '';
    }
    this._currentTopRoute = this.args.currentTopRoute;
  };

  <template>
    <aside class="doc-page-sidebar" ...attributes>
      <div class="doc-page-sidebar__inner-wrapper">
        <nav
          class="doc-page-sidebar__top-routes"
          aria-label="primary page navigation"
        >
          <ul class="doc-table-of-contents">
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <div class="doc-table-of-contents__heading">Main categories</div>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="about"
              >About</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="foundations"
              >Foundations</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="content"
              >Content</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="components"
              >Components</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="patterns"
              >Patterns</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="tooling"
              >Tooling</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <LinkTo
                class="doc-table-of-contents__link"
                @route="show"
                @model="about/support"
              >Support</LinkTo>
            </li>
            <li
              class="doc-table-of-contents__item doc-table-of-contents__item--depth-2"
            >
              <a
                class="doc-table-of-contents__link"
                href="https://github.com/hashicorp/design-system"
                target="_blank"
                rel="noopener noreferrer"
              >GitHub</a>
            </li>
          </ul>
        </nav>
        {{#if (or this.structuredPageTree this.isFiltered)}}
          <div class="doc-page-sidebar__filter">
            <DocFormFilter
              @isCompact={{true}}
              @filterQuery={{this.filterQuery}}
              @placeholder="Filter sidebar"
              autocomplete="off"
              autocorrect="off"
              autocapitalize="none"
              spellcheck="false"
              @onInput={{this.filterPageTree}}
            />
          </div>
          <nav
            class="doc-page-sidebar__table-of-contents"
            aria-label="secondary page navigation"
          >
            {{#if this.hasTableOfContents}}
              <DocTableOfContents
                @structuredPageTree={{this.structuredPageTree}}
                @depth={{1}}
              />
            {{else}}
              <p class="doc-text-body-small">No results found</p>
            {{/if}}
          </nav>
        {{/if}}
      </div>
    </aside>
  </template>
}
