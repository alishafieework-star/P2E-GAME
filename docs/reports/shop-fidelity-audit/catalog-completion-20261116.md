# Shop catalog and OTP completion checkpoint — 2026-11-16

This implements the owner-approved completion plan (D-176), independently of the
earlier broad Shop/Mission audit. It does not certify visual parity or close the
receipt/Mission backlog. Existing unrelated working-tree changes were preserved.

## Implemented

- Non-segmented Auth OTP normalizes ASCII lowercase to uppercase before the
  existing allow-list and length formatter. Selection and composing offsets stay
  unchanged. The segmented player formatter and backend payloads are unchanged.
- `GET /v1/shop/catalog` now carries coin/prize `imageUrl`, ordered `banners`
  (id, imageUrl, placement, optional typed destination) and `internet` offers.
  The in-app HTTP host supplies its configured media origin; the standalone host
  uses the request host. Pure in-process fixtures may omit coin image URLs and
  retain the existing source asset provider. Production HTTP consumes URLs.
- Both development media hosts serve original Shop rasters from `/shop/` using
  the existing restricted filename/path rules. Original files are unchanged.
- Coin grids/shelves consume API imagery. Promo/prize components accept catalog
  imagery and localized Retry. HTTP image arrival fades with the existing 200ms
  state token; Reduced Motion is immediate. Failures expose Retry without moving
  the artwork slot. No new static asset has been fabricated.
- Catalog banners use the existing paged Shelf and Page Indicator, manual Swipe
  only. Shrinking payloads clamp the index. Runtime timers/autoplay are absent.
- Internet offers now come from the repository-backed catalog. Coin/MCI/Internet
  destinations have explicit catalog loading/empty/error/offline presentations.
  Retry invalidates the actual load provider instead of only its derived view.
- Original cached Wi-Fi artwork is supplied to Internet category and pack slots.
  SMS slots receive the existing registry mail glyph; exact source review remains
  pending. Calls/Message/Combo no longer redirect to Internet. Their missing
  destination designs, and the prize destination, remain owner-deferred. Category
  semantics expose the disabled state; prize actions no longer have no-op handlers.

## Verification

- Scoped Product analysis: no issues (`shop-catalog-analyze-final.log`).
- Full Shop tests plus OTP formatter/parser, fake HTTP/media and real app shell:
  **59 passed, 4 owner-deferred Light cases skipped**
  (`shop-catalog-final-scope-tests.log`).
- A binary HTTP roundtrip fetches every one of the six catalog coin URLs and
  checks the response bytes against the unchanged original Figma PNG. Media GET,
  HEAD, missing-name and path-depth behavior also pass.
- The real app router is exercised with deterministic catalog data: Coin/MCI
  View All, Internet, Back, root coverage and Shop scroll restoration pass.
  Imperative pushes are asserted through the current router state rather than
  RouteInformationProvider's underlying tab URI.
- Manual promo Swipe, indicator changes, no automatic advancement and payload
  shrink pass. Failed test imagery deliberately exercises the Retry branch;
  this is behavioral evidence, not source artwork or screenshot approval.
- Architecture retains the same eight pre-existing Auth/startup/shared-debug
  violations; there are no new Shop violations. Agent synchronization passes
  with all 33 generated files current. No golden baseline was changed.
- The current Debug APK was rebuilt, installed and launched on
  `Medium_Phone_API_37.0` / `emulator-5554`. Reading the actual in-app server via
  ADB forwarding returned six coin image URLs and six Internet offers. The first
  coin PNG returned HTTP200 with548573 bytes. Entering lowercase `p` in the real
  Auth OTP screen displayed uppercase `P`; the screenshot is preserved at
  `C:/Users/alish/.codex/tmp/p2e-otp-uppercase.png`. This confirms behavior,
  not Figma pixel parity or completion of the unavailable artwork.

## Open source/design items — not complete

| Item | Status |
|---|---|
| Original promo banner and physical-prize images | Extraction blocked; sample banner list remains empty and prize image URLs absent. Infrastructure alone is not completion. |
| Original Combo category artwork | Missing from available source exports; no substitute was drawn. |
| Final per-slot comparison of Shop, Coin, MCI and Internet | Pending live source access and matched screenshots. |
| Calls/Message/Combo/prize destinations without frames | Deferred by owner, not sent to the wrong category. |
| Checkout Light | Still deferred by D-175. |

Figma was accessed read-only. `download_assets` for `106:25172` and the exact
owner-supplied `get_metadata` for `106:16891` on file
`zfeAauxjuQsZW3ymibOIFi` both returned `INVALID_ARGUMENT` with the tool's message
“Looks like you don't have edit access to this file.” This was a read request,
not a request to modify Figma. Exact-link debug UUID:
`9e9ca0a8-8969-4a24-a6e0-c261dd440bdf`. This does not establish that the owner
changed file sharing. Temporary Figma URLs are not runtime media sources.
