/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { service } from '@ember/service';
import { on } from '@ember/modifier';

import type HdsIntlService from '../../../services/hds-intl';

import {
  HdsAdvancedTableThSortOrderValues,
  HdsAdvancedTableThSortOrderLabelValues,
} from './types.ts';
import HdsAdvancedTableTh from './th.gts';
import HdsFormCheckboxBase from '../form/checkbox/base.gts';
import HdsAdvancedTableThButtonSort from './th-button-sort.gts';

import type { HdsFormCheckboxBaseSignature } from '../form/checkbox/base.gts';
import type {
  HdsAdvancedTableScope,
  HdsAdvancedTableThSortOrder,
  HdsAdvancedTableThSortOrderLabels,
} from './types.ts';
import type { HdsAdvancedTableThSignature } from './th.gts';
import type { HdsCompositeSignature } from '../composite/index.gts';

export interface HdsAdvancedTableThSelectableSignature {
  Args: {
    compositeItem?: HdsCompositeSignature['Blocks']['default'][0]['item'];
    isCompositeItemDisabled?: boolean;
    didInsert?: (
      checkbox: HdsFormCheckboxBaseSignature['Element'],
      selectionKey?: string
    ) => void;
    isSelected?: boolean;
    onClickSortBySelected?: () => void;
    onSelectionChange?: (
      target: HdsFormCheckboxBaseSignature['Element'],
      selectionKey: string | undefined
    ) => void;
    selectionAriaLabelSuffix?: string;
    selectionKey?: string;
    selectionScope?: HdsAdvancedTableScope;
    sortBySelectedOrder?: HdsAdvancedTableThSortOrder;
    willDestroy?: (
      selectionKey?: string,
      checkbox?: HdsFormCheckboxBaseSignature['Element']
    ) => void;
    isStickyColumn?: boolean;
    isStickyColumnPinned?: boolean;
  };
  Element: HdsAdvancedTableThSignature['Element'];
}

export default class HdsAdvancedTableThSelectable extends Component<HdsAdvancedTableThSelectableSignature> {
  @service declare readonly hdsIntl: HdsIntlService;
  @tracked private _isSelected = this.args.isSelected ?? false;

  private _guid = guidFor(this);
  private _checkboxId = `checkbox-${this._guid}`;
  private _labelId = `label-${this._guid}`;

  get isSortable(): boolean {
    return this.args.onClickSortBySelected !== undefined;
  }

  get ariaLabel(): string {
    const suffix =
      this.args.selectionAriaLabelSuffix ??
      this.hdsIntl.t(
        'hds.components.advanced-table.th-selectable.aria-label-suffix',
        { default: 'row' }
      );

    return this.hdsIntl.t(
      'hds.components.advanced-table.th-selectable.aria-label',
      {
        default: `Select ${suffix}`,
        suffix,
      }
    );
  }

  get ariaSort(): HdsAdvancedTableThSortOrderLabels | undefined {
    switch (this.args.sortBySelectedOrder) {
      case HdsAdvancedTableThSortOrderValues.Asc:
        return HdsAdvancedTableThSortOrderLabelValues.Asc;
      case HdsAdvancedTableThSortOrderValues.Desc:
        return HdsAdvancedTableThSortOrderLabelValues.Desc;
      default:
        // none is the default per the spec.
        return HdsAdvancedTableThSortOrderLabelValues.None;
    }
  }

  private _manageCheckbox = modifier(
    (checkbox: HdsFormCheckboxBaseSignature['Element']) => {
      const { didInsert, willDestroy } = this.args;
      const hasCallbacks =
        typeof didInsert === 'function' || typeof willDestroy === 'function';
      // read only when a callback needs it, `AdvancedTable::Tr` asserts when the key is missing
      const selectionKey = hasCallbacks ? this.args.selectionKey : undefined;

      if (typeof didInsert === 'function') {
        didInsert(checkbox, selectionKey);
      }

      return () => {
        if (typeof willDestroy === 'function') {
          willDestroy(selectionKey, checkbox);
        }
      };
    }
  );

  @action
  onSelectionChange(event: Event): void {
    // Assert event.target as HdsFormCheckboxBaseSignature['Element'] to access the 'checked' property
    const target = event.target as HdsFormCheckboxBaseSignature['Element'];
    this._isSelected = target.checked;
    const { onSelectionChange } = this.args;
    if (typeof onSelectionChange === 'function') {
      onSelectionChange(target, this.args.selectionKey);
    }
  }

  <template>
    <HdsAdvancedTableTh
      class="hds-advanced-table__th--is-selectable"
      aria-sort={{if this.isSortable this.ariaSort}}
      @scope={{@selectionScope}}
      @isStickyColumn={{@isStickyColumn}}
      @isStickyColumnPinned={{@isStickyColumnPinned}}
      @compositeItem={{@compositeItem}}
      @isCompositeItemDisabled={{@isCompositeItemDisabled}}
      ...attributes
    >
      <div class="hds-advanced-table__th-content">
        <HdsFormCheckboxBase
          id={{this._checkboxId}}
          class="hds-advanced-table__checkbox"
          checked={{@isSelected}}
          aria-label={{this.ariaLabel}}
          {{this._manageCheckbox}}
          {{on "change" this.onSelectionChange}}
        />
        {{#if this.isSortable}}
          <HdsAdvancedTableThButtonSort
            @sortOrder={{@sortBySelectedOrder}}
            @onClick={{@onClickSortBySelected}}
            @labelId={{this._labelId}}
          />
        {{/if}}
      </div>
    </HdsAdvancedTableTh>
  </template>
}
