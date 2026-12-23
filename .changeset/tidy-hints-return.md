---
"@hashicorp/design-system-components": patch
---

<!-- START components/form/primitives -->
`Form::Field`, `Form::Fieldset` - Fixed issue where conditionally hiding `HelperText` or `CharacterCount` left its ID in the control's `aria-describedby`, and showing it again listed the ID twice. The IDs now also follow the order of the elements in the DOM.
<!-- END -->

<!-- START components/form/key-value-inputs -->
`Form::KeyValueInputs` - Fixed issue where conditionally hiding `HelperText` left its ID in `aria-describedby`, and showing it again listed the ID twice. The IDs now also follow the order of the elements in the DOM.
<!-- END -->
