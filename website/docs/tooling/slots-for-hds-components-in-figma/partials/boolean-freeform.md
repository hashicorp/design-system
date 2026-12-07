## Boolean freeform-content

Slots support customizable freeform content, acting as an alternative for the ***genericInstance*** in Helios Figma components. Enable the ***hasSlot*** property to expose a customizable content area with pre-defined structure; enabling designers to add, remove, or reorder content in the slot without detaching the instance. 

!!! Info 

Rather than replacing the ***genericInstance*** in Helios Figma components, the boolean ***hasSlot*** property is supported in parallel to ensure the component is backwards compatible and custom content using the ***genericInstance*** is not overwritten. 

!!! 


<!-- 
IMAGE WILL BE INSERTED USING THE TWO LINES BELOW, CAPTION ALREADY UPDATED. 
----

![](/assets/tooling/design-tooling-figma-plugin/overview-figma-plugin-menu.png)

<Doc::ImageCaption @text=" Properties panel showcasing a Boolean slot property" />

-->

Components that use repeated slots: 
* Alert 
* Application State 
* Page Header 
* Stepper / Stepper List 
* Toast 
* Dialog Primitive 