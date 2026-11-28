# Games coverage ledger

The [EN Dark Games & Game collection](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69452) was inventoried read-only. Stage 48 verified all 79 page, state and Tour frame links against current metadata. The earlier review documented 20 drawn navigation arrows. The arrows document design intent. Interactive prototype bindings and visual acceptance still need verification. [Drawn Games navigation](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87545)

## Live EN Dark frame index

Read-only metadata for the collection contains 36 page and state frames and 43 Tour frames. The index uses the newer collection node IDs, including the Reel root frame `23115:71588`. Linked component and earlier frame references remain below. All compact viewport and Tour frames here are 402×874. The Expand frames retain 402 px width and extend the content. Frame identification and visual acceptance are tracked separately.

| Figma frame and dimensions | Flutter entry and matching fixture |
|---|---|
| [Viewport · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69454) · [Expand · 402×3365.5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-69863) | `/games` with all catalog modules, signed-in account and wallet. Expand represents the complete vertical sequence. |
| [Discover · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70273) · [Keyboard · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70446) · [Results · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70619) · [Expand · 402×1126](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70744) | `/games/search` with the same recents and sponsored data. Focus for Keyboard and seed a query matching games and studios for Results. |
| [Page · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70920) · [Sheet · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70988) · [Empty sheet · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71248) | `/games/bookmarks` with saved game IDs. Open the configured bookmark-preview action with saved IDs or an empty account for the sheets. |
| [Expand · 402×1110](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71511) · [Viewport · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71549) | `/games/downloads` with active and queued transfers, updates, installed games and storage. Expand includes Auto-update. |
| [Reel · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71588) | `/games/reels/sifu_combo?module=reels` with Sifu selected and the ordered Reel module. |
| [Top Charts · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71627) | `/games/charts?filter=popular` with the Popular catalog and account wallet state. |
| [Downloadable · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71792) · [Downloadable Expand · 402×3425.5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72047) · [Installed · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72302) · [Installed Expand · 402×4439](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72641) | `/games/game/:id` with current catalog details and the appropriate package state. Use missing installation for Downloadable and a current install with player progress for Installed. |
| [Viewport · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72983) · [Expand · 402×1572](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73145) | `/games/game/clash_of_clans/about` with introduction, features, release notes and game metadata. |
| [Viewport · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73308) · [Expand · 402×1192](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73415) | `/campaign/campaign-1` from the game event with details, reward and steps. Match join state before capture. |
| [Viewport · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73523) · [Expand · 402×1452](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73584) | `/games/game/clash_of_clans/missions` with game-specific quests and Play Level progress. |
| [Play Level sheet · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73646) | Open Play Level from the game Missions or Installed tile with minutes logged and reward milestones. |
| [Game · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74036) · [Overall · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74195) · [Scrolled · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74354) · [Your Position · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74552) · [Your Position with keyboard · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74797) | `/games/game/clash_of_clans/leaderboard` with both boards and a player position. Select the requested filter, scroll or open Your Position and focus its field. |
| [Reviews · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74992) · [Write a Review · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75112) · [Write a Review with keyboard · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75238) · [Reviews Expand · 402×1152](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75368) | `/games/game/clash_of_clans/reviews` with summary and review data. Open the composer and focus it for the keyboard variant. |
| [Studio · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75491) · [Following · 402×874](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75796) · [Expand · 402×2632](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-76101) | `/games/studio/supercell` with studio data, followed state and independent perk eligibility. Expand includes the complete vertical composition. |

### Individual Tour frames

Open the route and use the fixture in the Tour route inventory below. Links follow the step number in the frame name. In the Games group, steps 12 and 13 occur before steps 10 and 11 in layer order. Stage 62 makes all 43 Flutter stops runnable, including Downloads step 5. Its test-renderer captures are in `captures/tours-stage62`; live Android and per-frame Figma visual acceptance remain open.

Stage 64 corrects Games steps 5 and 13 to the first server-selected shelf card (`games.instant.tour-card`, `games.studios.tour-card`) and Studio step 4 to the game-list content without its header, using fresh source evidence. Seven-tour transitions and message appearance are implemented under D-220. The expanded test matrix and Android visual replay remain blocked by dependency/tooling access; no previous frame acceptance status is upgraded by this repair. [Current repair evidence](implementation/tour-motion-20261128/README.md).

| Tour | Figma step frames in playback order |
|---|---|
| Games | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-76409) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-76846) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-77283) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-77720) · [5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-78157) · [6](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-78594) · [7](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-79031) · [8](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-79468) · [9](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-79905) · [10](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-81216) · [11](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-81653) · [12](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-80342) · [13](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-80779) |
| Downloads | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82091) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82157) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82223) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82289) · [5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82355) |
| About | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82422) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82612) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82802) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82992) |
| Reviews | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83183) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83331) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83479) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83627) · [5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83775) · [6](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83923) |
| Studio | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-84072) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-84405) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-84738) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-85071) · [5](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-85404) · [6](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-85737) · [7](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-86070) · [8](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-86403) |
| Campaign | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-86737) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-86872) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87007) · [4](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87142) |
| Missions | [1](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87278) · [2](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87367) · [3](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87456) |

## Tour route and fixture inventory

Each Tour row links its Figma group. The sequence below comes from the current [Flutter tour plan](../../../lib/features/tour/src/presentation/games_tour_steps.dart) and the [route and fixture test](../../../test/features/tour/games_tour_catalog_test.dart). Each ordered target identifies one planned overlay capture. To reproduce a tour, enter the listed route as a signed-in first-visit account with no dismissal or completion stored for that tour. The baseline is Compact 402×874, English Dark, 1×, keyboard closed.

| Tour | Flutter route and data | Ordered spotlight targets |
|---|---|---|
| [Games (13)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-76408) | `/games`. Use the full development catalog and its named modules. | 1. Bookmark action · 2. Install section header · 3. Search action · 4. Hero banner · 5. Play instantly · 6. Discover games · 7. Recommended · 8. Install games · 9. Competitive · 10. Reels · 11. Featured studios · 12. Top charts · 13. Studios |
| [Downloads (5)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82090) | `/games/downloads`. Use storage data and an inventory with a transfer, an available update and an installed game. Load the account's `download-preferences`. | 1. Storage · 2. Downloading · 3. Updates · 4. Installed · 5. Auto-update. All five run in Stage 62; background automatic downloads are outside D-219. |
| [About (4)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-82421) | `/games/game/clash_of_clans/about`. Use full Clash of Clans detail copy and information. | 1. Introduction · 2. Features · 3. What's new · 4. Information |
| [Reviews (6)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-83182) | `/games/game/clash_of_clans/reviews`. Use the Clash of Clans ratings summary, AI summary and at least one review. | 1. Rating summary · 2. AI summary · 3. Write a review · 4. Sort · 5. Filters · 6. Review row |
| [Studio (8)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-84071) | `/games/studio/supercell`. Use the populated Supercell catalog with the follower perk and other studios. | 1. Studio hero · 2. Live events · 3. Follower perk · 4. Games · 5. News · 6. Coming soon · 7. Most popular · 8. Other studios |
| [Campaign (4)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-86736) | `/campaign/crown`. Use the unjoined Crown campaign with its details and at least one step. | 1. Campaign hero · 2. Details · 3. Steps · 4. Join |
| [Missions (3)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-87277) | `/games/game/clash_royal/missions`. Use the Clash Royal fixture with play progress and at least one available quest. | 1. Play Level · 2. Filters · 3. Quest row |

The existing test asserts that the spotlight overlaps each populated target and that its text appears. It covers all seven tours in English Dark and also Downloads and Missions in Persian Light at 2×. Stage 62 captures 43 English Dark stops and eight additional Persian Light stops. All 43 Figma comparisons remain open; runnable targets alone are not visual acceptance.

## Downloads route and states

Open `/games/downloads` through the Downloads action on downloadable Game Details. Use Compact 402×874, English Dark, 1× and closed keyboard for the current captures. Supply device storage and the appropriate account-scoped inventory state. All states below still need a matched comparison on a refreshed product build. [Downloads group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71510) · [Viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71549) · [Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71511) · [Storage card](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71522)

| State | Fixture and Flutter capture | Known Figma reference |
|---|---|---|
| Downloading | One active transfer with progress. [Capture](captures/games-downloads-active-flutter-compact-en-dark-stage22.png) | [Downloading row](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-51199) |
| Update available | Installed record with a newer available package. [Capture](captures/games-downloads-update-flutter-compact-en-dark-stage22.png) | [Update row](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-51224) |
| Installed | One installed, current-version package. [Capture](captures/games-downloads-installed-flutter-compact-en-dark-stage22.png) | [Installed row](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-51235) |
| Paused and queued | Supply a paused or queued transfer separately. [Paused](captures/games-downloads-paused-flutter-compact-en-dark-stage22.png) · [Queued](captures/games-downloads-queued-flutter-compact-en-dark-stage22.png) | Exact state frames pending |
| Empty and loading | Resolve the inventory to zero entries, or keep the initial load pending. [Empty](captures/games-downloads-empty-flutter-compact-en-dark-stage22.png) · [Loading](captures/games-downloads-loading-flutter-compact-en-dark-stage22.png) | Exact state frames pending |

## Game Details follow-up capture inventory

Use Compact 402×874 at 1×, English Dark, with a signed-in account. Record each named state separately. Viewport and Expand links come from the earlier read-only collection review. Child links are component references used by the implementation.

| Surface | Flutter entry and data | Known design reference |
|---|---|---|
| Game Details and Installed | `/games/game/sifu`. Use the Sifu detail fixture and an installer reporting no installed package for the base capture, then the current package version for Installed. For Installed, load play progress, achievements and the game's leaderboard. | [Game Details group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71791) · [Installed viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72302) · [Installed Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72641) · [Play Level tile](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72757) · [Achievements tile](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72767) · [Installed leaderboard preview](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72777) |
| Play Level sheet | From the Installed progress tile or the Play Level tile on game Missions. Seed minutes played, current level, next level and the reward schedule. | [Play Level sheet](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73646) · [Content](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73656) |
| About This Game | From Read More on `/games/game/clash_of_clans` to `/games/game/clash_of_clans/about`. Populate introduction, features, release notes and app information. Capture the initial and scrolled views. | [Viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-72983) · [Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73145) |
| Game Missions | `/games/game/clash_royal/missions`. Seed play progress and available and historical quests for this game. Capture category and history filter states. | [Viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73523) · [Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73584) · Individual filter frames pending |
| Leaderboard and Your Position | `/games/game/clash_of_clans/leaderboard`. Supply game-specific and Overall boards, with a signed-in player position. Capture both filters and open Your Position with keyboard closed and open. | [Leaderboard group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74035) · [Game](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74036) · [Overall](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74195) · [Scrolled](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74354) · [Your Position](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74552) · [Keyboard](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74797) |
| Ratings & Reviews and Write a Review | `/games/game/clash_of_clans/reviews`. Seed the rating summary, AI summary and reviews. Open the composer and capture keyboard closed and open, then exercise the draft and retry state with a rejected submission. Use the minimal fixture for the first-review state. | [Reviews group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74991) · [Viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-74992) · [Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75368) · [Write a Review](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75112) · [Keyboard](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75238) · [Composer content](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75122) |
| Campaign | The entry test opens the Clash of Clans event and follows the fixture's action to `/campaign/campaign-1`. For the Tour use `/campaign/crown` and the separate Crown fixture. Seed the details and steps and capture unjoined and joined states. | [Campaign viewport](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73308) · [Campaign Expand](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-73415) · [Earlier Campaign reference](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=19191-23569) |

## Collection groups and Bookmarks states

- **Search** · Open `/games/search` with recent queries and an empty field. Reproduce focus and keyboard together, then enter a query with matching games and studios. Exact individual frame links in this newer group remain pending. [Search group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70272)
- **Bookmarks** · Open `/games/bookmarks` with saved game IDs, then repeat with an empty account. Open the sheet through the configured bookmark-preview action with each fixture. The newer empty page node is still pending. [Bookmarks group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70919) · [Page](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70920) · [Populated sheet](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-70988) · [Empty sheet](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71248)
- **Reel and Top Charts** · Use the ordered module at `/games/reels/sifu_combo?module=reels` and a populated requested filter at `/games/charts?filter=popular`. [Reel group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71588) · [Reel frame](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71589) · [Top Charts group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-71626)
- **Studio** · Open `/games/studio/supercell` with the populated studio record and retest Following, Locked and Active using independent follow and perk eligibility data. [Studio group](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23115-75490)

File key for every node below: `fIJ70UuEUkL93YMFsNeket`. Read-only, 2026-11-24.

Each frame is either a family, a slot of a parent, a repeat, decoration, or OS chrome. Repeats are not new families.

## Cited frames

| Node | Name | Result |
|---|---|---|
| `19191:20299` | Games Page (Expand) | Page. Composes the families in output E. |
| `19249:24802` | Games Page | Compact viewport reference. Expand remains the page baseline. |
| `19347:23848` | Games Page - Reel | Action rail `19347:23861`, game overlay `19347:23882`, and progress `19347:23898`. |
| `19213:23647` | Games Page - Search Results | Clearable query, studio results `19218:24810`, and game results `19218:24941`. |
| `19474:27530` | Why This Ad modal frame | Home reference for the explanation body inside AppSheet. |
| `19400:24329` | Game - Studio · Following | Full Following and Active perk context. |
| `19191:20300` | Phone Components / status bar | OS chrome. |
| `19191:20303` | App Bar Container | Extend `app-bar.container`. Games category. |
| `19265:24560` | Hero Section Card | Reuse hero composition (`game.hero-banner` plus featured row). |
| `19191:20965` | Play instantly | Composition: section header, shelf, `game.compact-card`. View All destination unresolved. |
| `19218:25167` | Discover games · AD | Composition: extended header, shelf, `games.sponsored-game-card`. Same module again on Search at `19218:24608`. |
| `19361:23910` | Recommended for You | Same shelf composition as Home recommended. |
| `19191:20952` | Install games | Composition: header, `game.expand-card`, `collection.page-indicator`. |
| `19361:23922` | Competitive Games | Same compact shelf composition. |
| `19346:23876` | Game reels | Composition: header, shelf, `games.reel-tile`. View All has no destination. |
| `19346:23884` | Reel · Sifu | Tile, not a player page. Screenshot anatomy recorded in output A. Metadata listed no children. |
| `19346:23894`, `19346:23904`, `19346:23914` | Further reel tiles | Repeats of `games.reel-tile`. |
| `19310:23424` | Featured studios · AD | Composition: extended header, shelf, sponsored layout of `game.studio-card`. |
| `19191:21541` | Top charts | Composition: header, filter chips, `games.game-action-row`. |
| `19272:24510` | View All on Top charts | Control. Destination `19347:23610`. |
| `19341:23900` | Chart Chips | Reuse `chip.filter-bar`. |
| `19346:23803` | Chart List | Parent of action rows. Hidden `19346:23847` holds rows 6–9; the destination page shows them. |
| `19341:23907` | Play | Slot action on the row. `button.base`. Label varies (`Play`, `Get`). |
| `19191:21740` | Studios | Composition: header, `game.studio-card` slider. View All destination unresolved. |
| `19249:24726` | Studio Slider | Shelf of `game.studio-card`. |
| `19249:24728` | Cover inside the first studio card | Slot. Not the studio page. |
| `19191:24728` | Game - Studio | Studio page. Separate node from the cover above. |
| `19406:24488` | Studio Card · Miniclip on the studio page | Repeat of `game.studio-card`, single-game layout. |
| `19469:26532` | Follow Actions | State of the studio hero follow slot. |
| `19397:24399` | Perk Card · Locked | State of `games.follower-perk`. |
| `19400:24478` | Perk Card · Active | Second state of the same family. |
| `19391:24234` | Games Page - Bookmarks | Page. |
| `19191:21923` | Games Page - Search | Discover state only. |
| `19347:23610` | Games Page - Top Charts | Page. Same row and chips as the home chart, full nine rows. |
| `19474:27565` | Profile - Terms & Privacy | Existing legal-reader page. Not a Why Ad? modal. |
| `19191:20681` and sibling footers | Navigator, home indicator, hidden keyboard | Navigator is `navigation.bar` on the Games tab. It is `hidden` on Bookmarks, Search, Top Charts, and Studio. Home indicator and keyboard are OS chrome. |

## Studio page sections

| Node | Name | Result |
|---|---|---|
| `19469:26419` | Studio Hero | `games.studio-hero`. Logo, name, tagline, three stats, follow row. |
| `19469:26442` | Follow Actions (initial) | Slot. `Follow` plus `Notifications`. |
| `19397:24319` | Live events | Shelf of `games.studio-event-card`. Header action is hidden. |
| `19397:24392` | Follower perk | `games.follower-perk`. Section header is hidden. |
| `19191:25015` | Games | `games.game-action-row` with an index and an action caption (`Installed`, file size). |
| `19397:24408` | News | `games.studio-news-row`. Tag uses `badge.base`. |
| `19397:24444` | Coming soon | `games.coming-soon-card`. |
| `19191:25214` | Most popular | Reuse compact shelf. Header action hidden. |
| `19191:25406` | Other studios | Reuse studio slider. The label frame still contains hidden Required/Optional form chrome. That chrome is not a product control. |
| `19469:26450` | Wallpaper | Decorative fill behind the hero. Not a component. |

## Search and bookmarks internals

| Node | Name | Result |
|---|---|---|
| `19265:24546` | Search Box | New `field.search`. Sits in the bar beside a back action. |
| `19191:22143` | Recent searches | Header action `Clear`, plus dismissible chips. Reuse `chip.filter-chip` (`leadingIcon`, `onDismiss` already exist). |
| `19191:22277` | Top searches | `games.search-suggestion-row`. Trailing icon, no Play button. |
| `19191:22476` | Categories | `games.search-category-tile`. Header action hidden. |
| `19391:24240` | Bookmarks title block | Shared page intro with Top charts. Slot text, not a new family beyond `games.page-intro`. |
| `19391:24245` | Bookmark Filters | Reuse `chip.filter-bar`. All / Instant / Install. |
| `19391:24252` | Bookmark List | `games.game-action-row` with studio line and bookmark toggle. |

## October wireframe section

Section `19118:37807` contains G01–G115, captions, and viewport guides. Those guides and captions are annotations.

G01 is not the page to build. Its information architecture (tabs, campaign carousel, in-content search) conflicts with `19191:20299`. The later frame wins.

These G frames are state evidence for later planning. They are not new component families:

| Frames | Why they are not new families |
|---|---|
| G02, G03, G04 | Loading, error, and new-player states of the Games tab. No high-fidelity twin. Use existing section/screen status patterns when a design is still missing. |
| G05–G11 | All-games browse, category, and filter states. No cited high-fidelity destination for those View All controls. |
| G12–G14 | Saved games, including empty and removed. The cited bookmarks page is the populated visual. Empty remains a gap. |
| G15–G19 | Older search discover, typing, results, empty, and cleared recents. Appearance of discover follows `19191:21923`. Populated results use `19213:23647`. Empty and cleared recents remain open. |
| G20–G115 | Game Details, install, web session, reviews, campaigns, and missions. `GameDetailsScreen` and the missions/campaign features already own those flows. This pass does not re-inventory them as Games-tab components. |

Prototype connections were not available from metadata. Destinations in output E come from the owner’s cited nodes and from frames found by id, not from a prototype graph.
