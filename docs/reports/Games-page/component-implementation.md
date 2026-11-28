# Games component implementation

The component stage implements the 16 Games families and the three scoped extensions. The inventory records the component IDs and the Figma nodes. All newly introduced treatments are provisional. The existing Figma audit established the visible shapes, component boundaries, and detached references. The reconnected Figma connector supplied live design evidence. See [the live fidelity audit](component-fidelity-audit.md) for measurements, changes and remaining visual checks. R-117 covers missing Light twins and states.

## Public Design System contracts

| Family | Inputs and behavior | Source and status |
|---|---|---|
| `app-bar.container` | `GamesAppBar` owns the layout category and takes the existing avatar and wallet input, role-specific actions, an optional localized bookmark count, and caller-supplied Search artwork. The localized bookmark action label includes the count when relevant. Optional artwork reserves space without exposing an unlabeled control. | `19191:20303`. Games composes the Home wallet and action envelope provisionally. The source-backed App Bar catalog stays at its existing five variants until the Games spec can be extracted. The new composition appears in the Collections Gallery. |
| `collection.section-header` | The optional badge slot follows the standard one-tone title. The existing title and action paths stay callable. The badge has its own identity. | `19218:25168`. The audited title and badge are adjacent. Rendered validation and Light parity remain open. |
| `field.search` | The caller owns the text controller and optionally the focus node. Inputs are localized hint and clear label, optional source icon, enabled state, onChanged, and onSubmitted. Clear empties a filled query, reports one change, and returns focus. | `19265:24546` empty and `19265:24551` filled. Focus, disabled, and role mapping use the provisional contract. The signed-off original Search artwork is pending. |

## Games widget contracts

| Family | Typed presentation and caller contract |
|---|---|
| `game.studio-card` | The existing moreBy remains the default. iconRow takes icon children, labeledRow takes icon-and-name children, singleGame takes one preview, and sponsored takes one preview plus a badge with no footer action. The caller supplies the preview content. |
| `games.game-action-row` | chart, bookmark, studioCatalog, and searchResult share the identity shell. Rank, rank decoration, action captions, and AD badge belong to the variants that show them. Bookmark is a separate action from the game CTA. The optional metadata slot receives prepared content. Chart metadata uses catalog category, localized rating with the shared star SVG, and Instant or formatted package size. Older payloads without category continue to show the creator. |
| `games.sponsored-game-card` | Artwork, title, details, AD label and row callback. A click carries ad context in the caller. |
| `games.search-suggestion-row` / `games.search-category-tile` / `games.studio-search-result-row` | Display values and select callbacks. Search suggestion shows its rank and glyph. Category shows its count. Studio results show identity and optional verification. |
| `games.page-intro` | Typed bookmarks/topCharts presentations, title and description. |
| `games.studio-hero` / `games.follower-perk` | One caller-provided Follow state is reflected in the two widgets. The hero shows both observed Notify appearances. Notify remains disabled pending an independent action contract. Perk has locked and active states. |
| `games.studio-event-card` / `games.coming-soon-card` | Display-only media, time/date and reward information plus optional CTA. The timer and registration operation live with the caller. |
| `games.studio-news-row` | Thumbnail, title, formatted time/date, optional tag, and optional row callback. |
| `games.reel-tile` | Poster, count, caption, game icon/name, and optional tap. The audited baseline is 140×248 and the tile can grow for content. |
| `games.reel-action-rail` | One typed input per action supplies artwork, semantic label, caption/count, and callback. isSaved changes artwork and selected semantics. Save represents the reel and has no dependency on the game bookmark. |
| `games.reel-game-overlay` | Game identity, caption, and a full-width caller-owned CTA. |
| `games.ad-explanation-content` | Caller supplies the title, ordered rows, confirmation label and callback. Existing AppSheet owns the surface and dismissal integration. |

Apply `UiIdentityScope` in a preview, or supply a runtime locator. Repeated Game,
Studio, Ad, and Reel instances take their entity locator from the caller. Fixed
nested slots derive identities without exposing product text as identity keys.
The measured dimensions used in code are tracked per node in
`design/engineering/games_components.json`. Other provisional geometry and
styling borrow existing tokens until source measurement is available.

## Verification

- Collections Gallery previews the Design System App Bar, Search field, and
  Section Header. The product widget tests instantiate each Games family in
  isolation, including the Studio Card and row variants, Follow/Perk,
  and separate Reel Save and game Bookmark callbacks.
- The widget tests were launched with the existing workspace Flutter cache.
  The Flutter test engine could not connect to the local loopback listener
  (Windows socket error 10057), so test bodies are pending.
- Dark source match, generated Games App Bar source data, original Search
  artwork, and visual acceptance stay open. D-213 and D-214 govern the
  subsequent page-stage integrations.
