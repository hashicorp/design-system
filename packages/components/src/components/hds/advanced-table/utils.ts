/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { buildWaiter } from '@ember/test-waiters';

export const BORDER_WIDTH = 1;

export const TABLE_HEIGHT_PROPERTY = '--hds-var-advanced-table-height';

export function setTableHeightProperty(
  element: HTMLElement,
  height: number = element.offsetHeight
): number {
  element.style.setProperty(TABLE_HEIGHT_PROPERTY, `${height}px`);
  return height;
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
