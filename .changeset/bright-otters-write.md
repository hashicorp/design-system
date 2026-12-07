---
"@hashicorp/design-system-components": major
---

<!-- START components/form/textarea -->
`Form::Textarea` - Replaced Ember's built-in `Textarea` with a native HTML element in Base, Field, and contextual KeyValueInputs usage.

Removed implicit two-way `@value` updates. Consumers must explicitly update their state from `input` events to keep saved values, validation, and character counts in sync. Applications that dispatch `change` without `input` must also handle `change`. The `v8/textarea` codemod migrates straightforward `.hbs`, `.gts`, and `.gjs` bindings, updates backing classes, and reports cases requiring manual review.

These changes also affect multiline `Form::MaskedInput::Base`, `Form::MaskedInput::Field`, and contextual `Form::KeyValueInputs` `MaskedInput` controls. Add explicit value write-back handlers and update selectors to target `hds-form-textarea`, `hds-form-masked-input__control`, or application classes.

Removed the built-in `ember-text-area` and `ember-view` classes. Use `hds-form-textarea` or application classes instead.

`Form::Textarea::Base` no longer generates an `id`; supply one when associating a label with the textarea.
<!-- END -->
