# Home v2 — Flutter Implementation PRD

Date: 2026-11-30  
Owner: Cyber Miller  
Status: implementation specification; unresolved navigation stays unmapped  
Delivery: four sequential phases  
Reports: `docs/reports/home/`  
Decision: D-240

## 1. Outcome and source boundaries

Bring the existing Home tab in line with EN Dark v2. The visual authority is the read-only Home section `23168:184625` in file `fIJ70UuEUkL93YMFsNeket`. Frame relationships, the image-only Event Banner override, and the server-managed Why This Ad rule come from `home-wireframe-navigation-audit-v2.md`. That audit does not supply missing prototype timing or a destination for an unmapped control.

Architecture v1.3, Addendum v1.4, and newer decisions govern structure, state, and tests. Component reference reports are evidence, not decisions. Figma access for this work is read-only.

The current Home screen is migration input. It is not evidence that the v2 frame is already implemented. The October composition placed a full-bleed hero under the status bar and then Recommended, Multiplayer, Competition, and Mission/Quest. The v2 body order is App Bar, Stories, Event Banner, Discover games, Recommended, Event reels, Multiplayer, Competition, Daily Streak, Mission and Quest. The footer Navigator is a sibling of the body, not an item inside it. The Expand frame (`402×2705`) is the same stack drawn in full, not a second route.

## 2. Rules that bind every phase

- No raw colors, sizes, radii, or durations in features. New Home measurements from the read-only viewport metadata live in `design/engineering/home.json` and are generated into `HomeTokens`.
- Level 1 reuses Design System primitives (`AppSectionHeader`, `AppShelf`, `AppPageIndicator`, `AppButton`, `AppBadge`, `AppSheet`, `AppNavigationBar`, `AppIcon`). A new Design System component needs its own contract first.
- Level 2 is only for a widget that already has two feature consumers.
- Level 3 keeps a single-owner widget in its feature. `home` orders modules. Game cards stay in `games`. Quest cards stay in `missions`.
- Presentational widgets take display-ready values and callbacks. Fixed chrome copy is ARB. Titles, rewards, balances, ratings, and ad body copy come from the server fixture (D-184). Module and slide counts are not fixed in the widget.
- An `Unmapped` control may be pressed. It does not open a guessed route. The five header actions stay separate: `184657`, `184664`, `184671`, `184679`, `184687`.
- Do not build Account, Notifications inbox, Social, Wallet, tournaments, or game install in this PRD. Avatar already opens Account Menu (D-202). The Home App Bar has no bell slot; the bell stays unmapped. Social remains the existing placeholder.

## 3. Motion

The audited frames did not expose prototype reactions. That is not proof that motion is absent.

Use motion that is already approved, and do not invent a new duration:

- Press: D-136, through the existing press scale.
- Story and Reel push/pop: the shared page slide (D-073 / D-183). Reduced Motion is immediate.
- Why This Ad and Streak Details: existing `AppSheet` open and close.
- A game card that already opens Game Details keeps the D-131 squeeze.
- The 13-step tour reuses the existing spotlight motion. Reduced Motion settles immediately.

Story and Reel do not get a new animation contract. Claim Reward has no approved result motion because the claim contract is not defined.

## 4. Gates that stay closed

- Event Banner destinations, the five View More / View All actions, Points, Coins/+, Join tournament, and the reel Install action stay unmapped.
- Why This Ad is cached per account from the last successful server payload. No client TTL is invented. Offline reading uses that cache only. Another account cannot read it.
- Claim Reward does not change a balance locally.
- Skip and Got it still clear `homeTourPending` (D-142). Skip does not record that every step was viewed. Settings can set the flag again. Closing the tour does not jump Home back to offset 0 (D-240).

## 5. Phases

Phase N+1 starts only after phase N has a written report and its visual and functional checks passed.

### Phase 1 — Existing skeleton

Remove the full-bleed hero. Put the App Bar at the top of the scrolling body, under the status inset. Keep the status scrim and the centered 600 column. Keep Recommended, Multiplayer, Competition, and Mission/Quest, and disconnect their header actions from guessed tabs. Leave the body ready for the later modules.

Visual check: compact Dark, top of the page, scrolled middle, text scale 2, RTL. Functional check: vertical scrolling does not move the shell Navigator, a horizontal shelf does not steal the vertical drag, header actions do not change route, existing Mission / Games / Shop tabs still open their current routes.

### Phase 2 — New feed modules

Stories, image-only Event Banner, Discover games, Event reels, and Daily Streak. Data and counts come from `HomeExtrasRepository`. A banner slide with no destination is not tappable. A drag does not fire a tap. An empty module hides. A failed module shows the existing retry row.

### Phase 3 — Local detail surfaces

Story and Reel open with the shared page slide. Horizontal paging moves through the server-ordered stories. Vertical paging moves through the server-ordered reels (the same full-screen paging idea as D-216). Save and Share stay disabled until a server action exists. Why This Ad and Streak Details open and close through `AppSheet`. Got it dismisses them.

### Phase 4 — Thirteen-step tour and confirmed routes

Replace the five HTML stops with the thirteen Figma stops, in source order, using the existing spotlight. Anchors that are not on screen are skipped. Avatar stays on Account Menu. Bell, wallet amounts, banner destinations, and the detail CTAs stay unmapped and are listed in the phase report.

## 6. Out of scope

Production endpoints, a claim transaction, a notifications inbox, Social, Wallet, tournaments, and any commit that was not separately requested.
