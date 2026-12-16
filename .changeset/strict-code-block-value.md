---
"@hashicorp/design-system-components": major
---

<!-- START components/code-block -->
`CodeBlock` - Changed `@value` to throw an assertion error when passed `null` instead of rendering an empty block, and updated the assertion message to reference `@value`. Consumers should pass a string (for example `""`) while data is loading; transitioning `@value` to `""` now also clears previously rendered code and line numbers.
<!-- END -->
