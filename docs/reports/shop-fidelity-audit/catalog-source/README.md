# Live source restoration checkpoint — 2026-11-16

**Superseded checkpoint:** current implementation, evidence and remaining limits
are in [the 2026-11-17 verification report](../catalog-verification-20261117.md).
The historical pending list below is retained as an earlier checkpoint, not
the current task status.

The active goal is the complete OTP/Shop objective supplied in
`goal-objective.md` (attachment5d37edcf). This checkpoint is progress, not a
completion certificate. Receipt and Mission remain outside this goal.

## Authoritative source and completed extraction

Figma read access recovered. All calls were read-only on file
`zfeAauxjuQsZW3ymibOIFi`, using session
`1d77271e-c6df-4738-90cb-e60d65775af6`. The full Shop context was sparse; the
visible banner/prize/App Bar subtrees were requested separately before editing.
The four node context files here retain the full returned textual source.
The PNG reference files are comparison targets, never implementation assets.

- Original background images:106:25183 discount,106:25229 prizes.
- Original photos:106:25249 iPhone,106:25294 PS5.
- Original prize divider:106:25259. All five files have byte hashes and source
  node provenance in `assets/images/shop/figma/provenance.json`.
- Catalog now emits original banner/prize media URLs in addition to six coin
  URLs. HTTP verification covers all these entries, PNG signatures and exact
  response bytes against original files; no temporary Figma URL is used at runtime.
- Banner text, code badge and button are live widgets on original backgrounds.
  The two source presentations have distinct typography and image sizing.
  Native source-sized370x180 renders and reference PNGs are retained here.
- D-177 explicitly permits three repeated discount images in the development
  fixture. The three IDs differ. The prize promo is a separate placement.
  Runtime count/order/indicator follow the payload; one and five are tested.
- Prize cards now use the observed photo plate, source information spacing,
  price runs/currency artwork, notches/divider and compact blue-purple action.
  The iPhone fixture's cash price is230000000 to match the current source.
- The real Shop shell capture has source402x874 dimensions,54px top/12px bottom
  simulated insets, Dark/en/1x. Native system status pixels are absent. Current
  snapshots are `shop-viewport-current.png` and `shop-expand-current.png`;
  neither is a full-screen golden. The expanded reference is now native402x1728.
  Hero layout now places its image at y180 and first coin row at approximately
  y462, consistent with the source's y461.5 after physical pixel rounding.

## Verification and limitations

Latest follow-up (supersedes the older test counts below):

- Shop/real-router/HTTP/OTP scope:57 passed,4 owner-deferred Light skips
  (`shop-current-final-scope.log`). Final source geometry/banner follow-up:
  5 passed (`shop-final-banner-geometry.log`).
- Real HTTP image503 -> localized Retry -> original PNG success is exercised
  with unchanged80x80 slot (`shop-artwork-http-retry-final.log`).
- Banner payload2 ->5 ->1 ->0 ->5 passes, including last page, no autoplay,
  clamping and reset after empty. The fixture's repeated original images are
  explicitly owner-authorized; runtime count/order still come from the server.
- Shared Shelf focused tests:11 passed. Full DS:583 passed,4 existing failures
  in icon/nav press expectations and Button loading. Updated Shelf has no lint;
  DS Analyze retains one unrelated generated HTML token import info.
- Viewer Analyze passes. Full Viewer initially had35 pass/2 Gallery count
  failures after adding the third Shelf presentation; the Gallery assertions
  now cover all three enum choices and both localized tests pass.
- Product Analyze retains five unrelated transport/Auth/Game Details findings;
  there are no current Shop or new OTP formatter findings. Architecture retains
  eight existing violations. Agent sync passes33 files. Repository format
  check finds one existing Auth controller formatting difference; it was checked
  with output=none and was not rewritten.
- Source-sized capture asserts all six coin cards116x276, all data cards180x232
  and PS5 image48x80. The500,000 IRR label no longer increases the entire shelf
  height. MCI heading is y775.5 and Physical prizes y1299.5, matching source.
- Original32px Internet/SMS card SVGs, rounded data plates, compact CTA/progress,
  unstruck price comparison, PS5 portrait slot and discount group spacing are
  restored. Physical/footer and whole-page visual sign-off remain separate.
- Android Debug build succeeds. A real Android Auth journey displayed lowercase
  p12345 as P12345, verified it and reached registration/All Set/Home/Shop.
  The real in-app HTTP catalog returns6 coins,4 banners across two placements,
  2 prizes and6 Internet offers. Final Shop runtime video is still in progress.

- Integration before final hero spacing:51 passed,4 D-175 skips
  (`shop-live-assets-regression.log`). Includes original-media HTTP, banner
  paging and real-router regression. No product golden was created.
- Latest hero-spacing/page pass:6 passed (`shop-source-page-checkpoint.log`).
  Native banner geometry pass:2 passed (`shop-promo-source-captures-v2.log`).
- Latest scoped Analyze: no issues (`shop-source-followup-analyze.log`).
- Architecture: same eight pre-existing Auth/startup/debug violations; no new
  Shop violations (`shop-live-source-architecture.log`). Formatting and all33
  agent-file checks pass.
- The real-shell capture mocks only unavailable native cache/sensor channels
  and uses the deterministic catalog fixture. It is not the required Android
  HTTP-backed screen video, which still needs to be captured.

## Still open for the active goal

1. Finish Shop per-slot/full-scroll visual sign-off and Android capture. The
   scoped10px Shelf and History header artwork are now restored. Shared shell
   uses the existing D-031/D-165 Navigator: Leaderboard/Shop rather than the
   wireframe's Social/Store, and no fabricated Shop badge2. This remains a
   visible source distinction, not a claim of full-page pixel parity.
2. Complete the final physical-prize visual review; HTTP failure/Retry passes.
   Preserve accessibility, RTL and2x. Banner source pixel comparison is still
   pending; geometry tests alone do not certify matching typography/baselines.
3. Then inspect/close Coin Packs, MCI and Internet in the agreed order, including
   the original Combo artwork and source category/product icons.
4. Finish OTP native paste/autofill integration checks on fake and real contract
   shapes (formatter cursor/replacement/deletion now pass), and Android journey
   screenshots/video with the development HTTP server.
5. Run the final relevant Product/DS/Viewer checks after the remaining changes.
   D-175 and owner-deferred destinations remain explicit exclusions.
