/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { action } from '@ember/object';
import { assert } from '@ember/debug';
import { cached, tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { service } from '@ember/service';
import { modifier } from 'ember-modifier';
import { TrackedSet } from 'tracked-built-ins';
import { fn, hash } from '@ember/helper';
import { and, eq, not, notEq } from 'ember-truth-helpers';
import style from 'ember-style-modifier';
import { on } from '@ember/modifier';
import { sortBy } from '@nullvoxpopuli/ember-composable-helpers';

import { HdsAdvancedTableThSortOrderValues } from './types.ts';
import {
  HdsAdvancedTableDensityValues,
  HdsAdvancedTableVerticalAlignmentValues,
} from './types.ts';
import { getRowIdentity, requestAnimationFrameWaiter } from './utils.ts';
import HdsFilterBar from '../filter-bar/index.gts';
import HdsApplicationState from '../application-state/index.gts';
import HdsComposite from '../composite/index.gts';
import HdsAdvancedTableColumnManager from './column-manager/index.gts';
import HdsAdvancedTableTr from './tr.gts';
import HdsAdvancedTableTh from './th.gts';
import HdsAdvancedTableBody from './body.gts';
import HdsAdvancedTableTd from './td.gts';
import hdsT from '../../../helpers/hds-t.ts';

import type Owner from '@ember/owner';
import type { ComponentLike, WithBoundArgs } from '@glint/template';
import type {
  HdsAdvancedTableColumn,
  HdsAdvancedTableDensities,
  HdsAdvancedTableHorizontalAlignment,
  HdsAdvancedTableOnSelectionChangeSignature,
  HdsAdvancedTableSelectableRow,
  HdsAdvancedTableSortingFunction,
  HdsAdvancedTableThSortOrder,
  HdsAdvancedTableVerticalAlignment,
  HdsAdvancedTableExpandState,
  HdsAdvancedTableColumnReorderCallback,
  HdsAdvancedTableColumnResizeCallback,
  HdsAdvancedTableModel,
} from './types.ts';

import type { HdsAdvancedTableThSelectableSignature } from './th-selectable.gts';
import type { HdsAdvancedTableTrSignature } from './tr.gts';
import type { HdsFilterBarSignature } from '../filter-bar/index.gts';
import type { HdsFormCheckboxBaseSignature } from '../form/checkbox/base.gts';
import type HdsIntlService from '../../../services/hds-intl.ts';

export { BORDER_WIDTH } from './utils.ts';

// a flattened signature for the yielded `Tr` component
// Replaces `WithBoundArgs` to prevent TS infinite recursion crashes
// when processing deeply nested tree-grid data models.
export interface YieldedHdsAdvancedTableTr<T> {
  Args: {
    isSelected?: boolean;
    selectionKey?: string;
    selectionAriaLabelSuffix?: string;
    selectableColumnKey?: string;
    sortBySelectedOrder?: HdsAdvancedTableThSortOrder;
    onClickSortBySelected?: HdsAdvancedTableThSelectableSignature['Args']['onClickSortBySelected'];
  };
  Blocks: HdsAdvancedTableTrSignature<T>['Blocks'];
  Element: HdsAdvancedTableTrSignature<T>['Element'];
}

export const DENSITIES: HdsAdvancedTableDensities[] = Object.values(
  HdsAdvancedTableDensityValues
);
export const DEFAULT_DENSITY = HdsAdvancedTableDensityValues.Medium;

export const VALIGNMENTS: HdsAdvancedTableVerticalAlignment[] = Object.values(
  HdsAdvancedTableVerticalAlignmentValues
);
export const DEFAULT_VALIGN = HdsAdvancedTableVerticalAlignmentValues.Top;

const DEFAULT_SCROLL_DIMENSIONS = {
  bottom: '0px',
  height: '0px',
  left: '0px',
  right: '0px',
  width: '0px',
};

const REORDER_EDGE_SCROLL_TRIGGER_PX = 48;
const REORDER_EDGE_SCROLL_STEP_PX = 16;

const getScrollIndicatorDimensions = (
  scrollWrapper: HTMLDivElement,
  theadElement: HTMLDivElement,
  hasStickyFirstColumn: boolean,
  isStickyColumnPinned: boolean
) => {
  const horizontalScrollBarHeight =
    scrollWrapper.offsetHeight - scrollWrapper.clientHeight;
  const verticalScrollBarWidth =
    scrollWrapper.offsetWidth - scrollWrapper.clientWidth;

  let leftOffset = 0;

  if (hasStickyFirstColumn) {
    const stickyColumnHeaders = theadElement.querySelectorAll(
      '.hds-advanced-table__th--is-sticky-column'
    );

    stickyColumnHeaders?.forEach((el) => {
      // querySelectorAll returns Elements, which don't have offsetWidth
      // need to use offsetWidth to account for the cell borders
      const elAsHTMLElement = el as HTMLElement;
      leftOffset += elAsHTMLElement.offsetWidth;
    });

    // offsets the left: -1px position if there are multiple sticky columns or the first column has a fixed pixel width
    if (stickyColumnHeaders.length > 1) {
      leftOffset -= 1;
    }

    // offsets the left: -1px position if the sticky column is already pinned when the scroll indicator is calculated
    if (isStickyColumnPinned) {
      leftOffset -= 1;
    }
  }

  return {
    bottom: `${horizontalScrollBarHeight}px`,
    height: `${scrollWrapper.offsetHeight - horizontalScrollBarHeight}px`,
    left: `${leftOffset}px`,
    right: `${verticalScrollBarWidth}px`,
    width: `${scrollWrapper.offsetWidth - verticalScrollBarWidth}px`,
  };
};

const getStickyColumnLeftOffset = (
  theadElement: HTMLDivElement,
  hasRowSelection: boolean,
  isStickyColumnPinned: boolean
) => {
  // if there is no select checkbox column, the sticky column is all the way to the left
  if (!hasRowSelection) return '0px';

  const selectableCell = theadElement.querySelector(
    '.hds-advanced-table__th--is-selectable'
  ) as HTMLElement;

  let leftOffset = selectableCell?.offsetWidth ?? 0;

  // if the sticky column is pinned when the offset is calculated, we need to account for the increased width of the border
  if (isStickyColumnPinned && leftOffset > 0) {
    leftOffset -= 2;
  }

  return `${leftOffset}px`;
};

export interface HdsAdvancedTableSignature<T = HdsAdvancedTableModel> {
  Args: {
    align?: HdsAdvancedTableHorizontalAlignment;
    caption?: string;
    columns: HdsAdvancedTableColumn[];
    columnOrder?: string[];
    density?: HdsAdvancedTableDensities;
    identityKey?: string;
    isSelectable?: boolean;
    isStriped?: boolean;
    model: T[];
    reorderedMessageText?: string;
    selectionAriaLabelSuffix?: string;
    sortBy?: string;
    selectableColumnKey?: string;
    sortedMessageText?: string;
    sortOrder?: HdsAdvancedTableThSortOrder;
    valign?: HdsAdvancedTableVerticalAlignment;
    hasReorderableColumns?: boolean;
    hasResizableColumns?: boolean;
    hasStickyHeader?: boolean;
    hasStickyFirstColumn?: boolean;
    childrenKey?: string;
    maxHeight?: string;
    onColumnReorder?: HdsAdvancedTableColumnReorderCallback;
    onColumnResize?: HdsAdvancedTableColumnResizeCallback;
    onSelectionChange?: (
      selection: HdsAdvancedTableOnSelectionChangeSignature
    ) => void;
    onSort?: (sortBy: string, sortOrder: HdsAdvancedTableThSortOrder) => void;
  };
  Blocks: {
    actions?: [
      {
        FilterBar?: ComponentLike<HdsFilterBarSignature>;
      },
    ];
    body?: [
      {
        Td?: WithBoundArgs<
          typeof HdsAdvancedTableTd,
          'align' | 'compositeItem' | 'isCompositeItemDisabled'
        >;
        Tr?: ComponentLike<YieldedHdsAdvancedTableTr<T>>;
        Th?: WithBoundArgs<
          typeof HdsAdvancedTableTh,
          | 'compositeItem'
          | 'isCompositeItemDisabled'
          | 'depth'
          | 'isExpandable'
          | 'isExpanded'
          | 'isStickyColumnPinned'
          | 'newLabel'
          | 'onClickToggle'
          | 'parentId'
          | 'scope'
        >;
        data: T;
        rowIndex?: number | string;
        isOpen?: HdsAdvancedTableExpandState;
      },
    ];
    emptyState?: [];
  };
  Element: HTMLDivElement;
}

export default class HdsAdvancedTable<
  T = HdsAdvancedTableModel,
> extends Component<HdsAdvancedTableSignature<T>> {
  @service declare readonly hdsIntl: HdsIntlService;

  @tracked
  private _selectAllCheckbox?: HdsFormCheckboxBaseSignature['Element'] =
    undefined;
  @tracked private _isSelectAllCheckboxSelected?: boolean = undefined;
  @tracked private _tableHeight = 0;
  private _selectableRows: HdsAdvancedTableSelectableRow[] = [];
  // a row's checkbox unregisters and registers again when its `@selectionKey` changes, so this keeps its position
  private _lastRemovedRow?: {
    checkbox: HdsFormCheckboxBaseSignature['Element'];
    index: number;
  };
  private _isBulkSelectionChange = false;
  private _captionId = 'caption-' + guidFor(this);
  private _scrollHandler!: (event: Event) => void;
  private _dragOverHandler!: (event: DragEvent) => void;
  private _resizeObserver!: ResizeObserver;
  private _theadElement!: HTMLDivElement;
  private _scrollWrapperElement!: HTMLDivElement;

  @tracked scrollIndicatorDimensions = DEFAULT_SCROLL_DIMENSIONS;
  @tracked isStickyColumnPinned = false;
  @tracked isStickyHeaderPinned = false;
  @tracked hasPinnedFirstColumn: boolean | undefined = undefined;
  @tracked reorderedMessageText = '';
  @tracked showScrollIndicatorLeft = false;
  @tracked showScrollIndicatorRight = false;
  @tracked showScrollIndicatorTop = false;
  @tracked showScrollIndicatorBottom = false;
  @tracked stickyColumnOffset = '0px';

  // sorting properties
  @tracked currentSortBy?: string;
  @tracked currentSortOrder: HdsAdvancedTableThSortOrder =
    HdsAdvancedTableThSortOrderValues.Asc;

  // row expansion properties
  expandedRowIds = new TrackedSet<string>();

  private _setUpScrollWrapper = modifier((element: HTMLDivElement) => {
    this._scrollWrapperElement = element;

    const updateHorizontalScrollIndicators = () => {
      this.showScrollIndicatorRight = element.clientWidth < element.scrollWidth;
    };

    const updateBottomScrollIndicator = () => {
      // when hasReorderableColumns is true, the reorder handles are absolutely
      // positioned with translateY(50%), which causes them to overflow the
      // header's bottom edge by half their height, inflating scrollHeight even
      // when there is no actual scrollable content. visibility:hidden means
      // getBoundingClientRect() returns zeros at mount time, so we use
      // offsetHeight / 2 instead.
      let reorderHandleOverflow = 0;
      if (this.args.hasReorderableColumns) {
        const firstHandle = this._theadElement?.querySelector(
          '.hds-advanced-table__th-reorder-handle'
        ) as HTMLElement;
        if (firstHandle) {
          reorderHandleOverflow = firstHandle.offsetHeight / 2;
        }
      }

      this.showScrollIndicatorBottom =
        element.scrollHeight - reorderHandleOverflow - element.clientHeight > 0;
    };

    this._scrollHandler = () => {
      this._updateScrollIndicators(element);
    };

    this._dragOverHandler = (event: DragEvent) => {
      if (this.args.hasReorderableColumns !== true) {
        return;
      }

      const canScrollHorizontally = element.scrollWidth > element.clientWidth;

      if (!canScrollHorizontally) {
        return;
      }

      const firstReorderDropTarget = element.querySelector(
        '.hds-advanced-table__th-reorder-drop-target'
      );

      if (firstReorderDropTarget === null) {
        return;
      }

      const stickyColumnHeaders = element.querySelectorAll(
        '.hds-advanced-table__th--is-sticky-column'
      );
      const lastStickyColumnHeader = stickyColumnHeaders[
        stickyColumnHeaders.length - 1
      ] as HTMLDivElement | undefined;

      const leftVisibleEdge =
        lastStickyColumnHeader?.getBoundingClientRect().right ??
        firstReorderDropTarget.getBoundingClientRect().left;

      const leftScrollTrigger =
        lastStickyColumnHeader !== undefined
          ? leftVisibleEdge
          : leftVisibleEdge + REORDER_EDGE_SCROLL_TRIGGER_PX;

      const { right } = element.getBoundingClientRect();
      const rightScrollTrigger = right - REORDER_EDGE_SCROLL_TRIGGER_PX;

      if (event.clientX <= leftScrollTrigger) {
        element.scrollBy({ left: -REORDER_EDGE_SCROLL_STEP_PX });
      } else if (event.clientX >= rightScrollTrigger) {
        element.scrollBy({ left: REORDER_EDGE_SCROLL_STEP_PX });
      }
    };

    element.addEventListener('scroll', this._scrollHandler);
    element.addEventListener('dragover', this._dragOverHandler);

    const updateMeasurements = () => {
      const { isSelectable = false } = this.args;

      const newTableHeight = element.offsetHeight;

      const newDimensions = getScrollIndicatorDimensions(
        element,
        this._theadElement,
        this.hasStickyFirstColumn ? true : false,
        this.isStickyColumnPinned
      );

      const setUpdatedMeasurements = () => {
        if (this.isDestroying || this.isDestroyed) {
          return;
        }

        const isSameBottom =
          this.scrollIndicatorDimensions.bottom === newDimensions.bottom;
        const isSameHeight =
          this.scrollIndicatorDimensions.height === newDimensions.height;
        const isSameLeft =
          this.scrollIndicatorDimensions.left === newDimensions.left;
        const isSameRight =
          this.scrollIndicatorDimensions.right === newDimensions.right;

        if (
          isSameBottom &&
          isSameHeight &&
          isSameLeft &&
          isSameRight &&
          this._tableHeight === newTableHeight
        ) {
          return;
        }

        this._tableHeight = newTableHeight;
        this.scrollIndicatorDimensions = newDimensions;

        if (this.hasStickyFirstColumn) {
          this.stickyColumnOffset = getStickyColumnLeftOffset(
            this._theadElement,
            isSelectable,
            this.isStickyColumnPinned
          );
        }
      };

      requestAnimationFrameWaiter(setUpdatedMeasurements);
    };

    this._resizeObserver = new ResizeObserver((entries) => {
      entries.forEach(() => {
        updateMeasurements();
        updateHorizontalScrollIndicators();
        updateBottomScrollIndicator();
      });
    });

    this._resizeObserver.observe(element);

    updateMeasurements();

    // on render check if should show right scroll indicator
    updateHorizontalScrollIndicators();

    // on render check if should show bottom scroll indicator
    updateBottomScrollIndicator();

    return () => {
      element.removeEventListener('scroll', this._scrollHandler);
      element.removeEventListener('dragover', this._dragOverHandler);
      this._resizeObserver.disconnect();
    };
  });

  private _setUpThead = modifier((element: HTMLDivElement) => {
    this._theadElement = element;
  });

  private _syncSortArgs = modifier(() => {
    const { sortBy, sortOrder } = this.args;

    if (sortBy !== undefined) {
      this.currentSortBy = sortBy;
    }

    if (sortOrder !== undefined) {
      this.currentSortOrder = sortOrder;
    }
  });

  constructor(owner: Owner, args: HdsAdvancedTableSignature<T>['Args']) {
    super(owner, args);

    const { hasStickyFirstColumn, model } = args;

    this._runAssertions();

    this._initializeExpandedRows(model);

    if (hasStickyFirstColumn) {
      this.hasPinnedFirstColumn = true;
    }
  }

  get childrenKey(): string {
    return this.args.childrenKey ?? 'children';
  }

  get hasRowsWithChildren(): boolean {
    const { model } = this.args;

    return model.some((record) => {
      const children = (record as Record<string, unknown>)[this.childrenKey] as
        | Record<string, unknown>[]
        | undefined;

      return Array.isArray(children) && children.length > 0;
    });
  }

  @cached
  get expandableRowIds(): string[] {
    const { model } = this.args;

    const ids: string[] = [];

    const collect = (items: Record<string, unknown>[], parentPath: string) => {
      items.forEach((item, index) => {
        const indexPath =
          parentPath.length > 0 ? `${parentPath}.${index}` : String(index);
        const children = item[this.childrenKey] as
          | Record<string, unknown>
          | undefined;

        if (Array.isArray(children) && children.length > 0) {
          ids.push(getRowIdentity(item, this.identityKey, indexPath));

          collect(children, indexPath);
        }
      });
    };

    collect(model as Record<string, unknown>[], '');

    return ids;
  }

  get isAllExpanded(): boolean {
    if (this.expandableRowIds.length === 0) {
      return false;
    }

    return this.expandableRowIds.every((id) => this.expandedRowIds.has(id));
  }

  get sortCriteria(): string | HdsAdvancedTableSortingFunction<unknown> {
    const { columns } = this.args;

    const currentColumn = columns.find(
      (column) => column.key === this.currentSortBy
    );

    if (
      currentColumn?.sortingFunction &&
      typeof currentColumn.sortingFunction === 'function'
    ) {
      return currentColumn.sortingFunction;
    } else {
      return `${this.currentSortBy}:${this.currentSortOrder}`;
    }
  }

  get isEmpty(): boolean {
    const { model } = this.args;

    return model.length === 0;
  }

  get identityKey(): string | undefined {
    // we have to provide a way for the consumer to pass undefined because Ember tries to interpret undefined as missing an arg and therefore falls back to the default
    if (this.args.identityKey === 'none') {
      return undefined;
    } else {
      return this.args.identityKey ?? '@identity';
    }
  }

  get hasStickyFirstColumn(): boolean | undefined {
    // The user-controlled `hasPinnedFirstColumn` variable takes precedence over the model's `hasStickyFirstColumn` property.
    if (this.hasPinnedFirstColumn !== undefined) {
      return this.hasPinnedFirstColumn;
    } else if (this.args.hasStickyFirstColumn === false) {
      return this.args.hasStickyFirstColumn;
    }

    return undefined;
  }

  get sortedMessageText(): string {
    const { sortedMessageText } = this.args;

    if (sortedMessageText !== undefined) {
      return sortedMessageText;
    }

    if (this.currentSortBy === undefined) {
      return '';
    }

    const sortOrder =
      this.currentSortOrder === HdsAdvancedTableThSortOrderValues.Asc
        ? 'ascending'
        : 'descending';

    const columnLabel =
      this.args.columns.find((column) => column.key === this.currentSortBy)
        ?.label ?? this.currentSortBy;

    const options = {
      default: `Sorted by ${columnLabel} ${sortOrder}`,
      columnLabel,
    };

    return sortOrder === 'ascending'
      ? this.hdsIntl.t(
          'hds.components.advanced-table.sorted-message.ascending',
          options
        )
      : this.hdsIntl.t(
          'hds.components.advanced-table.sorted-message.descending',
          options
        );
  }

  get isSelectable(): boolean {
    const { isSelectable = false } = this.args;

    if (this.hasRowsWithChildren) {
      assert(
        '@isSelectable must not be true if there are nested rows.',
        !isSelectable
      );
      return isSelectable;
    }

    return isSelectable;
  }

  get isStriped(): boolean {
    const { isStriped = false } = this.args;

    if (this.hasRowsWithChildren) {
      assert(
        '@isStriped must not be true if there are nested rows.',
        !isStriped
      );
      return isStriped;
    }

    return isStriped;
  }

  get density(): HdsAdvancedTableDensities {
    const { density = DEFAULT_DENSITY } = this.args;

    assert(
      `@density for "Hds::Table" must be one of the following: ${DENSITIES.join(
        ', '
      )}; received: ${density}`,
      DENSITIES.includes(density)
    );

    return density;
  }

  get hasStickyHeader(): boolean {
    if (this.args.maxHeight && this.args.hasStickyHeader !== false) {
      return true;
    } else if (this.args.hasStickyHeader && !this.args.maxHeight) {
      assert('Must set @maxHeight to use @hasStickyHeader.', false);
    }

    return false;
  }

  get valign(): HdsAdvancedTableVerticalAlignment {
    const { valign = DEFAULT_VALIGN } = this.args;

    assert(
      `@valign for "Hds::Table" must be one of the following: ${VALIGNMENTS.join(
        ', '
      )}; received: ${valign}`,
      VALIGNMENTS.includes(valign)
    );

    return valign;
  }

  get classNames(): string {
    const classes = ['hds-advanced-table'];

    if (this.isStriped) {
      classes.push('hds-advanced-table--striped');
    }

    if (this.density) {
      classes.push(`hds-advanced-table--density-${this.density}`);
    }

    if (this.valign) {
      classes.push(`hds-advanced-table--valign-${this.valign}`);
    }

    if (this.hasRowsWithChildren) {
      classes.push(`hds-advanced-table--nested`);
    }

    if (this.hasStickyFirstColumn) {
      classes.push('hds-advanced-table--has-sticky-first-column');
    }

    if (this.hasStickyFirstColumn && this.isStickyColumnPinned) {
      classes.push('hds-advanced-table--sticky-first-column-pinned');
    }

    return classes.join(' ');
  }

  get theadClassNames(): string {
    const { hasResizableColumns } = this.args;

    const classes = ['hds-advanced-table__thead'];

    if (this.hasStickyHeader) {
      classes.push('hds-advanced-table__thead--sticky');
    }

    if (this.isStickyHeaderPinned) {
      classes.push('hds-advanced-table__thead--is-pinned');
    }

    if (hasResizableColumns) {
      classes.push('hds-advanced-table__thead--has-resizable-columns');
    }

    return classes.join(' ');
  }

  // these bridge the gap between strict TS and dynamic Glimmer templates
  asRowData = (source: Record<string, unknown>): T => source as unknown as T;
  asScope = (scope: string): 'col' | 'row' => scope as 'col' | 'row';
  // flattens the row interface to fix the potentially infinite nesting of rows with children
  asTr = (comp: unknown) => comp as ComponentLike<YieldedHdsAdvancedTableTr<T>>;

  private _initializeExpandedRows(model: T[]) {
    const traverse = (items: Record<string, unknown>[], parentPath: string) => {
      items.forEach((item, index) => {
        const indexPath =
          parentPath.length > 0 ? `${parentPath}.${index}` : String(index);
        if (item['isOpen'] === true) {
          this.expandedRowIds.add(
            getRowIdentity(item, this.identityKey, indexPath)
          );
        }

        const children = item[this.childrenKey] as
          | Record<string, unknown>[]
          | undefined;

        if (Array.isArray(children) && children.length > 0) {
          traverse(children, indexPath);
        }
      });
    };

    traverse(model as Record<string, unknown>[], '');
  }

  private _runAssertions() {
    const {
      columns,
      hasReorderableColumns,
      hasResizableColumns,
      hasStickyFirstColumn,
    } = this.args;

    if (this.hasRowsWithChildren) {
      const sortableColumns = columns.filter((column) => column.isSortable);
      const sortableColumnLabels = sortableColumns.map(
        (column) => column.label
      );

      assert(
        'Cannot have reorderable columns if there are nested rows.',
        !hasReorderableColumns
      );

      assert(
        `Cannot have sortable columns if there are nested rows. Sortable columns are ${sortableColumnLabels.toString()}`,
        sortableColumns.length === 0
      );

      assert(
        'Cannot have a sticky first column if there are nested rows.',
        hasStickyFirstColumn === undefined
      );

      assert(
        `Cannot have resizable columns if there are nested rows.`,
        !hasResizableColumns
      );
    }
  }

  private _onColumnReorder: HdsAdvancedTableColumnReorderCallback = ({
    column,
    newOrder,
    insertedAt,
  }) => {
    // Guard against accessing hdsIntl service after component destruction
    if (this.isDestroying || this.isDestroyed) return;

    const { reorderedMessageText } = this.args;

    if (reorderedMessageText !== undefined) {
      this.reorderedMessageText = reorderedMessageText;
    } else {
      const newPosition = insertedAt + 1;
      const translatedReorderedMessageText = this.hdsIntl.t(
        'hds.components.advanced-table.reordered-message',
        {
          default: `Moved ${column.label} column to position ${newPosition}`,
          columnLabel: column.label,
          newPosition,
        }
      );

      this.reorderedMessageText = translatedReorderedMessageText;
    }

    this.args.onColumnReorder?.({
      column,
      newOrder,
      insertedAt,
    });
  };

  onSelectionChangeCallback(
    checkbox?: HdsFormCheckboxBaseSignature['Element'],
    selectionKey?: string
  ): void {
    const { onSelectionChange } = this.args;

    if (typeof onSelectionChange !== 'function') return;

    onSelectionChange({
      selectionKey: selectionKey,
      selectionCheckboxElement: checkbox,
      selectedRowsKeys: this._selectableRows.reduce<string[]>((acc, row) => {
        if (row.checkbox.checked) {
          acc.push(row.selectionKey);
        }
        return acc;
      }, []),
      selectableRowsStates: this._selectableRows.reduce(
        (
          acc: { selectionKey: string; isSelected: boolean | undefined }[],
          row
        ) => {
          acc.push({
            selectionKey: row.selectionKey,
            isSelected: row.checkbox.checked,
          });
          return acc;
        },
        []
      ),
    });
  }

  @action
  toggleExpandAll() {
    const allIds = this.expandableRowIds;
    const isAllExpanded = allIds.every((id) => this.expandedRowIds.has(id));

    if (isAllExpanded) {
      this.expandedRowIds.clear();
    } else {
      // Add all IDs efficiently
      allIds.forEach((id) => this.expandedRowIds.add(id));
    }
  }

  @action
  toggleRow(rowId: string) {
    if (this.expandedRowIds.has(rowId)) {
      this.expandedRowIds.delete(rowId);
    } else {
      this.expandedRowIds.add(rowId);
    }
  }

  @action
  onSelectionAllChange(): void {
    this._isBulkSelectionChange = true;

    this._selectableRows.forEach((row) => {
      row.checkbox.checked = this._selectAllCheckbox?.checked ?? false;
      row.checkbox.dispatchEvent(new Event('change', { bubbles: true }));
    });

    this._isBulkSelectionChange = false;
    this._isSelectAllCheckboxSelected =
      this._selectAllCheckbox?.checked ?? false;
    this.onSelectionChangeCallback(this._selectAllCheckbox, 'all');
  }

  @action
  onSelectionRowChange(
    checkbox?: HdsFormCheckboxBaseSignature['Element'],
    selectionKey?: string
  ): void {
    if (this._isBulkSelectionChange) {
      return;
    }

    this.setSelectAllState();
    this.onSelectionChangeCallback(checkbox, selectionKey);
  }

  @action
  didInsertSelectAllCheckbox(
    checkbox: HdsFormCheckboxBaseSignature['Element']
  ): void {
    this._selectAllCheckbox = checkbox;
  }

  @action
  willDestroySelectAllCheckbox(): void {
    this._selectAllCheckbox = undefined;
  }

  @action
  didInsertRowCheckbox(
    checkbox: HdsFormCheckboxBaseSignature['Element'],
    selectionKey?: string
  ): void {
    if (selectionKey) {
      const row = { selectionKey, checkbox };

      if (this._lastRemovedRow?.checkbox === checkbox) {
        this._selectableRows.splice(this._lastRemovedRow.index, 0, row);
      } else {
        this._selectableRows.push(row);
      }
    }

    this._lastRemovedRow = undefined;
    this.setSelectAllState();
  }

  @action
  willDestroyRowCheckbox(
    selectionKey?: string,
    checkbox?: HdsFormCheckboxBaseSignature['Element']
  ): void {
    if (selectionKey === undefined) {
      return;
    }

    // match the checkbox when available, since two rows can briefly share a key while a reused row is re-keyed
    const index = this._selectableRows.findIndex((row) =>
      checkbox !== undefined
        ? row.checkbox === checkbox
        : row.selectionKey === selectionKey
    );

    if (index === -1) {
      return;
    }

    const [removedRow] = this._selectableRows.splice(index, 1);

    if (removedRow !== undefined) {
      this._lastRemovedRow = { checkbox: removedRow.checkbox, index };
    }

    this.setSelectAllState();
  }

  @action
  setSelectAllState(): void {
    if (this._selectAllCheckbox) {
      const selectableRowsCount = this._selectableRows.length;
      const selectedRowsCount = this._selectableRows.filter(
        (row) => row.checkbox.checked
      ).length;

      this._selectAllCheckbox.checked =
        selectedRowsCount === selectableRowsCount;
      this._selectAllCheckbox.indeterminate =
        selectedRowsCount > 0 && selectedRowsCount < selectableRowsCount;
      this._isSelectAllCheckboxSelected = this._selectAllCheckbox.checked;
    }
  }

  @action
  setSortBy(columnKey: HdsAdvancedTableColumn['key']): void {
    const { onSort } = this.args;

    if (columnKey === undefined) {
      return;
    }

    let newSortOrder = HdsAdvancedTableThSortOrderValues.Asc;

    if (this.currentSortBy === columnKey) {
      newSortOrder =
        this.currentSortOrder === HdsAdvancedTableThSortOrderValues.Asc
          ? HdsAdvancedTableThSortOrderValues.Desc
          : HdsAdvancedTableThSortOrderValues.Asc;
    }

    this.currentSortBy = columnKey;
    this.currentSortOrder = newSortOrder;

    if (typeof onSort === 'function') {
      onSort(columnKey, newSortOrder);
    }
  }

  private _updateScrollIndicators(element: HTMLElement): void {
    // 6px as a buffer so the shadow doesn't appear over the border radius on the edge of the table
    const SCROLL_BUFFER = 6;

    // left scroll indicator and sticky column styles
    if (element.scrollLeft > SCROLL_BUFFER) {
      if (this.hasStickyFirstColumn) {
        this.isStickyColumnPinned = true;
      }
      if (!this.showScrollIndicatorLeft) {
        this.showScrollIndicatorLeft = true;
      }
    } else if (element.scrollLeft === 0 && this.showScrollIndicatorLeft) {
      this.isStickyColumnPinned = false;
      this.showScrollIndicatorLeft = false;
    }

    // the right edge is how far the user can scroll, which is the full width of the table - the visible section of the table (also subtract the buffer)
    const rightEdge = element.scrollWidth - element.clientWidth - SCROLL_BUFFER;

    // right scroll indicator
    if (element.scrollLeft < rightEdge) {
      this.showScrollIndicatorRight = true;
    } else {
      this.showScrollIndicatorRight = false;
    }

    // sticky header
    if (element.scrollTop > 0) {
      if (this.hasStickyHeader) {
        this.isStickyHeaderPinned = true;
      }
      this.showScrollIndicatorTop = true;
    } else {
      if (this.hasStickyHeader) {
        this.isStickyHeaderPinned = false;
      }
      this.showScrollIndicatorTop = false;
    }

    // the bottom edge is how far the user can scroll, which is the full height of the table - the visible section of the table (also subtract the buffer)
    const bottomEdge =
      element.scrollHeight - element.clientHeight - SCROLL_BUFFER;

    // bottom scroll indicator
    if (element.scrollTop < bottomEdge) {
      this.showScrollIndicatorBottom = true;
    } else {
      this.showScrollIndicatorBottom = false;
    }
  }

  private _onPinFirstColumn = (): void => {
    this.hasPinnedFirstColumn = this.hasPinnedFirstColumn ? false : true;
    // we need to retrigger the scroll indicator updates if the pinned state is changed when the table is already scrolled
    this._updateScrollIndicators(this._scrollWrapperElement);
  };

  <template>
    <div class="hds-advanced-table__actions-container-wrapper">
      {{#if (has-block "actions")}}
        <div class="hds-advanced-table__actions">
          {{yield (hash FilterBar=(component HdsFilterBar)) to="actions"}}
        </div>
      {{/if}}

      <div
        class="hds-advanced-table__container
          {{(if
            this.isStickyHeaderPinned
            'hds-advanced-table__container--header-is-pinned'
          )}}"
        {{this._syncSortArgs}}
        ...attributes
      >
        {{! Caption }}
        <div
          id={{this._captionId}}
          class="sr-only hds-advanced-table__caption"
          aria-live="polite"
        >
          {{@caption}}
          {{this.sortedMessageText}}
          {{this.reorderedMessageText}}
        </div>

        <HdsAdvancedTableColumnManager
          @columns={{@columns}}
          @columnOrder={{@columnOrder}}
          @hasReorderableColumns={{@hasReorderableColumns}}
          @hasStickyFirstColumn={{this.hasStickyFirstColumn}}
          @isSelectable={{@isSelectable}}
          @onColumnReorder={{this._onColumnReorder}}
          as |CM|
        >
          <HdsComposite as |C|>
            {{! Grid }}
            <div
              class={{this.classNames}}
              role="grid"
              aria-describedby={{this._captionId}}
              {{style
                grid-template-columns=CM.gridTemplateColumns
                --hds-var-advanced-table-sticky-column-offset=this.stickyColumnOffset
                max-height=@maxHeight
              }}
              {{this._setUpScrollWrapper}}
              {{CM.syncColumnOrder CM.columns @columnOrder}}
              {{CM.syncWidthValues}}
              {{C.composite}}
            >
              {{! Header }}
              <div
                class={{this.theadClassNames}}
                role="rowgroup"
                {{this._setUpThead}}
                {{on "dragleave" (fn CM.setReorderHoveredColumnKey null)}}
              >
                <HdsAdvancedTableTr
                  @compositeGroup={{C.group}}
                  @compositeItem={{C.item}}
                  @selectionScope="col"
                  @onClickSortBySelected={{if
                    @selectableColumnKey
                    (fn this.setSortBy @selectableColumnKey)
                  }}
                  @sortBySelectedOrder={{if
                    (eq this.currentSortBy @selectableColumnKey)
                    this.currentSortOrder
                  }}
                  @isSelectable={{this.isSelectable}}
                  @onSelectionChange={{this.onSelectionAllChange}}
                  @didInsert={{this.didInsertSelectAllCheckbox}}
                  @willDestroy={{this.willDestroySelectAllCheckbox}}
                  @selectionAriaLabelSuffix={{hdsT
                    "hds.components.advanced-table.table-row.selection-aria-label-suffix"
                    default="all rows"
                  }}
                  @hasStickyColumn={{this.hasStickyFirstColumn}}
                  @isStickyColumnPinned={{this.isStickyColumnPinned}}
                >
                  {{#each CM.orderedColumns key="key" as |column|}}
                    <HdsAdvancedTableTh
                      @align={{column.align}}
                      @column={{column}}
                      @compositeItem={{C.item}}
                      @draggedColumnKey={{CM.draggedColumnKey}}
                      @firstColumnKey={{CM.firstColumnKey}}
                      @firstNonStickyColumnKey={{CM.firstNonStickyColumnKey}}
                      @hasReorderableColumns={{@hasReorderableColumns}}
                      @hasResizableColumns={{@hasResizableColumns}}
                      @hasSelectableRows={{this.isSelectable}}
                      @hasStickyFirstColumn={{this.hasStickyFirstColumn}}
                      @isStickyColumn={{if
                        (and
                          (eq column.key CM.firstColumnKey)
                          (notEq this.hasStickyFirstColumn undefined)
                        )
                        this.hasStickyFirstColumn
                        undefined
                      }}
                      @isStickyColumnPinned={{this.isStickyColumnPinned}}
                      @lastColumnKey={{CM.lastColumnKey}}
                      @reorderHoveredColumnKey={{CM.reorderHoveredColumnKey}}
                      @draggedColumnSiblingColumnKeys={{if
                        CM.draggedColumnKey
                        (CM.getSiblingColumnKeys CM.draggedColumnKey)
                      }}
                      @tableHeight={{this._tableHeight}}
                      @tooltip={{column.tooltip}}
                      @hasExpandAllButton={{this.hasRowsWithChildren}}
                      @isExpanded={{this.isAllExpanded}}
                      @isExpandable={{column.isExpandable}}
                      @sortOrder={{if
                        (eq column.key this.currentSortBy)
                        this.currentSortOrder
                      }}
                      @onBeginColumnResize={{CM.beginColumnResize}}
                      @onClickSort={{if
                        column.isSortable
                        (fn this.setSortBy column.key)
                      }}
                      @onClickToggle={{this.toggleExpandAll}}
                      @onColumnResize={{@onColumnResize}}
                      @onCommitColumnWidths={{CM.commitColumnWidths}}
                      @onGetAppliedWidth={{CM.getAppliedWidth}}
                      @onGetRenderedWidth={{CM.getRenderedWidth}}
                      @onMoveColumnToTerminalPosition={{CM.moveColumnToTerminalPosition}}
                      @onPinFirstColumn={{this._onPinFirstColumn}}
                      @onReorderDrop={{CM.moveColumnToDropTarget}}
                      @onResetTransientColumnWidths={{CM.resetTransientColumnWidths}}
                      @onResizeColumnByDelta={{CM.resizeColumnByDelta}}
                      @onRestoreColumnWidth={{CM.restoreColumnWidth}}
                      @onSetDraggedColumnKey={{CM.setDraggedColumnKey}}
                      @onSetReorderHoveredColumnKey={{CM.setReorderHoveredColumnKey}}
                      @onStepColumn={{CM.stepColumn}}
                      {{CM.syncThElements column.key}}
                    >
                      {{column.label}}
                    </HdsAdvancedTableTh>
                  {{/each}}
                </HdsAdvancedTableTr>

                {{#if this.showScrollIndicatorTop}}
                  <div
                    class="hds-advanced-table__scroll-indicator hds-advanced-table__scroll-indicator-top"
                  />
                {{/if}}
              </div>

              {{! Body }}
              <HdsAdvancedTableBody
                @childrenKey={{this.childrenKey}}
                @expandedRowIds={{this.expandedRowIds}}
                @identityKey={{this.identityKey}}
                {{! @glint-expect-error: [HDS-4380](https://hashicorp.atlassian.net/browse/HDS-4380) }}
                @sortedModel={{sortBy this.sortCriteria @model}}
                as |B|
              >
                {{#each B.rows key="id" as |row index|}}
                  {{#let
                    (and (not this.hasRowsWithChildren) (not row.hasChildren))
                    as |isSelectionAllowed|
                  }}
                    {{yield
                      (hash
                        Tr=(this.asTr
                          (component
                            HdsAdvancedTableTr
                            columnOrder=CM.columnOrder
                            compositeGroup=C.group
                            compositeItem=C.item
                            data=(this.asRowData row.source)
                            depth=row.depth
                            isCompositeItemDisabled=(not row.isVisible)
                            isParentRow=row.hasChildren
                            isLastRow=(and
                              (eq row.id B.lastVisibleRowId)
                              (notEq B.lastVisibleRowId undefined)
                            )
                            displayRow=row.isVisible
                            selectionScope=(if
                              isSelectionAllowed (this.asScope "row")
                            )
                            isSelectable=(if
                              isSelectionAllowed this.isSelectable
                            )
                            onSelectionChange=(if
                              isSelectionAllowed this.onSelectionRowChange
                            )
                            didInsert=(if
                              isSelectionAllowed this.didInsertRowCheckbox
                            )
                            willDestroy=(if
                              isSelectionAllowed this.willDestroyRowCheckbox
                            )
                            hasStickyColumn=this.hasStickyFirstColumn
                            isStickyColumnPinned=this.isStickyColumnPinned
                          )
                        )
                        Th=(component
                          HdsAdvancedTableTh
                          compositeItem=C.item
                          isCompositeItemDisabled=(not row.isVisible)
                          isExpandable=row.hasChildren
                          isExpanded=row.isExpanded
                          onClickToggle=(fn this.toggleRow row.id)
                          depth=row.depth
                          scope="row"
                          newLabel=undefined
                          parentId=undefined
                          isStickyColumnPinned=this.isStickyColumnPinned
                        )
                        Td=(component
                          HdsAdvancedTableTd
                          align=@align
                          compositeItem=C.item
                          isCompositeItemDisabled=(not row.isVisible)
                        )
                        data=(this.asRowData row.source)
                        rowIndex=index
                        isOpen=row.isExpanded
                      )
                      to="body"
                    }}
                  {{/let}}
                {{/each}}
              </HdsAdvancedTableBody>
            </div>
          </HdsComposite>
        </HdsAdvancedTableColumnManager>

        {{! Empty state }}
        {{#if this.isEmpty}}
          <div class="hds-advanced-table__empty-state">
            {{#if (has-block "emptyState")}}
              {{yield to="emptyState"}}
            {{else}}
              <HdsApplicationState as |A|>
                <A.Header
                  @title={{hdsT
                    "hds.components.advanced-table.empty-state.title"
                    default="No data available"
                  }}
                />
                <A.Body
                  @text={{hdsT
                    "hds.components.advanced-table.empty-state.description"
                    default="There is currently no data to display in the table."
                  }}
                />
              </HdsApplicationState>
            {{/if}}
          </div>
        {{/if}}

        {{#if this.showScrollIndicatorLeft}}
          <div
            class="hds-advanced-table__scroll-indicator hds-advanced-table__scroll-indicator-left"
            {{style
              height=this.scrollIndicatorDimensions.height
              left=this.scrollIndicatorDimensions.left
            }}
          />
        {{/if}}

        {{#if this.showScrollIndicatorRight}}
          <div
            class="hds-advanced-table__scroll-indicator hds-advanced-table__scroll-indicator-right"
            {{style
              height=this.scrollIndicatorDimensions.height
              right=this.scrollIndicatorDimensions.right
            }}
          />
        {{/if}}

        {{#if (and this.showScrollIndicatorBottom (not this.isEmpty))}}
          <div
            class="hds-advanced-table__scroll-indicator hds-advanced-table__scroll-indicator-bottom"
            {{style
              bottom=this.scrollIndicatorDimensions.bottom
              width=this.scrollIndicatorDimensions.width
            }}
          />
        {{/if}}
      </div>
    </div>
  </template>
}
