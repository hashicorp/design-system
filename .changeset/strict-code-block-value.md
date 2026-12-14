---
"@hashicorp/design-system-components": major
---

<!-- START components/code-block -->
`CodeBlock` - Passing `null` to `@value` now throws an assertion error instead of rendering an empty block. Consumers should pass a string (for example `""`) while data is loading.
<!-- END -->
