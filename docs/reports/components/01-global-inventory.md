# Global component inventory after Games discovery

This file is the pre-Games baseline plus the Games families. It does not replace `docs/reference/components/global_component_layer_matrix.md`. That matrix remains the October proposal. Where a decision or the code disagrees with it, the baseline and `02-change-report.md` say so.

Status:

- **implemented** — in the app now
- **identified** — named before Games, not built as that family
- **proposed** — required by the Games frames, not built
- **extend** — family exists; Games needs a bounded API addition
- **unresolved** — no family is approved

## Layer 1

| Identity | Status | Notes |
|---|---|---|
| MX-L1-01 `chip.filter-chip` | implemented | Games charts, bookmarks, and recent chips reuse it. |
| MX-L1-02 `badge.status-chip`, `badge.base` | implemented | Games uses `badge.base` for counts and AD. |
| MX-L1-03 `collection.key-value-row` | implemented | No Games use. |
| MX-L1-04 `progress.bar` | implemented | No Games use. |
| MX-L1-05 selection tile | identified | Unchanged by Games. |
| MX-L1-06 banner | identified | Follower perk did not reuse it. |
| MX-L1-07 `navigation.sticky-action-bar` | implemented | No Games use. |
| MX-L1-08 `tabs.segmented` | implemented | No Games use. The old G01 tabs are not the cited page. |
| MX-L1-09 timeline | identified | Unchanged. |
| MX-L1-10 podium as a Design System widget | not built | Shared leaderboard widget remains. |
| MX-L1-11 state hero | identified | Unchanged. |
| MX-L1-12 countdown card | identified | Studio events show a text countdown, not this card. |
| MX-L1-13 skeleton | identified | Unchanged. |
| MX-L1-14 NPS | identified | Unchanged. |
| `button.base` | implemented | Games actions. |
| `text-field.general`, password, OTP, checkbox, radio | implemented | Not the Games search field. |
| `app-bar.container` | extended, provisional | Add `games`. See GS-01. |
| `app-bar.action`, `navigation.bar`, `navigation.item` | implemented | |
| `sheet.app`, `dialog.app` | implemented | Why Ad? reuses AppSheet. |
| `AppFilterSheet` | implemented | Design System filter shell. |
| `collection.section-header` | extended, provisional | Optional badge. GS-06. |
| `collection.shelf`, `collection.page-indicator`, `layout.page-scaffold`, `AppIcon` | implemented | |
| `field.search` | implemented, provisional | GS-17. Layer 1 because it has no product model. |

## Layer 2

| Identity | Status | Notes |
|---|---|---|
| MX-L2-01 through MX-L2-11 | unchanged from the baseline | Games does not promote mission, shop, or leaderboard widgets. |
| `game.info-row` | implemented | Games hero row. |
| `reward.badge`, `reward.pill` | implemented | Studio points. |
| `collection.section` | implemented | Games modules. |
| `PlayerAvatar` | implemented | Games bar. |
| `PlayerPageFrame` | implemented | Account page frame. |
| `game.event-offer-card` | implemented | Shared by Game Details and Missions. |
| Leaderboard board | implemented | Not the chart row. |
| `SectionError`, `ConfirmationToast`, parallax canvas | implemented | Available to Games. No new behavior assigned. |

## Layer 3 — Games

| Key | `componentId` | Status | Path now or proposed |
|---|---|---|---|
| — | `game.compact-card` | implemented | `lib/features/games/.../game_compact_card.dart` |
| — | `game.expand-card` | implemented | `lib/features/games/.../game_expand_card.dart` |
| — | `game.hero-banner` | implemented | `lib/features/games/.../home_hero_banner.dart` |
| GS-20 | `game.studio-card` | extended, provisional | `lib/features/games/.../details/widgets/studio_card.dart` |
| — | Game Details pieces (`game.about-card`, media, ratings, review, primary data) | implemented | Unchanged by this pass. |
| GS-14 | `games.sponsored-game-card` | implemented, provisional | `lib/features/games/.../widgets/` |
| GS-15 | `games.reel-tile` | implemented, provisional | same area |
| GS-16 | `games.game-action-row` | implemented, provisional | same area |
| GS-18 | `games.search-suggestion-row` | implemented, provisional | same area |
| GS-19 | `games.search-category-tile` | implemented, provisional | same area |
| GS-21 | `games.studio-hero` | implemented, provisional | studio presentation widgets |
| GS-22 | `games.studio-event-card` | implemented, provisional | same |
| GS-23 | `games.follower-perk` | implemented, provisional | same |
| GS-24 | `games.studio-news-row` | implemented, provisional | same |
| GS-25 | `games.coming-soon-card` | implemented, provisional | same |
| GS-26 | `games.page-intro` | implemented, provisional | same |
| GS-30 | Why Ad? | composition | AppSheet and GS-36 |
| GS-31 | Reels player | composition | GS-34 and GS-35 |
| GS-33 | `games.studio-search-result-row` | implemented, provisional | Games widgets |
| GS-34 | `games.reel-action-rail` | implemented, provisional | Games widgets |
| GS-35 | `games.reel-game-overlay` | implemented, provisional | Games widgets |
| GS-36 | `games.ad-explanation-content` | implemented, provisional | `lib/features/games/src/presentation/widgets/ad_explanation_content.dart` |

Shop, missions, auth, account, onboarding, tour, and legal families stay as in the baseline.

## Parts that are not families

| Part | Parent |
|---|---|
| `HomeAppBarContent` | `app-bar.container` category `home` |
| Hero artwork box, parallax layers | `game.hero-banner` |
| `GameShelfSection` | Home/Games section composer over `collection.section` |
| Laurel, divider, bookmark icon, action caption | `games.game-action-row` |
| Studio stat, follow button, notify icon | `games.studio-hero` |
| Status bar, home indicator, hidden keyboard | OS chrome |
| Hidden Required/Optional under Other studios | Not a control. See Q-15. |
| G01–G115 captions and viewport lines | Annotations |

Full Games evidence: `docs/reports/Games-page/`.
