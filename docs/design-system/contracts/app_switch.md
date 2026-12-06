# AppSwitch

Status: provisional. Read-only current source: Games Downloads `23115:71541`, its generated Switch description and `implementation/source-20261128/downloads.context.txt` in the Games report.

The visible On switch is 48×28, radius 14, inset 2, with a 24×24 white knob (radius 12), a 14 px check and a black 24% shadow (y=1, blur=3). Disabled opacity is 40%. The interaction envelope is at least 48×48. D-326 uses the generated shared 220ms easeInOutCubic change for the track, knob and check together. A reversal begins from the current visual position. Reduced Motion applies the endpoint immediately. The caller still supplies the controlled state, which accessibility reports immediately.

The saved Figma Downloads Tour step 5 (`23115:82355`, Stage 48 source capture) confirms an accent-blue check glyph inside the white knob. Resolve its tint from the same source paint as the On track; it is not black.

API: `elementId`, optional `runtimeLocator`, accessible `label`, `AppSwitchState { off, on }`, nullable `ValueChanged<AppSwitchState> onChanged` and optional `focusNode`. Null callback disables interaction. Theme is resolved internally. There are no visual override parameters.

On Dark is source-backed. Off uses the existing Surface Container/Highest role and omits the check, with the knob at directional start. Light uses existing theme roles. Off/Light visual acceptance remains open under D-215; component-set source nodes returned by context are not selectable through the read-only connector. Do not describe these states as verified Figma twins.

Use Flutter's shared PressAction for pointer/keyboard handling and an explicit toggled semantics node. The visual stays fixed while the surrounding row may grow at 2× text. Directional knob alignment mirrors in RTL. No product or localization imports.

```json
{
  "componentId": "control.switch",
  "sourceNode": "23115:71541",
  "status": "provisional",
  "axes": {"state": ["off", "on"], "disabled": [false, true]},
  "metrics": {"width": 48, "height": 28, "knob": 24, "inset": 2, "radius": 14, "check": 14, "minimumHitTarget": 48},
  "sourceConfirmed": ["dark.on"],
  "pending": ["dark.off", "light", "focus visual", "original downloaded icon comparison"]
}
```
