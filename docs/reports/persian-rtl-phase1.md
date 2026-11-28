# Persian and RTL phase 1 coverage

This phase covers fixed client copy, mixed-direction display, and shared layouts
for the existing product flows. English remains the production default. Tests select
`en` or `fa` with existing localization delegates and local fixture data.
D-206 through D-208 govern language selection, typography, and formatting.

## Route inventory

The inventory was derived from the product Router, Auth and Account step
enums, Store physical step enum, and the Mission implementation manifest.
The entries below identify existing test coverage. A fixture test of a page
does not establish coverage for every action, state, width, and theme on it.

### Login and Register

- `/entry`: idle, focused, phone, email, keyboard visible, and Continue as
  with stored input. `screen_test.dart` covers both locales, multiple widths,
  and 1× and 2×. Account names and editable identifiers retain their source
  text. Social controls and Help are part of the inspected entry copy.
- `/entry/otp`, `/entry/verify`, `/entry/forgot-password`: the OTP tests
  cover input, error, resend, autofill, and registration handoff with local
  challenges. The Persian player challenge covers mixed-script paste and the
  localized timer and verify button. The password tests cover login and reset
  navigation.
- `/entry/password`, `/entry/create-password`: password and creation/reset
  use client-owned labels, hints, strength rules and error copy. Dedicated
  end-to-end tests still need to be repeated in both languages for every
  available login and password branch.
- `/entry/username`, `/entry/avatar`, `/entry/notifications`,
  `/entry/all-set`, and `/entry/welcome-back`: each route is seeded with
  local Auth flow state in the new bilingual heading/320px/2× checks.
  Username availability and validation also have dedicated fixture tests.
- `/entry/onboarding` and `/legal/:doc`: Onboarding text is in ARB and
  tests exercise all three slides, the mirrored swipe, and completion in
  both languages under Reduced Motion. Legal tests cover Terms/Privacy
  tabs and contents, including Persian contents numbering. A full scrolling
  and link pass for both legal documents is still needed.

### Home and linked game pages

- `/home`: header, wallet and navigation chrome, featured hero, recommended
  shelf, Home quests, countdown, and per-section error/retry. Fixture tests
  cover reference-width source geometry, Persian labels and digits, and
  Persian 2× layouts at 320, 600 and 840px in both themes.
- Home tour: fixture tests cover anchor tracking, scrolling past horizontal
  shelves and the localized screen-reader progress label.
- Game details under the tab and the root alias have fixture tests for ready,
  late loading, errors, offline copy, media viewer, reviews availability, and
  Persian text scale. The existing Reviews and Studio placeholders and the
  return to Game Details were exercised in both locales from Home and Mission
  Games. HTML5 stage error/retry and control labels use generated localization.

### Missions

- `/missions`, `ready`, `waiting`, `games`, `apps`, `qa`,
  `surveys`, and `platform`: existing tests cover payload-driven order,
  local results, task and waiting sheets in both locales, and the 320px
  matrix. Games covers both tabs and filtering.
- App detail includes installed, partner, and downloadable examples. QA
  includes open and full. Survey intro and active, completed and screened-out
  attempts are covered by the matrix. Quest covers active and completed.
  Campaign covers Join and Continue. The Light Back/Help case remains
  deferred per the existing design decision.
- Claim error, invite, filters, survey leave, and completion feedback still
  need an exhaustive bilingual action pass from their owning pages.
  History shares the Store destination.

### Store

- `/shop`, `coins`, `packages`, `packages/internet`, `prizes`, and
  prize details: catalog matrix covers both locales, reference width and
  320px at 2×, with the existing theme scope.
- `/shop/buy/:pack` and `/shop/history`: existing fixture tests cover
  payment selection, checkout, History/filter, receipt phases and receipt
  export. Checkout Light is deferred under D-175. A full bilingual pass
  through every tender, OTP outcome, and History-filter/receipt combination
  remains pending.
- `/shop/physical/:step`: identity, reviewing, verified, rejected, address,
  review, received, inventory, delivery, voucher, discount, support, ticket
  sent, ticket, and How To. The physical journey tests exercise these with
  fixture snapshots and simulated actions. Native chooser and share chrome
  belong to the platform.

### Profile and Account

- `/profile`: Profile list, header, installed games, activity and actions.
  Fixture tests cover locales, themes and scales and exercise opening and
  closing Playtime at 320px/2× in both languages. A full bilingual action pass
  for linked Games, History and Legal routes remains pending.
- `/account` and destinations: Edit, Plus, Wallet, My Games, Invite, Settings,
  Help, Switch, and Sign out. The destination matrix exercises both languages
  at reference width and Persian at 320px/2× in both themes, plus the existing
  Medium case. The Settings language row retains the current product behavior.

## Findings and repairs

- **High.** Home quest countdown overflowed at 320px and 2×. It now measures
  the digit boxes and labels and wraps whole time units when the horizontal
  row cannot fit. The source-width layout and single announcement are preserved.
- **High.** The All Set reward row could overflow in Persian at 320px/2×.
  The localized unit can wrap alongside the amount. The highlighted account
  handle is isolated from the surrounding sentence.
- **High.** The last Onboarding slide could request an ancestor rebuild
  during layout under Reduced Motion. Its decorative celebration is skipped
  in that mode.
- **Medium.** Legal and Mission Game Row chevrons compensated for RTL at
  their call sites as well as in the icon registry. They now use the registry
  direction alone. Legal contents and section numbers follow the active locale.
- **High.** At 320px/2×, Home Tour could overflow the actions. Its controls
  now reflow and use an ARB announcement with localized step/count placeholders.
- **Medium.** Store receipt order identifiers are directionally isolated on
  RTL paper and Profile retains the handle prefix. The source values remain
  available for export and callbacks.

An AST scan of 275 Dart presentation/shared/design-system files inspected
direct literals in Text and common copy-bearing arguments. It also exposed
interpolations that required manual review. Dynamic fixture prose, developer
logs, asset identifiers, route IDs, and markup were reviewed as separate
sources. Static scanning does not prove that all state-dependent copy is
localized. The date helpers and currency formatting are tracked separately
under D-208. Backend content and Kalameh activation remain outside this phase.

## Verification notes

- The product ARBs contain 856 matching message keys. Flutter generated the
  English and Persian resources from the repo's existing configuration.
- Final focused product verification passed 490 distinct tests across the
  application suites and the additional Onboarding and Router cases. Four
  Checkout Light cases were skipped under D-175. Scoped Dart analysis
  reported no diagnostics in the 19 inspected source and test files. The
  standard product analyzer could not initialize Riverpod lint without
  pub.dev access.
- The standard Windows Flutter test transport could not connect to its local
  WebSocket in this environment. Focused widget tests ran with Flutter's
  isolate-based test runner and the existing local fixtures. External HTTP and
  local server roundtrips were not needed for those widget checks.
- An earlier broad product run passed 722 tests, skipped four, and reported
  56 failures before the layout fixes and Auth test-harness correction. It
  included existing loopback, Windows golden, Auth timing and machine-specific
  capture cases. This does not establish a green full product suite.
- The independent Viewer suite passed 37 tests. The Design System suite passed
  581 and reported 11 failures in its existing icon/golden and control suites.
  No golden baseline updates were made. The architecture check reported eight
  violations in existing startup/Auth debug paths. Agent-file sync passed.
- Figma was not accessed live. Verification used the repository's checked-in
  contracts and runnable fixture tests.
