# Measured Shop instance contracts

## MCI source reconciliation — 106:29652 / 106:29787

- Header: shared24/30 title,24px horizontal/8px vertical padding;32px minimum
  subtitle row with16/20 copy and emphasized linked phone (isolated LTR).
- Categories block:16px padding,10px gaps. Inventory370x68 uses48px purple
  plate, the original40px coin image crop,12px gap,12/14 caption,24/20 number,
  16/20 unit and36px surface button. Original image bytes are retained; Flutter
  applies the Figma image-fill transform inside the40px clip.
- Category tiles180x60 have8px padding,44px high-surface icon plate/radius10,
  original20px Outline artwork,10px text insets,16/20 headline and14/18 Packs
  subtitle. Optional24x16 rose badge uses10/10 ExtraBold text. Scaled text grows.
- Ready To Buy is a horizontal `AppShelf` with10px gaps, not a product grid.
  The section is312px tall at1x: source36px header,12px gap,232px cards and
  16px outer padding. The SMS pack remains reachable horizontally.
- Rewards card370x282 at1x:12px outer padding,64px information,12px gaps,
  state panel with12px horizontal/16px vertical padding and16px gaps,20px
  season row,38px points/next-reward group,8px track with16px milestones and
  40px CTA. Existing D-171 fill/stripe timing is retained; reduced motion rests.
  Original source shapes, currency plates, clock and gradient stops are used.

These feature-owned presentations implement D-174 from the read-only wireframe
copy `zfeAauxjuQsZW3ymibOIFi`. They do not alter global DS Button defaults or
claim new source component-set variants. All values below are generated from
`design/engineering/shop_components.json`.

## Catalog promo and physical prize — live source follow-up

- Original background images from `106:25183` / `106:25229` are backgrounds,
  not full-card screenshots: text, discount badge and action stay native widgets.
  Background sizing differs: discount stretches to the source slot, prizes cover.
  Source typography/paints/geometry live in the engineering JSON and regenerate.
- `ShopPromoPresentation` selects the two existing source anatomies. The catalog
  supplies ordered image URLs, stable IDs, an accessibility label and optional
  typed destination. Data controls the number of pages; D-177 authorizes repeated
  original discount artwork for the three-slide development fixture only.
- Prize cards `106:25246` / `106:25290` retain the shared feature widget, original
  photos, 6px image inset/80px image, 10px information inset, source mixed price
  runs, 14px cutouts, original divider SVG and 32px compact action. Player balance
  is supplied separately from the offer price. Missing destination stays disabled.
- Source context and reference PNGs are retained in `catalog-source/`; raw assets
  are hashed in `assets/images/shop/figma/provenance.json`. No screenshot is used
  as an implementation asset. Final screen closure remains separate from captures.

## Data Pack Card — 106:25222 / 106:25225

The data plate clips to the source14px card corners. Price comparison runs
have no strike-through (D-178). The original Internet/SMS artwork is32px.

## Source slot reconciliation — 2026-11-16

- Coin cash runs may extend into the information inset at1x, as the source
  instance does. They must not make the500,000 IRR card taller than276px and
  shift the entire MCI section. At enlarged text scale the runs wrap and grow.
- Physical prize image formats are square80x80 (`106:25246`) and
  portrait48x80 (`106:25290`), both bottom-aligned and stretched exactly into
  the source image slot. `ShopPrizeImageFormat` is a typed slot choice; the
  product caller selects the PS5 format and supplies catalog imagery.
- Discount content has6px between the title group, code group and action
  group. The action group includes8px top/bottom padding. Those groups retain
  the source180px banner at reference text scale and grow with enlarged text.
- Zero banners hide the promo. Shrinking payloads update the retained page
  index; zero then five starts at the first slide. There is no autoplay.

- Shared `ShopPackCard.data`, no second product implementation. Source-dark
  resting anatomy:180px width,80px high surface-high image plate with32px source
  glyph,10px information padding,4px text insets,12px gaps around a zero-height
  divider. Mixed14/18 title and12/14 duration take display-ready runs through
  `ShopDataCardText`; the widget does not parse amounts/units out of strings.
- Price has10/12 caption in14px row,16px currency plate and14/18 number/unit
  runs in24px row. The leading source comparison value is not struck (D-178).
- Home source without value caption is180x232 with a32px compact action and
 6px action insets. In-progress uses the same32px region, source gradient at60%
  alpha and the end-side percentage label. Scaled/localized content grows.
- Original32px `data_wifi.svg` and `data_sms.svg` retain original paint and
  provenance. They are distinct from24px History/category artwork.
- Source context is preserved in `catalog-source/106-25222.txt` and
  `106-25225.txt`. Standalone source-sized render tests and existing interaction
  tests verify the anatomy without creating a product golden baseline.

## History Filter action — 106:25351

## Coin Packs header and payment note — 106:27617 / 106:27629

- `ShopCoinPacksHeader` composes display-ready title/body with24px directional
  horizontal inset and8px vertical padding. Title is English/Baseline/Headline-
  Small (24/30 SemiBold); subtitle is English/Variant/Body-Large (16/20 Medium)
  in a52px minimum row. The row grows with scaled/localized text.
- The product grid is centered,16px inset with10px gaps in both directions.
  Source cards are116x314 including the existing32px compact CTA and6px insets.
- `ShopPaymentNote` is used only by Coin Packs (source search fallback: this
  project is not indexed in codebase-memory). Its original20px note glyph sits
  in a48x40 frame at the top-start. Both lines use English/Variant/Label-Small
  (14/18 Medium), variant ink,10px vertical text padding, no extra horizontal
  inset or inter-column gap. The shared feature widget has56px min height.
- The1300-coin original image is the same `f839d.png` in Home106:25211 and
  Coin Packs106:27595. The old export is superseded, not repainted or cropped.

- Owner: `ShopHistoryFilters` / private `_FilterAction`.
- API: localized label and callback. Stable element ID `shop.history.filter`.
- Source visual: minimum76x34, radius10, horizontal inset10, glyph20, gap4,
  Outfit SemiBold14/18 with tracking-0.56, Surface Container/Base and
  On Surface/Emphasis. The 76px reference frame is a minimum so localized text
  and content scaling can grow. Material retains a minimum48px hit envelope.
- Source artwork: original `figma/filter.svg`, supplied through `SourceShopIcon`.
- Interaction: shared DS `PressAction` / D-136, including focus, hover, press
  and reduced motion. No per-platform branching.
- Identity: source instance106:25351 on the wireframe copy; provisional
  feature presentation with no invented source set ID.
- Verification: real-font capture checks visual76x34 at y126. History matrix
  checks both directions, both existing themes and content scales1/2.

## Payment selection — 106:27736 and corresponding method instances

- The existing `ShopPaymentMethodRow` selection API remains controlled.
- D-174's engineering200ms state transition fades the selected gradient and
  radio fill in both directions. `FieldMotion.curve` supplies the existing
  easeOut curve. Source hold/step receipt motion is unaffected.
- Reduced Motion goes directly to the final state. Tests observe intermediate
  opacity at100ms and the final state at200ms, including reverse selection.
- Layout remains on source geometry throughout; selection does not move the
  leading artwork or text. This is engineering motion, not claimed Figma timing.

## Detached discount input — 106:27715

The DS contract is `docs/design-system/contracts/text_field_system.md`.
The feature owns its external label, Apply action and feedback; the native
DS editor owns controller/focus/formatting/selection. Its engineering runtime
identity omits dedicated source IDs and reports resolved typography/presentation.
The parent Shop frame carries the wireframe source instance identity.

Checkout Light is deferred by D-175 and is not validated as a source screen.

## HUB component appearance follow-up — 2026-11-18

Owner excludes numeric/text/image inputs from the visual comparison of HUB
`y1Ulllfi5vLR7FWQhsPG2Q`, node `18914:11991`. The comparison fixture uses
identical display inputs for the coin/data cards and both transaction variants.
Measured frames: coin116×276, data180×232, transaction370×68. Sampled source
surface colors match the Flutter render exactly: base#171717 and high#262626.

The transaction divider differed: the manually painted1px square dashes were
replaced with the original1.5×48 Figma SVG from the previously captured
high-fidelity History context (`live-20261116/history.txt`, `imgVectorLine`).
The source inset is10px at each end. Original geometry/paint is retained; only
its layout height expands with accessible text. Asset provenance records SHA256.

`hub_component_comparison_test.dart` captures current native widgets without
creating a golden baseline. Reference/current comparison images are under
`hub-components-20261118/`. Thirteen component/screen/capture tests pass and
scoped Analyze passes. Live detailed inspection of the HUB file is currently
blocked by the Figma MCP View-seat tool-call limit. This is not certification
of every HUB variant or pixel-identical font rasterization.

## Shop copy revision — 2026-11-18 (D-186 / D-187)

File `6j6P4U7CuCpb2veyJfXKoW` was read only. Full code context, source node IDs and measured geometry are retained in
`revision-20261118/source`; original unedited asset bytes and SHA256 are recorded in `revision-20261118/assets.json`.
Existing Design System/Viewer baselines and the full token snapshot are not replaced.

| Contract | Source | Anatomy / API |
|---|---|---|
| `ShopPackCard.coin` inline | `19200:25547`, `19200:25370` | Typed `ShopCoinCardPresentation.inline`;180px width,100px plate,80px artwork,10px information inset,14px caption row,20px inline value row,12px divider gaps,24px price rows,32px CTA with6px side/bottom inset; total278px for fitting copy. Amount16/20w600; bonus14/18w600; units14/18w500. Legacy stacked variant retained explicitly. Long/2x text grows rather than silently truncating (E-131). |
| `ShopPackCard.data` cash row | `19200:25384` | Existing180px data layout plus optional display-ready cash amount/unit/icon; adds24px only when present (new source total256px). Existing points-only pages keep232px. |
| `ShopPhysicalPrizeCard` | `19177:19505`, Shop shelf `19200:25408` | Existing180x290 photo/price/CTA anatomy; optional whole-card action for product navigation, independent CTA with shared press feedback. Photo slot80x80 or48x80. Server SKU identifies product; title/spec/amount/image are inputs. |
| Points-only voucher | `19200:27587` | Reuses prize layout with original32px voucher artwork and no cash/or rows;180x248. Deferred actions disabled. Identity `shop.voucher-card`; E-130 approved temporary sample copy. |
| `ShopCatalogGrid` | `19200:25535`, `19177:19442` | Two compact columns,10px gaps,16px page inset; shrink card constraints on narrow phones, preserve text scaling. Wider layouts use width-derived column counts. |
| Prize detail content | `19177:19693` |220px hero with original image,24px horizontal title inset, dynamic key/value rows, source divider/price,42px step icon plates with24px original SVGs,200px media area. Display-ready text/providers/callbacks only; no repository or router inside presentation widgets. |
| Product media | Owner clarification, D-187 | Server supplies kind/image URL/video URL/optional poster. Image lists page manually with payload-derived dots and clamp on data shrink. Video preview displays original play artwork; playback integration deferred. |

New page headers and detail labels use ARB; product values and instructions are backend copy. Dynamic user values remain formatted
at the screen boundary. Product/list/details use the existing Shop Browse App Bar and D-183500ms page transition in both directions.
All feature widgets remain provisional source contracts, including the missing Light twins (R-112). Financial destinations remain
explicitly unspecified (R-111), never local successes or redirects to coin checkout.
