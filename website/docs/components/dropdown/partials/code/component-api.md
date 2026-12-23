## Component API

The Dropdown component is composed of different child components each with their own APIs:

- The Dropdown component
    - Optional header and footer
- Toggle components to open/close the Dropdown
    - ToggleButton
    - ToggleIcon
- ListItem components, to build the Dropdown’s list items
    - Description
    - Generic
    - Interactive
    - Separator
    - Title

### Dropdown

<Doc::ComponentApi as |C|>
  <C.Property @name="<[D].ToggleButton>" @type="yielded component">
    `Dropdown::Toggle::Button` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].ToggleIcon>" @type="yielded component">
    `Dropdown::Toggle::Icon` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Header>" @type="yielded component">
    `Dropdown::Header` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Title>" @type="yielded component">
    `Dropdown::ListItem::Title` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Description>" @type="yielded component">
    `Dropdown::ListItem::Description` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Separator>" @type="yielded component">
    `Dropdown::ListItem::Separator` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Interactive>" @type="yielded component">
    `Dropdown::ListItem::Interactive` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].CopyItem>" @type="yielded component">
    `Dropdown::ListItem::CopyItem` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Checkmark>" @type="yielded component">
    `Dropdown::ListItem::Checkmark` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Checkbox>" @type="yielded component">
    `Dropdown::ListItem::Checkbox` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Radio>" @type="yielded component">
    `Dropdown::ListItem::Radio` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Generic>" @type="yielded component">
    `Dropdown::ListItem::Generic` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="<[D].Footer>" @type="yielded component">
    `Dropdown::Footer` yielded as contextual component (see below).
  </C.Property>
  <C.Property @name="[D].close" @type="function">
    Function to programmatically close the Dropdown yielded to the content.
    <br/><br/>
    If this function is invoked using an `\{{on "click"}}` modifier applied to the `ListItem::Interactive` element, there is a quirky behavior of the Ember `<LinkTo>` component which requires a workaround to have the events executed in the right order (this happens only if it has a `@route` argument). Read more about the issue and a possible solution [in this GitHub comment](https://github.com/hashicorp/design-system/pull/399#issuecomment-1171186772).
  </C.Property>
  <C.Property @name="listPosition" @type="string" @values={{array "bottom-left" "bottom-right" "top-left" "top-right" }} @default="bottom-right">
    _Notice: If `@enableCollisionDetection` is set, the list will automatically flip position to remain visible when near the edges of the screen regardless of the starting placement._
  </C.Property>
  <C.Property @name="isInline" @type="boolean" @default="false">
    If an `@isInline` parameter is provided, then the element will be displayed as `inline-block` (useful to achieve specific layouts like in a container with right alignment). Otherwise, it will have a `block` layout.
  </C.Property>
  <C.Property @name="enableCollisionDetection" @type="boolean" @default="false">
    Setting it to `true` will automatically flip the list position to remain visible when near the edges of the viewport.
  </C.Property>
  <C.Property @name="isOpen" @type="boolean" @default="false">
    Controls if the list should be rendered initially opened.
    <br />
    <br />
    _Notice: In this case, the list can't be dismissed via `esc` or clicking outside until the end user has interacted with it (it's in a "manual" state). To render the list initially opened while keeping it dismissible, use `forceState` instead._
  </C.Property>
  <C.Property @name="forceState" @type="enum" @values={{array "open" "close" }}>
    Programmatically controls the visibility of the list. Applies on initial render and whenever the value changes. Takes precedence over `isOpen`.
    <br />
    <br />
    _Notice: The list can still be opened or closed by the end user (e.g., via the toggle, `esc`, or clicking outside). Use `onOpen` and `onClose` to keep the value passed to `forceState` in sync, otherwise the value may become stale._
  </C.Property>
  <C.Property @name="returnFocusTo" @type="string">
    The `id` of the element where the focus should be returned when the list is closed while focus is inside it.
  </C.Property>
  <C.Property @name="width" @type="string" @valueNote="any valid CSS width (px, rem, etc)">
    By default, the Dropdown List has a `min-width` of `200px` and a `max-width` of `400px`, so it adapts to the content size. If a `@width` parameter is provided then the list will have a fixed width.
    <br/><br/>We discourage the use of percentage values for this argument. The Dropdown list is [a `popover` element](https://developer.mozilla.org/en-US/docs/Web/HTML/Global_attributes/popover), so relative units use `document` as a reference (not the parent element), meaning percentage values act similar to `vw`.
    If `@matchToggleWidth` is set, `@width` is overridden.
  </C.Property>
  <C.Property @name="height" @type="string" @valueNote="any valid CSS height (px, rem, etc)">
    If a `@height` parameter is provided then the list will have a max-height.
  </C.Property>
  <C.Property @name="matchToggleWidth" @type="boolean" @default="false">
    Sets the Dropdown List’s width to match the width of the Toggle. It overrides the `@width` value if set.
  </C.Property>
  <C.Property @name="preserveContentInDom" @type="boolean" @default="false">
    Controls if the content is always rendered in the DOM, even when the dropdown is closed.
  </C.Property>
  <C.Property @name="onOpen" @type="function">
    A callback function invoked (if provided) when the list is opened.
  </C.Property>
  <C.Property @name="onClose" @type="function">
    A callback function invoked (if provided) when the list is closed.
  </C.Property>
  <C.Property @name="onFocusOut" @type="function">
    A callback function invoked (if provided) when the list loses focus, and focus does not move to another element.
    <br />
    <br />
    _Notice: Focus can be lost if content inside the dropdown is removed dynamically. This callback should be used to set focus to another element if this occurs. Without this callback the dropdown will close automatically when focus is lost._
  </C.Property>
  <C.Property @name="boundary" @type="Boundary | string">
    Provides an option to specify a parent or ancestor container element to act as the boundary for collision detection vs. the browser window boundaries which is the default. The value provided must be either a `Boundary` type as specified in the [Floating UI library documentation](https://floating-ui.com/docs/detectoverflow#options) or an id string for the boundary container element.
    <br />
    <br />
    Must be used in conjunction with setting `enableCollisionDetection` to `true`.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

### Contextual components

#### [D].ToggleButton

The `Dropdown::Toggle::Button` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="text" @required={{true}} @type="string">
    Text of the ToggleButton. If no text value is defined, an error will be thrown.
  </C.Property>
  <C.Property @name="color" @type="enum" @values={{array "primary" "secondary" "secondary-muted" }} @default="primary">
    _Notice: `secondary-muted` is visually identical to `secondary` for the HDS theme, but differs for Carbon themes._
  </C.Property>
  <C.Property @name="size" @type="enum" @values={{array "medium" "small" }} @default="medium"/>
  <C.Property @name="isFullWidth" @type="boolean" @default="false">
    Indicates that a button should take up the full width of the parent container.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="count" @type="string | number">
    Displays an optional count indicator using the [Badge Count](/components/badge-count) component.
  </C.Property>
  <C.Property @name="badge" @type="string">
    Displays an optional badge indicator using the [Badge](/components/badge) component.
  </C.Property>
  <C.Property @name="badgeIcon" @type="string">
    Appends an icon to the optional badge indicator. Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].ToggleIcon

The `Dropdown::Toggle::Icon` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="text" @required={{true}} @type="string">
    Value of `aria-label` for the ToggleIcon. If no text value is defined, an error will be thrown.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="hasChevron" @type="boolean" @default="true">
    Per design, `false` is only currently allowed when the "more-horizontal" or "more-vertical" icons are used; it is set to `true` by default.
  </C.Property>
  <C.Property @name="imageSrc" @type="string"/>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].Header / [D].Footer

The `Dropdown::Header` / `Dropdown::Footer` components, yielded as contextual components.

Note: if the Dropdown content exceeds the height of the container, the header and footer remain fixed while the list of items adjusts its height.

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of the Dropdown header/footer.
  </C.Property>
  <C.Property @name="hasDivider" @type="boolean" @default="false" />
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].Title

The `Dropdown::ListItem::Title` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="text" @required={{true}} @type="string">
    Text to be used for the title. If no text value is defined, an error will be thrown.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].Description

The `Dropdown::ListItem::Description` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="text" @required={{true}} @type="string">
    Text to be used for the description. If no text value is defined, an error will be thrown.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].Separator

The `Dropdown::ListItem::Separator` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>

#### [D].Interactive

The `Dropdown::ListItem::Interactive` component, yielded as contextual component.

It internally uses the [`Hds::Interactive`](/utilities/interactive) utility component. For more details about this component API, please refer to [its documentation page](/utilities/interactive?tab=code#component-api).

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of `interactive` block.
  </C.Property>
  <C.Property @name="<[I].Badge>" @type="yielded component">
    The `Badge` component, yielded as contextual component inside `interactive` blocks of the `Dropdown`. It exposes the same API as the [`Badge` component](/components/badge).
  </C.Property>
  <C.Property @name="color" @type="enum" @values={{array "action" "critical" }} @default="action">
    Color applied to the text and (optional) icons.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Leading icon. Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="trailingIcon" @type="string">
    Trailing icon. Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="isLoading" @type="boolean" @default="false">
    Controls if the item is in “loading” state. When in this state, the item is not actually interactive, but you can pass the other expected arguments for the item (they’re simply ignored).
  </C.Property>
  <C.Property @name="href">
    URL passed to the `<a>` element.
  </C.Property>
  <C.Property @name="isHrefExternal" @type="boolean">
    Controls whether or not the `<a>` link is external. When left `undefined` or explicitly set to `true` it adds the `target="_blank"` and `rel="noopener noreferrer"` attributes to the `<a>` tag (for security reasons).
  </C.Property>
  <C.Property @name="route/models/model/query/current-when/replace">
    Parameters passed as arguments to the `<LinkTo/LinkToExternal>` component.
  </C.Property>
  <C.Property @name="isRouteExternal" @type="boolean" @default="false">
    Controls if the “LinkTo” is external to the Ember engine ([more details here](https://ember-engines.com/docs/link-to-external)) in which case it will use a `<LinkToExternal>` instead of a simple `<LinkTo>` for the @route.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
    <br/><br/>
    In this component, the `...attributes` are not supported on the root element (an `<li>` element) but on the underlying element/component (`<button>`, `<a>`, `<LinkTo>` or `<LinkToExternal>` depending on the `@route/@href` arguments).
  </C.Property>
</Doc::ComponentApi>

#### [D].CopyItem

The `Dropdown::ListItem::CopyItem` component, yielded as contextual component.

It internally uses the [`Copy::Snippet`](/components/copy/snippet) component. For more details about this component API, please refer to [its documentation page](/components/copy/snippet?tab=code#component-api).

<Doc::ComponentApi as |C|>
  <C.Property @name="copyItemTitle" @type="string">
    Displays a title above the text to be copied.
  </C.Property>
  <C.Property @name="text" @required={{true}} @type="string">
    Text to be copied. If no text value is defined, an error will be thrown.
    <br><br>
    _Notice: this argument is forwarded (as `textToCopy`) to the [`Copy::Snippet` component](/components/copy/snippet?tab=code#component-api)._
  </C.Property>
  <C.Property @name="isTruncated" @type="boolean" @default="true">
    Constrains text to one line and truncates it based on available width. Text will only be truncated if it does not fit within the available space.
    <br><br>
    Please be aware there are [serious accessibility concerns](/components/copy/snippet?tab=accessibility) with using this feature.
    <br><br>
    _Notice: this argument is forwarded to the [`Copy::Snippet` component](/components/copy/snippet?tab=code#component-api)._
  </C.Property>
</Doc::ComponentApi>

#### [D].Checkmark

The `Dropdown::ListItem::Checkmark` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of the element.
  </C.Property>
  <C.Property @name="selected" @type="boolean" @default="false">
    Displays a checkmark symbol indicating the current selection.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="count" @type="string | number">
    Displays an optional count indicator.
  </C.Property>
  <C.Property @name="href">
    URL passed to the `<a>` element.
  </C.Property>
  <C.Property @name="isHrefExternal" @type="boolean">
    Indicates whether or not the `<a>` link is external. When left `undefined` or explicitly set to `true` it adds the `target="_blank"` and `rel="noopener noreferrer"` attributes to the `<a>` tag (for security reasons).
  </C.Property>
  <C.Property @name="route/models/model/query/current-when/replace">
    Parameters passed as arguments to the `<LinkTo/LinkToExternal>` component.
  </C.Property>
  <C.Property @name="isRouteExternal" @type="boolean" @default="false">
    Controls if the “LinkTo” is external to the Ember engine ([more details here](https://ember-engines.com/docs/link-to-external)) in which case it will use a `<LinkToExternal>` instead of a simple `<LinkTo>` for the @route.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  <br/><br/>
    In this component, the `...attributes` are not supported on the root element (an `<li>` element) but on the underlying element/component (`<button>`, `<a>`, `<LinkTo>` or `<LinkToExternal>` depending on the `@route/@href` arguments).
  </C.Property>
</Doc::ComponentApi>

#### [D].Checkbox

The `Dropdown::ListItem::Checkbox` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of the element, to be used in the item as label for the input control.
  </C.Property>
  <C.Property @name="id" @type="string">
    Input control’s `id` attribute.
    <br/><br/>
    By default, the `id` is automatically generated by the component. Use this argument to pass a custom `id`.
  </C.Property>
  <C.Property @name="value" @type="string">
    Input control’s `value` attribute.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="count" @type="string | number">
    Displays an optional count indicator.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
    <br/><br/>
    The attributes will be applied to the `<input>` element. This means you can use all the standard HTML attributes of the `<input>` element and all the usual Ember techniques for event handling, validation, etc.
    <br/><br/>
    Examples of HTML attributes: `name`, `placeholder`, `disabled`, `readonly`, `required`. See [the whole list of HTML attributes](https://developer.mozilla.org/en-US/docs/Web/HTML/Element/input#attributes). Examples of Ember modifiers: `\{{on "input" [do something]}}`, `\{{on "change" [do something]}}`, `\{{on "blur" [do something]}}`.
  </C.Property>
</Doc::ComponentApi>

#### [D].Radio

The `Dropdown::ListItem::Radio` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of the element, to be used in the item as label for the input control.
  </C.Property>
  <C.Property @name="id" @type="string">
    Input control’s `id` attribute.
    <br/><br/>
    By default, the `id` is automatically generated by the component. Use this argument to pass a custom `id`.
  </C.Property>
  <C.Property @name="value" @type="string">
    Input control’s `value` attribute.
  </C.Property>
  <C.Property @name="icon" @type="string">
    Acceptable value: any [icon](/icons/library) name.
  </C.Property>
  <C.Property @name="count" @type="string | number">
    Displays an optional count indicator.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
    <br/><br/>
    The attributes will be applied to the `<input>` element. This means you can use all the standard HTML attributes of the `<input>` element and all the usual Ember techniques for event handling, validation, etc.
    <br/><br/>
    Examples of HTML attributes: `name`, `placeholder`, `disabled`, `readonly`, `required`. See [the whole list of HTML attributes](https://developer.mozilla.org/en-US/docs/Web/HTML/Element/input#attributes). Examples of Ember modifiers: `\{{on "input" [do something]}}`, `\{{on "change" [do something]}}`, `\{{on "blur" [do something]}}`.
  </C.Property>
</Doc::ComponentApi>

#### [D].Generic

The `Dropdown::ListItem::Generic` component, yielded as contextual component.

<Doc::ComponentApi as |C|>
  <C.Property @name="yield">
    Elements passed as children are yielded as inner content of the ListItem. When using the “generic” ListItem, the product team is responsible for implementing the layout and accessibility.
  </C.Property>
  <C.Property @name="...attributes">
    This component supports use of [`...attributes`](https://guides.emberjs.com/release/in-depth-topics/patterns-for-components/#toc_attribute-ordering).
  </C.Property>
</Doc::ComponentApi>
