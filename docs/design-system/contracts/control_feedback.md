# Control feedback

D-260 adds optional activation and text-edit events to the shared interaction contract. The app supplies event handlers through the ControlFeedback ThemeExtension. PressAction reports an activation before forwarding an enabled control's existing callback. AppTextField reports a text-edit event before forwarding its existing onChanged callback.

Handlers receive an event kind. Field contents, element labels, account data and backend outcomes stay with their existing owners. The product app resolves device preferences and the platform adapter. Consumers can leave the extension absent.

The control's existing identity, source mapping, paint, press motion, focus, hit region, semantics and Gallery variant continue to describe its rendered state. This extension is interaction data. The DS package owns the event contract and imports neither product state nor platform plugins.

Consumer errors are isolated by the product's feedback service. A haptic request must allow the control's existing action to continue. A cancelled pointer gesture and an inactive control produce no activation.

The package regression covers pointer activation, cancellation, inactive controls and manual field edits through the actual shared controls. Existing component Gallery entries and golden suites remain the rendered-reference cases.
