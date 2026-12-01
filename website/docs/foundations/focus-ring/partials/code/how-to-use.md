!!! Information

**A note about versions**

The tokens used here refer to `v7.0` or above of the components package, and `v6.0` or above of the tokens package. If you are using an older version, refer to the [documentation for your version](/whats-new/release-notes).

!!!

## How to use this style

We recommend applying the “focus-ring” style to an element using the **design token** provided as a custom CSS property.

!!! Warning

**Consumer responsibility**

Note that `border-radius` is not included with this token and needs to be set according to the specs of the UI element. Consider using `inherit`.
!!!

### Design tokens (recommended)

Use the `--hds-focus-ring-box-shadow-action` [design token](/foundations/tokens) directly in your CSS definitions. Note that it can only be used with the `box-shadow` property.

[[code-snippets/focus-ring-token-usage]]

### CSS helper classes

The CSS helper class `.hds-focus-ring-box-shadow` is a wrapper of the design token. It’s likely you’ll need to use this helper class in composition with other classes (instead of directly in a template) because it’s connected to the element’s “focused” pseudo-state.

To use this class, ensure you’ve imported the relevant CSS file:

[[code-snippets/focus-ring-imports]]

## Examples

### Border radius

<div class="hds-focus-ring-box-shadow-action" style="margin-bottom: 16px;">
  <Doc::Placeholder @text="no radius" @width="100" @height="100" @background="transparent" />
</div>

<div class="hds-focus-ring-box-shadow-action" style="margin-bottom: 16px; border-radius: 5px;">
  <Doc::Placeholder @text="with border radius" @width="100" @height="100" @background="transparent" />
</div>

### Colors

<div class="hds-focus-ring-box-shadow-action" style="margin-bottom: 16px;">
  <Doc::Placeholder @text="action" @width="100" @height="100" @background="transparent" />
</div>

<div class="hds-focus-ring-box-shadow-critical" style="margin-bottom: 16px;">
  <Doc::Placeholder @text="critical" @width="100" @height="100" @background="transparent" />
</div>
