# Games & Game visual fidelity review

## Stage 1 · Main Games and Search Discover

The previous reports were reviewed on 2026-11-25 against worktree base `7035f33` and current local changes. The [coverage ledger](01-coverage-ledger.md) maps the original Games frames and components. The [page implementation report](flutter-pages-implementation.md) records prior Inspector corrections and reference measurements. The historical [acceptance report](99-acceptance.md) covers the component inventory. Full rendered acceptance remains open.

The [Games & Game collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-69452) is the scope authority. The read-only connector returned `UNAUTHORIZED` and requires reauthentication. The existing ledger predates this collection and cannot establish its complete frame and Tour inventory. The list below preserves known mappings for the next pass.

- **Games tab** · `/games`, English Dark, catalog with hero and all modules. The current Flutter compact capture is [Games tab](captures/games-tab-flutter-compact-en-dark.png). The historical source reports cover the app bar, hero and shelf structure. Fresh source and Flutter comparison remains open. [Compact frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19249-24802) · [Expand frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-20299)
- **Search Discover** · `/games/search`, empty query, keyboard closed, account seeded with Clash Royale and Chess in recents. The current Flutter capture is [Search Discover](captures/games-search-flutter-compact-en-dark.png). The recorded Figma field height is 48 px and the current render measures 314×48 px at (72, 62) on a 402×874 viewport. The earlier Inspector corrections kept a 64 px header and restored the inset Top Searches group. Original Search artwork and a full-frame review remain open. [Page frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21923) · [Field frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19265-24546)

The captures use the product routes in the Flutter test engine, rendered at 1× with development fixtures. The first capture lacked account history and exposed a test-engine sensor dependency. The rerun stubbed the sensor channels and supplied the two recent searches. The capture test completed successfully and the field geometry stayed unchanged. Network artwork still did not render in either capture. Wallet balances were unresolved in the Games tab. These are evidence gaps in the capture, so neither page is visually accepted.

The owner's earlier Search screenshot shows a chevron after Clear and Why this ad?. The fresh Flutter capture shows both text actions without chevrons. The reference also starts Top Searches with Backgammon, while the current development data starts with Clash of Clans. These differences are open for verification against the full current frame. Product styling and fixture data were unchanged in this stage.

## Queued comparisons from the existing inventory

- **Search Results** · `/games/search` with Supercell typed, keyboard and scroll state to match each source frame. Include game and studio results and the no-results state. [Populated frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19213-23647)
- **Bookmarks** · `/games/bookmarks` with populated and empty accounts. Open the sheet through the server-configured bookmark preview action with the same two datasets. Resolve both sheet state links from the collection. [Full page](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19391-24234)
- **Top Charts** · `/games/charts?filter=popular`, populated chart data. Compare Popular, Trending and New and preserve the selected filter when opening from the Games preview. [Full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610)
- **Discover games and Why Ad?** · Open the placement explanation from Games and Search with the matching advertisement data. [Games placement](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19218-25167) · [Sheet reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19474-27530)
- **Studio** · `/games/studio/supercell` with initial Follow and locked perk, then Following and active perk with a separate eligible account state. Include the Miniclip single-game Studio card where used. [Page](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-24728) · [Following](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19400-24329)
- **Reel** · `/games/reels/sifu_combo?module=reels` with Sifu artwork, server counts and the selected module. Capture before playback and with active media and progress. [Reel frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71589)
- **Downloads** · `/games/downloads` with installed, update available, queued, paused and active downloads, plus device storage. Auto-update remains open. [Downloads frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71511)
- **Game Details and follow-ups** · Use `/games/game/:id` for base and Installed, `/about`, `/missions`, `/leaderboard` and `/reviews` under the same game, and the Campaign link in that game's event data. Use installed progress, game and Overall ranking fixtures, Your Position with and without keyboard, active and historical missions, and Write a Review with and without keyboard. Map the remaining full-frame links from the collection. [Campaign](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-23569) · [Write a Review content](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-75122)
- **Tours** · Run each with a first-visit account and populated Games, Downloads, About, Reviews, Studio, Campaign and Missions routes. The implementation has 43 planned steps across the seven groups. Acquire the source frame links individually and verify spotlight and tooltip placement at each step.

At the start of each next pass, read the preceding entry and rerender the corrected frame before moving to the next one. Record the source frame, expected and measured geometry, change and rerun evidence. Keep unavailable artwork and state references open.

## Stage 2 · Search Discover rerun

Stage 1 was reviewed before editing. The reference for this pass was the Search screenshot supplied by the owner for [Search Discover](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21923). The read-only Figma connector still requires reauthentication.

- **Clear and Why this ad?** · Source screenshot shows two trailing chevrons. The Stage 1 capture shows zero. Search now uses the existing directional chevron option on both section headers. The rebuilt 402×874 capture shows both chevrons and the capture test checks both controls.
- **Top Searches** · The reference order is Backgammon, Chess, Clash Royal, 8 Ball Pool and Sifu. The Stage 1 capture shows Clash of Clans, Chess, 8 Ball Pool, Brawl Stars and Hokm. Both language fixtures now supply the reference order and the capture test checks all five rendered labels. Production continues to render the order supplied by the catalog.
- **Search field** · The recorded Figma height is 48 px. The Stage 2 Flutter field still measures 314×48 px at (72, 62).

[Stage 1 Flutter capture](captures/games-search-flutter-compact-en-dark.png) · [Stage 2 Flutter capture](captures/games-search-flutter-compact-en-dark-rerun.png)

The two corrected items passed the rerun. Full-frame acceptance is open. The capture still lacks network artwork and uses the existing provisional Search glyph. The screenshot also shows shorter spacing before Top Searches and a second sponsored card in the reference. Those details need measurement and matching data before the next visual pass.

## Stage 3 · Search Discover shelf and section spacing

Stage 2 was reviewed before this pass. The reference is the owner's screenshot for [Search Discover](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21923) and the recorded [sponsored shelf](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19218-24608). The screenshot is scaled to roughly two thirds of the 402 px design width, so measurements inferred from it are approximate.

- **Sponsored shelf** · The reference shows Chess followed by a partially visible 8 Ball Pool card. Stage 2 shows one card. The development catalog now supplies both cards in English and Persian with distinct placement IDs. The rerun confirms two 276×104 px cards at x=16 and x=304, separated by 12 px. The reference's second card begins at approximately x=304 after normalizing screenshot scale.
- **Gap before Top Searches** · The reference shows about 12–14 px between the end of the first card and the title's visible text. The Stage 2 screenshot shows about 44 px. The Search Discover sections now omit the shared 16 px vertical padding on both sides of this boundary. In Stage 3, the first card ends at y=354 and the title box begins at y=360. The visible text begins about 13 px after the card. The rendered comparison confirms the reduction.
- **Regression check** · The rebuilt capture still shows both section-action chevrons and the five-item Top Searches order recorded in Stage 2. The live connector continues to require sign-in. Network artwork, the Search glyph and full-frame acceptance remain open.

[Stage 2 Flutter capture](captures/games-search-flutter-compact-en-dark-rerun.png) · [Stage 3 Flutter capture](captures/games-search-flutter-compact-en-dark-stage3.png)

## Stage 4 · Artwork in rebuilt captures

Stage 3 was reviewed before debugging the capture. The earlier harness populated the cache for unresized images. Cards resolve resized cache keys. The new harness serves the development media files to Flutter's normal image loader and waits for decoded images to render. The capture test rechecks the card bounds, section chevrons and Top Searches order from Stages 2 and 3. Both 402×874 English Dark captures have rendered artwork.

The sponsored Chess card and the visible portion of the 8 Ball Pool card now show the artwork present in the owner's Search screenshot. All five Top Searches rows also show artwork. The Games hero and Play instantly cards render with the fixture images. No product code was changed to load images for this test. Games wallet values and the original Search glyph remain open in the first capture.

[Search with artwork](captures/games-search-flutter-compact-en-dark-stage4.png) · [Games with artwork](captures/games-tab-flutter-compact-en-dark-stage4.png)

## Stage 5 · Popular chart content

Stage 4 was reviewed and the Games and Search artwork checks ran again on the rebuilt test application. The full chart was captured at 402×874, English Dark, at 1× using `/games/charts?filter=popular` and the development catalog. The comparison uses the owner's screenshots of the [Games preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21541) and [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610).

- **Popular order** · The reference has Backgammon, Chess, Clash Royal, 8 Ball Pool, Sifu, Dome Keeper, Brawl Stars, 9 Kings and Hay Day. The previous fixture agreed through rank 4 and supplied Clash of Clans, Sifu, Hokm, Brawl Stars and Dome Keeper for ranks 5–9. The development catalog now supplies the reference order and explicit ranks in both languages. Its Games preview supplies the first five entries. The capture test verified all nine rendered row titles in order, and the catalog test verified the preview. All 108 targeted tests passed.
- **Open, high severity** · The reference header shows Back and Help. The current build shows Back, wallet controls and a timer icon. The reference shows a flat list with studio names under game titles. The current build shows rows inside a filled container with dividers and category, rating and size or launch mode in the subtitle. The selected Popular chip is white in the reference and dark gray in the current capture. Hay Day is partially clipped in the Flutter viewport. Recheck the current Figma frame and measure the header, list insets and row spacing before signing off on these differences.

Read-only Figma access still requires reauthentication. The chart remains open for visual acceptance. [Stage 5 Flutter capture](captures/games-top-charts-flutter-compact-en-dark-stage5.png)

## Stage 6 · Publisher subtitles

Stage 5 was reviewed before editing. The rebuilt 402×874 English Dark application rechecked the nine Popular titles, the Search field and sponsored shelf, and the decoded artwork before taking both chart captures.

- **Row subtitle** · The owner's [Games preview reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21541) and [full chart reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610) show publisher names such as Board Games, Chess.com and Kepler Interactive. Stage 5 showed category, rating and size or launch mode. The shared row binding now renders the publisher already supplied by the server. The capture test checked all five subtitles in the preview and all nine on the full screen. Both captures were visually reviewed and all 108 targeted tests passed.
- **Still open** · Header controls, the selected chip color, list surface and dividers, and the final row's visibility at the top scroll position. The live read-only Figma connection returned `UNAUTHORIZED`. Targeted Dart analysis did not complete because the sandbox could not fetch `riverpod_lint` from pub.dev. The test application compiled and executed.

[Stage 6 Games preview](captures/games-top-charts-preview-flutter-compact-en-dark-stage6.png) · [Stage 6 full chart](captures/games-top-charts-flutter-compact-en-dark-stage6.png)

## Stage 7 · Chart viewport and scroll rerun

Stage 6 was reviewed and its publisher assertions ran again in the preview and the full 402×874 English Dark screen. Flutter test-engine render boxes were measured at 1×. The [full-chart reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610) supplied by the owner has a 268 px wide frame in the screenshot. Reference values below use an approximate 1.5× normalization. Its system inset and crop still need to be confirmed against live Figma.

- **Row pitch and image size** · The reference has about 72 px between the first two image tops and an approximately 52 px square image. Flutter measures 73 px between row tops and a 52×52 image. These dimensions are close within the screenshot estimate. No row-height change was made.
- **List placement** · The reference's first game image starts around x=50 and y=170 from the frame origin. Flutter starts at x=78 and y=260. The rebuilt app measures a 64 px header at y=54–118, a first row at y=250–322 and a list viewport at y=118–862. The inset and header differences stay open. Compare offsets from the live screen content origin before changing safe-area behavior.
- **Ninth row and filters** · The reference shows all nine rows in the supplied view. Flutter initially lays out the last row at y=834–906, 44 px beyond the scroll viewport bottom. A vertical swipe reveals the entire last row. The test checked both viewport states and verified that tapping Trending and New produces the corresponding catalog entries. Visual comparison of those filters needs their Figma states.

[Fresh preview](captures/games-top-charts-preview-flutter-compact-en-dark-stage7.png) · [Initial viewport](captures/games-top-charts-flutter-compact-en-dark-stage7.png) · [Scrolled viewport](captures/games-top-charts-scrolled-flutter-compact-en-dark-stage7.png)

## Stage 8 · Top Charts header

Stage 7 was reviewed before editing. The [full chart reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610) supplied by the owner shows two controls, Back and Help, at opposite ends. Stage 7 showed Back, balances, Add Coins and a timer icon. The chart now composes the existing `GamesBackBar` under its stable `games.charts.app-bar` identity. The Help icon is visible with its existing disabled interaction pending a destination contract.

The rebuilt Compact English Dark header measured 402×64 with 48×48 targets at (16, 62) and (338, 62). The rebuilt screenshot shows Back and Help only. The route test verified that Back returns to Games. The publisher, row order, filter and scroll assertions ran again. The last row still extends 44 px below the initial viewport and is fully visible after scrolling. All 108 targeted tests passed.

The existing Back App Bar has a Dark source. Its Light variant remains deferred under D-175, so the shared component omits this header in Light. Exact current Figma insets, list surface and dividers, and the selected filter colors are open. The read-only Figma connector still requires reauthentication. [Stage 8 Flutter capture](captures/games-top-charts-flutter-compact-en-dark-stage8.png)

## Stage 9 · Selected chart filter

Stage 8 was reviewed before editing. Direct pixel samples in both owner-supplied Dark references show a `#FFFFFF` fill with dark text for selected Popular. Stage 8 Flutter had a `#404040` fill with white text. The `gamesChart` presentation now uses the existing Dark `On Surface/Emphasis` and `Alpha/Black` roles for its enabled, selected state. Chart Light retains its existing token pair pending a Light reference. The contract and Games component Gallery record the variant.

Fresh captures of the [Games chart preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-21541) and [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19347-23610) both sampled at `#FFFFFF` inside the selected chip. The full screen reran Back, Help configuration, publishers, scroll and filters. The targeted product suite passed 108 tests. The targeted Gallery and Design System suite passed 13 tests, including the Dark and Light role assertions.

The row container remains `#171717` with `#262626` dividers in Flutter. The supplied references show flat `#141218` gaps across the rows. Resolve the list surface and row insets in the next pass. Figma's live connector still requires reauthentication.

[Stage 9 Games preview](captures/games-top-charts-preview-flutter-compact-en-dark-stage9.png) · [Stage 9 full chart](captures/games-top-charts-flutter-compact-en-dark-stage9.png)

## Stage 10 · Chart reference conflict and Search Results baseline

Stage 9 was reviewed and the full chart was captured again. The earlier [Inspector integration report](flutter-pages-implementation.md) records an inset surface and dividers for the same Top Charts area. The engineering snapshot identifies the one-pixel divider as [node 19346:23812](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19346-23812). The owner's images show flat row gaps. The live read-only connector returned `UNAUTHORIZED`, so source revision, list insets and divider visibility remain unresolved. The fresh chart capture rechecked row order, filters and Back navigation.

The [Search Results frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19213-23647) inventory records studio and game rows. Three Flutter states were reproduced through `/games/search` at 402×874, English Dark, at 1× with the keyboard closed.

- **Supercell** · The current catalog search matches studio names and game titles separately. The query renders the Supercell studio and zero game rows. The Figma frame's exact result data remains unverified. [Studio-only results](captures/games-search-supercell-flutter-compact-en-dark-stage10.png)
- **Chess** · The query renders the Chess.com studio plus the sponsored Chess result. Flutter measures the field at 314×48, the studio result at 402×64 and the game result at 402×66. The capture test verified both rows, decoded artwork and the sponsored label. [Studio and game results](captures/games-search-studio-and-game-flutter-compact-en-dark-stage10.png)
- **No results** · The query `zzzz` renders the localized empty-state message in the widget tree. The capture shows missing glyphs in the text because the widget uses the default style and the test engine runs with platform fonts disabled. The current empty frame and keyboard treatment remain unverified. [Empty result baseline](captures/games-search-empty-flutter-compact-en-dark-stage10.png)

[Stage 10 Flutter chart rerun](captures/games-top-charts-flutter-compact-en-dark-stage10.png)

## Stage 11 · Readable Search empty message

Stage 10 was reviewed and its Search Results and chart assertions ran again. The `No results found` message now uses the existing Games body typography and theme-aware text role. Before the fix the capture engine rendered fallback squares. After recompilation the test verified the bundled font family and the fresh screenshot showed legible text. The studio-only and combined-result cases still render, and all 108 targeted tests passed.

The empty frame's Figma typography, placement and keyboard states remain open. The live Figma access attempt was read-only and requires reauthentication. [Stage 11 empty result capture](captures/games-search-empty-flutter-compact-en-dark-stage11.png)

## Stage 12 · Reel paging and controls

Stage 11 was reviewed before the run. The rebuilt Search empty state still rendered the bundled font at 402×874. [Search rerun](captures/games-search-empty-flutter-compact-en-dark-stage12.png)

The [Reel frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71589) route was reproduced through `/games/reels/sifu_combo?module=reels`, using the Dark English development catalog at 402×874 and 1×. The owner's earlier Flutter screenshot showed a visible side scrollbar. The new screenshot fills the viewport and shows no scrollbar. The running widget test found no Flutter or raw scrollbar and verified both native WebView scrollbar settings are disabled. The capture used the decoded poster and an instrumented WebView placeholder.

- **Vertical navigation** · The approved interaction in D-216 is a full-screen step in module order. The vertical pager snapped from Sifu at index 0 to Clash of Clans at index 1 after one upward swipe. A downward swipe returned to index 0. Only one WebView was mounted after each settled gesture. The existing Games route suite also passed all three tests, including alternate module order and removal of the WebView on exit.
- **Overlay geometry** · The recorded reference uses a 370×52 CTA and a 3 px progress track with 16 px side insets. The existing route test confirmed the CTA size. The new capture measured a 370×3 track at (16, 850), a 402×56 header and a rail ending at y=666 where the overlay starts.
- **Open** · Native video playback, the real play affordance, media continuity during a gesture and final Figma appearance were outside the evidence of this run. ADB could not start its daemon on TCP 5037. The live read-only Figma connector still requires reauthentication.

[Sifu opening state](captures/games-reel-sifu-flutter-compact-en-dark-stage12.png) · [Next Reel after upward swipe](captures/games-reel-after-swipe-flutter-compact-en-dark-stage12.png)

## Stage 13 · Bookmarks page and sheet baseline

Stage 12 was reviewed, and the Reel swipe assertions and opening capture ran again before opening Bookmarks. [Reel rerun](captures/games-reel-sifu-flutter-compact-en-dark-stage13.png)

The [populated Bookmarks reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19391-24234) was mapped to the Games header bookmark action. The same account data is shown by the separate server-configured `bookmarksSheet/saved` action on Games, as specified in D-218. A 402×874 English Dark run at 1× and with the keyboard closed seeded Chess and Sifu into an isolated bookmark store.

- **Full page** · The header action opened the dedicated screen. Flutter measured a 64 px header, a 52 px intro and an 80 px first row. Known [Figma row](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19391-24253) artwork is 56 px square. The captures show both saved games and the page filters. Live frame geometry and exact source data remain unverified. [Populated page](captures/games-bookmarks-full-flutter-compact-en-dark-stage13.png)
- **Sheet** · The Games preview action opened the app sheet with the same two rows. Removing both games through their visible bookmark buttons produced the empty sheet. Reopening the page showed the same empty data. [Populated sheet](captures/games-bookmarks-sheet-full-flutter-compact-en-dark-stage13.png)
- **Empty copy** · The page and sheet render fallback squares in the test-engine captures. The shared empty copy currently uses the default text style. The live read-only connector returned `UNAUTHORIZED`. The empty page and both sheet frame links still need to be recovered from the [collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-69452). [Empty page baseline](captures/games-bookmarks-empty-flutter-compact-en-dark-stage13.png) · [Empty sheet baseline](captures/games-bookmarks-sheet-empty-flutter-compact-en-dark-stage13.png)

## Stage 14 · Readable Bookmarks status copy

Stage 13 was reviewed before editing. The shared Bookmarks page and sheet now use the existing Games body typography and theme-aware body role for loading and empty messages. The fresh captures show legible text in both empty views, where Stage 13 showed missing glyphs. Widget assertions checked the bundled font in each view.

The rerun exercised the Games header and preview actions again. On the populated page, Instant showed Chess and Install showed Sifu. The populated sheet showed both titles. Removing them via the sheet updated the page and sheet to the same empty state. All 108 targeted tests passed. Exact source typography, placement, and the sheet-specific reference frames remain open until read-only Figma access is restored.

[Empty page after the fix](captures/games-bookmarks-empty-flutter-compact-en-dark-stage14.png) · [Empty sheet after the fix](captures/games-bookmarks-sheet-empty-flutter-compact-en-dark-stage14.png)

## Stage 15 · Why this ad? placement and sheet geometry

Stage 14 was reviewed and the empty Bookmarks page and sheet were captured again. Both retained legible text after the product build was recompiled. [Page rerun](captures/games-bookmarks-empty-flutter-compact-en-dark-stage15.png) · [Sheet rerun](captures/games-bookmarks-sheet-empty-flutter-compact-en-dark-stage15.png)

The [Games sponsored placement](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19218-25167), [Search sponsored placement](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19218-24608), and [Featured studios](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19310-23424) were exercised at 402×874, English Dark, 1×, keyboard closed. [Why This Ad](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19474-27530) is the Home sheet reference recorded in the component contract.

- **Placement and dismissal** · Both Discover placements render the sponsored-placement explanation. Featured studios renders the studio-specific explanation. Each `Got it` action closed its sheet and returned to the same Games or Search screen. The capture test passed all three cases.
- **Body geometry** · Flutter measures an identical 362×190 body and 330×46 confirmation on all three routes. The 24 px inset from body to title matches the recorded reference measurement. The standard host adds another 20 px, resulting in a title at x=44 on the screen. The 2 px separator does not render with the one-reason fixture. Host-relative title position, confirm paint and multiple-reason layout remain open against the source frame.
- **Host position** · The body starts at y=586 on Games and y=642 on Search, a 56 px shift. Games keeps the tab Navigator below its sheet. Search uses a full-screen destination. Exact host spacing, placement copy and the Light twin remain open in the reference contract. The live Figma connection was attempted read-only and requires reauthentication.

[Games Discover](captures/games-why-ad-discover-flutter-compact-en-dark-stage15.png) · [Featured studios](captures/games-why-ad-featuredStudios-flutter-compact-en-dark-stage15.png) · [Search Discover](captures/games-why-ad-search-discover-flutter-compact-en-dark-stage15.png)

## Stage 16 · Studio follow and perk baseline

Stage 15 was reviewed. The rebuilt app repeated all three ad-placement assertions and captured the Search sheet again. [Why Ad rerun](captures/games-why-ad-search-discover-flutter-compact-en-dark-stage16.png)

The Supercell studio opened through the tappable Search result at 402×874, English Dark, 1×, and with the keyboard closed. The capture test started with an unfollowed account and no perk entitlement. Follow sent the studio id and updated the hero to Following, while the perk stayed locked. Returning an independent entitlement from the development account request changed the perk to Active.

- **Hero and perk geometry** · The recorded [Studio hero](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19469-26419) logo is 64 px square. The rebuilt Flutter logo is 64×64 and the hero is 402×254. The catalog supplies one stat and the recorded reference shows three. The [locked](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19397-24399) and [active](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19400-24478) Flutter cards both measure 402×68. The earlier comparison describes a shorter Active card. Its exact height, stat values, logo plate and Notify artwork need the source frame.
- **Section order** · The [Studio page](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-24728) coverage ledger lists Live events, Follower perk, Games, News, Coming soon, Most popular and Other studios. The development catalog sends Live events, Games, Most popular, Follower perk, News, Coming soon and Other studios. In Flutter Games already starts in the first viewport and the perk requires scrolling past Most popular.

[Initial Follow](captures/games-studio-follow-flutter-compact-en-dark-stage16.png) · [Locked perk](captures/games-studio-perk-locked-flutter-compact-en-dark-stage16.png) · [Following](captures/games-studio-following-locked-flutter-compact-en-dark-stage16.png) · [Active perk](captures/games-studio-following-active-flutter-compact-en-dark-stage16.png)

## Stage 17 · Studio section order

Stage 16 was reviewed before editing. The development server now supplies the section order recorded in the [Studio coverage ledger](01-coverage-ledger.md) for the [Studio frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=19191-24728). The first viewport in the new 402×874 Flutter capture shows Live events, then the locked Follower perk starting at y=706, then Games. The previous capture showed Games directly after Live events and the perk only after scrolling past Most popular. The catalog test now pins the reference order and all 108 targeted tests passed.

The rebuilt app also repeated the separate follow and entitlement assertions. The active perk retained its amber border and check and measured 402×68, the same as the locked state. The exact Active height, three source stat values, hero text contrast on the source wallpaper, and Notify artwork remain open. The full live source could not be inspected because the read-only Figma connector requires reauthentication.

[Studio with corrected order](captures/games-studio-follow-flutter-compact-en-dark-stage17.png) · [Active perk rerun](captures/games-studio-following-active-flutter-compact-en-dark-stage17.png)

## Stage 18 · Downloads verification and capture readiness

Stage 17 was reviewed before opening the Downloads pass. The production entry is the Downloads action on a downloadable game's details page. It opens `/games/downloads`. The [Downloads frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71511) maps to the [header](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71515), [intro](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71518), and [storage card](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71522) source links in the implementation. The row identities map to [downloading](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-51199), [update available](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-51224), and [installed](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-51235). Queued and paused use the downloading row family in Flutter. Their individual reference links remain open.

- **Capture inputs** · Compact 402×874 at 1×, English Dark, keyboard closed. The existing device fixture supplies 2 GB used of 32 GB. Hold the initial version probe to reproduce loading. For Sifu, return no installed version for Empty, version 1 for Update Available, and version 2 for Installed. Hold transfer at 25% for Downloading, pause it for Paused, or keep one install active and submit a second for Queued. The Persian empty state has its own fixture case. The local capture harness was prepared for these inputs.
- **Runtime rerun** · The stage 17 kernel was rerun and passed all 108 targeted tests, including English and Persian inventory, update and installed row checks at 370×78, pause and resume at 25%, queue behavior, and batch confirmation. A separate older Downloads-only kernel failed its queued-versus-installing assertion. The later kernel passes that same named batch test. These are behavioral checks from existing builds.
- **Fresh evidence pending** · Fresh compilation of both the Studio rerun and Downloads captures failed before execution. The shell cannot read the configured C: Dart package cache. The readable D: cache lacks the required WebView and sensors packages, and pub.dev is unreachable from the shell. The live read-only Figma connector also returned `UNAUTHORIZED`. This stage produced no new app screenshots, Studio re-render, or matched Downloads measurements. No product visual change was made.

## Stage 19 · Tour capture inventory

Stage 18 was reviewed. The SDK still cannot read the configured package cache, and the alternate cache lacks the WebView package. The read-only Figma connection returned `UNAUTHORIZED`. Neither Studio nor Downloads has a new capture to compare.

The [Tour inventory](01-coverage-ledger.md#tour-route-and-fixture-inventory) now records every planned stop across all seven tours, the entry route and the data required to reproduce each group. The prior compiled suite records successful spotlight-overlap and copy checks for all seven populated English Dark tours, plus Downloads and Missions in Persian Light at 2×. The plan has 43 stops and the populated test exercises 42 in English Dark. Downloads Auto-update is the excluded target.

Each stop still needs its own source frame and a fresh Flutter capture before visual acceptance. No source node was inferred for an unverified Tour frame.

## Stage 20 · Game Details capture inventory and Inspector availability

Stage 19 was reviewed. The [Game Details follow-up inventory](01-coverage-ledger.md#game-details-follow-up-capture-inventory) now maps seven surface groups to reproducible routes, fixture states, keyboard conditions, and known source component nodes. The existing compilation evidence covers Installed and Play Level, Leaderboard with keyboard, and Reviews with draft and retry in both languages, both themes and at 1× and 2×. The same suite covers the Campaign entry and return, the About targets and game-specific Mission filtering. These checks establish behavior for the recorded inputs.

A Windows Product Inspector process was present with a window, and Chrome showed a window for the Figma file. The Computer Use tool reported that neither window was approved for access. The read-only Figma connector separately returned `UNAUTHORIZED`. No new Inspector measurement, Figma image, or Flutter capture was obtained. The previous Studio and Downloads capture gates remain open. No product visuals changed.

## Stage 21 · Downloads capture baseline

Stage 20 was reviewed. Reusing the verified Stage 17 kernel as the Flutter compiler input allowed the Downloads capture harness to compile without reading the inaccessible dependency cache. The harness uses the product Downloads widget under the `/games/downloads` route, the development inventory fixture and the test engine at 402×874 and 1×. It produced English Dark captures for loading, empty, installed, update available, active, paused and queued, plus Persian Dark empty. All five widget cases passed. The inspected English empty capture showed fallback boxes for the used-storage label and empty message. The loading message used the same unstyled text path.

[Empty baseline](captures/games-downloads-empty-flutter-compact-en-dark-stage21.png) · [Active baseline](captures/games-downloads-active-flutter-compact-en-dark-stage21.png) · [Queued baseline](captures/games-downloads-queued-flutter-compact-en-dark-stage21.png)

## Stage 22 · Downloads text rendering

Stage 21 was reviewed. The used-storage label now uses the existing Game Details muted label style. Loading and empty messages use the same localized Games body style and theme role used by Bookmarks. The isolated harness compiled the current screen source with its import paths adjusted for the harness and reused the verified dependencies from the previous kernel. It tested the current widget implementation with the same fixture and dimensions. The capture harness also hid its debug banner.

All five cases passed again and eight screenshots were produced. The new English and Persian empty captures show legible storage and inventory text, and the new loading screenshot shows the legible loading message. The open [Downloads reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71511) and [storage component](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket/MY-P2E------Copy-?node-id=23115-71522) were unavailable because read-only Figma access requires reauthentication. The screenshots establish Flutter-side rendering and behavior. Full product rebuild, Inspector measurement, exact Figma typography and layout, and the Studio rerender remain pending.

[English empty](captures/games-downloads-empty-flutter-compact-en-dark-stage22.png) · [Persian empty](captures/games-downloads-empty-flutter-compact-fa-dark-stage22.png) · [Loading](captures/games-downloads-loading-flutter-compact-en-dark-stage22.png) · [Installed](captures/games-downloads-installed-flutter-compact-en-dark-stage22.png) · [Update](captures/games-downloads-update-flutter-compact-en-dark-stage22.png) · [Active](captures/games-downloads-active-flutter-compact-en-dark-stage22.png) · [Paused](captures/games-downloads-paused-flutter-compact-en-dark-stage22.png) · [Queued](captures/games-downloads-queued-flutter-compact-en-dark-stage22.png)

## Stage 23 · Installed Game Details and Play Level baseline

Stage 22 was reviewed and the five Downloads capture cases passed again. The Installed harness then opened `/games/game/sifu` with the current package version, a 59-minute Play Level fixture, achievements, and empty mission and ranking previews. It captured the page opening, the progress section and the Play Level sheet in English and Persian Dark at 402×874 and 1×. All eight test cases passed across English and Persian, Light and Dark, and 1× and 2×.

The [Play Level sheet reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73656) awaits live visual comparison. Flutter measures an 8 px progress indicator at 59/60 and displays the next level and the 20-hour milestone. The page displays the Play Level and Achievements cards along with the [Installed leaderboard preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72777). Both empty preview labels render as fallback boxes in the test engine. The populated mission and ranking states need separate captures. Read-only Figma access still requires reauthentication.

[Installed opening](captures/games-installed-initial-flutter-compact-en-dark-stage23.png) · [Installed progress](captures/games-installed-progress-flutter-compact-en-dark-stage23.png) · [Play Level sheet](captures/games-installed-play-level-sheet-flutter-compact-en-dark-stage23.png)

## Stage 24 · Installed preview status typography

Stage 23 was reviewed. The Missions preview and [Installed leaderboard preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72777) emitted unstyled status labels. They now use the existing Games body typography and theme role. At 402×874, the previous capture showed fallback squares and the new capture shows both legible empty messages. The test checked the bundled font family. All eight Installed and Play Level cases passed again, including the update cancellation case.

The isolated harness built the current screen and changed preview sources with imports adjusted for the harness and reused compiled dependencies. Six fresh captures cover opening, progress and the [Play Level sheet](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73656) in English and Persian Dark. Exact Figma typography, complete Installed layout and populated previews remain open. Read-only Figma access requires reauthentication. A full app rebuild and Studio rerun still lack current evidence.

[Installed progress rerun](captures/games-installed-progress-flutter-compact-en-dark-stage24.png) · [Play Level rerun](captures/games-installed-play-level-sheet-flutter-compact-en-dark-stage24.png) · [Persian progress](captures/games-installed-progress-flutter-compact-fa-dark-stage24.png)

## Stage 25 · Leaderboard and Your Position baseline

Stage 24 was reviewed and all eight Installed and Play Level cases passed again. The Leaderboard harness opened `/games/game/clash_of_clans/leaderboard` with distinct game and Overall boards, then opened Your Position from Overall. At 402×874 and 1×, it captured five states each in English and Persian Dark. The keyboard-open state uses a simulated 320 px bottom inset. The capture displays the Flutter layout above that inset and does not show a native keyboard.

All eight Leaderboard cases passed across both languages, both themes and 1×/2×. They verify filter selection, search normalization, empty results and query retention after an offline retry. The baseline English capture exposed fallback squares in the rank, points and points-to-next-rank summary and the no-match message. The full source frame links still require read-only access to the [Games & Game collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452).

[Game filter](captures/games-leaderboard-game-flutter-compact-en-dark-stage25.png) · [Overall filter](captures/games-leaderboard-overall-flutter-compact-en-dark-stage25.png) · [Your Position](captures/games-leaderboard-position-flutter-compact-en-dark-stage25.png) · [Keyboard inset](captures/games-leaderboard-position-keyboard-inset-flutter-compact-en-dark-stage25.png) · [No results baseline](captures/games-leaderboard-position-empty-search-flutter-compact-en-dark-stage25.png)

## Stage 26 · Your Position typography

Stage 25 was reviewed. The summary numbers now use the existing Game Details label style and emphasis role. The labels and status messages use Games body typography. The rebuilt harness compiled the current Leaderboard source with adjusted import paths and reused compiled dependencies. Ten captures were produced again. The English fixture now visibly shows rank 12, 1,840 points and 30 points to the next rank. The no-match message is also readable after a search.

All eight cases passed again with assertions for the bundled font and existing filter, search and retry behavior. The 320 px inset is still simulated. Exact Figma values for typography, placement, and native keyboard composition, as well as the full product and Studio reruns, remain open. The read-only Figma connector still requires reauthentication.

[Your Position rerun](captures/games-leaderboard-position-flutter-compact-en-dark-stage26.png) · [Keyboard inset rerun](captures/games-leaderboard-position-keyboard-inset-flutter-compact-en-dark-stage26.png) · [No results rerun](captures/games-leaderboard-position-empty-search-flutter-compact-en-dark-stage26.png) · [Persian sheet](captures/games-leaderboard-position-flutter-compact-fa-dark-stage26.png)

## Stage 27 · Ratings & Reviews and Write a Review baseline

Stage 26 was reviewed and all eight Leaderboard cases passed again. The Reviews harness opened the populated Clash of Clans review page and the empty Sample review page. At 402×874 and 1× in Dark, it captured the page, four-star composer, and failure state over a simulated 320 px keyboard inset. The nine review tests passed, including the 500-character limit, disabled duplicate submission, preserved draft and successful retry. The capture showed fallback squares in the empty reviews message and the submit failure message. The chip arrangement, exact composer typography and native keyboard layout need a live reference.

[Populated Reviews](captures/games-reviews-populated-page-flutter-compact-en-dark-stage27.png) · [Empty baseline](captures/games-reviews-first-review-page-flutter-compact-en-dark-stage27.png) · [Failure baseline](captures/games-reviews-populated-retry-keyboard-inset-flutter-compact-en-dark-stage27.png)

## Stage 28 · Readable Reviews status messages

Stage 27 was reviewed. The empty-state, submission-failure and over-limit messages now use bundled Games body typography and the current theme's body role. The isolated harness compiled the current screen and composer with adjusted import paths and reused compiled dependencies. All nine cases passed again with the added font assertions. It produced nine screenshots in English and Persian Dark. The English empty and retry captures show legible messages. The retry capture still shows the existing four-star selection and draft.

The [Write a Review content frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75122) could not be opened because read-only Figma access requires reauthentication. Exact typography, filter placement, native keyboard rendering and a full-product capture remain open.

[Empty Reviews rerun](captures/games-reviews-first-review-page-flutter-compact-en-dark-stage28.png) · [Composer rerun](captures/games-reviews-populated-composer-flutter-compact-en-dark-stage28.png) · [Retry with keyboard inset](captures/games-reviews-populated-retry-keyboard-inset-flutter-compact-en-dark-stage28.png)

## Stage 29 · Campaign and game Missions

Stage 28 was reviewed and all nine Reviews cases passed again. The two new capture harnesses reused compiled dependencies and rendered the test fixtures at 402×874, 1×, Dark with the keyboard closed.

- **Campaign** · From the Clash of Clans event, the harness opened `/campaign/campaign-1` with one campaign step, 300 points and no banner artwork. In both English and Persian, it captured the unjoined page, Join action and joined page. All eight route tests passed across both languages, both themes and 1×/2×. The tests verify Join changes to Continue, Continue launches the expected game intent, and Back returns to the originating game. The [Campaign design reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-23569) is still needed to compare artwork, layout and the exact labels. No visual changes were made. [Unjoined](captures/games-campaign-unjoined-flutter-compact-en-dark-stage29.png) · [Joined](captures/games-campaign-joined-flutter-compact-en-dark-stage29.png)
- **Game Missions** · The harness opened `/games/game/clash_of_clans/missions` with 20 minutes of Play Level progress, an active quest and an archived quest. It used a fixed clock and local game icon. The route test verified the Active and History filters, exclusion of a quest from another game, opening the Play Level sheet and selecting the right history entry. The dedicated Missions frame still needs its link from the [collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452). [Active](captures/games-missions-active-flutter-compact-en-dark-stage29.png) · [History](captures/games-missions-history-flutter-compact-en-dark-stage29.png) · [Play Level](captures/games-missions-play-level-flutter-compact-en-dark-stage29.png)

The read-only Figma connector returned `UNAUTHORIZED`. These captures establish the Flutter states and route behavior. Matched Figma measurements and the full product rerun remain open.

## Stage 30 · About This Game

Stage 29 was reviewed. The eight Campaign route cases and one game Missions case passed again. The About harness opened `/games/game/clash_of_clans/about` at 402×874, Dark, 1×, with the keyboard closed. The populated English and Persian fixtures show the introduction, Features, What's new and Information. The legacy payload omits optional features and release data and shows the introduction and Information. Five tests passed, including the legacy parsing check and the existing Persian RTL test at 2×.

The full [Games & Game collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452) still requires read-only reauthentication. The exact About frame, section offsets and typography remain open. No product visual change was made.

[About opening](captures/games-about-initial-flutter-compact-en-dark-stage30.png) · [Information](captures/games-about-information-flutter-compact-en-dark-stage30.png) · [Legacy data](captures/games-about-legacy-flutter-compact-en-dark-stage30.png) · [Persian opening](captures/games-about-initial-flutter-compact-fa-dark-stage30.png)

## Stage 31 · Tour baseline and spotlight geometry

Stage 30 was reviewed before the Tour capture pass. The instrumented harness used the populated routes in the [Tour inventory](01-coverage-ledger.md#tour-route-and-fixture-inventory). It captured 42 English Dark stops at 402×874 and 1× across all seven tours. The test asserts that each spotlight overlaps its intended target. All nine Tour cases passed, including Persian Light at 2× for Downloads and Missions. Each captured stop has its bounds and a matching PNG. Downloads Auto-update is the one planned stop without a control or capture.

These are baseline captures from the reused compiled product dependencies, not a full rebuild. The Downloads Tour still shows the older fallback glyphs in the storage label, while the standalone Stage 22 source capture shows the fix. The seven groups need a rebuilt product comparison with each individual Figma overlay, including the actual target, text, card placement and insets.

[Spotlight measurements for all 42 stops](captures/tours-stage31/spotlight-geometry.tsv) · [Games Bookmark example](captures/tours-stage31/games-01.png) · [Studio perk example](captures/tours-stage31/studio-03.png) · [Downloads Installed example](captures/tours-stage31/downloads-04.png)

## Stage 32 · Downloads, Reviews and Studio Tour rerun

Stage 31 was reviewed. The isolated harness compiled the current Downloads, Reviews, Studio and Tour destination source files with imports adjusted for the harness. It reused compiled dependencies. All nine Tour cases passed again. Eighteen fresh English Dark captures cover Downloads (4), Reviews (6) and Studio (8) at 402×874 and 1×. The matching spotlight bounds are recorded for every capture.

- **Downloads** · The Storage step now shows legible `2 GB of 32 GB used`. The spotlight rect shrank from 386×132 to 386×112 px. Each of the next three spotlights moved up 20 px and kept its size. The fourth control still says Next and its press ends the tour because the planned Auto-update target is absent. The Auto-update and ending design remain open. [Storage rerun](captures/tours-stage32/downloads-01.png) · [Last reachable step](captures/tours-stage32/downloads-04.png)
- **Reviews and Studio** · All 14 spotlight rectangles matched their Stage 31 measurements. The new captures checked that the overlays continue to target the current screen sources. The screenshots do not establish Figma geometry or theme parity. [Write a Review Tour stop](captures/tours-stage32/reviews-03.png) · [Studio perk Tour stop](captures/tours-stage32/studio-03.png)

The live read-only [Figma collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452) still requires reauthentication. The per-step Figma links, matched measurements and a full-product rebuild remain pending. No product code changed in this pass. [Stage 32 geometry](captures/tours-stage32/spotlight-geometry.tsv)

## Stage 33 · Studio screen and Miniclip card rerun

Stage 32 was reviewed. The current Studio screen source was compiled in an isolated Flutter host with adjusted imports and reused compiled dependencies. The host opened `/games/studio/supercell` with the development catalog at 402×874, English Dark, 1× and with no Tour overlay. One expanded route and state test passed. Five fresh screenshots cover Follow, Following with a locked perk, Following with an active perk, the Miniclip single-game card and its destination.

- **Studio hero and perk** · Both artwork slots decoded. The hero logo measured 64×64, matching the recorded envelope of the [Studio hero](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19469-26419). Follow updates independently of entitlement. The Locked and Active perk cards measure 402×68 at y=706. The source ledger describes a shorter Active card, and its exact height remains open. The development Supercell catalog sends `monopoly_banner.jpg` from the Boom Beach fixture as both logo and wallpaper. The fresh capture shows Monopoly branding behind Supercell; the source artwork is still needed for an exact correction. [Follow](captures/games-studio-follow-flutter-compact-en-dark-stage33.png) · [Following, locked](captures/games-studio-following-locked-flutter-compact-en-dark-stage33.png) · [Following, active](captures/games-studio-following-active-flutter-compact-en-dark-stage33.png)
- **Miniclip card** · The Other studios shelf rendered the [single-game presentation](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19406-24488) with server-provided artwork, studio name and the 8 Ball Pool game. The test selected View studio and reached the Miniclip destination. Exact overlay, action placement and colors are still pending a matched reference. [Card](captures/games-studio-miniclip-single-game-card-flutter-compact-en-dark-stage33.png) · [Destination](captures/games-studio-miniclip-destination-flutter-compact-en-dark-stage33.png)

The standalone Studio rerender is now recorded. Read-only Figma access still requires reauthentication, and visual acceptance and a full product rebuild remain open. No product code changed in this pass.

## Stage 34 · Games header with reference account data

Stage 33 was reviewed and its Studio test passed again. No identifiable original Supercell logo or wallpaper was found in the local artwork. The artwork remains open against the [Studio wallpaper layer](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19469-26450).

The [Games header](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-20303) was reconstructed in the Flutter test host using the owner's screenshot as the available reference. The new 402×874 English Dark capture at 1× uses the fixture hero artwork, avatar A, 5,325 points, 150 coins, zero bookmarks and a 24 px top inset. This supplies the account values that were unresolved in Stage 4. The route test asserted all four displayed account values and verified that tapping Bookmark and Search opens the correct destinations.

The owner screenshot shows the avatar, Bookmark and Search centers at approximately x=40, 315 and 362 after scaling its 268 px frame to 402 px. Flutter measures x=40, 314 and 362. The four detected action targets are 48×48. The visible header artwork and account values can now be compared like for like. Exact wallet subcontrol spacing, the original Search glyph and full-page visual acceptance remain open. The live read-only connector returned `UNAUTHORIZED`. No product code changed.

[Games header rerun with reference data](captures/games-header-reference-data-flutter-compact-en-dark-stage34.png)

## Stage 35 · Top Charts Dark surface and actions

Stage 34 was reviewed and the Games header account and navigation assertions ran again. Sampling both owner-supplied Dark screenshots for the [Games preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541) and the [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610) gave `#171717` for Play and Get and `#141218` between rows. The previous Flutter capture showed `#404040` actions on a `#171717` panel with visible dividers. The Dark chart now uses the existing base surface for the actions and exposes the page background through the list. It preserves the separator space as part of row pitch. Light retains its existing container and divider treatment pending a matching reference.

[Full chart palette rerun](captures/games-top-charts-flutter-compact-en-dark-stage35.png) · [Preview palette rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage35.png)

## Stage 36 · Top Charts Dark row insets

Stage 35 was reviewed. In the same two owner references, the normalized first image starts near x=50 and the actions run to the trailing edge. Flutter measured x=78 and the action ended at x=374 before the inset correction. The shared Dark chart layout now omits the 28 px horizontal list inset. The rebuilt capture measured x=50, 52×52 artwork, a 28 px action height and a 73 px row pitch. The first Play action ended at x=402. Pixel checks confirmed `#171717` for Play and Get and `#141218` both inside and between rows. The capture used the same 24 px simulated top inset as Stage 35. All nine full-chart rows were laid out, and the first and last game art are visible in the capture.

The isolated harness compiled the current catalog, destination and row sources with adjusted import paths and reused compiled dependencies. It passed the header, destination, button paint and chart geometry assertions. The earlier Inspector report describes a different panel treatment for these nodes. The correction follows the two owner-supplied screenshots, and the live revision still needs review. Exact vertical insets, Light colors and a full-product rerun remain open. The read-only connector still requires reauthentication.

[Full chart inset rerun](captures/games-top-charts-flutter-compact-en-dark-stage36.png) · [Preview inset rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage36.png)

## Stage 37 · Top Charts heading and filter alignment

Stage 36 was reviewed and the header navigation, row pitch, artwork and button assertions ran again. The owner's [Games preview screenshot](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541) shows the three filters centered, with an estimated center at x=201 after normalizing the frame to 402 px. The prior Flutter preview aligned the group to the start. The new Dark preview puts the filter bar at x=79.4–322.6 with center x=201 and preserves horizontal scrolling for longer labels.

The [full chart screenshot](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610) places the title near x=8 and the filters near the leading edge. The full Flutter title moved from x=24 to x=8 in Dark. The full filter bar still aligns to the start and retains its 16 px internal chip inset. The test rechecked all nine rows, artwork at x=50 and a 73 px row pitch. The two new captures use the same fixture, English Dark theme, 402×874 viewport and 24 px simulated top inset as Stage 36.

The isolated harness compiled the current screen and intro sources and passed. Exact chip radius and paints for all filter states, vertical offsets and the Light reference remain open. The live read-only Figma connector still requires reauthentication, and a full product rebuild remains pending.

[Preview rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage37.png) · [Full chart rerun](captures/games-top-charts-flutter-compact-en-dark-stage37.png)

## Stage 38 · Top Charts filter-to-list gap

Stage 37 was reviewed. Direct pixel samples from both owner screenshots show a 12 px gap between the visible selected chip and the first game image at the screenshot scale. Normalizing their 268 px frame width to 402 px gives approximately 18 px. The Stage 37 Flutter preview and full chart both measured 35 px. This relative measurement excludes the status bar and the differing screenshot crops.

Both Dark chart compositions now omit the 12 px spacer and 4 px top list inset. The new pixel samples measure 19 px in both views. The isolated harness compiled the current source and passed the checks for the centered preview filters, full heading inset, 52×52 artwork at x=50, 73 px row pitch, action color, nine Popular rows and a switch to Trending. Light still uses its existing spacing pending a reference.

Exact absolute vertical placement, chip shape and the live [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610) and [preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541) comparisons remain open. Read-only Figma access requires reauthentication. A full product rebuild was not used for this pass.

[Preview spacing rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage38.png) · [Full chart spacing rerun](captures/games-top-charts-flutter-compact-en-dark-stage38.png)

## Stage 39 · Dark Top Charts unselected filter fill

Stage 38 was reviewed and the current chart sources were recaptured at 402×874, English Dark, 1×. The supplied [Games preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541) and [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610) screenshots both sample at `#171717` inside the unselected Trending and New filters. The matching Flutter pixels measured `#141218` in Stage 38 because the chip fill was transparent. The shared chart variant now uses the existing `Surface Container/Base` role for enabled and unselected Dark filters. Sampling both Flutter captures again confirmed `#171717` inside both chips.

The isolated Flutter harness used the current component and chart sources with reused compiled dependencies. Five targeted cases passed, covering the header and chart route regression and selected and unselected paints in Dark and Light. The direct `flutter test --no-pub test/chips/app_filter_chip_test.dart` invocation produced no output before it was stopped. Light retains its existing fill while its reference is pending.

The supplied screenshots show a rounder silhouette than the stored 8 px radius for [node 19341:23901](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19341-23901). Exact corner radius and absolute alignment still need a matched source revision. The read-only connector returned `UNAUTHORIZED` again. Both frames remain open for full-product rebuild and live visual verification.

[Preview fill rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage39.png) · [Full chart fill rerun](captures/games-top-charts-flutter-compact-en-dark-stage39.png)

## Stage 40 · Top Charts selected filter silhouette

Stage 39 was reviewed and its compiled isolated host was rerun. All five cases passed again. Both regenerated 402×874 English Dark captures still sample at `#171717` inside Trending and New. No full rebuild was performed.

For the selected Popular chip, the topmost row of white pixels at a per-channel threshold of 224 is 35 px wide in each supplied screenshot. That is about 53 px at 402 px width. The new Flutter captures measure 55 px in the preview and 56 px in the full chart at the same threshold. The first row at maximum observed width is 8 px below the top of the chip in the supplied [preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541) and 9 px below in the [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610). With the 268-to-402 px frame-width normalization, those offsets are 12 and 13.5 px. The corresponding Flutter offsets are 5 and 7 px. This quantifies the silhouette difference in both views. Raster thresholds and subpixel alignment prevent reading an exact design radius from these measurements.

The recorded radius source is 8 px at [node 19341:23901](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19341-23901). Radius and theme code were left unchanged pending the live reference for each composition. The read-only connector returned `UNAUTHORIZED`, and the collection URL was also unavailable in the web fetch. Both chart states remain open for matched Inspector and full-product verification. [Preview rerender](captures/games-top-charts-preview-flutter-compact-en-dark-stage39.png) · [Full chart rerender](captures/games-top-charts-flutter-compact-en-dark-stage39.png)

## Stage 41 · Full Inspector build diagnosis

Stage 40 was reviewed and the isolated host regenerated both chart screenshots. Its five targeted cases passed. For the native Product Inspector, the existing `game.charts` scenario opens `/games/charts` signed in with `HomeFixture.success`. The matching design is the [full chart](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19347-23610). Use `/games` and the same fixture for the [preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21541). [Inspector scenario](../../../dev_tools/inspector/hosts/product_host/lib/scenarios/product_scenarios.dart#L821)

The native build failed before compilation because Flutter could not create its configuration directory under Windows Roaming. Direct frontend compilation then failed on the host package configuration's unreadable Pub cache. An isolated package configuration redirected 84 exact-version dependencies to the readable D: cache, reducing the compiler diagnostic count from 5,755 to 62. The D: cache lacks exact copies of 36 resolved packages. Confirmed imports blocking the alternate build include `sensors_plus`, `share_plus`, `file_selector`, `shared_preferences`, `flutter_secure_storage` and `flutter_inappwebview`. Android ADB reported zero connected devices.

The local native runner's current kernel predates the filter source used in Stage 39. The read-only Figma connector also returned `UNAUTHORIZED`. No product code changed. The paired native Inspector comparison, chip-radius decision and both frame approvals remain open. [Preview rerender](captures/games-top-charts-preview-flutter-compact-en-dark-stage39.png) · [Full chart rerender](captures/games-top-charts-flutter-compact-en-dark-stage39.png)

## Stage 42 · Search Discover source differences

Stage 41 was reviewed and both charts were captured again in the isolated Flutter host. The harness opened `/games/search` from the Games header at 402×874, English Dark, 1×, with a 24 px top inset and the keyboard closed. The development catalog supplied the existing two sponsored cards and the five Top Searches titles. The signed-in account supplied Chess and Clash Royale as recents. The runner passed all five targeted cases, including the Search destination and category visibility assertions. The harness was recompiled using the Stage 39 dependencies. [Preview rerun](captures/games-top-charts-preview-flutter-compact-en-dark-stage42.png) · [Full chart rerun](captures/games-top-charts-flutter-compact-en-dark-stage42.png) · [Search capture](captures/games-search-flutter-compact-en-dark-stage42.png)

- **Search field** · At the center of the field in the supplied [Search frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21923), the flat field has about 56 px leading clearance after normalizing the 268 px viewport to 402 px. Its trailing edge nearly meets the frame. Flutter's field begins at x=72 and leaves 16 px trailing clearance. The source records a 64 px header and a 48 px back target, while the exact horizontal placement and original leading SVG remain open. [Field source](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19265-24546)
- **Top Searches** · The supplied screenshot has `#141218` through the first row, matching its page background. Flutter shows a `#171717` panel at x=16–385 with `#141218` outside it. The [earlier live Inspector review](flutter-pages-implementation.md#page-integration) records the inset panel as the source treatment. [Top Searches reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-22277)
- **Categories** · The supplied screenshot shows stacked, full-width Play instantly and Recommended entries on `#171717`. Flutter shows Puzzle and Board side by side on 179 px tiles with a 12 px gap. The earlier live review records the same two-column geometry as Flutter. The fixture categories and the active source layout need to be matched before changing composition. [Categories reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-22476)

No product styling or catalog changes were made. The read-only connector returned `UNAUTHORIZED`. The field offset, original Search SVG, and the conflicts between the supplied screenshot and the earlier Figma review remain open for a live frame and native Inspector comparison.

## Stage 43 · Compact Dark Search header alignment

Stage 42 was reviewed and both chart captures were regenerated with identical SHA-256 hashes. For the supplied [Search Discover frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21923), the normalized field starts at approximately x=56 and reaches the trailing edge. Stage 42 Flutter measured x=72–386 at the same 402 px width. The Compact Dark header now omits the horizontal wrapper padding and reuses the 48 px Back target, 8 px gap and 64 px minimum header. In the new capture the field measures x=56–402 and 346×48 at 1×, with the same y=32. Pixel sampling confirms the border crosses the new leading and trailing positions. [Before](captures/games-search-flutter-compact-en-dark-stage42.png) · [After](captures/games-search-flutter-compact-en-dark-stage43.png)

The recompiled test host passed all five targeted cases. Search geometry was also checked in eight Compact combinations of English and Persian, Light and Dark, and 1× and 2×. The layout mirrored in Persian, the field grew to 56 px at 2× and the Back hit target stayed 48×48. Light retains its earlier insets pending its reference. The shell regression test now asserts the new Dark geometry and the Back target size.

Formatting passed for both edited Dart files. The standard shell test could not start because Flutter could not access Windows Roaming. Architecture and agent-file checks reported failures in unrelated files. The read-only Figma connector returned `UNAUTHORIZED`. The original Search SVG (R-118), the live Search Results header comparison, the two Discover section conflicts from Stage 42 and the native Inspector run remain open.

## Stage 44 · Search Discover sponsored label placement

Stage 43 was reviewed and its Search field bounds were recaptured at x=56–402, y=32–80. The supplied [Search Discover screenshot](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-21923) shows **Discover games** without an AD badge beside the title. The visible Chess card carries its own AD badge. Stage 43 Flutter rendered both labels. The Compact Dark Search placement now omits the duplicate header badge and keeps the catalog-supplied card badge, existing action and chevron. The shared card and Games-tab placement were untouched. [Search placement reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19218-24608) · [Before](captures/games-search-flutter-compact-en-dark-stage43.png) · [After](captures/games-search-flutter-compact-en-dark-stage44.png)

The rebuilt isolated host passed five targeted cases and the eight English/Persian, Light/Dark and 1×/2× Search combinations. The test opened the Why this ad? sheet and verified its return to Search. In the new 402×874 Dark capture, 472 pixels changed in the sampled header-badge region and zero changed in the sampled Chess card badge region. The regenerated Top Charts and Games header images matched the previous hashes. Formatting passed for the two edited Dart files.

Light and wider Search retain their existing header treatment pending their source frames. The read-only Figma connector again returned `UNAUTHORIZED`. The full-build Inspector measurement, original Search SVG, Top Searches and Categories remain open.

## Stage 45 · Reel scrollbar and pointer regression

Stage 44 was reviewed. The Search Discover capture was regenerated at 402×874 English Dark and matched its Stage 44 SHA-256 hash. Search still has the x=56–402 field, the card-level AD badge and no duplicate header badge. The runner also reopened the ad explanation and returned to Search.

The [Reel frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71589) was recaptured at 402×874, English Dark and 1× through `/games/reels/sifu_combo?module=reels`, with the current development catalog, poster and a WebView placeholder. The owner's earlier Inspector screenshot shows the gray right-side vertical scrollbar. The new captures have full-width media and no side scrollbar. The Flutter pager has neither a Scrollbar nor RawScrollbar. Both WebView scrollbars and both WebView scroll axes are disabled, and the HTML media stage also declares `overflow: hidden`. The thin bottom line is playback progress.

An upward mouse drag settled at index 1, Clash of Clans. A downward touch swipe returned to index 0, Sifu. One WebView widget was mounted after each gesture and none remained after leaving the route. All five targeted runner cases passed, including the combined Search and Reel assertions. No product code changed in this stage. [Sifu opening](captures/games-reel-sifu-flutter-compact-en-dark-stage45.png) · [Next Reel](captures/games-reel-after-swipe-flutter-compact-en-dark-stage45.png)

The development fixture resolves the shared `games_motion_sample.mp4`. The placeholder verifies the native widget settings and the selected source, while playback and the native gesture handoff remain unverified. The read-only Figma connector returned `UNAUTHORIZED`. Native and source-frame acceptance remain open.

## Stage 46 · Reel touch direction and Downloads inventory

Stage 45 was reviewed. A freshly compiled isolated runner again opened the [Game reels frame's Flutter route](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71589) at 402×874, English Dark and 1×. An upward touch swipe opened Clash of Clans from Sifu. A horizontal touch drag on Clash of Clans held index 1. The runner rechecked the mouse drag, downward touch return and removal of the WebView on exit. All five targeted cases passed. The new Sifu, next Reel and Search captures matched their previous SHA-256 hashes. [Sifu capture](captures/games-reel-sifu-flutter-compact-en-dark-stage45.png) · [Next Reel capture](captures/games-reel-after-swipe-flutter-compact-en-dark-stage45.png)

The [Downloads coverage ledger](01-coverage-ledger.md#downloads-route-and-states) now includes six independently reproducible inventory states plus loading. It connects the page and known row references to the route, fixtures and Stage 22 Flutter evidence. Exact links for queued, paused, empty and loading and their matched comparison remain open.

The read-only Figma connector returned `UNAUTHORIZED`. ADB failed to start its daemon at port 5037. No native Reel playback or live Figma measurement was observed, and no product code changed.

## Stage 47 · Recovered collection frame links

Stage 46 was reviewed. The rebuilt isolated runner passed all five cases again, including the Reel pointer and touch assertions. Six refreshed Flutter captures, including both Reel states, matched the prior SHA-256 hashes. No product code changed.

The earlier read-only Figma review in this chat documented 36 page/state frames, 43 Tour frames and 20 drawn arrows within the [EN Dark collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452). Its navigation and missing-pages replies supplied 41 unique collection node IDs. The [coverage ledger](01-coverage-ledger.md) now contains all 41 links alongside Flutter routes and fixture instructions, including the Downloads viewport, Installed variants, About, Missions, Campaign, Leaderboard and Your Position, Reviews and Write a Review, both Bookmark sheets and all seven Tour groups. These are historical references recovered from this chat. The live connector returned `UNAUTHORIZED`.

The 43 individual Tour overlay links still need to be extracted from their groups. Undocumented state links, matching captures from the full product build and visual acceptance remain open. Known viewport, expanded-content and keyboard variants can now be addressed individually when the design connection is restored.

## Stage 48 · Live collection inventory and Search corrections

Read-only Figma access was restored. Stage 47's recovered links were reconciled with the [live EN Dark collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452). The [frame index](01-coverage-ledger.md#live-en-dark-frame-index) now links all 36 page and state frames and each of the 43 Tour steps. The index gives Flutter routes, fixture conditions and actual source dimensions. It sorts Tours by the numbered frame name, including the out-of-layer-order Games steps 10–13.

- **Search field** · [Live frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70273) and [field node](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70278) establish x=72, y=62 and 314×48. Stage 44 Flutter had x=56 and 346×48. Restoring the directional 16 px wrapper inset brought Flutter to x=72, y=62 and 314×48 at the same 54 px simulated top inset. Back measured 48×48. The live frame takes precedence over the earlier supplied screenshot for this collection.
- **Search actions and sponsored heading** · The live frame has zero chevrons on Clear and Why this ad? and one AD badge on the Discover games heading. Stage 44 Flutter had two chevrons and no heading badge. The Compact Dark route now shows the live treatment. The test also verified the card badge remains and Why this ad? still opens and returns from the sheet. [Figma capture](captures/games-search-figma-en-dark-stage48.png) · [Flutter capture](captures/games-search-flutter-compact-en-dark-stage48.png)
- **Remaining Search differences** · The live field has a plain search icon and the hint “Search games or studios”. Flutter still shows the provisional image-search icon and a shorter hint. Recents styling and seed data, sponsored-card presentation and shelf gap, section spacing, page background and Top Searches fixture order also differ. The live frame confirms an inset Top Searches panel. Those remaining differences are open.
- **Top Charts and Downloads Tour** · The live [Top Charts viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71627) shows a wallet header, icon-bearing filters and an inset list. The earlier Flutter screenshot-based adjustments need a new comparison against that frame. [Top Charts capture](captures/games-top-charts-figma-en-dark-stage48.png) The live [Downloads Tour step 5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82355) confirms the missing Auto-update on Wi-Fi control and its spotlight. It still needs a corresponding Flutter state. [Auto-update capture](captures/games-downloads-tour-auto-update-figma-en-dark-stage48.png)

The isolated runner passed all five targeted tests, including the previous Reel touch checks and eight Search theme, language and text-scale combinations. The 402×874 Search capture is from that rebuilt test host. Dart formatting found no changes in either edited file before a Windows telemetry permission error. Full product Inspector measurements and visual acceptance remain open.

## Stage 49 · Localized Search hint and live route states

Stage 48 was reviewed. Flutter still measured the Search field at x=72, y=62 and 314×48. The [live field](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70278) and [focused frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70446) say “Search games or studios”. Flutter previously displayed “Search”. The route now uses the ARB message `gamesSearchHint` in English and Persian. Flutter's localization generator wrote the three generated files, and the direct Dart formatter completed formatting because the SDK CLI could not open its cache lock. [Discover rerender](captures/games-search-flutter-compact-en-dark-stage49.png)

Five targeted cases passed. The isolated host verified the new hint in English and Persian, both themes and both text scales. It also opened the field with a 331 px simulated keyboard inset, typed the query `c` and returned to Discover after clearing the field. The focused render uses a simulated inset and does not draw native keyboard artwork. [Focused Figma frame](captures/games-search-keyboard-figma-en-dark-stage49.png) · [Focused Flutter with inset](captures/games-search-keyboard-inset-flutter-compact-en-dark-stage49.png)

The [live Results frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70619) now has its own captured evidence. The identical query displays three studio rows and a “16 results” header in Figma. The current Flutter fixture shows seven studio rows and no result-count header. Figma places the game results in an inset panel. Flutter's results are full width. Matching the data and validating the Results presentation are open. [Figma Results](captures/games-search-results-c-figma-en-dark-stage49.png) · [Flutter Results](captures/games-search-results-c-flutter-compact-en-dark-stage49.png)

The [exact Search glyph](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70279) is still pending under R-118. The shell could not resolve the Figma export host, and the read-only SVG export script was rejected by the tool approval gate. The screenshot connector remained available read-only. The generated text and both edited Dart files passed the format check. Full product Inspector and native keyboard comparisons remain open.

## Stage 50 · Search Results count and panel

Stage 49 was reviewed. A rebuilt Flutter host reproduced the previous Discover and focused-field captures with identical hashes. The [live Results frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70619) and [list source](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70675) show a separate Studios heading and a game-count heading above a 370 px panel. Stage 49 Flutter showed “Studio”, zero count headings and full-width game rows.

Flutter now shows the localized Studios heading and counts the game matches returned by the current catalog filter. The result panel reuses the collection header and GameSurface, has directional 16 px insets and paints the existing 1.5 px separator between rows. With query `c`, Flutter shows “8 results” and measures a panel from x=16 to x=386. Read-only Figma and Flutter captures both sample `#171717` inside the panel. The supplied design data shows “16 results” and three studios. Flutter shows eight games and seven studios, so the panel begins at y=666 versus y=462 in Figma. The fixture and studio layout need to be aligned before an absolute vertical comparison. The page background also differs, `#141218` in Flutter and `#0A0A0A` in Figma. [Figma Results](captures/games-search-results-c-figma-en-dark-stage49.png) · [Before](captures/games-search-results-c-flutter-compact-en-dark-stage49.png) · [After](captures/games-search-results-c-flutter-compact-en-dark-stage50.png)

All five targeted cases passed in the isolated host. Results checks covered singular and plural, Persian digits at 2× in Light, studio-only matches and the empty state. Category-only results continue through their existing flow. Localization files were regenerated and the five affected Dart files passed formatting. The original Search icon, studio presentation, matched fixture and full-product Inspector comparison remain open.

## Stage 51 · Search page surface and Studios layout

Stage 50 was reviewed and its result panel was reproduced. The live [Search Discover](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70273) and [Search Results](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70619) use `Surface/Base` (`#0A0A0A` in Dark). Stage 50 Flutter sampled at `#141218`. The Search route now selects the existing semantic page surface, and both new Dark captures sample at `#0A0A0A`. [Discover rerun](captures/games-search-flutter-compact-en-dark-stage51.png)

The [Studios section](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70630) uses a 16 px directional section inset, an 8 px space between studio rows and a 48 px logo envelope. Flutter now composes the existing section header and studio rows with those insets and spacing. With an isolated fixture containing Supercell, Miniclip.com and Chess.com in the source order, the Flutter Studios header measured x=16, y=126, 370×36. The first row measured x=16, y=174, 370×64, with its artwork envelope beginning at x=32, y=190. The next row started at y=246. The game panel began at y=462, matching Figma at the same 402×874 viewport and simulated 54 px status inset. [Source capture](captures/games-search-results-c-figma-en-dark-stage49.png) · [Three-studio Flutter capture](captures/games-search-results-c-matched-studios-flutter-compact-en-dark-stage51.png)

The normal development catalog still supplies seven matching studios and eight game matches for `c`. With that data, the new Flutter result panel starts at y=750. The matched-layout fixture only narrowed and reordered the studios. Game results, studio artwork and secondary text still need matching data. Five targeted cases passed, including results counts, studio-only and empty results, Light Persian at 2× and the prior Reel cases. Formatting passed. Original Search glyph and full-product Inspector comparison remain open. [Unmodified catalog capture](captures/games-search-results-c-flutter-compact-en-dark-stage51.png)
