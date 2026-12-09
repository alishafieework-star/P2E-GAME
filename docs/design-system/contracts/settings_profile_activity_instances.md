# Profile activity sections

EN Dark source is Profile Expand `23168:224346`, recently played `23168:224387` and Play stats `23168:224394` in the read-only Settings copy. The PRD Phase03 and audit6.3 govern the actual Profile page. Light retains its previous composition.

Recently played has a Title-Small18/24 heading inset12 within the section's16px start. The scrollable carousel starts at16px, advances by120px cards with12px gaps, and clips at the viewport edge. The final card can scroll to the16px trailing inset. Reuse the public Detailed GameCompactCard and original rating/icon components. Profile supplies the source16px Price Tag overlay rather than applying a global card or badge restyle. Server list order, media, ratings and reward amounts control the cards. Game Details uses the existing route where the catalog provides the game's ID.

Play stats has an18/23 heading,34px range controls with8px gaps, the172px chart container, and the three68px highlight tiles. Controls use the shared row press motion and expose selection through semantics. The chart has a140px media slot and source-colored16/12px padded composition with14×8 swatches, a10px legend gap and18/16px label/value line boxes. Highlight and legend layouts reflow at large text. The source geometry is preserved at402px/1×. P03-SVG-01 is resolved: the eight original ring/track SVGs are integrated, with provenance in `design/figma/2026-12-01_settings-profile-instances/artwork.json` and regression evidence in `docs/reports/setting/evidence/phase-03/phase03-restored-artwork-regression.log`. The center total and legend render from server values.

D-248 approves the implemented 560ms reveal from zero to server values on entry and a 560ms update from the currently displayed values on range change, using the original ring and track shapes. Reduced Motion jumps to final values. Resolving the asset flag does not waive final per-frame visual acceptance.

`profilePlayStats` supplies the default range and ordered range payloads. A range has optional highlights and total, with an ordered category list. The mock API supplies real numeric samples. Missing statistics do not fabricate values. Invalid selected range, repeated categories or invalid numbers produce the established Profile error with Retry. A selection is local to the current Profile view. Entering a new account uses that account's default. Source controls identify thisWeek, thisMonth and allTime. Localized labels and duration formatting are prepared outside the presentation widgets.

## Owner runtime repair — 2026-12-06

D-366/D-371 preserve the actual chart State through AccountContentPage entry/return and same-account refresh. PageBodyMotion retains its ancestry at rest; the first-frame Navigator proxy cannot start content early. Profile ranges continue from displayed values and retain existing motion tokens and Reduced Motion.
