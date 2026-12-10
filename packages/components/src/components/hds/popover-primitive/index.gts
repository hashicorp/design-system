/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { assert, warn } from '@ember/debug';
import { next } from '@ember/runloop';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { hash } from '@ember/helper';

import type { ModifierLike } from '@glint/template';
import type Owner from '@ember/owner';

import registerEvent from '../../../modifiers/hds-register-event.ts';
import anchoredPositionModifier from '../../../modifiers/hds-anchored-position.ts';

import type { HdsAnchoredPositionOptions } from '../../../modifiers/hds-anchored-position.ts';
import type { HdsPopoverPrimitiveForceStates } from './types.ts';

export interface HdsPopoverPrimitiveSignature {
  Args: {
    isOpen?: boolean;
    enableSoftEvents?: boolean;
    enableClickEvents?: boolean;
    boundary?: HdsAnchoredPositionOptions['boundary'];
    onOpen?: () => void;
    onClose?: () => void;
    onFocusOut?: () => void;
    forceState?: HdsPopoverPrimitiveForceStates;
    returnFocusTo?: string;
  };
  Blocks: {
    default: [
      {
        setupPrimitiveContainer: ModifierLike<SetupPrimitiveContainerModifier>;
        setupPrimitiveToggle: ModifierLike<SetupPrimitiveToggleModifier>;
        setupPrimitivePopover: ModifierLike<SetupPrimitivePopoverModifier>;
        toggleElement?: HTMLButtonElement;
        popoverElement?: HTMLElement;
        isOpen: boolean;
        showPopover: () => void;
        hidePopover: (event?: Event) => void;
        togglePopover: () => void;
        boundary?: HdsAnchoredPositionOptions['boundary'];
      },
    ];
  };
}

interface SetupPrimitiveContainerModifier {
  Element: HTMLElement;
}

export interface SetupPrimitiveToggleModifier {
  Element: HTMLButtonElement;
}

export interface SetupPrimitivePopoverModifier {
  Element: HTMLElement;
  Args: {
    Positional: [];
    Named: { anchoredPositionOptions?: HdsAnchoredPositionOptions };
  };
}

export default class HdsPopoverPrimitive extends Component<HdsPopoverPrimitiveSignature> {
  @tracked private _isOpen;
  @tracked private _isClosing = false;
  @tracked private _anchoredPositionOptions?: HdsAnchoredPositionOptions;
  private _containerElement?: HTMLElement;
  private _toggleElement?: HTMLButtonElement;
  private _popoverElement?: HTMLElement;
  // this will enable "soft" events for the toggle ("hover" and "focus")
  enableSoftEvents = this.args.enableSoftEvents ?? false;
  // this will enable "click" events for the toggle
  enableClickEvents = this.args.enableClickEvents ?? false;
  private _timer?: ReturnType<typeof setTimeout> | null;
  private _cleanupAnchoredPosition?: () => void;
  // used to cache forceState value, so setupPrimitivePopover can avoid tracking forceState
  private _currentForceState = this.args.forceState;
  private _isReturningFocus = false;
  private _isSwitchingMode = false;
  private _previousIsOpen?: boolean;
  // true while a mouse/touch press is in progress, used to tell pointer focus loss apart from keyboard focus loss
  private _isPointerDown = false;
  // set when focus leaves container during pointer press, so close waits until the press ends
  private _isCloseDeferred = false;

  constructor(owner: Owner, args: HdsPopoverPrimitiveSignature['Args']) {
    super(owner, args);
    // prioritize forceState over isOpen
    if (this._currentForceState !== undefined) {
      this._isOpen = this._currentForceState === 'open';
    } else {
      this._isOpen = this.args.isOpen ?? false;
    }
  }

  willDestroy(): void {
    super.willDestroy();
    this._cleanupAnchoredPosition?.();
  }

  setupPrimitiveContainer = modifier<SetupPrimitiveContainerModifier>(
    (element: HTMLElement): (() => void) => {
      this._containerElement = element;

      // we register the "soft" events
      if (this.enableSoftEvents) {
        // @ts-expect-error: known issue with type of invocation
        registerEvent(this._containerElement, [
          'mouseenter',

          this.onMouseEnter,
        ]);
        // @ts-expect-error: known issue with type of invocation
        registerEvent(this._containerElement, [
          'mouseleave',

          this.onMouseLeave,
        ]);
        // @ts-expect-error: known issue with type of invocation
        registerEvent(this._containerElement, ['focusin', this.onFocusIn]);
      }
      // we always want the focusOut event
      // @ts-expect-error: known issue with type of invocation
      registerEvent(this._containerElement, ['focusout', this.onFocusOut]);

      // track pointer presses anywhere in the page, listener runs before focus moves
      // listens for capture phase, so presses are counted even if the element stops propagation
      document.addEventListener(
        'pointerdown',
        this.onDocumentPointerDown,
        true
      );
      document.addEventListener('pointerup', this.onDocumentPointerEnd, true);
      document.addEventListener(
        'pointercancel',
        this.onDocumentPointerEnd,
        true
      );

      // note: reading `@forceState` here (via `_syncForceState`) makes this modifier track it, so the modifier re-runs and re-syncs the popover state whenever `@forceState` changes
      this._syncForceState();

      return () => {
        document.removeEventListener(
          'pointerdown',
          this.onDocumentPointerDown,
          true
        );
        document.removeEventListener(
          'pointerup',
          this.onDocumentPointerEnd,
          true
        );
        document.removeEventListener(
          'pointercancel',
          this.onDocumentPointerEnd,
          true
        );
      };
    }
  );

  private _syncForceState(): void {
    // cache value in currentForceState, so setupPrimitivePopover can avoid tracking forceState
    this._currentForceState = this.args.forceState;

    if (
      this._currentForceState === undefined ||
      this._popoverElement === undefined
    ) {
      return;
    }

    // so that an explicit forceState change overrides the mouse-leave close delay for soft events
    if (this._timer) {
      clearTimeout(this._timer);
    }

    // close before switching modes, so close handling (e.g. returnFocusTo) can run as usual
    if (
      this._currentForceState === 'close' &&
      this._popoverElement.matches(':popover-open')
    ) {
      this.hidePopover();
    }

    if (this._popoverElement.popover !== 'auto') {
      // browser will automatically close an open popover when its mode changes
      // use isSwitchingMode flag to suppress beforetoggle while this happens
      this._isSwitchingMode = true;
      this._popoverElement.popover = 'auto';
      this._isSwitchingMode = false;
    }

    if (
      this._currentForceState === 'open' &&
      !this._popoverElement.matches(':popover-open')
    ) {
      this.showPopover();
    }
  }

  setupPrimitiveToggle = modifier<SetupPrimitiveToggleModifier>(
    (element: HTMLButtonElement) => {
      this._toggleElement = element;

      assert(
        `The toggle element of "Hds::PopoverPrimitive" must be a <button>; element received: <${element.tagName.toLowerCase()}>`,
        element instanceof HTMLButtonElement
      );

      this._linkToggleAndPopover();

      // Return a teardown function to clean up the modifier's side effects.
      // This is a safeguard against bugs where this element might be
      // cached and re-parented in the DOM, rather than being fully destroyed.
      return () => {
        element.removeAttribute('aria-controls');
        element.removeAttribute('popovertarget');
      };
    }
  );

  setupPrimitivePopover = modifier<SetupPrimitivePopoverModifier>(
    (
      element: HTMLElement,
      _positional,
      named: { anchoredPositionOptions?: HdsAnchoredPositionOptions }
    ): void | (() => void) => {
      // aside from initial render, setup modifier reruns for changes to isOpen or element changes
      const isNew = element !== this._popoverElement;
      // update component reference
      this._popoverElement = element;

      // We need to create a popoverId in order to connect the popover and the toggle with aria-controls
      // and an id is needed to implement `onclick` event listeners
      if (!element.id) {
        element.id = guidFor(this);
      }

      // Register "onBeforeToggle" + "onToggle" callback functions to be called when a native 'toggle' event is dispatched
      // registered before applying state, so closes triggered below are handled
      element.addEventListener('beforetoggle', this.onBeforeTogglePopover);
      element.addEventListener('toggle', this.onTogglePopover);

      const isOpen = this.args.isOpen;
      // to make sure popover mode is only set to manual on new element setup or isOpen value changing to true
      // used when forceState isn't defined and isOpen = true
      const isOpenChanged = isNew || isOpen !== this._previousIsOpen;
      this._previousIsOpen = isOpen;

      // any defined forceState value should take precedence over isOpen
      // use currentForceState which caches value of forceState, so we can avoid having modifier rerun every time forceState changes
      if (this._currentForceState !== undefined) {
        if (isNew) {
          element.popover = 'auto';

          if (this._currentForceState === 'open') {
            element.showPopover();
          } else {
            element.hidePopover();
          }
        }
        // this should be an extremely edge case, but in the case the popover needs to be initially forced to be open
        // we need to use the "manual" state to support the case of multiple "menus" opened at the same time
        // IMPORTANT! if a "popover" is set to "open" with a "manual" state, then it can't be closed via `esc` and `click outside`
      } else if (isOpen) {
        if (isOpenChanged) {
          if (element.popover !== 'manual') {
            // switching the mode of an open popover closes it, use isSwitchingMode flag to suppress beforetoggle it while this happens
            this._isSwitchingMode = true;
            element.popover = 'manual';
            this._isSwitchingMode = false;
          }

          element.showPopover();
        }
        // for new element where no forceState is set and/or isOpen is set to false
        // also handles @isOpen changing from true to false, since changing the mode will make the browser close the popover for us
      } else if (element.popover !== 'auto') {
        element.popover = 'auto';
      }

      // if prev element had isOpen = true, a newly swapped in element that starts closed fires no toggle event
      // so reconcile the isOpen state to reflect new element
      if (isNew && !element.matches(':popover-open')) {
        // need to defer to next runloop because this._isOpen already read in this render
        // eslint-disable-next-line ember/no-runloop
        next((): void => {
          if (this.isDestroying || this.isDestroyed) {
            return;
          }

          if (this._isOpen && !this._popoverElement?.matches(':popover-open')) {
            this._isOpen = false;
          }
        });
      }

      // we need to spread the argument because if it's set via `{{ hash … }}` Ember complains when we overwrite one of its values
      if (named.anchoredPositionOptions) {
        this._anchoredPositionOptions = {
          ...named.anchoredPositionOptions,
        };
      }

      this._linkToggleAndPopover();

      return () => {
        element.removeEventListener('beforetoggle', this.onBeforeTogglePopover);
        element.removeEventListener('toggle', this.onTogglePopover);
      };
    }
  );

  // Apply the `hds-anchored-position` modifier to the "popover" element
  // (notice: this function runs the first time when the element the modifier was applied to is inserted into the DOM, and it autotracks while running.
  // Any tracked values that it accesses will be tracked, including the arguments it receives, and if any of them changes, the function will run again)
  // This modifiers uses the Floating UI library to provide:
  // - positioning of the "popover" in relation to the "toggle"
  // - collision detection (optional)
  private _applyAnchoredPositionModifier(): void {
    if (
      this._toggleElement !== undefined &&
      this._popoverElement !== undefined
    ) {
      // eslint-disable-next-line ember/no-runloop
      next((): void => {
        if (this.isDestroying || this.isDestroyed) {
          return;
        }

        // Called as a function, the modifier hands its teardown back to us
        // instead of Ember, so we have to run it before reapplying and on destroy
        this._cleanupAnchoredPosition?.();
        // @ts-expect-error: known issue with type of invocation
        this._cleanupAnchoredPosition = anchoredPositionModifier(
          this._popoverElement, // element the modifier is attached to
          [this._toggleElement], // positional arguments
          this._anchoredPositionOptions // named arguments
        ) as () => void;
      });
    }
  }

  private _linkToggleAndPopover(): void {
    if (
      this._toggleElement === undefined ||
      this._popoverElement === undefined
    ) {
      return;
    }

    const popoverId = this._popoverElement.id;

    this._toggleElement.setAttribute('aria-controls', popoverId);

    if (this.enableClickEvents) {
      this._toggleElement.setAttribute('popovertarget', popoverId);
    } else {
      this._toggleElement.removeAttribute('popovertarget');
    }

    this._applyAnchoredPositionModifier();
  }

  showPopover = (): void => {
    try {
      if (this._popoverElement) {
        this._popoverElement.showPopover();
      }
    } catch (error) {
      warn(
        `The invocation of \`showPopover\` for the popover element caused an unexpected error: ${JSON.stringify(
          error
        )}`,
        {
          id: 'hds-popover.show-popover-action.invocation-failed',
        }
      );
    }
  };

  // the event may be passed by the `on` modifier, so we need to keep it as an argument here
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  hidePopover = (_event?: Event): void => {
    try {
      if (this._popoverElement) {
        this._popoverElement.hidePopover();
      }
    } catch (error) {
      warn(
        `The invocation of \`hidePopover\` for the popover element caused an unexpected error: ${JSON.stringify(
          error
        )}`,
        {
          id: 'hds-popover.hide-popover-action.invocation-failed',
        }
      );
    }
  };

  togglePopover = (): void => {
    try {
      if (this._popoverElement) {
        this._popoverElement.togglePopover();
      }
    } catch (error) {
      warn(
        `The invocation of \`togglePopover\` for the popover element caused an unexpected error: ${JSON.stringify(
          error
        )}`,
        {
          id: 'hds-popover.toggle-popover-action.invocation-failed',
        }
      );
    }
  };

  // fired just _before_ the "popover" is shown or hidden
  onBeforeTogglePopover = (event: ToggleEvent): void => {
    if (this._isSwitchingMode) {
      return;
    }

    if (event.newState === 'closed') {
      // we need this flag to check if it's in the "closing" process,
      // because the browser automatically returns the focus to the "trigger" button
      // and this would re-open immediately the popover because of the `focusin` event
      this._isClosing = true;

      // set focus to another element before popover closes, so focus isnt lost
      const { returnFocusTo } = this.args;
      if (returnFocusTo && this._popoverElement) {
        const returnFocusTarget = document.getElementById(returnFocusTo);

        if (
          returnFocusTarget &&
          this._popoverElement.contains(document.activeElement)
        ) {
          // browser will synchronously fire `focusout` when the focus moves to the new element
          // use isReturningFocus flag to suppress onFocusOut while this happens
          this._isReturningFocus = true;
          returnFocusTarget.focus();
          this._isReturningFocus = false;
        }
      }
    }
  };

  // fired just _after_ the "popover" is shown or hidden
  onTogglePopover = (event: ToggleEvent): void => {
    // the browser combines toggle events in the same task, so if open + close or close + open are called,
    // return bc there's no effective state change, but make sure _isOpen is in sync
    if (event.oldState === event.newState) {
      this._isOpen = event.newState === 'open';

      // beforetoggle may have flagged a close, so reset it
      this._isClosing = false;
      return;
    }

    if (event.newState === 'open') {
      this._isOpen = true;

      // we call the "onOpen" callback if it exists (and is a function)
      const { onOpen } = this.args;
      if (typeof onOpen === 'function') {
        onOpen();
      }
    } else {
      this._isOpen = false;

      // reset the "isClosing" flag (the `toggle` event is fired _after_ the popover is closed)
      this._isClosing = false;

      // if the popover was initially forced to be open (using the "manual" state) then revert its status to `auto` once the user interacts with it
      if (this.args.isOpen) {
        if (this._popoverElement) {
          this._popoverElement.popover = 'auto';
        }
      }

      // we call the "onClose" callback if it exists (and is a function)
      const { onClose } = this.args;
      if (typeof onClose === 'function') {
        onClose();
      }
    }
  };

  onMouseEnter = (): void => {
    if (this._timer) {
      clearTimeout(this._timer);
    }
    this.showPopover();
  };

  onFocusIn = (): void => {
    // don't re-open the popover if the focus is returned because the closing
    if (!this._isClosing) {
      if (this._timer) {
        clearTimeout(this._timer);
      }
      this.showPopover();
    }
  };

  onMouseLeave = (): void => {
    this._timer = setTimeout((): void => this.hidePopover(), 500);
  };

  onFocusOut = (event: FocusEvent): void => {
    // to avoid triggering a second hide when moving focus to another element with returnFocusTo
    if (this._isReturningFocus) {
      return;
    }

    if (this._containerElement) {
      let isFocusStillInside = false;
      if (
        event.relatedTarget &&
        // if the related target is not part of the disclosed content we close the disclosed container
        this._containerElement.contains(event.relatedTarget as Node)
      ) {
        isFocusStillInside = true;
      } else if (
        document.activeElement &&
        // due to inconsistent implementation of relatedTarget across browsers we use the activeElement as a fallback
        this._containerElement.contains(document.activeElement)
      ) {
        isFocusStillInside = true;
      }
      // if the target receiving the focus is _not_ part of the disclosed content we close the disclosed container
      if (!isFocusStillInside) {
        const { onFocusOut } = this.args;
        if (!event.relatedTarget && typeof onFocusOut === 'function') {
          onFocusOut();
          return;
        }

        // when focus leaves container bc of a pointer press, wait until the press ends to close popover
        // without this, onFocusOut runs during pointerdown, so hidePopover + onClose run BEFORE the external pressed element's click handler
        // (e.g. onClose updates @forceState first, so an external toggle bound to @forceState sees closed and mistakenly reopens the popover)
        if (this._isPointerDown) {
          this._isCloseDeferred = true;
          return;
        }

        this.hidePopover();
      }
    }
  };

  onDocumentPointerDown = (): void => {
    this._isPointerDown = true;
  };

  // fired on pointerup or pointercancel
  onDocumentPointerEnd = (): void => {
    this._isPointerDown = false;

    if (!this._isCloseDeferred) {
      return;
    }
    this._isCloseDeferred = false;

    if (this._containerElement?.contains(document.activeElement)) {
      return;
    }

    // if browser's light dismiss has already closed the auto popover, skip hidePopover
    if (!this._popoverElement?.matches(':popover-open')) {
      return;
    }

    // queue toggle event for next task, where onClose is called
    this.hidePopover();
  };

  <template>
    {{yield
      (hash
        setupPrimitiveContainer=this.setupPrimitiveContainer
        setupPrimitiveToggle=this.setupPrimitiveToggle
        setupPrimitivePopover=this.setupPrimitivePopover
        toggleElement=this._toggleElement
        popoverElement=this._popoverElement
        isOpen=this._isOpen
        showPopover=this.showPopover
        hidePopover=this.hidePopover
        togglePopover=this.togglePopover
        boundary=@boundary
      )
    }}
  </template>
}
