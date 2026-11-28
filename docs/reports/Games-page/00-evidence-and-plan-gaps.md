# Games component discovery — evidence baseline and plan gaps

Phase 2 only. No screen, route, or widget was added to the app.

| Fact | Value |
|---|---|
| Repository revision | `7035f33` |
| Observation date | 2026-11-24 |
| Figma access | Read-only. `get_metadata` and one `get_screenshot`. No write tool, no `get_design_context`. |
| Games file key | `fIJ70UuEUkL93YMFsNeket` |
| Design System map key | `7PGTHT5CQzbTsWZQnPIQce` (`docs/agents/figma-map.md`, verified 2026-10-19). Different file. Existing component identities still cite the map key. |
| Shop revision key | `6j6P4U7CuCpb2veyJfXKoW` (D-186). Not a Games source. |
| `design/figma/LATEST` | Absent. There is no snapshot to quote for these frames. The live file is the appearance source for this pass. |
| HTML behavior source | `docs/Sample/P2E - v2.0.html` |
| Prior layer matrix | `docs/reference/components/global_component_layer_matrix.md` (Shop, Leaderboard, Missions wireframes only) |
| Identity | Contract v1.1. `componentId` is the family. `elementId` is the usage. `entityKey` and `slotPath` stay separate from the Figma node id. |

## Authority order used here

1. Figma appearance of the frames the owner cited on `fIJ70UuEUkL93YMFsNeket`.
2. Architecture v1.3, Addendum v1.4, and later decisions in `docs/agents/registers/decisions.md`. A later decision beats the October matrix when they disagree.
3. HTML only where a counterpart exists and Figma does not specify the interaction. HTML does not override appearance.
4. The October Games wireframe section is an earlier flow inventory. It does not replace the cited high-fidelity frames.

## What the execution plan missed

The plan is usable. These gaps were closed inside this phase instead of by writing a new plan.

| Gap | What the evidence shows |
|---|---|
| Cited “Reels page” `19346:23884` | This node is the first tile inside `Reels Slider` on Games Page (Expand). It is 140×248. Metadata returned no child layers. The screenshot shows a poster, a play mark, `31.2K`, the title `SIFU`, the caption, a game mark, and the name `Sifu`. No full-screen player, gesture, autoplay, or paging spec was found. |
| Reels View All | Present as a text button. No destination frame. It stays disabled in a later implementation. No placeholder route is proposed. |
| Cited “modal” `19474:27565` | The node is the full page `Profile - Terms & Privacy`, not a sheet or dialog. It is the wrong pattern for Why Ad?. |
| “Second studio component” `19406:24488` | Same studio-card family as the Games slider (`19249:24726`), repeated under Other studios. One family, several layouts. |
| Button pair `19397:24399` / `19400:24478` | Locked and active states of the follower-perk card, not a separate control family. |
| Follow `19469:26532` | State of the studio hero’s follow row: label `Following`, check icon, and `Notifications Active`. |
| Extra modules on the cited page | Featured studios advertisement, chart chips, bookmark count on the app bar, and the studio page sections Live events, Follower perk, News, Coming soon, and the studio game list. |
| Other View All controls | Play instantly, Recommended, Install games, Competitive, and Studios show View All. Only Top charts has a cited destination (`19347:23610`). Prototype links are not in metadata. No other destination frame was found by name. |
| Earlier Games wireframes | Section `19118:37807`, “Games · Wireframes (27 Oct 2026)”, holds G01–G115. G01 is a different page: For you / All games tabs, campaign cards, and search/saved under the title. The owner’s Home comparison and node `19191:20299` win for the Games tab appearance. G02, G03, G14, G17, and G18 still matter as state evidence. |
| Bookmark authority | D-123 and `JsonBookmarkStore` keep bookmark ids on the device. The owner requirement is one shared, server-backed bookmark state. Recorded in output G. Not resolved here. |
| Search results | The cited Search frame is the discover state only. Results, empty, and cleared-recent states exist on the older G16–G19 frames, with a different field and result layout. |

## Home compared with Games Page (Expand)

Home (`HomeScreen`) order: hero, recommended compact shelf, multiplayer expand shelf, competition compact shelf, quests.

Games `19191:20299` order: app bar, hero, Play instantly, Discover games ad, Recommended, Install games, Competitive, Game reels, Featured studios ad, Top charts, Studios.

Shared structure: scrolling page, hero over the bar, section header plus horizontal shelf, compact cards, one paged expand shelf, bottom navigator. Games adds ads, reels, charts, studios, and replaces the Home bar actions.

Home must keep `HomeAppBar` (`profile`, `help`, `addCoins`). The Games bar is a new category on the same app-bar family: avatar, wallet, bookmarks with a count, search. `DownloadableGameAppBar` is a different category (back, downloads, bookmark, profile) and is not the Games tab bar.
