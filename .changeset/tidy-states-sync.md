---
"@hashicorp/design-system-components": major
---

<!-- START utilities/disclosure-primitive -->
`DisclosurePrimitive` - Replaced internal usage of `@ember/render-modifiers` with `ember-modifier`. This also affects `Accordion` and `Reveal`.
<!-- END -->

<!-- START components/dropdown -->
`Dropdown` - Replaced internal usage of `@ember/render-modifiers` in `ToggleIcon` by deriving the image fallback from `@imageSrc`. An `@imageSrc` that failed to load is tried again once a different image has loaded or failed, but not when `@imageSrc` is only removed and set again.
<!-- END -->

<!-- START components/app-side-nav -->
`AppSideNav` - Replaced internal usage of `@ember/render-modifiers` with `ember-modifier` in `PortalTarget`.
<!-- END -->
