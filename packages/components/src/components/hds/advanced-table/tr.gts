/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { assert } from '@ember/debug';
import { hash } from '@ember/helper';
import { tracked } from '@glimmer/tracking';
import { eq } from 'ember-truth-helpers';

import HdsAdvancedTableThSelectable from './th-selectable.gts';

import type {
  HdsAdvancedTableCell,
  HdsAdvancedTableScope,
  HdsAdvancedTableThSortOrder,
} from './types.ts';
import type { HdsFormCheckboxBaseSignature } from '../form/checkbox/base.gts';
import type { HdsAdvancedTableSignature } from './index.gts';
import type { HdsCompositeSignature } from '../composite/index.gts';
import type { HdsAdvancedTableThSelectableSignature } from './th-selectable.gts';

type HdsCompositeDefaultBlock = HdsCompositeSignature['Blocks']['default'][0];

export interface BaseHdsAdvancedTableTrSignature<T> {
  Args: {
    columnOrder?: HdsAdvancedTableSignature['Args']['columnOrder'];
    compositeGroup?: HdsCompositeDefaultBlock['group'];
    compositeItem?: HdsCompositeDefaultBlock['item'];
    displayRow?: boolean;
    selectableColumnKey?: HdsAdvancedTableSignature['Args']['selectableColumnKey'];
    isCompositeItemDisabled?: boolean;
    isLastRow?: boolean;
    isSelectable?: boolean;
    isSelected?: boolean;
    isParentRow?: boolean;
    hasReorderableColumns?: HdsAdvancedTableSignature['Args']['hasReorderableColumns'];
    data?: T;
    selectionAriaLabelSuffix?: string;
    selectionKey?: string;
    selectionScope?: HdsAdvancedTableScope;
    sortBySelectedOrder?: HdsAdvancedTableThSortOrder;
    depth?: number;
    didInsert?: (
      checkbox: HdsFormCheckboxBaseSignature['Element'],
      selectionKey?: string
    ) => void;
    onSelectionChange?: (
      checkbox?: HdsFormCheckboxBaseSignature['Element'],
      selectionKey?: string
    ) => void;
    willDestroy?: () => void;
    onClickSortBySelected?: HdsAdvancedTableThSelectableSignature['Args']['onClickSortBySelected'];
    hasStickyColumn?: boolean;
    isStickyColumnPinned?: boolean;
  };
  Blocks: {
    default?: [
      {
        orderedCells?: HdsAdvancedTableCell<T>[];
      },
    ];
  };
  Element: HTMLDivElement;
}

/*
 * NOTE: There is currently an issue with `WithBoundArgs` or Glint that causes a typing error where @selectionKey is set as always required.
 *
 * Until this is fixed, we are holding off on doing a union with the SelectableHdsAdvancedTableTrArgs
 */

// Extended interface for selectable rows
// export interface SelectableHdsAdvancedTableTrArgs
//   extends BaseHdsAdvancedTableTrSignature {
//   Args: BaseHdsAdvancedTableTrSignature['Args'] & {
//     isSelectable: true;
//     selectionScope?: HdsAdvancedTableScopeValues.Row;
//     selectionKey: string; // Now required for selectable rows
//   };
// }

// Union type to combine both possible states
export type HdsAdvancedTableTrSignature<T> = BaseHdsAdvancedTableTrSignature<T>;
// | SelectableHdsAdvancedTableTrArgs;

export default class HdsAdvancedTableTr<T> extends Component<
  HdsAdvancedTableTrSignature<T>
> {
  @tracked private isSelectedOverride?: boolean;
  private _cellsByKey = new Map<string, HdsAdvancedTableCell<T>>();

  get selectionKey(): string | undefined {
    if (this.args.isSelectable && this.args.selectionScope === 'row') {
      assert(
        `@selectionKey must be defined on Table::Tr or B.Tr when @isSelectable is true`,
        this.args.selectionKey
      );
      return this.args.selectionKey;
    }
    return undefined;
  }

  // Carbon applies styles to the entire row when it is selected, so we need a state to track the selection state to toggle the appropriate class.
  get isSelected(): boolean {
    return this.isSelectedOverride ?? this.args.isSelected ?? false;
  }

  get classNames(): string {
    const { depth, isLastRow, isParentRow, displayRow } = this.args;
    const classes = ['hds-advanced-table__tr'];

    if (depth && depth > 0) {
      classes.push('hds-advanced-table__tr--nested');
    }

    if (isParentRow) {
      classes.push('hds-advanced-table__tr--parent-row');
    }

    if (displayRow === false) {
      classes.push('hds-advanced-table__tr--hidden');
    }

    if (isLastRow) {
      classes.push('hds-advanced-table__tr--last-row');
    }

    if (this.isSelected) {
      classes.push(`hds-advanced-table__tr--is-selected`);
    }

    return classes.join(' ');
  }

  private _getOrCreateCell(columnKey: string): HdsAdvancedTableCell<T> {
    let cell = this._cellsByKey.get(columnKey);

    if (cell === undefined) {
      const getContent = (): HdsAdvancedTableCell<T>['content'] => {
        const { data } = this.args;
        if (data === undefined || data === null) {
          return undefined as HdsAdvancedTableCell<T>['content'];
        }
        return data[columnKey as keyof T] as HdsAdvancedTableCell<T>['content'];
      };

      cell = {
        columnKey,
        get content() {
          return getContent();
        },
      };
      this._cellsByKey.set(columnKey, cell);
    }

    return cell;
  }

  get cells(): HdsAdvancedTableCell<T>[] {
    const { columnOrder, data } = this.args;

    if (columnOrder === undefined || data == null) {
      return [];
    }

    return columnOrder.map((columnKey) => this._getOrCreateCell(columnKey));
  }

  get orderedCells(): HdsAdvancedTableCell<T>[] | undefined {
    return this.cells;
  }

  onSelectionChange = (
    checkbox?: HdsFormCheckboxBaseSignature['Element'],
    selectionKey?: string
  ): void => {
    this.isSelectedOverride = checkbox?.checked ?? false;

    const { onSelectionChange } = this.args;
    if (typeof onSelectionChange === 'function') {
      onSelectionChange(checkbox, selectionKey);
    }
  };

  <template>
    <div class={{this.classNames}} role="row" {{@compositeGroup}} ...attributes>
      {{#if @isSelectable}}
        <HdsAdvancedTableThSelectable
          role={{if (eq @selectionScope "row") "gridcell" "columnheader"}}
          @compositeItem={{@compositeItem}}
          @isCompositeItemDisabled={{@isCompositeItemDisabled}}
          @isSelected={{this.isSelected}}
          @selectionScope={{@selectionScope}}
          @selectionKey={{this.selectionKey}}
          @selectionAriaLabelSuffix={{@selectionAriaLabelSuffix}}
          @sortBySelectedOrder={{@sortBySelectedOrder}}
          @didInsert={{@didInsert}}
          @willDestroy={{@willDestroy}}
          @onClickSortBySelected={{@onClickSortBySelected}}
          @onSelectionChange={{this.onSelectionChange}}
          @isStickyColumn={{@hasStickyColumn}}
          @isStickyColumnPinned={{@isStickyColumnPinned}}
        />
      {{/if}}

      {{yield (hash orderedCells=this.orderedCells)}}
    </div>
  </template>
}
