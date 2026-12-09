# Settings Address source instances

Read-only file fIJ70UuEUkL93YMFsNeket, EN Dark v2. Scope: list227315, Manual227388/227447 and the shared fields in Details227356/227413. Source contexts/renders are retained in docs/reports/setting/evidence/phase-07/source. D-271 owns provider/backend scope; D-272 records provisional behavior.

Layer2: existing ProfileBackBar, ProfilePageHeading, PageScaffold viewport, SettingsRow/AppSwitch and AppButton. New single-owner AddressPageLayout, AddressSavedCard, AddressKindChoices, AddressInputField and AddressSteps remain in feature presentation/widgets. Layer3 AccountAddressesScreen/manual form and AccountAddressActions own localization, route context, input normalization, account scope and requests. No new public DS widget is introduced.

Existing generated metrics/text tokens exactly cover the shared source dimensions:16px page/card inset,12px list/card gap,16px card radius,40px icon tile with12px radius,32px Edit plate with10px radius and original18px Edit SVG. Source card styles are English/Baseline/Label-Medium16/20, Status-Medium10/12, Variant/Body-Medium14/18 and Variant/Body-Small12/14. Dynamic address, recipient and postal data stay server-supplied and caller-formatted.

Manual fields reuse14px input padding,16px radius,1.5px stroke,12px label/input and icon/text gap,24px original glyph,104px multiline minimum,8px label inset and6px label/indicator gap. Fixed interface copy is localized. Input/cursor/selection and focus use existing source color roles. Four required fields normalize numeric digits only when constructing the wire draft; the original free address remains user text. Error/empty/validation copy is provisional under D-272.

Home/Work/Other source pills use36px minimum height,18px radius,12px start/14px end inset,8px block inset,20px original glyph,6px content gap and2px label inset. Selection reuses Sky/900 and Sky/100 already captured in the Profile token family. Existing press feedback remains enabled. The complete Step Wizard was exported read-only as an exact402×17 SVG, preserving round stroke caps that were distorted by stretching the small standalone dot exports. Its source layout is16.01px; the existing16px token reserves the slot and only transparent export tail extends beyond it. This subpixel layout remainder is explicit, not a new global override.

Thirteen exact original artwork instances are hashed in design/figma/2026-12-02_settings-address-instances/artwork.json and emitted by the existing Account artwork generator. Original root dimensions and bytes are retained. No source map screenshot is used as a working map. The Details increment below adds no artwork; the actual map and native location capability remain open.

The viewport host pins the source footer above actual keyboard insets, scrolls body content and constrains medium/expanded width with existing adaptive tokens. Native system keyboard/status/home controls remain OS-owned. Test captures are evidence only, not product goldens or final acceptance.

## Details increment — D-276

Details227356 reuses the source Back bar, complete Step Wizard, page heading, category choices, required fields and pinned46px Save. AddressMapPreview is a feature-owned layer2 slot using the existing140px extent and16px radius. Its runtime explicitly displays a localized unavailable state until a real renderer is supplied; the source map and Edit on map overlay are not claimed implemented. This medium-impact gap keeps visual acceptance open. No static map screenshot or provider credential enters product assets.

The source Details form has no default switch; its value comes from the backend selection. Its multiline field includes the source1px MultilineHeight layout column and12px gap, using existing tokens; the same source column also applies to Manual. Postal display uses locale digits and five/five grouping, while Save normalizes to10 ASCII digits. Source identities bind Details heading/steps/fields to227356/227361/227377/227379/227380/227381. Existing shared transition and Reduced Motion behavior remain unchanged.

Layer3 loads AddressMapSelection by opaque ID from authenticated account data, clears draft controllers on account replacement, validates the selection and returns a typed server-confirmed AccountAddress. Unsupported/missing/foreign selections cannot open an editable form. Editing the address text clears the stale coordinate and selection. Review route: /account/address-details?selection=<opaque-id>. This route is an integration surface; Add/Menu/Shop map entry remains inactive. The source comparison and204-case focused regression are linked in the Phase07 report. No new public DS component or golden baseline was introduced.

The later D-277 Map chrome/route increment is specified in [Address Map instances](settings_address_map_instances.md). Add is now capability-gated and remains inactive in the ordinary app because no real renderer is configured. The Map review route can enter Manual, while its injected test renderer verifies the Details route/result forwarding. This does not establish actual provider-map or native location acceptance.

## Keyboard composition — D-293,2026-12-03

Fresh read-only context/screenshots of227413 and227447 distinguish the two IME
states. Details227413 starts its form at Address: the normal Details map preview
and category choices are omitted while the actual bottom keyboard inset is
nonzero. Manual227447 retains Home/Work/Other above Address. Closing the keyboard
restores the normal Details preview/categories without changing their draft or
the address/plaque/unit/postal controllers. Stable field/row keys retain the
focused EditableTextState when these preceding siblings enter/leave the column.
No replacement preview, invented keyboard artwork or new animation is added.

The existing PageScaffold resizes for the OS IME; AddressPageLayout keeps Save in
its pinned footer above that resized viewport and scrolls all required inputs.
OS keyboard/status/navigation pixels remain native, so an Android app-surface
capture is not an iOS keyboard reproduction. Existing source assets, tokens,
shared page motion and Reduced Motion remain unchanged. No public DS API,
localization copy or golden baseline changes.

Historical D-293 border interpretation, corrected by D-309 below: the keyboard
read was generalized to all unfocused inputs as Outline/Base. That was too broad;
the source differentiates Default, Focused and Written. The keyboard composition,
keyed focus retention and pinned Save contract above remain unchanged.

## Field source states and centered paint — D-309,2026-12-04

Fresh read-only whole Manual227388 context/screenshot, focused field227461 and
written-focused field227434 context/screenshots, and raw bindings/geometry for
all four normal/keyboard frames establish the following existing source states:

- Empty Default227402: Outline/Variant,1.5px centered stroke,104px multiline
  layout height. Its14px padding and input origin do not include the stroke.
- Empty Focused227461: Outline/Base,2px centered stroke. Reuse the existing
  generated2px passwordFieldStroke metric; no raw width or new token is added.
- Written227377: Outline/Base,1.5px centered stroke. The focused-written Details
  instance227434 overrides its stroke to Palette/Primary at the same1.5px width.
- Placeholder text: English/Muted/Body-Large,Outfit400,16/20,-4% spacing.
  Written text: English/Baseline/Body-Large,Outfit600,16/20,-4% spacing,
  using the existing SettingsAccountInstanceText.statValue full-name binding.

AddressInputField now derives these states from actual focus and controller
content, including returning to Default after clearing and blurring. Existing
Rose error presentation remains provisional. Stroke paint extends0.75px outside
the1.5px logical field edge; it does not consume padding or shift the input.
The pixel measurement explicitly checks paint outside that edge, while focus,
typing and clearing must preserve the logical370x104 field and text origin.
No source artwork, font file, global typography, layout, server operation,
platform policy, Light design or motion timing changes.

The prior global Outline/Base claim and inside-stroke paint were implementation
defects. These are not Figma errata or a global text-raster acceptance. Source
facts and current comparisons are retained in the Phase07 report; complete
frame/provider/iOS/visual gates remain open.

## Saved-card number presentation — D-312,2026-12-04

Live read-only list227315 distinguishes raw server storage from display grouping: postal I23168:227323;20604:215 uses19919-45631 and recipient217 uses0912 827 9503. The list now calls the existing shared postal formatter, as Delivery already does. The new pure shared address-phone formatter groups recognized Iranian local09 eleven-digit values4/3/4, localizes digits through the existing locale contract and preserves masked, international and unsupported structures. It does not infer a country or change the server/model/cache/edit/request value. Screens supply display-ready strings to the unchanged shared AddressSavedCard; no styling, DS API, token, artwork or localization key changes.

The existing real-route save/lost-response Retry regression checks the grouped source strings and unformatted server readback. Existing320px2x EN/RTL route tests now also render the saved list before opening Manual; RTL remains plumbing, not a Persian release. The new source/render comparison is diagnostic; known low font raster differences remain unaccepted. Final phase/provider/iOS/Light gates are unchanged.

## Owner runtime repair — 2026-12-06

D-373 supersedes the new-address manual fallback: Add opens Map, and both continuation actions require a resolved server selection. The Details preview is independent of editable address text. A selected point may be replaced through a typed pickOnly return to the same draft. Legacy editing forms show the saved point or Choose location. Production map capability and postcode lookup remain backend responsibilities; no frontend provider key is introduced.
