# F — Shared data dependency map

No schema is proposed. This map says who must share one entity so a later API can be planned without duplicate payloads.

| Entity | Authority to plan against | Readers | Writer | Destination | Duplication risk |
|---|---|---|---|---|---|
| Game | Backend game record, already loaded for Game Details by id | Compact card, expand card, hero row, action row, sponsored card, studio card preview, reel tile’s game mark, search suggestion when it points at a game | None in the widget. Bookmark and install commands are separate. | Game Details route for that id. Sponsored and reel destinations must use the same id, not a copied URL on each button. | A card that embeds a full game document, and a second request per visible card. |
| Studio | Backend studio record | Studio card (every presentation), studio hero, perk, news and events that name the studio, search category only when the target is a studio | Follow command | Studio page for that id | Two studio cards on one page each carrying a private follow flag. |
| Follow | One flag per studio per account | Hero follow button and perk card. Any later studio card that shows follow. | One command. Success updates every reader of that studio id. | None | Perk Follow and hero Follow posting two requests or storing two booleans. |
| Notify | Icon on the hero. Only observed together with Following. | Hero notify button | Unknown. Do not invent a second entity until the owner confirms it is independent of Follow. | Unknown | Treating the one drawn pair as two confirmed toggles. |
| Bookmark | D-213: server authority, with one account-scoped flag per game. The current device-local `JsonBookmarkStore` is pending migration. | Games bar count, bookmark rows, Game Details bookmark button, account library list | One command | Bookmarks page lists the same ids | Each row caching “saved” without the shared flag. The local store and a future server flag disagreeing after reinstall. |
| Advertisement | Backend ad record: media, text, and destination | Discover-games module on Games and on Search, featured-studios module | None in the widget | Destination id on the ad, resolved by the client action registry (D-184). The card does not hard-code a game or a URL. | Copying the destination onto every button instead of one ad target. |
| Reel | Backend reel record: poster, counts, caption, game id, and media reference. Mock server for initial page development (D-214). | Reel tile and player | Save targets reelId, independently of game bookmarks. | Player reference `19347:23848` | Decoding video inside the shelf. |
| Chart | Backend ordered list plus the selected chip id | Tab preview (five rows) and Top charts page (nine rows in the sample) | Chip selection | Same row widget, same game ids | A second hand-built list on the destination page. |
| Search | Query, recent queries, suggestion list, category list | Search page | Recent list changes on search and on dismiss/clear | Suggestion and category destinations are ids | Hard-coded recent names or category counts. |
| Balance and profile | Existing account-scoped balance and profile | Games app bar | Existing account flows. The bar does not fetch them itself. | Profile opens account, as Home already does | A Games-only copy of the wallet. |
| Page composition | Backend module list | Games tab | Server | — | A fixed Dart list of the ten sample sections. |

## Paths that must stay one chain

1. **Chart row and Play.** The row and the button receive the same game id. Play opens Game Details for that id. `Get` is a label, not a different entity.
2. **Two studio visuals and Follow.** Slider card, studio hero, and perk read one studio. Follow from the hero and Follow from the perk write one flag. Other studios’ cards update if they show that studio.
3. **Bookmark control and Bookmarks page.** The bar count, the bookmark row icon, Game Details, and the account library read one set. Removing a bookmark on the page changes the count and the Game Details icon.

## Cache

Any of these records that are cached must be account-scoped and cleared on sign-out, consistent with D-123’s deletion rule and D-184. Cache is not the authority for follow, bookmark, or an ad destination. Widgets receive display-ready values and ids. They do not parse the raw payload.

## Loading and failure

The cited frames show the populated case. Home already hides an empty shelf and shows `SectionError` for a failed section. Games modules should use that same split: a failed module does not blank the page. Screen-level failure has no high-fidelity frame. That gap is in output G.
