/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { hash } from '@ember/helper';

import { getRowIdentity } from './utils.ts';

type HdsAdvancedTableRowWrapper<T> = {
  id: string;
  source: T;
  depth: number;
  isExpanded: boolean;
  isVisible: boolean;
  hasChildren: boolean;
};

export interface HdsAdvancedTableBodySignature<T> {
  Args: {
    childrenKey: string;
    expandedRowIds: Set<string>;
    identityKey?: string;
    sortedModel: T[];
  };
  Blocks: {
    default: [
      {
        lastVisibleRowId: string | undefined;
        rows: HdsAdvancedTableRowWrapper<T>[];
      },
    ];
  };
  Element: HTMLDivElement;
}

export default class HdsAdvancedTableBody<
  T extends Record<string, unknown>,
> extends Component<HdsAdvancedTableBodySignature<T>> {
  @cached
  get rows(): HdsAdvancedTableRowWrapper<T>[] {
    const { sortedModel, childrenKey, expandedRowIds, identityKey } = this.args;
    const rows: HdsAdvancedTableRowWrapper<T>[] = [];

    const traverse = (
      items: T[],
      depth: number,
      ancestorsExpanded: boolean,
      parentPath: string
    ) => {
      items.forEach((item, index) => {
        const indexPath =
          parentPath.length > 0 ? `${parentPath}.${index}` : String(index);
        const id = getRowIdentity(item, identityKey, indexPath);
        const isExpanded = expandedRowIds.has(id);
        const children = item[childrenKey] as T[] | undefined;
        const hasChildren = Array.isArray(children) && children.length > 0;
        const isVisible = depth === 0 || ancestorsExpanded;

        rows.push({
          id,
          source: item,
          depth,
          isExpanded,
          isVisible,
          hasChildren,
        });

        if (hasChildren) {
          traverse(children, depth + 1, isVisible && isExpanded, indexPath);
        }
      });
    };

    traverse(sortedModel, 0, false, '');

    return rows;
  }

  get lastVisibleRowId(): string | undefined {
    const visibleRows = this.rows.filter((row) => row.isVisible);
    const lastVisibleRow = visibleRows[visibleRows.length - 1];

    return lastVisibleRow?.id;
  }

  <template>
    <div class="hds-advanced-table__tbody" role="rowgroup" ...attributes>
      {{yield (hash lastVisibleRowId=this.lastVisibleRowId rows=this.rows)}}
    </div>
  </template>
}
