---
"@hashicorp/design-system-components": major
---

<!-- START components/form/super-select -->
`SuperSelect` - Upgraded `ember-power-select` from 8.12.0 to 9.0.3, which requires `ember-basic-dropdown` 9.

To migrate:
- **This change fails silently:** components passed to `@selectedItemComponent` now receive the selected option as `@selected` instead of `@option`. A component that still reads `@option` renders nothing, with no error or warning. Search your app for `@option` in these components and replace it with `@selected`.
- Install `ember-basic-dropdown` `^9.0.1`, which is a peer dependency, and make sure `@glimmer/component` is `^2.2.1` or later, which `ember-power-select` 9 requires.
- Upgrade `@ember/test-helpers` to `^5.7.0`, which `ember-power-select` and `ember-basic-dropdown` 9 require as a peer dependency.
- Import the `ember-basic-dropdown` styles before the `ember-power-select` styles, because `ember-power-select` no longer includes them. With Sass, make sure both `node_modules/ember-basic-dropdown` and `node_modules/ember-power-select` are in `sassOptions.includePaths` in `ember-cli-build.js`, then add `@use "ember-basic-dropdown";` before `@use "ember-power-select";`. With CSS, import `node_modules/ember-basic-dropdown/dist/vendor/ember-basic-dropdown.css`, and change the `ember-power-select` path to `node_modules/ember-power-select/dist/vendor/ember-power-select.css`.
- Components can no longer be passed by name as strings to `@selectedItemComponent`, `@placeholderComponent`, `@beforeOptionsComponent`, `@afterOptionsComponent`, `@optionsComponent` or `@triggerComponent`. Pass the component itself.
- `@options` and `@selected` no longer accept Ember `ArrayProxy`, `ObjectProxy` or `PromiseProxy` instances. Pass native arrays or promises instead.
- When "Clear selected" is used in `SuperSelect::Multiple`, `@onChange` now receives an empty array instead of `null`.
- The options list and the "after options" content are now wrapped in a `div.ember-power-select-options-wrapper` element. Update custom CSS or test selectors that rely on them being direct children of the dropdown content.

The signatures of the `Base` and `Field` components are now generic over the option type (`T`) and the `@extra` type (`TExtra`), which are inferred from `@options` and `@extra`. As a result:
- The yielded option, `@selected`, `@onChange`, `@search` and the other callbacks are typed with the option type, so `{{! @glint-expect-error }}` comments around yielded options must be removed, because Glint reports unused ones as errors.
- `@selected` must be an option, `undefined` or (in `SuperSelect::Multiple`) an array of options. `null` is no longer accepted.
- `@onChange` in `SuperSelect::Single` receives `T | undefined`.
- Custom components passed to `@selectedItemComponent` and similar arguments must match the signatures from `ember-power-select/types` (for example `PowerSelectSelectedItemSignature<T>`), using the same option type as `@options`. For `SuperSelect::Multiple`, set the third type parameter to `true` (for example `PowerSelectSelectedItemSignature<T, TExtra, true>`).
- Import the `Select` type from `ember-power-select/types` instead of `ember-power-select/components/power-select`.
- The `@multiple` argument was removed from the signatures, since the component type already determines it.
<!-- END -->

<!-- START components/form/key-value-inputs -->
`KeyValueInputs` - The yielded `SuperSelectSingle` and `SuperSelectMultiple` components keep the generic types of the `SuperSelect` `Base` components, so their options are typed from `@options`. The `SuperSelect` migration steps also apply to these components, including the stricter `@selected` and `@onChange` types and removing `{{! @glint-expect-error }}` comments around yielded options.
<!-- END -->

<!-- START components/segmented-group -->
`SegmentedGroup` - The yielded `SuperSelectSingle` and `SuperSelectMultiple` components keep the generic types of the `SuperSelect` `Base` components, so their options are typed from `@options`. The `SuperSelect` migration steps also apply to these components, including the stricter `@selected` and `@onChange` types and removing `{{! @glint-expect-error }}` comments around yielded options.
<!-- END -->
