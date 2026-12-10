## Boolean freeform-content

Slots support freeform content, acting as an alternative for the ***genericInstance*** in Helios Figma components. Use the ***hasSlot*** Boolean property to enable this freeform content area where designers can add, remove, or reorder content without detaching the instance. 

![](/assets/tooling/slots-for-hds-components/boolean-freeform-slot-example.png)

<Doc::ImageCaption @text=" Properties panel showcasing a Boolean slot property" />

!!! Info 
To prevent breaking changes, ***hasSlot*** and ***genericInstance*** Booleans coexist within the listed components. This allows users to continue working with existing ***genericInstance*** content, opt into using slots, or use both approaches. 
!!!

Components that use repeated slots: 
* Alert 
* Application State 
* Page Header 
* Stepper / Stepper List 
* Toast 
* Dialog Primitive 