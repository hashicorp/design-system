/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';
import { waitUntil, type TestContext } from '@ember/test-helpers';
import sinon from 'sinon';
import { ROOT_ID } from '@hashicorp/design-system-components/services/hds-icon-registry';

import HdsIconRegistryService, {
  makeDomSafeId,
  makeSymbolIdFromKey,
  type HdsIconDefinition,
} from '@hashicorp/design-system-components/services/hds-icon-registry';
import {
  HdsIconLibraryValues,
  HdsIconSizeValues,
  type HdsIconLoader,
} from '@hashicorp/design-system-components/components/hds/icon/types';

import type { IconName } from '@hashicorp/flight-icons/svg/index';

const makeSymbolIdFromDefinition = ({
  library,
  name,
  size,
}: HdsIconDefinition): string => {
  const key =
    library === HdsIconLibraryValues.Flight
      ? `${library}-${name}-${size}`
      : `${library}-${name}`;

  return makeSymbolIdFromKey(key);
};

const makeDefinition = (
  overrides: Partial<HdsIconDefinition> = {},
): HdsIconDefinition => ({
  library: HdsIconLibraryValues.Flight,
  name: 'alert' as IconName,
  size: HdsIconSizeValues.Sixteen,
  ...overrides,
});

const ensureRoot = (): SVGSVGElement => {
  let root = document.getElementById(ROOT_ID) as SVGSVGElement | null;

  if (root === null) {
    root = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
    root.id = ROOT_ID;

    document.body.appendChild(root);
  }

  return root;
};

const removeRoot = (): void => {
  document.getElementById(ROOT_ID)?.remove();
};

interface HdsIconRegistryServicePrivate {
  _resolveLoader(definition: HdsIconDefinition): HdsIconLoader;
}

const stubResolveLoader = (
  service: HdsIconRegistryService,
  getLoader: (definition: HdsIconDefinition) => HdsIconLoader,
) => {
  return sinon
    .stub(service as unknown as HdsIconRegistryServicePrivate, '_resolveLoader')
    .callsFake((definition: HdsIconDefinition) => {
      return getLoader(definition);
    });
};

module('Unit | Service | hds-icon-registry', function (hooks) {
  setupTest(hooks);

  let service: HdsIconRegistryService;

  hooks.beforeEach(function () {
    service = this.owner.lookup(
      'service:hds-icon-registry',
    ) as HdsIconRegistryService;

    removeRoot();
    ensureRoot();
  });

  hooks.afterEach(function () {
    sinon.restore();
    removeRoot();
  });

  test('it exists', function (assert) {
    assert.ok(service, 'service is registered');
    assert.ok(service.requestLoad.bind(service), 'requestLoad exists');
    assert.ok(service.getSymbolId.bind(service), 'getSymbolId exists');
  });

  test('makeDomSafeId replaces non-DOM-safe characters', function (assert) {
    assert.strictEqual(
      makeDomSafeId('flight-alert-16'),
      'flight-alert-16',
      'keeps letters, numbers, underscores, and hyphens',
    );

    assert.strictEqual(
      makeDomSafeId('flight:alert@16/outline'),
      'flight-alert-16-outline',
      'replaces unsupported characters with hyphens',
    );
  });

  test('makeSymbolIdFromKey prefixes and sanitizes the key', function (assert) {
    assert.strictEqual(
      makeSymbolIdFromKey('flight-alert-16'),
      'hds-icon-flight-alert-16',
      'prefixes a safe key',
    );

    assert.strictEqual(
      makeSymbolIdFromKey('carbon:calendar@filled'),
      'hds-icon-carbon-calendar-filled',
      'sanitizes and prefixes an unsafe key',
    );
  });

  test('it loads a requested icon and returns the symbol id', async function (assert) {
    const definition = makeDefinition();
    const symbolId = makeSymbolIdFromDefinition(definition);
    const loader = sinon
      .stub()
      .resolves({ default: `<symbol id="${symbolId}"></symbol>` });

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);

    assert.strictEqual(
      service.getSymbolId(definition),
      null,
      'returns null before icon is loaded',
    );

    await waitUntil(() => service.getSymbolId(definition) === symbolId);
    await waitUntil(() => document.getElementById(symbolId) !== null);

    assert.ok(loader.calledOnce, 'loader called once');
    assert.strictEqual(
      service.getSymbolId(definition),
      symbolId,
      'returns generated symbol id after load',
    );
    assert.ok(
      document.getElementById(symbolId),
      'symbol is injected in the sprite root',
    );
  });

  test('it de-duplicates queued loads for the same icon key', async function (assert) {
    const definition = makeDefinition({ name: 'airport' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);

    let resolveLoaderPromise:
      | ((value: { default: string }) => void)
      | undefined;
    const loaderPromise = new Promise<{ default: string }>((resolve) => {
      resolveLoaderPromise = resolve;
    });
    const loader = sinon.stub().returns(loaderPromise);

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);
    service.requestLoad(definition);

    await waitUntil(() => loader.calledOnce);

    assert.ok(loader.calledOnce, 'only one queued loader run is started');

    resolveLoaderPromise?.({ default: `<symbol id="${symbolId}"></symbol>` });
    await waitUntil(
      () => document.querySelectorAll(`#${symbolId}`).length === 1,
    );

    assert.strictEqual(
      document.querySelectorAll(`#${symbolId}`).length,
      1,
      'symbol is injected only once',
    );
  });

  test('it batches different icons into a single frame flush', async function (assert) {
    const root = ensureRoot();
    const definitions = [
      makeDefinition({ name: 'add-circle' as IconName }),
      makeDefinition({ name: 'api' as IconName }),
      makeDefinition({ name: 'archive' as IconName }),
    ];

    const rafCallbacks: FrameRequestCallback[] = [];
    const rafStub = sinon
      .stub(window, 'requestAnimationFrame')
      .callsFake((callback: FrameRequestCallback) => {
        rafCallbacks.push(callback);
        return 1;
      });

    stubResolveLoader(service, (definition: HdsIconDefinition) => {
      return () =>
        Promise.resolve({
          default: `<symbol id="${makeSymbolIdFromDefinition(definition)}"></symbol>`,
        });
    });

    for (const definition of definitions) {
      service.requestLoad(definition);
    }

    await waitUntil(() => rafCallbacks.length === 1);

    assert.ok(
      rafStub.calledOnce,
      'only one animation frame flush is scheduled',
    );

    rafCallbacks[0]?.(0);
    await waitUntil(() => root.children.length === 3);

    assert.strictEqual(
      root.children.length,
      3,
      'all unique symbols are injected',
    );
    for (const definition of definitions) {
      assert.strictEqual(
        service.getSymbolId(definition),
        makeSymbolIdFromDefinition(definition),
        'each icon resolves to its symbol id',
      );
    }
  });

  test('it marks an icon as loaded when its symbol was injected before the flush', async function (assert) {
    const root = ensureRoot();
    const definition = makeDefinition({ name: 'award' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);

    const rafCallbacks: FrameRequestCallback[] = [];
    sinon
      .stub(window, 'requestAnimationFrame')
      .callsFake((callback: FrameRequestCallback) => {
        rafCallbacks.push(callback);
        return 1;
      });

    stubResolveLoader(service, () => {
      return () =>
        Promise.resolve({ default: `<symbol id="${symbolId}"></symbol>` });
    });

    service.requestLoad(definition);

    await waitUntil(() => rafCallbacks.length === 1);

    // another copy of the registry (eg. an engine's) injects the same symbol first
    const symbol = document.createElementNS(
      'http://www.w3.org/2000/svg',
      'symbol',
    );
    symbol.id = symbolId;
    root.appendChild(symbol);

    rafCallbacks[0]?.(0);

    assert.strictEqual(
      service.getSymbolId(definition),
      symbolId,
      'resolves to the symbol that is already in the document',
    );
    assert.strictEqual(
      document.querySelectorAll(`#${symbolId}`).length,
      1,
      'does not inject the symbol a second time',
    );
  });

  test('it injects only the missing symbols when a flush mixes existing and new ones', async function (assert) {
    const root = ensureRoot();
    const existingDefinition = makeDefinition({ name: 'award' as IconName });
    const existingSymbolId = makeSymbolIdFromDefinition(existingDefinition);
    const newDefinition = makeDefinition({ name: 'bank-vault' as IconName });
    const newSymbolId = makeSymbolIdFromDefinition(newDefinition);

    const rafCallbacks: FrameRequestCallback[] = [];
    sinon
      .stub(window, 'requestAnimationFrame')
      .callsFake((callback: FrameRequestCallback) => {
        rafCallbacks.push(callback);
        return 1;
      });

    stubResolveLoader(service, (definition: HdsIconDefinition) => {
      return () =>
        Promise.resolve({
          default: `<symbol id="${makeSymbolIdFromDefinition(definition)}"></symbol>`,
        });
    });

    service.requestLoad(existingDefinition);
    service.requestLoad(newDefinition);

    await waitUntil(() => rafCallbacks.length === 1);

    const existingSymbol = document.createElementNS(
      'http://www.w3.org/2000/svg',
      'symbol',
    );
    existingSymbol.id = existingSymbolId;
    root.appendChild(existingSymbol);

    rafCallbacks[0]?.(0);

    assert.strictEqual(
      service.getSymbolId(existingDefinition),
      existingSymbolId,
      'resolves the icon whose symbol already exists',
    );
    assert.strictEqual(
      service.getSymbolId(newDefinition),
      newSymbolId,
      'resolves the icon injected by the flush',
    );
    assert.strictEqual(
      root.querySelector(`#${existingSymbolId}`),
      existingSymbol,
      'keeps the existing symbol instead of replacing it',
    );
    assert.strictEqual(
      root.children.length,
      2,
      'injects only the missing symbol',
    );
  });

  test.each(
    'it resolves an icon in two registries that flush the same symbol',
    {
      'this registry flushes first': [0, 1],
      'the other registry flushes first': [1, 0],
    },
    async function (this: TestContext, assert, flushOrder: number[]) {
      this.owner.register(
        'service:hds-icon-registry-engine',
        HdsIconRegistryService,
      );
      const otherService = this.owner.lookup(
        'service:hds-icon-registry-engine',
      ) as HdsIconRegistryService;
      const definition = makeDefinition({ name: 'award' as IconName });
      const symbolId = makeSymbolIdFromDefinition(definition);

      const rafCallbacks: FrameRequestCallback[] = [];
      sinon
        .stub(window, 'requestAnimationFrame')
        .callsFake((callback: FrameRequestCallback) => {
          rafCallbacks.push(callback);
          return 1;
        });

      const getLoader = () => () =>
        Promise.resolve({ default: `<symbol id="${symbolId}"></symbol>` });
      stubResolveLoader(service, getLoader);
      stubResolveLoader(otherService, getLoader);

      service.requestLoad(definition);
      otherService.requestLoad(definition);

      await waitUntil(() => rafCallbacks.length === 2);

      for (const index of flushOrder) {
        rafCallbacks[index]?.(0);
      }

      assert.strictEqual(
        service.getSymbolId(definition),
        symbolId,
        'resolves in this registry',
      );
      assert.strictEqual(
        otherService.getSymbolId(definition),
        symbolId,
        'resolves in the other registry',
      );
      assert.strictEqual(
        document.querySelectorAll(`#${symbolId}`).length,
        1,
        'injects the symbol once',
      );
    },
  );

  test('it enforces max concurrent loads and drains queued work', async function (assert) {
    const total = 40;
    const definitions = Array.from({ length: total }, (_, index) => {
      return makeDefinition({
        name: `icon-${index}` as IconName,
      });
    });

    const pendingResolvers: Array<(value: { default: string }) => void> = [];

    let startedLoads = 0;

    stubResolveLoader(service, () => {
      return () => {
        startedLoads++;
        return new Promise<{ default: string }>((resolve) => {
          pendingResolvers.push((value) => {
            resolve(value);
          });
        });
      };
    });

    for (const definition of definitions) {
      service.requestLoad(definition);
    }

    const maxConcurrent = (service as unknown as { _maxConcurrent: number })
      ._maxConcurrent;

    await waitUntil(() => startedLoads === maxConcurrent);

    assert.strictEqual(
      startedLoads,
      maxConcurrent,
      'only max concurrent loads start immediately',
    );

    while (startedLoads < total) {
      const activeBatch = pendingResolvers.splice(0);
      const startedLoadsBeforeBatch = startedLoads;

      for (const [index, resolve] of activeBatch.entries()) {
        const symbolId = `hds-icon-concurrency-${startedLoads}-${index}`;

        resolve({ default: `<symbol id="${symbolId}"></symbol>` });
      }

      await waitUntil(
        () => startedLoads > startedLoadsBeforeBatch || startedLoads === total,
      );
    }

    const remaining = pendingResolvers.splice(0);

    for (const [index, resolve] of remaining.entries()) {
      const symbolId = `hds-icon-concurrency-final-${index}`;

      resolve({ default: `<symbol id="${symbolId}"></symbol>` });
    }

    assert.strictEqual(
      startedLoads,
      total,
      'queued work is fully drained after active loads resolve',
    );
  });

  test('it marks a failed load as error and keeps symbol unresolved', async function (assert) {
    const definition = makeDefinition({ name: 'apps' as IconName });
    const loader = sinon.stub().rejects(new Error('load failed'));

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);

    await waitUntil(() => loader.calledOnce);

    assert.ok(loader.calledOnce, 'loader was attempted');
    assert.strictEqual(
      service.getSymbolId(definition),
      null,
      'returns null after a failed load',
    );

    service.requestLoad(definition);

    assert.ok(
      loader.calledOnce,
      'failed key is not re-queued once entry exists in the registry',
    );
  });

  test('it marks a failed load as loaded when its symbol is already in the document', async function (assert) {
    const root = ensureRoot();
    const definition = makeDefinition({ name: 'award' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);

    let rejectLoad: ((reason: Error) => void) | undefined;
    const loader = sinon.stub().returns(
      new Promise<{ default: string }>((_, reject) => {
        rejectLoad = reject;
      }),
    );

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);

    await waitUntil(() => loader.calledOnce);

    // another registry instance injects the symbol while this load is in flight
    const symbol = document.createElementNS(
      'http://www.w3.org/2000/svg',
      'symbol',
    );
    symbol.id = symbolId;
    root.appendChild(symbol);

    rejectLoad?.(new Error('load failed'));

    await waitUntil(() => service.getSymbolId(definition) !== null);

    assert.strictEqual(
      service.getSymbolId(definition),
      symbolId,
      'resolves to the symbol that is already in the document',
    );
  });

  test('it resolves a failed icon once another registry injects its symbol', async function (this: TestContext, assert) {
    this.owner.register(
      'service:hds-icon-registry-engine',
      HdsIconRegistryService,
    );
    const otherService = this.owner.lookup(
      'service:hds-icon-registry-engine',
    ) as HdsIconRegistryService;
    const definition = makeDefinition({ name: 'award' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);
    const failingLoader = sinon.stub().rejects(new Error('load failed'));

    stubResolveLoader(service, () => failingLoader as HdsIconLoader);
    stubResolveLoader(otherService, () => {
      return () =>
        Promise.resolve({ default: `<symbol id="${symbolId}"></symbol>` });
    });

    service.requestLoad(definition);

    await waitUntil(() => failingLoader.calledOnce);

    otherService.requestLoad(definition);

    await waitUntil(() => otherService.getSymbolId(definition) === symbolId);

    assert.strictEqual(
      service.getSymbolId(definition),
      symbolId,
      'resolves once the other registry injects the symbol',
    );
    assert.strictEqual(
      document.querySelectorAll(`#${symbolId}`).length,
      1,
      'injects the symbol once',
    );
  });

  test('it adds the sprite root when it is missing', async function (assert) {
    removeRoot();

    const definition = makeDefinition({ name: 'apps' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);
    const loader = sinon
      .stub()
      .resolves({ default: `<symbol id="${symbolId}"></symbol>` });

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);

    await waitUntil(() => service.getSymbolId(definition) === symbolId);

    const root = document.getElementById(ROOT_ID);

    assert.strictEqual(
      root?.parentElement?.id,
      'ember-testing',
      'adds the sprite root to #ember-testing',
    );
    assert.strictEqual(
      document.getElementById(symbolId)?.parentElement,
      root,
      'injects the symbol in the added sprite root',
    );
  });

  test('it adds the sprite root again when the cached one was removed', async function (assert) {
    const firstDefinition = makeDefinition({ name: 'apps' as IconName });
    const firstSymbolId = makeSymbolIdFromDefinition(firstDefinition);
    const secondDefinition = makeDefinition({ name: 'airport' as IconName });
    const secondSymbolId = makeSymbolIdFromDefinition(secondDefinition);

    stubResolveLoader(service, (definition) => {
      const symbolId = makeSymbolIdFromDefinition(definition);

      return sinon.stub().resolves({
        default: `<symbol id="${symbolId}"></symbol>`,
      }) as HdsIconLoader;
    });

    service.requestLoad(firstDefinition);

    await waitUntil(
      () => service.getSymbolId(firstDefinition) === firstSymbolId,
    );

    removeRoot();

    service.requestLoad(secondDefinition);

    await waitUntil(
      () => service.getSymbolId(secondDefinition) === secondSymbolId,
    );

    const root = document.getElementById(ROOT_ID);

    assert.strictEqual(
      root?.parentElement?.id,
      'ember-testing',
      'adds a new sprite root to #ember-testing',
    );
    assert.strictEqual(
      document.getElementById(secondSymbolId)?.parentElement,
      root,
      'injects the symbol in the new sprite root',
    );
    assert.strictEqual(
      document.getElementById(firstSymbolId)?.parentElement,
      root,
      'moves the symbols loaded before to the new sprite root',
    );
  });

  test('it warns when sprite root cannot be added and icon remains unresolved', async function (assert) {
    removeRoot();

    // without `#ember-testing` there is nowhere to add the sprite root in tests
    const getElementById = document.getElementById.bind(document);

    sinon
      .stub(document, 'getElementById')
      .callsFake((id: string) =>
        id === 'ember-testing' ? null : getElementById(id),
      );

    const definition = makeDefinition({ name: 'apps' as IconName });
    const symbolId = makeSymbolIdFromDefinition(definition);
    const loader = sinon
      .stub()
      .resolves({ default: `<symbol id="${symbolId}"></symbol>` });

    stubResolveLoader(service, () => loader as HdsIconLoader);

    // count only this warning, other code can warn too while the test runs
    const spriteRootWarning = sinon
      .stub(console, 'warn')
      .withArgs(sinon.match(/Sprite root element/));

    service.requestLoad(definition);

    await waitUntil(() => loader.calledOnce);
    await waitUntil(() => spriteRootWarning.calledOnce);

    assert.ok(loader.calledOnce, 'loader still runs');
    assert.ok(
      spriteRootWarning.calledOnce,
      'warns once when sprite root is missing',
    );
    assert.strictEqual(
      service.getSymbolId(definition),
      null,
      'icon remains unresolved when no sprite root exists',
    );
  });

  test('it generates a carbon symbol id without size in the key', async function (assert) {
    const definition = makeDefinition({
      library: HdsIconLibraryValues.Carbon,
      name: 'calendar' as IconName,
    });
    const loader = sinon
      .stub()
      .resolves({ default: '<symbol id="hds-icon-carbon-calendar"></symbol>' });

    stubResolveLoader(service, () => loader as HdsIconLoader);

    service.requestLoad(definition);

    await waitUntil(
      () => service.getSymbolId(definition) === 'hds-icon-carbon-calendar',
    );

    assert.strictEqual(
      service.getSymbolId(definition),
      'hds-icon-carbon-calendar',
      'carbon key excludes size from the generated symbol id',
    );
    assert.notStrictEqual(
      service.getSymbolId(definition),
      'hds-icon-carbon-calendar-16',
      'carbon key does not include size suffix',
    );
  });
});
