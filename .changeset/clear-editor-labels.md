---
"@hashicorp/design-system-components": patch
---

<!-- START components/code-editor -->
`CodeEditor` - Fixed issue where removing the `Title` or `Description` left its ID in the textbox's `aria-labelledby` or `aria-describedby`, and changes to the `aria-label`, `aria-labelledby` or `aria-describedby` sources after the editor loaded were not applied.
<!-- END -->
