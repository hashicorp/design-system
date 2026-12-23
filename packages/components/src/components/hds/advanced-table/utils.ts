/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { guidFor } from '@ember/object/internals';
import { buildWaiter } from '@ember/test-waiters';

export const BORDER_WIDTH = 1;

export function getRowIdentity(
  item: Record<string, unknown>,
  identityKey: string | undefined,
  indexPath: string
): string {
  if (identityKey === undefined || identityKey === '@identity') {
    return `guid:${guidFor(item)}`;
  }

  if (identityKey === '@index') {
    return `index:${indexPath}`;
  }

  let current: unknown = item;
  for (const segment of identityKey.split('.')) {
    if (
      current === null ||
      current === undefined ||
      typeof current !== 'object'
    ) {
      current = undefined;
      break;
    }
    current = (current as Record<string, unknown>)[segment];
  }

  if (
    typeof current === 'string' ||
    typeof current === 'number' ||
    typeof current === 'boolean'
  ) {
    return `${typeof current}:${String(current)}`;
  }

  return `guid:${guidFor(item)}`;
}

const waiter = buildWaiter('raf-waiter');

// a utility that wraps requestAnimationFrame and integrates with Ember's test waiters
export function requestAnimationFrameWaiter(callback: () => void) {
  const token = waiter.beginAsync();

  return requestAnimationFrame(() => {
    try {
      callback();
    } finally {
      waiter.endAsync(token);
    }
  });
}

export function measureColumnWidth(
  descendant: Element | null | undefined
): `${number}px` | undefined {
  const th = descendant?.closest('.hds-advanced-table__th');

  if (!(th instanceof HTMLElement)) {
    return undefined;
  }

  return `${th.offsetWidth}px`;
}

export function pixelToNumber(px: `${number}px`): number {
  return Number(px.replace('px', ''));
}

export function isPixelSize(value?: string): boolean {
  if (value === undefined) {
    return false;
  }

  return /^-?\d+(\.\d+)?px$/.test(value);
}

export function parsePixel(value?: string): number | undefined {
  if (value === undefined) {
    return undefined;
  }

  if (!isPixelSize(value)) {
    return undefined;
  }

  return pixelToNumber(value as `${number}px`);
}
