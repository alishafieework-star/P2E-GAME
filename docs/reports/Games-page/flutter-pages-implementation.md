# Games Flutter pages

## Page integration

- Catalog placements supply independent advertisement actions and artwork, Studio card variants, Search Discover content and a preview list per chart filter. Games records supply optional banners and icons independently of the square cover.
- Games and Search share the sponsored shelf card and placement explanation. Search uses the in-app catalog for textual matching and renders sponsored and verified result markers from the fixture. The Clear control and recent-search chips have separate visual and touch sizes.
- Studio previews use icon-only and icon-and-name slots in the existing card. The Studio page renders wallpaper, stat icons, game action captions and news tags when supplied. Following and perk eligibility use separate account read models.
- The Reel action rail sits above the game information and its full-width CTA. A playback-driven read-only bar renders below the overlay. Tile titles, ordering and destinations come from the fixture. The mock permits saves for any configured Reel id.
- The Dart frontend compiled the product entry point. A direct Flutter engine run passed 32 targeted tests covering catalog and account contracts, shell routes, the Games Gallery, control measurements, and component previews across brightness, direction and text scale. The standard Flutter commands could not write the installed SDK cache. Android device playback could not be tested because ADB could not start its daemon.
- D-215 defines the development delivery boundary. The live Figma connection was restored and reviewed read-only. Fresh pixel comparison, missing Light and state frames, and Android/iOS playback acceptance remain open.
- The live Search category grid uses 179 px tiles in two columns with 12 px gaps on its 402 px frame. Flutter now matches that geometry. The Reel uses full-bleed media, a source-linked `games.reel-header` at `19347:23854`, source-sized shades, server counts on the rail and a 370×52 CTA at the reference width. Its track uses the source 3 px height, 2 px radius, 16 px page insets and white fill over a 25% white track. Native playback and source artwork still need verification.
- The connector exposed the original Search SVG export. The development shell could not resolve the Figma asset host, so the original artwork has yet to be installed.
- The Inspector review of the Games and Search frames restored the 64 px Search header and the inset Top Searches panel, then aligned the chart preview and full list with the inset surface, chart chips, dividers and wallet header. The mock now includes the six Search categories and the source ordering of the Popular chart. Studio icon-only previews use the source 52 px slots.

## Delivered

- The product shell opens `GamesTabScreen` at `/games`. The development Games catalog supplies module order, presentation kind, record references and typed action intents. The tab composes the current Hero, App Bar, Shelf, cards and row families.
- Bookmarks, Search, Top charts and the selected Reel are pushed above the shell. The existing Details and Studio route builders handle entity destinations. The Studio page renders the catalog's stats, game list, follow state, perk eligibility and optional event, news and upcoming-release entries.
- Discover games and Featured studios use existing card families. Why Ad resolves copy by the placement ID in the action. Reel View All stays disabled even when the payload supplies a valid route.
- Development account mutations use the shared cookie transport. The mock resolves the authenticated account before applying a per-ID Bookmark, Follow or Reel Save command. Eligibility is returned separately. Bookmark logout cleanup clears frontend state without deleting server records.
- The in-app development stack and command-line fake share the catalog, account and Reel media handlers. Studio sections and chart ranks come from the development payload. On a development account switch, the Games epoch rebuilds the account read models and supersedes pending writes from the previous scope.

## Development contract and limitations

| Capability | Development implementation |
|---|---|
| Page composition | `GET /v1/games/catalog`. Localized JSON configuration comes from `tool/fake_backend/fixtures/games/games-composition.fixture` and game records come from the existing game fixtures. |
| Account state | `GET /v1/games/account/{bookmarks,following,saved-reels,perks,search-history}`. Mutable groups accept `POST` with `id` and `enabled`. Mock state lives in the server process. |
| Search | Discover and query results use the downloaded catalog. Search history is account-scoped on the mock server and supports recording, removing and clearing queries. |
| Reel playback | A user gesture starts video in the existing mobile WebView package. The rail and game information overlay the video. A media error exposes Retry. The player view is removed when covered or suspended. The development media origin serves a two-second original portrait motion fixture with byte ranges. Decoding and lifecycle verification on devices remain open. |
| Production | Games is unconfigured until the production catalog and account contracts are available. |

Search and Reel art remain provisional. The Search control currently uses the registered Image Search glyph to keep the mock flow reachable. Figma required reauthentication on the latest attempt. Visual parity, including the Reel overlay and missing Light references, still needs Flutter captures compared with the source.

## Verification

- The read-only Figma connection recovered. Reference captures were retrieved for Games, Bookmarks, Search, Search Results, Top Charts, Studio, Reel and Why Ad. Comparing the Games frame with the source exposed a missing chart filter bar on the tab. The tab now uses the catalog's chart filters and forwards the selected filter to View All.
- The Windows Inspector product host now loads the Games catalog fixture and exposes scenarios for Games, Bookmarks, Search, Top Charts, Studio and Reel. Its Dart frontend compiled. The native Windows build stopped while resolving `storage.googleapis.com` for the Windows engine artifacts, so no fresh Inspector render was captured.
- The stored Reel reference puts the action rail above the information block and gives the CTA the full width. The page integration has corrected that structure. A fresh capture remains necessary to verify the media crop, progress geometry and paints.
- Eight standalone Dart scenarios passed using the catalog, mock and Riverpod logic with no sockets. They cover embedded asset loading, byte ranges, placement copy, Reel header disabling, server-defined routes and rank data, account isolation and stale mutation completion.
- The Flutter frontend compiler produced Kernel artifacts for `lib/main.dart`, the shell navigation tests and the Games account scope tests. This check establishes compilation.
- The development API and media-server entry points compiled to Dart kernel. The token regeneration check passed.
- The Flutter runner reported Windows loopback error 10057 before the selected suites loaded. A direct Dart HTTP loopback attempt reproduced the same error.
- The Flutter debug bundle stopped in the native-asset hook when Dart could not access its telemetry log. Full analysis also encountered an analyzer-plugin dependency resolution error in this environment.
- Route tests cover navigation by the real Games header controls, selection of a Studio search result, Back, and retained search results. These assertions are pending a runnable Flutter test environment.
- Device playback, GS-family screenshot comparison, responsive and RTL render checks, and profile-mode performance are pending runtime verification.

| Surface | Current evidence | Pending visual or device evidence |
|---|---|---|
| Games and Bookmarks | Catalog composition, invalid destinations, and two-account Bookmark isolation passed standalone checks. Header navigation assertions compiled. | Captures for `19191:20299`, `19191:20303` and `19391:24234`, including wallet geometry and empty filter layouts. |
| Search | Header navigation, Studio search result and Back assertions compiled. | Discover and Results captures for `19191:21923` and `19213:23647`. Original Search artwork remains R-118. |
| Top charts and Game Details | Chart ranks match the server preview and destination. Replacing a card action changed the resolved game destination in the standalone check. | Charts capture for `19347:23610` and real Flutter Play/Get and Back behavior. |
| Sponsored content and Why Ad | Placement-bound copy and invalid placement checks passed. | Ad and sheet captures for `19218:25167` and `19474:27530`. |
| Studio | Section order and separate Follow eligibility passed standalone checks. | Studio and card captures for `19191:24728` and `19406:24488`. Follow and Perk states still need rendered captures. |
| Reel | Mock clip is served with validated HTTP byte ranges. Save remains account-scoped and View All rejects even a known chart destination. | `19347:23848` render, actual playback and background audio on Android and iOS. ADB could not start its daemon on TCP 5037 in this environment. |
