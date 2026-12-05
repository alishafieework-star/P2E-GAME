# Settings Profile identity and statistics — scoped Dark instances

Status: feature compositions implemented; full Profile appearance is not accepted.
Authority: D-229/D-231, the Phase03 PRD and navigation audit. Source file fIJ70UuEUkL93YMFsNeket is read-only.
Source facts: design/figma/2026-12-01_settings-profile-instances/appearance.json.
This bounded capture follows the existing Settings instance pipeline; it is not a complete DS snapshot and does not update LATEST.

## Ownership and API

ProfileIdentityBlock and ProfileStatsCard stay in player_profile presentation/widgets (Level2). They import no providers, routing, localization or data models. AccountMenuAvatar gains an explicit profile usage, retaining the existing identity-card/switcher recipes unchanged. No new public DS widget or Gallery family is added; the package exports generated source facts through its public library.

ProfileIdentityBlock receives an avatar widget, prepared username and optional prepared membership text. ProfileStatsCard receives three prepared label/value records for level/points/coins. Their fixed three-slot anatomy follows source, while content, module presence/order, balance authority and locale formatting stay with the caller/server. There is no raw color/style/size parameter.

## Source anatomy

Avatar Block224352 has block padding8/gap6. Avatar224353 is96x96, with Container/Purple and On Container/Purple; source initial uses English/Baseline/Headline-Small60024/30, tracking-4%. Username uses English/Baseline/Title-Medium60020/26, tracking-4%, On Surface/Emphasis. Membership uses English/Muted/Body-Small40012/14, tracking-4%, On Surface/Muted.

Stats Card224368 uses Surface Container/Base, radius20, inline8/block14 padding, with three expanded columns. Values use English/Baseline/Title-Medium60020/26; labels use English/Muted/Body-Small40012/14 with On Surface/Variant. The two Surface/Base dividers are2x36. At370px source width and1x text, its height is70. The containing Content block has16px padding.

All IDs above have prefix23168. Text uses bundled Outfit; Persian keeps the existing provisional bundled fallback. Content is not capped at1.3. Under D-044, the card measures the actual scaled labels/values and stacks its cells vertically when the three source columns cannot fit them, rather than shrinking text or splitting ordinary account amounts. RTL mirrors horizontal column order; stacked order remains Level/Points/Coins. Avatar letter and media share an extent that grows for the scaled line; image loading/error retains the caller-provided initial, and image changes use no gapless previous-image rendering.

## Identity and semantics

The consuming widgets retain source IDs224352,224353 and224368 with diagnostic component IDs account.profile-identity, account.profile-avatar and account.profile-stats. No username, membership text or numeric account value enters identity metadata. These are source-instance mappings, not certification of unseen master variant axes.

The picture is decorative beside the identity text. Statistics remain readable text in their source order. These display parts introduce no new press/motion behavior. The existing Edit button retains DS press and route motion.

## Integration

The actual AccountDestinationScreen Profile uses these pieces for Dark. Legacy Light keeps its original composition. The development account-menu payload adds the explicit edit module after stats; Dark renders that CTA only when the server module list supplies it. Light retains its existing identity CTA. No widget invents module order or business values.

Other Profile sections and the header remain migration work; source rings/assets, Privacy target, notification action and dedicated chart motion are not certified by this increment. The current route prevents old AsyncValue identity/balance from appearing during account replacement or sign-out.

## Evidence and limits

Eight isolated captures cover402/320px, en/faRTL and1x/2x. Source checks independently assert164px identity height,96px avatar,70px statistics height and exact source text metrics at English1x. Runtime captures are source-review artifacts, never new product goldens.

The final combined profile-parts-final-regression.log passes140 tests across six files, including source geometry, large-text numeric readability, avatar/media behavior, Edit lifecycle, actual Profile wiring, server module reorder/omission, retained-data isolation, legacy Light and existing account/development-contract regressions. Earlier26/114 runs overlap and are not additional unique tests.

The source/runtime crop has matching measured box geometry, with remaining text/raster differences. Raw pixel counts are in profile-parts-pixel-measurement.json; no tolerance, font change or visual acceptance is inferred from those numbers.

