/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { registerDestructor } from '@ember/destroyable';
import type RouteInfo from '@ember/routing/route-info';
import type Transition from '@ember/routing/transition';

export interface DocumentLike {
  body?: Element | null;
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
  body: Element,
  previousClasses: ReadonlyArray<string>,
  nextClasses: ReadonlyArray<string>,
): void {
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
    if (body !== undefined && body !== null && appliedClasses.length > 0) {
      updateBodyClasses(body, appliedClasses, []);
      appliedClasses = [];
    }
  });
}
