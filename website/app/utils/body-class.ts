/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { registerDestructor } from '@ember/destroyable';
import type RouteInfo from '@ember/routing/route-info';
import type Transition from '@ember/routing/transition';

export interface SimpleBodyElement {
  classList?: DOMTokenList;
  getAttribute(name: string): string | null;
  setAttribute(name: string, value: string): void;
  removeAttribute?(name: string): void;
}

export interface DocumentLike {
  body?: SimpleBodyElement | null;
}

export interface RouterLike {
  on(event: 'routeDidChange', fn: (transition: Transition) => void): unknown;
  off(event: 'routeDidChange', fn: (transition: Transition) => void): unknown;
}

const registeredOwners = new WeakSet<object>();

export function getRouteBodyClasses(
  routeInfo: RouteInfo | null | undefined,
): string[] {
  const classes = new Set<string>();
  let current: RouteInfo | null | undefined = routeInfo;

  while (current !== null && current !== undefined) {
    const parts = current.name.split('.').filter((part) => part.length > 0);
    const prefix: string[] = [];

    for (const part of parts) {
      classes.add(part);
      prefix.push(part);
      classes.add(prefix.join('-'));
    }

    current = current.parent;
  }

  return [...classes];
}

export function updateBodyClasses(
  body: SimpleBodyElement,
  previousClasses: ReadonlyArray<string>,
  nextClasses: ReadonlyArray<string>,
): void {
  if (body.classList !== undefined) {
    const nextSet = new Set(nextClasses);
    const previousSet = new Set(previousClasses);

    for (const className of previousClasses) {
      if (!nextSet.has(className)) {
        body.classList.remove(className);
      }
    }

    for (const className of nextClasses) {
      if (!previousSet.has(className)) {
        body.classList.add(className);
      }
    }
    return;
  }

  const existing = (body.getAttribute('class') ?? '')
    .split(/\s+/)
    .filter((token) => token.length > 0);
  const previousSet = new Set(previousClasses);
  const retained = existing.filter((token) => !previousSet.has(token));
  const merged = [...new Set([...retained, ...nextClasses])];

  if (merged.length > 0) {
    body.setAttribute('class', merged.join(' '));
  } else if (body.removeAttribute !== undefined) {
    body.removeAttribute('class');
  }
}

export function setupBodyClass(
  destroyable: object,
  router: RouterLike | undefined,
  documentService: DocumentLike | undefined,
): void {
  if (
    router === undefined ||
    documentService === undefined ||
    registeredOwners.has(destroyable)
  ) {
    return;
  }

  registeredOwners.add(destroyable);
  let appliedClasses: string[] = [];

  const onRouteDidChange = (transition: Transition): void => {
    const body = documentService.body;
    if (body === undefined || body === null) {
      return;
    }

    const nextClasses = getRouteBodyClasses(transition.to);
    updateBodyClasses(body, appliedClasses, nextClasses);
    appliedClasses = nextClasses;
  };

  router.on('routeDidChange', onRouteDidChange);

  registerDestructor(destroyable, () => {
    registeredOwners.delete(destroyable);
    router.off('routeDidChange', onRouteDidChange);
    const body = documentService.body;
    // preserve ssr body classes during fastboot teardown where SimpleDOM has no classList
    if (
      body !== undefined &&
      body !== null &&
      body.classList !== undefined &&
      appliedClasses.length > 0
    ) {
      updateBodyClasses(body, appliedClasses, []);
      appliedClasses = [];
    }
  });
}
