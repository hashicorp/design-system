---
"@hashicorp/design-system-components": patch
---

<!-- START components/code-block -->
`CodeBlock` - Changed Prism.js to load when the first code block renders instead of when the app loads. This fixes `Prism is not defined` errors and missing line numbers in apps built with Vite 8 (Rolldown), and moves Prism.js out of the app's initial bundle. Apps no longer need to set a global `Prism` (e.g. `globalThis.Prism = Prism`) for code blocks to work.
<!-- END -->
