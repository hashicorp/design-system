---
"@hashicorp/design-system-components": minor
---

<!-- START utilities/composite -->
`Composite` - Refined focus and keyboard handling:

-Added a `selected` argument to the `item` modifier. When focus is outside the composite, the selected item is the entry point.
-Changed arrow keys that aren't used for navigation by the configured orientation to keep their default browser behavior.
<!-- END -->

<!-- START components/filter-bar -->
`FilterBar` - Refactored filter tabs to use the `Composite` utility component for accessible keyboard navigation.
<!-- END -->

<!-- START components/stepper/nav -->
`StepperNav` - Refactored the interactive variant to use the `Composite` utility component for accessible keyboard navigation.
<!-- END -->

<!-- START components/tabs -->
`Tabs` - Refactored the tab list to use the `Composite` utility component for accessible keyboard navigation.
<!-- END -->