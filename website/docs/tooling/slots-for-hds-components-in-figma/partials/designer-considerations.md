## Designer considerations

A new Boolean property, ***hasSlot***, would be introduced alongside the existing ***hasGenericInstance*** and ***hasMedia*** properties to support customizable content in applicable components. Rather than replacing generics or instance swaps, slots extend the existing component configuration model. This approach helps preserve existing designs and reduces the risk of breaking content overrides in Figma, allowing consumers to adopt slots without disrupting their current work. 

### Preferred instance lists

Certain slots within components require users to use only component instances from the **preferred instance list**. Approved instances are selected to ensure alignment with the intended component behavior and maintain design consistency. 

If an instance outside of the approved list is used, it will be flagged and the following message will appear: 

>*"This slot contains non-preferred instances. Click the slot to view available options."*

To remove non-preferred instances, either: 
* Delete them directly from the **Layers** panel, or 
* Select the component, click the **Limit** badge, select **View Layers**, and then delete the instance or press **Backspace/Delete** on your keyboard. 

### Fix layout configurations

#### Auto-Layout configuration 
Some components may require designers to adjust certain auto-layout properties after inserting content into a slot. This may include modifying width, height, or gap spacing to ensure the component layout remains consistent and behaves as intended. 

#### Variant mismatches
Some inserted instances may default to a different variant than expected (for example, Small instead of Medium). After insertion, review the selected variant and update it as needed to maintain consistency with the surrounding component content. 

#### Hidden variants in lists
As mentioned, slots enable users to add, remove, rearrange, and resize content within a component without detaching it. In the past, components such as lists relied on hidden layers to accommodate varying amounts of content. With slots, users can simply add or remove instances as needed, eliminating the need for this workaround. 

To help keep layers organized, we recommend deleting any hidden or unused items that are no longer needed. This helps reduce clutter in the Layers panel and makes component management easier. 
<!-- 
IMAGE WILL BE INSERTED USING THE TWO LINES BELOW, CAPTION ALREADY UPDATED. 
----

![](/assets/tooling/design-tooling-figma-plugin/overview-figma-plugin-menu.png)

<Doc::ImageCaption @text="Example of a dropdown components's hidden list items" />

-->