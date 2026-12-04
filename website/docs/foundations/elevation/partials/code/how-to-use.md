!!! Information

**A note about versions**

The tokens used here refer to `v7.0` or above of the components package, and `v6.0` or above of the tokens package. If you are using an older version, refer to the [documentation for your version](/whats-new/release-notes).

!!!

## How to use these styles

You can apply an `elevation` or `surface` effect to an element via **design tokens** or **CSS helper classes**.

!!! Warning

**Consumer responsibility**

Note that `border-radius` is not included with this token and needs to be set according to the specs of the UI element.
!!!

### Design tokens

Use the `elevation` and `surface` [design tokens](/foundations/tokens) directly in your CSS definitions. Note that they can only be used with the `box-shadow` property.

[[code-snippets/elevation-tokens]]

#### Available CSS variables

##### Elevation variables
<!-- algolia-ignore-start -->
<Doc::VarsList @items={{this.cssVariables.elevations}} />
<!-- algolia-ignore-end -->

##### Surface variables
<!-- algolia-ignore-start -->
<Doc::VarsList @items={{this.cssVariables.surfaces}} />
<!-- algolia-ignore-end -->


### CSS helper classes

1. Ensure you’ve imported the relevant CSS file. 

[[code-snippets/elevation-imports]]

2. Use a predefined CSS helper class.


[[code-snippets/elevation-helper-class-usage]]

#### Available CSS helper classes

##### Elevation helpers
<!-- algolia-ignore-start -->
<Doc::VarsList @items={{this.cssHelpers.elevations}} />
<!-- algolia-ignore-end -->

##### Surface helpers
<!-- algolia-ignore-start -->
<Doc::VarsList @items={{this.cssHelpers.surfaces}} />
<!-- algolia-ignore-end -->
