---
"@hashicorp/design-system-components": major
---

<!-- START components/form/primitives -->
`Form::HelperText`, `Form::Error` and `Form::CharacterCount` - Replaced internal usage of `@ember/render-modifiers` with `ember-modifier`. Their undocumented `@onInsert` and `@onRemove` arguments now run with autotracking, so they run again when a different function is passed.
<!-- END -->

<!-- START components/code-editor -->
`CodeEditor` - Replaced internal usage of `@ember/render-modifiers` with `ember-modifier` in `Title` and `Description`. The undocumented `@onInsert` argument of `Title` and `Description` now runs with autotracking, so it runs again when a different function is passed.
<!-- END -->
