# Text Field System — D-024 development contract

Source: immutable development-text-fields snapshot, six live sets / 34 variants.
Base TextField 10, Password 10 Dark, OTP cell 6 Dark, Radio 8. Raw Written/Edit
states remain distinct. Version/designer approval is unavailable.

Public controls: AppTextField, AppPasswordField, AppOtpCell, AppOtpField,
AppRadio and AppRadioGroup. Both consumers use the same package implementations.
Shared presentation primitives support a read-only source catalog; dev reference
overrides do not claim simultaneous native focus or manufacture runtime source IDs.

Interaction: error > success > focused > written > default. Nonempty focused
editing keeps the floating label and Written input typography; it is not success.
OTP maps empty active to Focused, populated active to Edit, populated inactive
to Written. Validation is caller-controlled. FieldFeedback.error requires a
nonblank message in release too. Supporting content and its gap are absent when
empty; errors cannot be hidden. One requirement enum selects required OR optional,
with separate indicator visibility and caller-localized indicator copy.

Controllers/focus nodes are externally owned when supplied and otherwise disposed
internally. Rebuilds keep native editing objects. Password begins obscured and
changes obscureText immediately, without crossfading text, normalizing its value
or exposing it in metadata. Localized show/hide labels come from the caller.

OTP uses one native editor, not disconnected cell editors, for paste/autofill,
selection, replacement and formatters. Code length and accepted characters are
caller configuration; completion fires only on a distinct newly completed value.
Logical cell order is explicitly LTR inside either surrounding UI direction.
The six-cell reference consumer has 8 padding, 8 gaps and a real 10-unit divider
after the FIRST cell, not merely six evenly spaced cells. Runtime uniform layout
and source-reference divider layout are explicit configurations. Group feedback
is outside source cells. Values survive success artwork and are never inspected.

Radio is a rounded 20-unit square (radius 8), inside a 36-unit hover surface,
with the actual 4-unit inset effect when selected. Native RadioGroup keyboard
registry is reused with custom source rendering. Group selection is controlled;
deselection is opt-in, never implied by requirement. No Error variant is invented.
Runtime targets may grow to 48 while source visual bounds are measured separately.

Motion: actual Radio hover SMART_ANIMATE / EASE_OUT / ~300 ms. Inspected click
reactions have no explicit transition. Engineering label 160 ms, color 120 ms,
support expansion 150 ms, easeOut, generated from field_motion.json. Reduced
motion uses an immediate target-size layout for body/support expansion rather than a zero-duration AnimatedSize controller. A stable keyed subtree preserves native editor state when the OS motion policy changes. Other reduced-motion transitions use zero duration; normal size animation durations/curves stay unchanged. No claim is made about every possible Figma motion API.

Light Password/OTP are engineering extensions only when all Dark semantic paints
resolve to verified matching Light names; shared supporting paints are retained.
They have null source variant/set IDs and retain an explicit Dark basis reference.
Disabled/read-only/focus-only extensions likewise do not invent source variants.
Persian uses bundled Vazirmatn as the existing provisional typography fallback.

Source supporting error backgrounds include unbound but recorded source paints;
these remain in generated source data, never hand-authored widget constants.
All geometry/paint/text roles resolve from generated data; no default Material
input decoration or generic green/red policy substitutes for the source.

The engineering OTP group helper reuses Base TextField supportText typography (14/18), rather than the OTP cell Headline Small (24/30).

D-026 supersedes the same-name-only derived Light rule above. Per-part variable bindings are generated from the actual Base TextField Dark/Light twins: body and helper use different Light surface roles; label/input/icon roles follow their matching anatomy. Existing source geometry, shared error paints and null dedicated source IDs remain.

D-069 adds `AppOtpFeedbackTone`. `source` keeps the Figma OTP appearance, including the white verified icon and the red error digit on a neutral border. `status` is an owner-requested engineering appearance: Success uses a green border and green verified icon and hides the digit; Error uses a red border and red digit. Fills stay neutral. Colors come from the Actions/Success and Actions/Error On Container skin roles. Status color moves over the generated 250ms easeOut. Entering Error shakes at most 8dp for 400ms. Reduced motion changes color immediately and does not shake. This narrowly supersedes the no-shake sentence in the motion paragraph above for the status tone only.

D-174 adds `AppOtpField.rejectionEpoch` (default 0). Increment it for each server rejection, including a repeated submission of the unchanged code. Transport failures must not increment it. It is an event counter, not a Figma visual axis.

D-174 adds `FieldInputPresentation.detached` for the detached Shop discount instance `106:27715`. It retains the existing native editor, controller/focus lease, formatting and semantics. The feature owns the external label, Apply control and animated feedback. Geometry is generated from `design/engineering/shop_components.json`: 52px minimum input height, 16px radius, 14px inset, 24px leading artwork and 12px gap. `FieldInputOptions.leading` accepts source artwork; default source/phone presentations remain unchanged. Detached is an engineering extension; its parent Shop identity owns the source frame. Live Gallery and Inspector coverage is documented below; visual approval remains pending.


D-174 detached follow-up: the original Shop instance uses Regular16/20 with
tracking -0.64 and a 1.5px outline. The native editor preserves the selected script
font family (including provisional Vazirmatn) while replacing only these measured
metrics and paints. Hint uses On Surface/Muted; entered text uses On Surface/Emphasis.
`FieldRuntimeSnapshot.resolvedPresentation` records detached geometry, paints and
artwork identity without entered text. Its dedicated source IDs remain null.
The Viewer Live presentation selector exposes Source and Detached independently of
the source catalog; source counts and source-reference cards are unchanged. The
representative registry artwork is explicitly labelled. Inspector presents resolved
detached values and retains base styles only as basis metadata, with no source-size
claim. Tests cover editor/controller retention, metadata privacy and the 2x matrix.
This does not authorize or implement the deferred Checkout Light screen (D-175).

`FieldInputPresentation.detached` is invalid for `AppPasswordField`; debug asserts reject that unsupported combination.
