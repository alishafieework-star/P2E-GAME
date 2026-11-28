# G — Open questions and design gaps

Nothing in this list is an approved behavior. A later phase needs the owner or the designer to close it.

| Id | Gap | Evidence | Severity | Effect | Who closes it | Done when |
|---|---|---|---|---|---|---|
| Q-01 | Why Ad? has a Home sheet reference at `19474:27530`. | Figma screenshot. The cited Terms & Privacy node is a separate page. | Medium | Build the sheet body from caller-supplied content. | Owner | Games copy and page-stage integration are approved. |
| Q-02 | Reel page appearance is available at `19347:23848`. | Figma screenshot and `Flow · Reel`. | High | Build standalone rail and overlay. Page-stage playback uses the mock server and Save targets the reel. View All stays disabled. | Owner | Playback lifecycle and remaining action behavior are specified for the page stage. |
| Q-03 | Server is the bookmark authority (D-213). Current runtime uses the D-123 device store. | Owner decision and `game_details_repository.dart`. | High | Standalone widgets receive server-owned state through caller inputs. | Owner | Page-stage plan settles migration/offline treatment and connects the server-backed implementation. |
| Q-04 | Notify may or may not be independent of Follow. Only two combined visuals were found. | `19469:26442`, `19469:26532` | Medium | The hero can be built as one observed pair. A separate notify API would be a guess. | Designer or owner | A frame or a note shows the legal combinations. |
| Q-05 | View All on Play instantly, Recommended, Install games, Competitive, and Studios has no cited destination. | Those buttons are on `19191:20299`. Name search of the wireframe page found no matching destination. Prototype links are not in metadata. | High | Those actions stay disabled, same rule as Reels View All, until a frame is cited. | Owner | Each control is either given a frame or explicitly disabled. |
| Q-06 | Populated results have a current frame. Empty and cleared recents still use older evidence. | `19213:23647` and G16–G19. | Medium | The populated result components are in scope. | Designer | Confirm the current empty and cleared-recent appearance. |
| Q-07 | Bookmarks empty and removed states are only on G14 and G13, not on `19391:24234`. | Both nodes | Medium | The populated page is specified. Empty is not. | Designer | An empty frame in the new visual language, or permission to use the existing empty pattern. |
| Q-08 | Games tab loading and error are G02 and G03, which use the old tab layout, not `19191:20299`. | G02, G03, and the new page | Medium | Section errors can follow Home. A full-page failure visual is unspecified for the new layout. | Designer | A frame, or permission to use the existing status pattern. |
| Q-09 | No Light frames were found for the cited Games pages. | Walked nodes are Dark | Medium | Dark can be matched. Light stays the theme resolver’s job only where tokens already exist. New families need Light specs or an explicit provisional note. | Designer | Light twins, or a registered provisional. |
| Q-10 | Reel tile layer tree was not returned. | `get_metadata` on `19346:23884` was an empty frame. The screenshot is not empty. | Medium | Slots are inferred from pixels. A build should confirm text versus baked artwork. | Design extraction | A layer dump or a component with real text nodes. |
| Q-11 | Coming soon has one state. Pre-registered is not drawn. | `19397:24451` | Low | The button can be built as a single action. A second look would be a guess. | Designer | A second frame, or confirmation that the label is only server text. |
| Q-12 | Filter chip geometry differs at some audited nodes. | Charts and Bookmarks show 30/32 px source pills. The code medium pill has an 18 px line and 7 px vertical padding per side at 1×, with a 48 px minimum interaction envelope. Recent Search shows a 36 px chip with inline remove; the current dismiss action sits beside the visual pill. | Low | Reuse covers interaction and needs visual review before page styling. | Designer and implementation | Confirm geometry and treatment for each use. |
| Q-13 | October G01 is a different Games tab (For you / All games, campaigns, in-content search). | `19118:38219` versus `19191:20299` | High if someone builds G01 | Building G01 would contradict the owner’s Home comparison. This inventory follows `19191:20299`. | Owner | Confirm the October section is historical for the Games tab. |
| Q-14 | HTML bookmarks are a modal and a toast. Figma bookmarks are a page. | `P2E - v2.0.html` around the bookmarks modal. Frame `19391:24234`. | Medium | The page is the appearance. Toast copy is not a new component. `ConfirmationToast` already exists if a confirmation is later required. | Owner | Say whether a toast is still required after the page exists. |
| Q-15 | “Other studios” label still contains hidden Required and Optional form chrome. | `19191:25410` | Low | Implement the visible label only. | Designer | The hidden form chrome is removed or confirmed as accidental. |

## Behavior that was looked for and not found

| Topic | Figma | HTML |
|---|---|---|
| Reel swipe, autoplay, mute, preload, end card | Not specified | No reels block found |
| Transition into a reel | Not specified | Not specified |
| Why Ad? content and dismissal | Not specified | Not specified |
| Whether Follow and Notify can differ | Not specified | Studio follow exists in the HTML studio screen. Notify is not specified there as a separate Games control. |

Page pushes use the existing shared slide. That is an app rule (D-073), not a Games-specific invention. Button press uses D-136. Reduced motion uses the existing hold-still rule.
