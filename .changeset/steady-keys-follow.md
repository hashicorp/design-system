---
"@hashicorp/design-system-components": patch
---

<!-- START components/table/advanced-table -->
`AdvancedTable` - Fixed issue where changing a row's `@selectionKey` while the row stayed rendered left the old key in `selectedRowsKeys`, alongside the new one. The row also keeps its position in `selectedRowsKeys`.
<!-- END -->
