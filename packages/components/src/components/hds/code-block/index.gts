/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { assert } from '@ember/debug';
import { renderSettled } from '@ember/renderer';
import { htmlSafe } from '@ember/template';
import { guidFor } from '@ember/object/internals';
import { isDestroyed, isDestroying } from '@ember/destroyable';
import { waitForPromise } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { hash } from '@ember/helper';
import { on } from '@ember/modifier';
import { service } from '@ember/service';
import style from 'ember-style-modifier';

import type { SafeString } from '@ember/template';
import type { WithBoundArgs } from '@glint/template';
import hdsT from '../../../helpers/hds-t.ts';

import { HdsCodeBlockLanguageValues } from './types.ts';
import HdsCodeBlockCopyButton from './copy-button.gts';
import HdsButton from '../button/index.gts';
import HdsCodeBlockTitle from './title.gts';
import HdsCodeBlockDescription from './description.gts';
import {
  encodeCode,
  getPrism,
  loadPrism,
  normalizeWhitespace,
} from './prism.ts';

import type { HdsCodeBlockTitleSignature } from './title.gts';
import type { HdsCodeBlockDescriptionSignature } from './description.gts';
import type { HdsCodeBlockLanguages } from './types.ts';
import type { HdsCopyButtonSignature } from '../copy/button/index.gts';
import type HdsIntlService from '../../../services/hds-intl.ts';

export const LANGUAGES: HdsCodeBlockLanguages[] = Object.values(
  HdsCodeBlockLanguageValues
);

export interface HdsCodeBlockSignature {
  Args: {
    ariaLabel?: string;
    ariaLabelledBy?: string;
    ariaDescribedBy?: string;
    hasCopyButton?: boolean;
    hasLineNumbers?: boolean;
    hasLineWrapping?: boolean;
    highlightLines?: string;
    lineNumberStart?: number;
    isStandalone?: boolean;
    language?: HdsCodeBlockLanguages;
    maxHeight?: string;
    value: string;
    copyButtonText?: HdsCopyButtonSignature['Args']['text'];
    onCopy?: HdsCopyButtonSignature['Args']['onSuccess'];
    copySuccessMessageText?: HdsCopyButtonSignature['Args']['ariaMessageText'];
  };
  Blocks: {
    default: [
      {
        Title?: WithBoundArgs<typeof HdsCodeBlockTitle, 'didInsertNode'>;
        Description?: WithBoundArgs<
          typeof HdsCodeBlockDescription,
          'didInsertNode'
        >;
      },
    ];
  };
  Element: HTMLDivElement;
}

export default class HdsCodeBlock extends Component<HdsCodeBlockSignature> {
  @service declare readonly hdsIntl: HdsIntlService;

  // shows the unhighlighted code (e.g. for copying) until prism has loaded
  @tracked private _prismCode: SafeString = htmlSafe(encodeCode(this.code));
  @tracked private _isExpanded: boolean = false;
  @tracked private _codeContentHeight: number = 0;
  @tracked private _codeContainerHeight: number = 0;
  @tracked private _titleId: string | undefined;
  @tracked private _descriptionId: string | undefined;

  // Generates a unique ID for the code content
  private _preCodeId = 'pre-code-' + guidFor(this);
  private _preCodeElement!: HTMLPreElement;
  private _observer!: ResizeObserver;

  // If a code block is hidden from view, and made visible after load, the Prism code needs to be re-run
  private _setUpCodeObserver = modifier((element: HTMLElement) => {
    this._preCodeElement = element.querySelector(
      '.hds-code-block__code'
    ) as HTMLPreElement;
    this._observer = new ResizeObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.contentBoxSize) {
          this._updateCodeHeights();
          this._updatePrismPlugins();
        }
      });
    });
    this._observer.observe(element);

    return () => {
      this._observer.disconnect();
    };
  });

  private _setUpCodeBlockCode = modifier((element: HTMLElement) => {
    this._isExpanded = false; // reset expanded state on updates
    this.setPrismCode(element);
    return () => {};
  });

  get ariaLabelledBy(): string | undefined {
    if (this.args.ariaLabel !== undefined) {
      return;
    }

    return this.args.ariaLabelledBy ?? this._titleId;
  }

  get ariaDescribedBy(): string | undefined {
    return this.args.ariaDescribedBy ?? this._descriptionId;
  }

  // code text content for the CodeBlock
  get code(): string {
    const code = this.args.value;

    assert(
      '@value for "Hds::CodeBlock" must have a valid value',
      code !== undefined && code !== null
    );

    return code;
  }

  get maxHeight(): string | undefined {
    return this._isExpanded ? 'none' : this.args.maxHeight;
  }

  // Shows overlay footer if maxHeight is set and the pre tag content height is greater than the pre tag height
  get showFooter(): boolean {
    if (this.args.maxHeight) {
      return this._codeContentHeight > this._codeContainerHeight;
    }
    return false;
  }

  // Name of coding language used within CodeBlock for syntax highlighting
  get language(): HdsCodeBlockLanguages | undefined {
    return this.args.language ?? undefined;
  }

  // Displays line numbers if true
  get hasLineNumbers(): boolean {
    return this.args.hasLineNumbers ?? true;
  }

  // Make CodeBlock container corners appear rounded (the standalone variation)
  get isStandalone(): boolean {
    return this.args.isStandalone ?? true;
  }

  // Make text content wrap to multiple lines
  get hasLineWrapping(): boolean {
    return this.args.hasLineWrapping ?? false;
  }

  registerTitleElement = (
    element: HdsCodeBlockTitleSignature['Element']
  ): void => {
    this._titleId = element.id;
  };

  registerDescriptionElement = (
    element: HdsCodeBlockDescriptionSignature['Element']
  ): void => {
    this._descriptionId = element.id;
  };

  setPrismCode = (element: HTMLElement): void => {
    const code = this.code;
    const language = this.language;

    if (code.length > 0) {
      void waitForPromise(this._highlightCode(element, code, language));
    } else if (this._prismCode.toString().length > 0) {
      void waitForPromise(this._clearCode(element));
    }
  };

  private _clearCode = async (element: HTMLElement): Promise<void> => {
    await Promise.resolve();

    if (this._isTornDown || this.code.length > 0) {
      return;
    }

    this._prismCode = htmlSafe('');

    const lineNumbers = element.querySelector('.line-numbers-rows');
    if (lineNumbers !== null) {
      element.removeChild(lineNumbers);
    }

    this._preCodeElement
      ?.querySelectorAll('.line-highlight')
      .forEach((node) => node.remove());

    await renderSettled();

    if (!this._isTornDown) {
      this._updateCodeHeights();
    }
  };

  private _highlightCode = async (
    element: HTMLElement,
    code: string,
    language: HdsCodeBlockLanguages | undefined
  ): Promise<void> => {
    try {
      const prism = await loadPrism();

      if (this._isTornDown || this.code !== code) {
        return;
      }

      const normalizedCode = normalizeWhitespace(prism, code);
      const grammar = language ? prism.languages[language] : undefined;

      if (language && grammar) {
        this._prismCode = htmlSafe(
          prism.highlight(normalizedCode, grammar, language)
        );
      } else {
        this._prismCode = htmlSafe(encodeCode(normalizedCode));
      }

      // Existing line numbers must be removed in order to be updated correctly
      const lineNumbers = element.querySelector(
        '.line-numbers-rows'
      ) as HTMLElement;
      if (lineNumbers) {
        element.removeChild(lineNumbers);
      }

      if (this.args.highlightLines) {
        this._prismCode = this._addHighlightSrOnlyText(
          this._prismCode.toString()
        );
      }

      // Force prism-line-numbers plugin initialization, required for Prism.highlight usage
      // See https://github.com/PrismJS/prism/issues/1234
      prism.hooks.run('complete', {
        code: normalizedCode,
        element,
      });

      // the heights and prism plugins have to be measured against the rendered code
      await renderSettled();

      if (this._isTornDown) {
        return;
      }

      this._updateCodeHeights();
      this._updatePrismPlugins();
    } catch {
      // e.g. a prism chunk failed to download
      if (this._isTornDown || this.code !== code) {
        return;
      }

      this._prismCode = htmlSafe(encodeCode(code));

      await renderSettled();

      if (!this._isTornDown) {
        this._updateCodeHeights();
      }
    }
  };

  private get _isTornDown(): boolean {
    return isDestroying(this) || isDestroyed(this);
  }

  private _updateCodeHeights = (): void => {
    if (!this._isExpanded) {
      // Get the actual height & the content height of the preCodeElement
      this._codeContentHeight = this._preCodeElement?.scrollHeight ?? 0;
      this._codeContainerHeight = this._preCodeElement?.clientHeight ?? 0;
    }
  };

  private _updatePrismPlugins = (): void => {
    const prism = getPrism();

    // the resize observer can fire before prism has loaded or while the code is empty
    if (prism === undefined || this.code.length === 0) {
      return;
    }

    if (this.hasLineNumbers && prism.plugins['lineNumbers']) {
      // eslint-disable-next-line @typescript-eslint/no-unsafe-call, @typescript-eslint/no-unsafe-member-access
      prism.plugins['lineNumbers'].resize(this._preCodeElement);
    }

    // Force prism-line-highlight plugin initialization
    // Context: https://github.com/hashicorp/design-system/pull/1749#discussion_r1374288785
    if (this.args.highlightLines) {
      // we piggy-back on the plugin's `resize` event listener to trigger a new call of the `highlightLines` function: https://github.com/PrismJS/prism/blob/master/plugins/line-highlight/prism-line-highlight.js#L337
      if (window) window.dispatchEvent(new Event('resize'));
    }
  };

  toggleExpanded = (): void => {
    this._isExpanded = !this._isExpanded;
  };

  // Logic for determining where line highlighting starts and ends taken from Prism.js plugin source code
  // Context: https://github.com/PrismJS/prism/blob/19f8de66b0f3a79aedbbf096081a4060fc0e80af/src/plugins/line-highlight/prism-line-highlight.ts#L82
  private _addHighlightSrOnlyText = (code: string): SafeString => {
    const NEW_LINE_EXP = /\n(?!$)/g;
    const lines = code.split(NEW_LINE_EXP);
    const numLines = lines.length;
    const lineOffset = (this.args.lineNumberStart ?? 1) - 1;
    const startText = this.hdsIntl.t(
      'hds.components.code-block.highlight-start',
      {
        default: 'highlight start',
      }
    );
    const endText = this.hdsIntl.t('hds.components.code-block.highlight-end', {
      default: 'highlight end',
    });
    const highlightStart = `<span class="sr-only">${startText}</span>`;
    const highlightEnd = `<span class="sr-only">${endText}</span>`;

    const ranges = this.args.highlightLines
      ?.replace(/\s+/g, '')
      .split(',')
      .filter(Boolean);

    if (ranges && ranges.length > 0) {
      const highlightedLines = [] as { start: number; end: number }[];

      ranges.forEach((currentRange) => {
        const range = currentRange.split('-');
        const start = +range[0]! - lineOffset;
        let end = range[1] ? +range[1] - lineOffset : start;
        end = Math.min(numLines, end);
        highlightedLines.push({
          start: start,
          end: end,
        });
      });

      highlightedLines.forEach((line) => {
        lines[line.start - 1] = highlightStart + lines[line.start - 1];
        lines[line.end - 1] = lines[line.end - 1] + highlightEnd;
      });

      return htmlSafe(lines.join('\n'));
    } else {
      return htmlSafe(code);
    }
  };

  get classNames(): string {
    // Currently there is only one theme so the class name is hard-coded.
    // In the future, additional themes such as a "light" theme could be added.
    const classes = ['hds-code-block', 'hds-code-block--theme-dark'];

    if (this.language) {
      classes.push(`language-${this.language}`);
    }

    if (this.isStandalone === true) {
      classes.push('hds-code-block--is-standalone');
    }

    if (this.hasLineWrapping === true) {
      classes.push('hds-code-block--has-line-wrapping');
    }

    // Note: Prism.js is using the specific class name "line-numbers" to determine implementation of line numbers in the UI
    if (this.hasLineNumbers) {
      classes.push('line-numbers');
    }

    if (this.showFooter) {
      classes.push('hds-code-block--has-overlay-footer');
    }

    if (this._isExpanded) {
      classes.push('hds-code-block--is-expanded');
    }

    if (this.args.hasCopyButton) {
      classes.push('hds-code-block--has-copy-button');
    }

    return classes.join(' ');
  }

  <template>
    <div class={{this.classNames}} ...attributes {{this._setUpCodeObserver}}>
      <div class="hds-code-block__header">
        {{~yield
          (hash
            Title=(component
              HdsCodeBlockTitle didInsertNode=this.registerTitleElement
            )
          )
        ~}}
        {{~yield
          (hash
            Description=(component
              HdsCodeBlockDescription
              didInsertNode=this.registerDescriptionElement
            )
          )
        ~}}
      </div>
      <div class="hds-code-block__body">
        {{! content within pre tag is whitespace-sensitive; do not add new lines! }}
        <pre
          class="hds-code-block__code"
          {{style maxHeight=this.maxHeight}}
          data-line={{if this.code @highlightLines}}
          data-start={{@lineNumberStart}}
          id={{this._preCodeId}}
          aria-label={{@ariaLabel}}
          aria-labelledby={{this.ariaLabelledBy}}
          aria-describedby={{this.ariaDescribedBy}}
          tabindex="0"
        ><code {{this._setUpCodeBlockCode}}>
            {{~this._prismCode~}}
          </code></pre>

        {{#if @hasCopyButton}}
          <HdsCodeBlockCopyButton
            @targetToCopy="#{{this._preCodeId}}"
            aria-describedby={{this._preCodeId}}
            @text={{@copyButtonText}}
            @onCopy={{@onCopy}}
            @copySuccessMessageText={{@copySuccessMessageText}}
          />
        {{/if}}
      </div>
      {{#if this.showFooter}}
        <div class="hds-code-block__overlay-footer">
          <HdsButton
            class="hds-code-block__height-toggle-button"
            @text={{if
              this._isExpanded
              (hdsT
                "hds.components.code-block.height-toggle-button.show-less"
                default="Show less code"
              )
              (hdsT
                "hds.components.code-block.height-toggle-button.show-more"
                default="Show more code"
              )
            }}
            @color="secondary-muted"
            @icon={{if this._isExpanded "unfold-close" "unfold-open"}}
            @size="small"
            {{on "click" this.toggleExpanded}}
          />
        </div>
      {{/if}}
    </div>
  </template>
}
