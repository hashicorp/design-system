/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { guidFor } from '@ember/object/internals';

import { getRowIdentity } from '@hashicorp/design-system-components/components/hds/advanced-table/utils';

module('Unit | Component | hds/advanced-table/utils', function () {
  test('getRowIdentity returns a namespaced guidFor when identityKey is undefined or @identity', function (assert) {
    const item = { id: 'row-1' };

    assert.strictEqual(
      getRowIdentity(item, undefined, '0'),
      `guid:${guidFor(item)}`,
    );
    assert.strictEqual(
      getRowIdentity(item, '@identity', '0'),
      `guid:${guidFor(item)}`,
    );
  });

  test('getRowIdentity returns a namespaced indexPath when identityKey is @index', function (assert) {
    const item = { id: 'row-1' };

    assert.strictEqual(getRowIdentity(item, '@index', '0'), 'index:0');
    assert.strictEqual(getRowIdentity(item, '@index', '2.1'), 'index:2.1');
  });

  test('getRowIdentity namespaces primitive property paths so mixed-type IDs do not collide', function (assert) {
    assert.strictEqual(getRowIdentity({ id: 42 }, 'id', '0'), 'number:42');
    assert.strictEqual(getRowIdentity({ id: '42' }, 'id', '0'), 'string:42');
    assert.notStrictEqual(
      getRowIdentity({ id: 1 }, 'id', '0'),
      getRowIdentity({ id: '1' }, 'id', '0'),
    );
    assert.strictEqual(
      getRowIdentity({ meta: { key: 'alpha' } }, 'meta.key', '0'),
      'string:alpha',
    );
  });

  test('getRowIdentity falls back to a namespaced guidFor when the property is missing or null', function (assert) {
    const missingItem = { name: 'no-id' };
    const nullItem = { id: null };
    const nullMetaItem = { meta: null };

    assert.strictEqual(
      getRowIdentity(missingItem, 'id', '0'),
      `guid:${guidFor(missingItem)}`,
    );
    assert.strictEqual(
      getRowIdentity(nullItem, 'id', '0'),
      `guid:${guidFor(nullItem)}`,
    );
    assert.strictEqual(
      getRowIdentity(nullMetaItem, 'meta.id', '0'),
      `guid:${guidFor(nullMetaItem)}`,
    );
  });
});
