/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import { TrackedMap } from 'tracked-built-ins';
import { hash } from '@ember/helper';
import {
  isPixelSize,
  measureColumnWidth,
  parsePixel,
  pixelToNumber,
} from '../utils.ts';

import type {
  HdsAdvancedTableNormalizedColumn,
  HdsAdvancedTablePixelString,
} from '../types.ts';
import type { ModifierLike } from '@glint/template';

export const DEFAULT_WIDTH = '1fr'; // default to '1fr' to allow flexible width
export const DEFAULT_MIN_WIDTH = '150px';
export const SUBPIXEL_TOLERANCE = 0.5;
// layout is measured in whole pixels (`offsetWidth`, `scrollWidth`)
const MEASUREMENT_TOLERANCE = 1;
// Chromium and WebKit lay out in 1/64px units, but serialize computed sizes
// with fewer digits, so measured track sizes are snapped back onto that grid
const LAYOUT_UNITS_PER_PX = 64;

const snapToLayoutUnit = (px: number): number =>
  Math.round(px * LAYOUT_UNITS_PER_PX) / LAYOUT_UNITS_PER_PX;

type HdsAdvancedTableColumnWidth = HdsAdvancedTableNormalizedColumn['width'];

export interface HdsAdvancedTableSyncWidthValuesSignature {
  Element: HTMLDivElement;
}

interface HdsAdvancedTableColumnManagerWidthSignature {
  Args: {
    columns: HdsAdvancedTableNormalizedColumn[];
    orderedColumns: HdsAdvancedTableNormalizedColumn[];
    thElements: TrackedMap<string, HTMLDivElement>;
    isSelectable?: boolean;
    getColumnByKey: (
      key: string
    ) => HdsAdvancedTableNormalizedColumn | undefined;
  };
  Blocks: {
    default: [
      {
        gridTemplateColumns: string;
        syncWidthValues: ModifierLike<HdsAdvancedTableSyncWidthValuesSignature>;
        beginColumnResize: () => void;
        resizeColumnByDelta: (
          columnKey: HdsAdvancedTableNormalizedColumn['key'],
          deltaPx: number
        ) => number;
        commitColumnWidths: () => void;
        getAppliedWidth: (
          columnKey: HdsAdvancedTableNormalizedColumn['key']
        ) => HdsAdvancedTableNormalizedColumn['width'];
        getRenderedWidth: (
          columnKey: HdsAdvancedTableNormalizedColumn['key']
        ) => HdsAdvancedTablePixelString | undefined;
        getSiblingColumnKeys: (
          columnKey: HdsAdvancedTableNormalizedColumn['key'] | null
        ) => {
          previous?: HdsAdvancedTableNormalizedColumn['key'];
          next?: HdsAdvancedTableNormalizedColumn['key'];
        };
        resetTransientColumnWidths: () => void;
        restoreColumnWidth: (
          columnKey: HdsAdvancedTableNormalizedColumn['key']
        ) => void;
      },
    ];
  };
}

export default class HdsAdvancedTableColumnManagerWidth extends Component<HdsAdvancedTableColumnManagerWidthSignature> {
  private _columnWidths = new TrackedMap<string, HdsAdvancedTableColumnWidth>();
  private _originalColumnWidths = new TrackedMap<
    string,
    HdsAdvancedTableColumnWidth
  >();
  private _transientColumnWidths = new TrackedMap<
    string,
    HdsAdvancedTablePixelString
  >();
  private _resizeStartWidths = new TrackedMap<string, number>();
  private _resizedColumnFloors = new TrackedMap<string, number>();

  syncWidthValues = modifier<HdsAdvancedTableSyncWidthValuesSignature>(() => {
    const { columns } = this.args;

    for (const column of columns) {
      this._columnWidths.set(column.key, column.width ?? DEFAULT_WIDTH);
      this._originalColumnWidths.set(column.key, column.width ?? DEFAULT_WIDTH);
      this._resizedColumnFloors.delete(column.key);
    }
  });

  // the grid lays out its tracks in this order, which can differ from the
  // stored column order until it syncs (or for tables that can't reorder)
  private get _renderedColumnKeys(): string[] {
    return this.args.orderedColumns.map((column) => column.key);
  }

  get gridTemplateColumns(): string {
    const { isSelectable, orderedColumns } = this.args;

    let style = isSelectable ? 'min-content ' : '';

    for (const col of orderedColumns) {
      style += ` ${this._getGridTrack(col)}`;
    }

    return style;
  }

  // a plain `fr` track can't shrink below its content, so a resized column
  // would snap back on release; resized columns get an explicit floor instead
  private _getGridTrack(
    column: HdsAdvancedTableNormalizedColumn
  ): HdsAdvancedTableColumnWidth {
    const width = this.getAppliedWidth(column.key);
    const floor = this._resizedColumnFloors.get(column.key);

    if (width === undefined || isPixelSize(width) || floor === undefined) {
      return width;
    }

    return `minmax(${floor}px, ${width})`;
  }

  getAppliedWidth = (
    columnKey: HdsAdvancedTableNormalizedColumn['key']
  ): HdsAdvancedTableNormalizedColumn['width'] => {
    const width = this._columnWidths.get(columnKey);
    const transientWidth = this._transientColumnWidths.get(columnKey);

    return (
      transientWidth ??
      width ??
      `${this.args.thElements.get(columnKey)?.offsetWidth ?? 0}px`
    );
  };

  getSiblingColumnKeys = (
    columnKey: HdsAdvancedTableNormalizedColumn['key'] | null
  ): {
    previous?: HdsAdvancedTableNormalizedColumn['key'];
    next?: HdsAdvancedTableNormalizedColumn['key'];
  } => {
    if (columnKey === null) {
      return {};
    }

    const keys = this._renderedColumnKeys;
    const columnIndex = keys.indexOf(columnKey);

    if (columnIndex === -1) {
      return {};
    }

    return {
      previous: columnIndex === 0 ? undefined : keys[columnIndex - 1],
      next: columnIndex === keys.length - 1 ? undefined : keys[columnIndex + 1],
    };
  };

  private _getPxWidth(key: string): number {
    const width = this._columnWidths.get(key);

    if (width !== undefined && isPixelSize(width)) {
      return pixelToNumber(width as `${number}px`);
    } else {
      return this.args.thElements.get(key)?.offsetWidth ?? 0;
    }
  }

  private _colMinPx(
    column: HdsAdvancedTableNormalizedColumn | undefined
  ): number {
    const minWidth = column?.minWidth ?? DEFAULT_MIN_WIDTH;

    return isPixelSize(minWidth) ? pixelToNumber(minWidth) : 0;
  }

  private _colMaxPx(
    column: HdsAdvancedTableNormalizedColumn | undefined
  ): number {
    const maxWidth = column?.maxWidth;

    return maxWidth !== undefined && isPixelSize(maxWidth)
      ? pixelToNumber(maxWidth)
      : Infinity;
  }

  beginColumnResize = (): void => {
    this._resizeStartWidths.clear();

    const trackWidths = this._measureTrackWidths();

    for (const key of this._renderedColumnKeys) {
      const pixelWidth = trackWidths.get(key) ?? this._getPxWidth(key);

      this._resizeStartWidths.set(key, pixelWidth);
      this._transientColumnWidths.set(key, `${pixelWidth}px`);
    }
  };

  // `offsetWidth` rounds to whole pixels, so freezing flexible tracks at it
  // would shift every column when a resize starts and again when it ends;
  // resolved track sizes are exact and unaffected by transforms
  private _measureTrackWidths(): Map<string, number> {
    const grid = this._getGridElement();
    const columnKeys = this._renderedColumnKeys;

    if (grid === undefined) {
      return new Map();
    }

    const tracks = window
      .getComputedStyle(grid)
      .gridTemplateColumns.split(' ')
      .map((track) => parsePixel(track));
    // a selectable table has an extra leading track for the checkboxes
    const columnTracks = tracks.slice(tracks.length - columnKeys.length);

    if (columnTracks.length !== columnKeys.length) {
      return new Map();
    }

    return new Map(
      columnKeys.flatMap((key, index) => {
        const width = columnTracks[index];

        return width === undefined
          ? []
          : [[key, snapToLayoutUnit(width)] as const];
      })
    );
  }

  // headers of removed columns stay registered (unregistering them on teardown
  // would update tracked state mid-render), so skip detached ones
  private _getRenderedThElement(): HTMLDivElement | undefined {
    return [...this.args.thElements.values()].find(
      (thElement) => thElement.isConnected
    );
  }

  private _getGridElement(): HTMLElement | undefined {
    const grid = this._getRenderedThElement()?.closest('.hds-advanced-table');

    return grid instanceof HTMLElement ? grid : undefined;
  }

  private _distributeWidthChange(keys: string[], amount: number): void {
    let remaining = amount;

    for (const key of keys) {
      const start = this._resizeStartWidths.get(key) ?? 0;
      const column = this.args.getColumnByKey(key);
      let applied = 0;

      if (remaining > 0) {
        applied = Math.min(
          remaining,
          Math.max(0, this._colMaxPx(column) - start)
        );
      } else if (remaining < 0) {
        applied = -Math.min(
          -remaining,
          Math.max(0, start - this._colMinPx(column))
        );
      }

      this._transientColumnWidths.set(key, `${start + applied}px`);
      remaining -= applied;
    }
  }

  private _distributableCapacity(keys: string[], grow: boolean): number {
    return keys.reduce((sum, key) => {
      const start = this._resizeStartWidths.get(key) ?? 0;
      const column = this.args.getColumnByKey(key);

      return (
        sum +
        (grow
          ? Math.max(0, this._colMaxPx(column) - start)
          : Math.max(0, start - this._colMinPx(column)))
      );
    }, 0);
  }

  resizeColumnByDelta = (
    columnKey: HdsAdvancedTableNormalizedColumn['key'],
    deltaPx: number
  ): number => {
    const order = this._renderedColumnKeys;
    const index = order.indexOf(columnKey);

    if (index === -1) {
      return 0;
    }

    const draggedKeys = [columnKey];
    // nearest-to-boundary first, so the cascade grows outward
    const rightKeys = order.slice(index + 1);

    let actualDelta: number;

    if (deltaPx > 0) {
      const capacity = Math.min(
        this._distributableCapacity(draggedKeys, true),
        this._distributableCapacity(rightKeys, false)
      );

      actualDelta = Math.max(0, Math.min(deltaPx, capacity));
    } else if (deltaPx < 0) {
      const capacity = Math.min(
        this._distributableCapacity(draggedKeys, false),
        this._distributableCapacity(rightKeys, true)
      );

      actualDelta = Math.min(0, -Math.min(-deltaPx, capacity));
    } else {
      actualDelta = 0;
    }

    this._distributeWidthChange(draggedKeys, actualDelta);
    this._distributeWidthChange(rightKeys, -actualDelta);

    return actualDelta;
  };

  commitColumnWidths = (): void => {
    const entries = this.args.columns.map((column) => {
      const startPixelWidth = this._resizeStartWidths.get(column.key);
      const transientWidth = this._transientColumnWidths.get(column.key);
      const pixelWidth =
        transientWidth !== undefined
          ? pixelToNumber(transientWidth)
          : this._getPxWidth(column.key);

      return {
        column,
        pixelWidth,
        isMeasured: startPixelWidth !== undefined,
        isFlexible:
          this._parseFrMultiplier(
            this._columnWidths.get(column.key) ?? DEFAULT_WIDTH
          ) !== undefined,
        hasMoved:
          startPixelWidth !== undefined &&
          Math.abs(pixelWidth - startPixelWidth) > SUBPIXEL_TOLERANCE,
      };
    });

    if (!entries.some((entry) => entry.hasMoved)) {
      return;
    }

    const isOverflowing = this._isTableOverflowing();
    // when only fixed columns moved, the space left for `fr` tracks is
    // unchanged, so the flexible columns keep their weights (and proportions)
    const hasFlexibleColumnMoved = entries.some(
      (entry) => entry.hasMoved && entry.isFlexible
    );
    const flexibleEntries = entries.filter(
      (entry) => entry.isFlexible && entry.isMeasured
    );
    const weightScale = this._getWeightScale(
      flexibleEntries.reduce((sum, entry) => sum + entry.pixelWidth, 0),
      this._measureFreeTrackSpace()
    );

    for (const {
      column,
      pixelWidth,
      isMeasured,
      isFlexible,
      hasMoved,
    } of entries) {
      // weights on a pixel scale resolve to the committed widths exactly; when
      // a column is held at its floor, the weights left over must still sum to
      // at least 1, or the grid leaves part of the free space empty
      if (isFlexible && isMeasured && hasFlexibleColumnMoved) {
        this._columnWidths.set(column.key, `${pixelWidth * weightScale}fr`);
      }

      if (!hasMoved) {
        continue;
      }

      if (isFlexible) {
        const committedPx = Math.floor(pixelWidth);

        // an overflowing table leaves no free space for `fr` tracks, so they
        // render at their floor; otherwise a column that started below its
        // minimum keeps its resized width
        this._resizedColumnFloors.set(
          column.key,
          isOverflowing
            ? committedPx
            : Math.min(this._colMinPx(column), committedPx)
        );
      } else {
        // rounding to whole pixels would take the difference out of the
        // flexible columns' share and push them below their floors
        this._columnWidths.set(column.key, `${pixelWidth}px`);
      }
    }
  };

  // a resize moves width between columns without changing the total, so the
  // table overflows after the commit exactly when it did before; the header
  // spans every track, unlike `scrollWidth`, which also counts cell content
  // spilling past the last column
  private _isTableOverflowing(): boolean {
    const scroller = this._getGridElement();
    const thead = this._getRenderedThElement()?.closest(
      '.hds-advanced-table__thead'
    );

    if (scroller === undefined || !(thead instanceof HTMLElement)) {
      return false;
    }

    return thead.offsetWidth - scroller.clientWidth > MEASUREMENT_TOLERANCE;
  }

  resetTransientColumnWidths = (): void => {
    this._transientColumnWidths.clear();
  };

  restoreColumnWidth = (
    columnKey: HdsAdvancedTableNormalizedColumn['key']
  ): void => {
    const originalWidth = this._getOriginalWidth(columnKey);
    const originalWeight = this._parseFrMultiplier(originalWidth);

    this._transientColumnWidths.delete(columnKey);
    this._resizedColumnFloors.delete(columnKey);

    if (originalWeight === undefined) {
      this._columnWidths.set(columnKey, originalWidth);
      return;
    }

    const flexibleKeys = this._renderedColumnKeys.filter(
      (key) =>
        this._parseFrMultiplier(this._getOriginalWidth(key)) !== undefined
    );

    if (!flexibleKeys.some((key) => this._resizedColumnFloors.has(key))) {
      for (const key of flexibleKeys) {
        this._columnWidths.set(key, this._getOriginalWidth(key));
      }
      return;
    }

    const trackWidths = this._measureTrackWidths();
    const currentWidthOf = (key: string): number =>
      trackWidths.get(key) ?? this._getPxWidth(key);
    const sumWidths = (widths: Iterable<number>): number =>
      [...widths].reduce((sum, width) => sum + width, 0);
    const freeSpace = this._measureFreeTrackSpace();
    const flexibleSpace =
      sumWidths(flexibleKeys.map(currentWidthOf)) + freeSpace;
    const originalSum = this._sumOriginalWeights(flexibleKeys);

    if (flexibleSpace <= 0 || originalSum <= 0) {
      this._columnWidths.set(columnKey, originalWidth);
      return;
    }

    // the column gets back its original share of the flexible space; in a
    // partially filled table the other columns keep their widths, otherwise
    // they share the rest
    const targetPx =
      (flexibleSpace * originalWeight) / Math.max(1, originalSum);
    const otherKeys = flexibleKeys.filter((key) => key !== columnKey);
    const otherCurrentWidths = new Map(
      otherKeys.map((key) => [key, currentWidthOf(key)])
    );
    const otherWidths =
      freeSpace > 0 &&
      targetPx + sumWidths(otherCurrentWidths.values()) <= flexibleSpace
        ? otherCurrentWidths
        : this._distributeFlexibleSpace(otherKeys, flexibleSpace - targetPx);
    const usedSpace = targetPx + sumWidths(otherWidths.values());
    const weightScale = this._getWeightScale(
      usedSpace,
      flexibleSpace - usedSpace
    );

    this._columnWidths.set(columnKey, `${targetPx * weightScale}fr`);

    for (const [key, px] of otherWidths) {
      this._columnWidths.set(key, `${px * weightScale}fr`);
    }
  };

  private _getOriginalWidth(key: string): string {
    return this._originalColumnWidths.get(key) ?? DEFAULT_WIDTH;
  }

  private _sumOriginalWeights(keys: string[]): number {
    return keys.reduce(
      (sum, key) =>
        sum + (this._parseFrMultiplier(this._getOriginalWidth(key)) ?? 0),
      0
    );
  }

  // space the grid leaves unused, which happens when its `fr` weights sum
  // below 1
  private _measureFreeTrackSpace(): number {
    const grid = this._getGridElement();

    if (grid === undefined) {
      return 0;
    }

    const tracksPx = window
      .getComputedStyle(grid)
      .gridTemplateColumns.split(' ')
      .reduce((sum, track) => sum + (parsePixel(track) ?? 0), 0);
    const freeSpace = grid.clientWidth - tracksPx;

    return freeSpace > MEASUREMENT_TOLERANCE ? freeSpace : 0;
  }

  // a partially filled table gives each `fr` track its weight times the space
  // left for flexible columns, so weights there are fractions of that space
  private _getWeightScale(flexiblePx: number, freeSpace: number): number {
    return freeSpace > MEASUREMENT_TOLERANCE && flexiblePx > 0
      ? 1 / (flexiblePx + freeSpace)
      : 1;
  }

  // sizes tracks the way the grid sizes `fr` tracks: a track whose share falls
  // below its floor is held there, and the others share what's left
  private _distributeFlexibleSpace(
    keys: string[],
    space: number,
    heldKeys: ReadonlySet<string> = new Set()
  ): Map<string, number> {
    const floorOf = (key: string): number =>
      this._resizedColumnFloors.get(key) ?? 0;
    const weightOf = (key: string): number =>
      this._parseFrMultiplier(this._columnWidths.get(key) ?? DEFAULT_WIDTH) ??
      0;

    const freeKeys = keys.filter((key) => !heldKeys.has(key));
    const heldSpace = [...heldKeys].reduce((sum, key) => sum + floorOf(key), 0);
    const freeWeight = freeKeys.reduce((sum, key) => sum + weightOf(key), 0);
    const pxPerWeight =
      freeWeight > 0 ? Math.max(0, space - heldSpace) / freeWeight : 0;
    const newlyHeldKeys = freeKeys.filter(
      (key) => weightOf(key) * pxPerWeight < floorOf(key)
    );

    if (newlyHeldKeys.length > 0) {
      return this._distributeFlexibleSpace(
        keys,
        space,
        new Set([...heldKeys, ...newlyHeldKeys])
      );
    }

    return new Map(
      keys.map((key) => [
        key,
        heldKeys.has(key) ? floorOf(key) : weightOf(key) * pxPerWeight,
      ])
    );
  }

  getRenderedWidth = (
    columnKey: HdsAdvancedTableNormalizedColumn['key']
  ): HdsAdvancedTablePixelString | undefined => {
    return measureColumnWidth(this.args.thElements.get(columnKey));
  };

  private _parseFrMultiplier(value: string): number | undefined {
    const match = /^(-?\d+(?:\.\d+)?)fr$/.exec(value);

    return match ? Number(match[1]) : undefined;
  }

  <template>
    {{yield
      (hash
        gridTemplateColumns=this.gridTemplateColumns
        syncWidthValues=this.syncWidthValues
        beginColumnResize=this.beginColumnResize
        resizeColumnByDelta=this.resizeColumnByDelta
        commitColumnWidths=this.commitColumnWidths
        getAppliedWidth=this.getAppliedWidth
        getSiblingColumnKeys=this.getSiblingColumnKeys
        getRenderedWidth=this.getRenderedWidth
        restoreColumnWidth=this.restoreColumnWidth
        resetTransientColumnWidths=this.resetTransientColumnWidths
      )
    }}
  </template>
}
