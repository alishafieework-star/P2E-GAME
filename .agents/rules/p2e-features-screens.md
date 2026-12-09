---
trigger: glob
description: "Rules for feature screens and product widgets in lib/features and lib/shared/widgets. Apply when building or editing screens, pages, flows or product widgets."
globs: "lib/features/**, lib/shared/widgets/**"
---
<!-- GENERATED from docs/agents/rules/features-screens.md by tool/agents/sync_agent_files.dart. Do not edit; edit the source. -->

# Features and screens

- D-229/D-230/D-231: Settings migration uses only read-only Figma copy `fIJ70UuEUkL93YMFsNeket`,
  section `23168:224048`, with the ten-phase PRD in `docs/reports/setting/settings-implementation-prd-v2.md`.
  Reuse approved Account page and AppSheet motion. Dedicated KYC/chart motion needs evidence or owner approval.
  New Settings Light appearance waits for its Figma twin; it is not synthesized from existing tokens.
  Account content/outcomes stay server-owned; development examples come from the mock server. Read the previous
  phase report, retain visual/functional evidence and pass the phase gate before advancing.

- D-232/D-235: Settings v2 Help & FAQ's eventual destination is Help Center directly; keep the link disabled for now
  by owner direction because that destination is not implemented. Do not add a Help Center dependency to Phase02.
  Its separate Help & Support modal trigger remains deliberately open under D-233.
  Add another account preserves the current account until new authentication succeeds. Account/Settings logout share
  confirmation content on their respective hosts, then SessionTeardown and main Authentication.

- D-235: Switch-account network failure keeps the current account and its Sheet open with Retry; it is not invalid-token
  authentication. Account Menu My games opens the My Games family; Terms of Use and Privacy open the matching Legal tabs.
  D-236 accepts only the identified standard-row raster pair's low residual, never a global tolerance or future screen.

- D-233 temporarily maps Settings v2 Manage account to `/account/edit`, Plus to `/account/plus` and Inventory to
  `/shop/physical/inventory`. This is route equivalence only. Keep the Help & Support modal entry trigger open
  until the owner supplies it; do not invent or certify that trigger.

- D-227: Mission Ready tracks fill once and remain solid green afterward; no repeating diagonal stripe. Home retains its existing motion.

- D-225 approves all 18 Mission tours with Games first-visit/account persistence and D-220 motion. D-226 requires the
  Ready reference sample's independent backend progress label even where it disagrees with the green step count (E-139).
  These approvals do not certify tour implementation or visual acceptance.

- D-221 updates the Mission appearance reference to read-only file `fIJ70UuEUkL93YMFsNeket`, section `23115:58746`; root viewport `23115:58748` and Expand `23115:58887`. Follow the frame comparison/repair/recheck workflow in `docs/reports/Mission/frame-repair-progress.md`. D-193–D-198 still govern feature ownership, unresolved deferrals, claim feedback, routes and the temporary `/v1/missions/*` contract in `docs/reports/figma-mission/implementation/manifest.md`. New Light remains deferred (E-134, R-113). D-223 retains `/shop/history` by explicit owner choice. Sponsored actions follow D-222; D-224 wires Bell only to the existing OS notification permission port, without navigation or a backend preference write. Deferred controls stay disabled until their scope is resolved. Production does not call the temporary missions endpoints. Mission motion durations are generated from the engineering source required by D-198 and are not written as feature literals.

- D-191 / D-217: Inventory Active status text stays readable green, matching its source glyph (E-132).
  Inline Coin Pack amount/Bonus rows keep the complete value on one line and scale down only as needed.
  Reserve the same line height for all values at the current text scale. This does not authorize price overflow.

- D-188 / D-189: the supplied physical-prize redemption and owned-inventory journey uses the read-only copy frames in
  `docs/reports/shop-fidelity-audit/physical-flow-20261118/source`. Its route orchestration owns localization, API results and
  navigation; display widgets receive prepared data/callbacks. Development identity decisions and order/ticket outcomes
  come from the account-scoped mock API. Confirmation is idempotent. Shared cookie transport carries server-issued tokens.
  No production KYC/payment service or actual cash charge is implied. D-175's missing Back Light twin remains deferred.

- D-186 / D-187: the revised Shop source is `6j6P4U7CuCpb2veyJfXKoW` (scoped evidence in
  `docs/reports/shop-fidelity-audit/revision-20261118`). Server-selected inline coin cards have a180px source width and
  compact Coin Packs/prize grids have two columns. Physical Prizes and selected-product details are real destinations
  with D-183 transitions. Product copy/media and module order come from the catalog. Voucher destinations and prize
  payment destinations were originally unspecified (E-130 / R-111); D-188 now supplies the physical journey only. Image media pages manually; actual
  video playback is deferred by the owner. These requirements do not claim completion of other server-driven pages.

- D-184 / D-185: follow `docs/agents/rules/server-driven-product.md`. Configurable page composition, module order,
  dynamic content, actions and supported presentation-variant selection belong to the backend. Historical sample counts
  and values below describe development fixtures, not fixed runtime UI requirements. This does not replace approved
  component geometry or interaction contracts.

- Use the `p2e-build-screen` skill for any screen built from a Figma frame.
- Screens compose Design System components, `lib/shared/widgets`, and that feature's own `presentation/**/widgets/`.
  A widget with one product owner stays in the feature (D-067). Do not put it in the Design System.
  If a second feature needs it, promote it to the Design System or `shared` first.
- No raw colors, sizes, radii, font sizes or durations. Spacing comes from spacing tokens. Overrides need `// OVERRIDE(O-###)`.
- Banned widgets (v1.3 §15.3) stay banned in screens and `lib/shared/widgets`. A file under `presentation/**/widgets/`
  may use `TextButton` for a single-owner control. `tool/check_architecture.dart` enforces both.
- Screens use `PageScaffold` / `SafeArea` and respect system insets (Android edge-to-edge).
- Each screen implements loading, empty, error, offline and success states, even when Figma shows only success.
  Missing designs for those states → provisional pattern from the Design System (`packages/design_system/lib/src`) plus a designer request.
- Product widgets used by several features (`CurrencyChip`, `RewardPill`, …) live in `lib/shared/widgets`; the game card stays in
  the `games` feature public API until its family cycle moves it to L2 (ADR-DS-02, partially supersedes D-017/D-101). The Design System stays product-agnostic. Auth Entry controls listed in D-067 stay in
  `lib/features/auth/src/presentation/entry/widgets/`, including their hero image and brand SVGs.
- D-162: `LeaderboardPodiumPlayer`, `LeaderboardRankRow` and `LeaderboardPointsTag` live in
  `lib/shared/widgets/leaderboard_board.dart`. The onboarding climb keeps its animation and sample cast. Callers pass
  display-ready rank, name and points text.
- D-163: Shop pack, prize, payment, receipt, history, rewards and Plus pieces live in
  `lib/features/shop`. They take display-ready text and are not Design System exports. The shared layer stays empty
  for them until a second feature needs one.
- D-164: Those shop frames follow the measured wireframe geometry and gradients. The shop filter chip is not a restyle of
  `chip.filter-chip`. Artwork that is not in the icon registry is passed in by the caller.
- D-165: The Shop tab is the shop page (`106:25002` viewport, `106:25172` full scroll). It composes the shop cards.
  Actions that open a later shop frame accept a press and do not navigate yet. Missing glyphs and rasters stay caller-supplied.
- D-166: Coin Packs View All, MCI Packages View All, the shop header's trailing action and a coin pack open their frames with the shared page slide (D-073). Those frames cover the Navigator. Buy Coins is one page whose four frames are the selected payment method. MCI category pages and checkout stay closed.
- D-167: History Filter opens one `AppSheet`. MCI Packages adds the package choices, locks payment to Points and hides Payment Method. Coin Packs and Physical Prizes keep Payment With and Payment Method. The sample history rows stay until a history API exists.
- D-168: A History row opens one receipt machine for real goods and coin purchases. Success and failure are data on that machine. The print motion is the HTML receipt printer. Save Receipt does not export a file yet.
- D-169: Buy Coins Continue opens that same receipt machine. Mobile bill opens the existing OTP field first. A wrong code shakes; a matching sample code turns the cells green and then prints the receipt. Checkout has no payment API yet, so the sample result succeeds.
- D-170: The History sample has nine rows. Status is the existing large `AppBadge`. The DCB sample code is `P46883`. The calls price is `1,500` (E-126). Do not invent icon ids for the missing glyphs.
- D-171: MCI Packages Ready To Buy shows the three claimable packs, with struck price 5,325. Home keeps 6,500. The rewards line grows, then its stripe scrolls. Reduced motion holds the finished line still. The Home Daily Streak card is separate.
- D-172: The four MCI categories and Ready View All open Internet Packages with the shared slide. Any pack card opens one confirm sheet. Redeem plays the existing receipt machine for that pack. Earn More and Plus stay closed.
- D-173: Points-only data Buy Pack opens Redeem then checkout; coin packs stay on Buy Coins. History Filter applies to the sample rows. Receipt, Redeem, DCB and filter identities use the Figma phase nodes. Checkout goes through `/v1/shop/*` on the existing 8787 fake. Production still rejects the fake.
- D-176 supersedes D-172's unrelated-category redirects: only Internet and Ready View All open the supplied Internet page. Calls, Message, Combo and prize destinations without frames are disabled pending the designer. Shop promotional paging is manual, never autoplay; original media comes from the development catalog/media origin. OTP letter case is normalized to uppercase in fake and real entry without changing the backend wire contract.
- D-177 permits three development discount slides with repeated original artwork. Runtime slide count/order and dots come from the server payload (one or five are valid); never hard-code three in the presentation.
- Tablet (Medium/Expanded): only the safe rules from the architecture (max content width, `AdaptiveGrid` column count).
  Do not invent tablet layouts; they arrive with the tablet design.
- Fixed interface copy comes from ARB; dynamic product copy comes from the backend (D-184).
  Mixed-direction content (nicknames, numbers) uses bidi isolation.

D-044: every product screen must be tested at compact width, scales1.0 and2.0, both locales and both brightness modes. Content must scroll, never clip. Only fixed-chrome text has the shared1.3 cap.

D-049: in fa locale every user-visible digit is Persian (۰–۹), including values, counts, badges and validation copy. Stored/transmitted values remain ASCII under the existing normalization policy. Product callers perform display conversion through shared/formatting; DS widgets do not transform supplied text. Test display values separately from storage/wire values.

D-068: the phone OTP screen lives in `lib/features/auth`. Its single-owner rows stay in `presentation/otp/widgets`. Dev request, resend and verify call the local HTTP fake; production still has no fake backend. Product locale and theme stay D-065.

D-070: a verified OTP holds on the screen for the generated success duration. A server-rejected code shakes; offline and server failures do not. The rejected code stays. The session does not become signed in here (D-139).

D-071: the OTP SMS listener starts before request and resend. Player SMS autofill uses the `P-` plus five-digit pattern (D-156).

D-074: one development SMS code fills the OTP field and submits it. A player SMS code only fills the field (D-156). Typing still needs the button. The success hold then continues.

D-157: the player SMS letter cell starts empty. The keyboard is the full text keyboard until a letter is typed.

D-072: a registered account with a password opens Enter Password. The development password is P12345. Forgot password reuses the OTP screen with reset copy. Product locale and theme stay D-065. Where the player goes next is D-139.

D-073: Back and the auth primary buttons move with the shared horizontal page slide. Destinations follow D-139.

D-075: Create a Password and Set a New Password share the four password rules. The dev server stores a password that matches its confirmation. Registered accounts that have not set one still accept P12345. Signing in waits for Welcome Back or All Set (D-139).

D-135: when the HTML prototype and the current routes disagree, the HTML flow wins. Screens that already exist in Figma keep Figma appearance. Prototype test aids are not product features.

D-138: Onboarding lives in `lib/features/onboarding`. It does not import auth. Finishing stores `onboardingSeen` and reveals Auth Entry.

D-139: registration is verify, username, create password, avatar, notifications, then All Set. Sign-in ends on Welcome Back. `signedIn` starts only from Start Playing or Let's Play.

D-140: username, avatar, notifications, All Set, Welcome Back, Continue as and the auth Help sheet stay in the auth feature and compose existing components. `PlayerAvatar` is shared. `AppSheet` is the provisional sheet. Notification permission goes through the shared port.

D-161: Username Continue and the available badge require `CheckUserName` Success with `available: true`. Suggestions come only from that response when taken. Local validation is length and character shape matching Users. `SaveUserName` stays on Complete (D-152).

D-141: Terms and Privacy open the in-app legal reader. They do not open the browser.

D-142: the Home tour lives in `lib/features/tour`. Other features only mark `TourTarget` anchors from `lib/shared/tour`. They do not import the tour.

D-058 exception: free-text Auth Entry identifiers are displayed exactly as typed,
including ASCII digits inside email. Domain normalization changes only the
classified wire value. Display-only welcome rewards still follow D-049.


## Home components — D-101 / D-102

- Game cards and the Home hero belong to the `games` public API. The quest card belongs to `missions`. `home` only orders sections.
- `GameInfoRow` and `RewardBadge` live in `lib/shared/widgets` because games and missions both use them, and missions cannot import games.
- `AppSectionHeader`, `AppPageIndicator` and `AppShelf` are provisional Design System collection primitives.
- A widget under `presentation/**/widgets/` or in `lib/shared/widgets` is presentational. It takes display-ready text, formatted numbers, images, enums and callbacks. It imports no Riverpod, go_router, localizations, repositories, domain, data, shared read models or `lib/app`. Feature sections do that. `tool/check_architecture.dart` enforces it.
- Home geometry, per-theme roles and text styles come from `docs/snapshots/2026-10-24_home/evidence` through `tool/tokens/generate_home.cjs`. Widgets read `ThemedRole` and `ThemedPaint` values; they do not pick colors by brightness.
- D-103: `CollectionSection` (header, full-bleed content, optional footer) is a shared product widget, not a Design System component. `AppShelf` sits full-bleed inside it. Sections watch their own read model, show the provisional retry row on failure and hide when empty.
- D-104: after Home scrolls, a `Surface/Base` scrim covers only the status-bar inset. From Medium upward the Home column is `contentMaxWidth` and centered. D-240 removes the full-bleed hero, so the parallax factors are unused on the v2 composition.
- D-240: Home v2 follows read-only Figma `fIJ70UuEUkL93YMFsNeket` section `23168:184625`. The App Bar is the first body child and scrolls; the Navigator stays fixed. The five View More / View All controls stay pressable and open no guessed route. Story and Reel use the shared page slide. Why This Ad and Streak Details use AppSheet. Why This Ad copy is server-owned and cached per account. Claim does not mint a local reward. The 13-step tour keeps the existing spotlight motion. Closing the tour keeps the Home scroll position. Skip still clears `homeTourPending` (D-142).
- D-121: Game Details is a games screen, not a shell placeholder. It is nested under the tab the player came from so the Navigator stays visible. Its geometry comes from `tool/tokens/generate_game_details.cjs`. Presentational pieces stay under `presentation/details/widgets/`; the screen and sections own providers, copy and navigation. Empty sections hide. A quest is shown on a game only through `gameId` on the missions read model (D-124).
- D-125: See More Comments is shown only when `reviews.total` is greater than the comments already listed. A complete list omits the button.
- D-126: Tapping a Game Details media tile opens a full-screen viewer of those pictures. A horizontal drag moves between them. Back uses the component arrow on the start corner.
- D-128: The media viewer fades open and closed in 200ms, easeOut both ways. It does not scale. Reduced motion skips the animation. The duration lives in `design/engineering/game_details.json`.
- D-129: Home hero parallax is a transform, not a per-frame rebuild. Cover images decode at display width. The reward overlay scrim does not use a live backdrop blur (E-120).
- D-130: The hero does not move on each scroll frame. Measured raster time stayed high while that transform ticked.
- D-132: Game Details opens before its payload arrives. The request starts with the entrance. The loaded body appears after that entrance. Until the response arrives, the page keeps its loading state.
- D-133: Home profile, help and add-coins accept a press and do not navigate. Game Details profile stays unavailable. Press scales follow D-136. The Home profile shows the selected avatar (D-140).
- D-136: Home Play Now, View More, the Navigator indicator and the expand-card image use the HTML hover and press values. Reduced motion stays at rest.
- D-142: Home, games and missions expose tour anchors. They do not start or describe the tour.

## Domain repository contracts — D-055

Domain remains pure Dart. It may import exactly lib/core/errors/app_failure.dart
(package:mygame_p2e/core/errors/app_failure.dart or a relative URI resolving to the
same file) for the shared Result<T>/AppFailure contract from Architecture14.1.
That single file may import/export only dart:core or dart:async, may not be part of
another library, and may not reach Flutter, packages or any other lib file.
tool/check_architecture.dart enforces both sides. Other core files, shared, data,
presentation and Flutter/non-pure package imports remain forbidden in domain.
A second shared pure core file requires a new decision; never expand D-055.
