# Home --- Wireframe, Content & Navigation Specification

**Project:** MY P2E / MyGame\
**Design file:** `MY-P2E Copy`\
**Design version:** `EN - Dark Version - v2`\
**Audit date:** 2026-11-30\
**Document revision:** V2 (existing report edited; original V1 retained)\
**Status:** Existing frame inventory and named-flow audit retained; product-owner overrides incorporated; several interaction hotspots and destination mappings remain unresolved.\
**Scope:** Home screen, its expanded canvas representation, 13-step first-entry tour, Story/Reel views, Why This Ad sheet, Daily Streak details, Event Banner image-only carousel behavior, and cross-area entry/exit connections.

> This document records what is present in the live Figma structure, what can be established from named Flow Arrow vectors and geometry, and explicit product-owner decisions that override the visual reference. A named Flow Arrow proves a documented frame relationship; it does not, by itself, prove the exact clickable hotspot, trigger, backend rule, or runtime behavior. Figma prototype connections have a separate hotspot, trigger/action, and destination definition ([Figma: Connect your prototype](https://help.figma.com/hc/en-us/articles/360040315773-Connect-your-prototype)). Unverified behavior is explicitly marked rather than silently assumed.

------------------------------------------------------------------------

## 1. Source of truth and audit method

  --------------------------------------------------------------------------------------------------------------------------------------------
  Source                  Node                                                                                         Purpose
  ----------------------- -------------------------------------------------------------------------------------------- -----------------------
  Parent page, EN - Dark  [`23168:173667`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-173667)   Locate Home and
  v2                                                                                                                   cross-area connectors

  Home section            [`23168:184625`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184625)   Main page, detail
                                                                                                                       screens, and Home-local
                                                                                                                       arrows

  Home main page          [`23168:184627`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184627)   Normal viewport
                                                                                                                       composition

  Home expanded page      [`23168:184701`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184701)   Full scroll content

  Home tour section       [`23168:184775`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184775)   13 first-entry tour
                                                                                                                       frames

  Home local arrows       [`23168:186457`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186457)   Story, Reel, ad
                                                                                                                       explanation, streak
                                                                                                                       details

  Cross-area arrows       [`23168:238230`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238230)   Home connections to
                                                                                                                       other app areas

  Story detail            [`23168:186130`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186130)   Full-screen Story view

  Event Reel detail       [`23168:186176`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186176)   Full-screen short-video
                                                                                                                       view

  Why This Ad             [`23168:186223`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186223)   Advertising
                                                                                                                       transparency sheet

  Streak details          [`23168:186327`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186327)   Seven-day reward
                                                                                                                       explanation
  --------------------------------------------------------------------------------------------------------------------------------------------

### Evidence levels

-   **F-G --- Figma + geometry:** the arrow's named source/destination
    and its endpoint placement were checked against frame bounds.
-   **F-N --- Figma name:** the named arrow identifies a
    source/destination, but the source-control mapping was not
    geometrically confirmed.
-   **F-S --- Figma structure:** the frame or component exists in the
    live document; existence alone does not prove a navigation path.
-   **I --- Inference:** a likely interpretation from layout or copy;
    not an independently drawn route.
-   **U --- Unresolved:** more prototype inspection or a product
    decision is needed.

The audit was read-only. No Figma layers were edited. The Figma file
uses the `23168:` node namespace for this v2 page. Do not substitute
older `23115:` IDs from the earlier design version.

### Revision log — V2

- Preserved the original Home frame inventory, all named Flow Arrow IDs, the 13-step Tour inventory, and the existing section structure.
- Added the five separate View More / View All controls to the unresolved navigation register.
- Added the product-owner override for the Event Banner carousel: image-only slides; the entire slide image is the tap target when a destination exists; no overlaid text or CTA button.
- Reclassified the additional sentence in Why This Ad as non-authoritative sample/design content. The modal's main copy is server-managed and cached by the app; it is not a confirmed design defect.
- Added explicit implementation and QA requirements for the new Event Banner behavior and server-managed Why This Ad content.

------------------------------------------------------------------------

## 2. Scope and inventory

  -------------------------------------------------------------------------
  Item                                         Count Interpretation
  --------------------- ---------------------------- ----------------------
  Home section                                     1 `23168:184625`

  Main page                                        2 Normal viewport and
  representations                                    expanded/full-scroll
                                                     representation

  Home first-entry tour                           13 Sequential guide
                                                     frames

  Detail frames                                    4 Story, Event Reel, Why
                                                     This Ad, Streak
                                                     Details

  Home-local named                                 4 All connect the
  arrows                                             expanded Home
                                                     representation to a
                                                     detail frame

  Cross-area Home                                  8 6 primary app-area
  outgoing arrows                                    destinations plus 2
                                                     content destinations

  Incoming Home arrows                             4 Two
  in cross-area group                                post-authentication
                                                     routes and two
                                                     registration-to-tour
                                                     routes

  Explicit Figma                                   0 No reactions were
  prototype reactions                                exposed by the
  read from frames                                   inspected frame nodes;
                                                     do not interpret this
                                                     as proof that no
                                                     prototype interactions
                                                     exist elsewhere
  -------------------------------------------------------------------------

### Main page dimensions

-   Device frame: **402 × 874 px**.
-   Expanded frame: **402 × 2705 px**.
-   Both retain the same content order and fixed footer/navigation
    concept.
-   The expanded frame is a full-content representation, not a separate
    product destination.

------------------------------------------------------------------------

## 3. Home page hierarchy and content

The normal Home frame contains a phone status area, scrollable body, and
fixed footer/navigation. The body is 740 px high in the 874 px viewport;
the footer is 80 px high.

  -------------------------------------------------------------------------------
              Order Section /     Node          Dimensions /  Visible content and
                    component                   structure     role
  ----------------- ------------- ------------- ------------- -------------------
                  1 Phone         `184628` /    402 × 54      iPhone status bar
                    Components /  `184629`                    
                    Status Bar                                

                  2 App Bar       `184631`      402 × 64      Account avatar,
                    Container                                 points balance,
                                                              coin
                                                              balance/top-up,
                                                              notification bell

                  3 Stories       `184632`      402 × 124     Horizontal story
                                                              row: Royale Cup, 2×
                                                              Points, New game,
                                                              Chess Week,
                                                              Winners, 9 Kings

                  4 Event Banner  `184639`      402 × 296     Horizontal
                                                              event/tournament
                                                              slider; three event
                                                              cards in the canvas

                  5 Discover      `184649`      402 × 182     Sponsored games
                    games · AD                                carousel, AD
                                                              marker, "Why this
                                                              ad?"

                  6 Recommended   `184656`      402 × 282     Compact game cards
                    for You                                   with points and
                                                              ratings

                  7 Event reels   `184663`      402 × 326     Vertical
                                                              short-video/event
                                                              cards and View All

                  8 Multiplayer   `184670`      402 × 323.5   Featured wide game
                    Games                                     card and carousel
                                                              pagination

                  9 Competition   `184678`      402 × 282     Competitive game
                    Games                                     cards with points
                                                              and ratings

                 10 Daily Streak  `184685`      402 × 270     Daily check-in,
                                                              weekly progress,
                                                              coin reward, streak
                                                              details

                 11 Mission and   `184686`      402 × 421.5   Quest/game cards,
                    Quest                                     progress, reward
                                                              tiers, countdown,
                                                              View All Missions

                 12 Footer /      `184695` /    402 × 80 /    Persistent bottom
                    Navigator Bar `184696`      402 × 68      navigation: Home,
                                                              Mission, Games,
                                                              Social, Store
  -------------------------------------------------------------------------------

### 3.1 App bar

The visible app bar contains: - Profile/avatar entry. - Points balance
(sample content: `12,450 pts`). - Coins balance (sample content:
`1,450`) and plus/top-up affordance. - Notification bell with a red
unread indicator.

The displayed balances and badge counts are sample design content, not
fixed business rules. Runtime values must come from the appropriate
account/wallet/notification data source.

### 3.2 Stories

Six story instances are present in the row: 1. Royale Cup 2. 2× Points
3. New game 4. Chess Week 5. Winners 6. 9 Kings

The Story detail frame contains: - Story artwork/background and
top/bottom shading. - Progress indicator. - Story header with
publisher/time and LIVE/tournament metadata. - Content title and
description. - CTA: "Join tournament".

The 13-step tour describes Stories as news from games and events; it
says users can tap the sides to move through a story and drag sideways
for the next one. These gestures are copy in the tour and should be
verified against the intended interaction implementation.

### 3.3 Event Banner — image-only carousel (product-owner override)

The Event Banner section (`23168:184639`) contains an `Event Slider` (`23168:184714`) with three card instances:

| Slide | Figma instance | Current sample text / CTA in Figma |
|---|---|---|
| Royale Weekend Cup | [`23168:184715`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184715) | Tournament; Ends in 2d 14h; Royale Weekend Cup; Top 100 players share 50,000 pts; Join now |
| Double points in Sifu | [`23168:184716`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184716) | Tournament; 3 days left; Double points in Sifu; Every mission pays 2× until Monday; Play now |
| MONOPOLY night | [`23168:184717`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184717) | Tournament; Friday 20:00; MONOPOLY night; Play with friends for +1,500 pts; Remind me |

**Authoritative implementation override supplied by the product owner:** the Event Banner slides must be image-only. Do not render the Figma sample badge, timer, title, description, reward copy, or separate CTA button over the artwork. The intended presentation is the image itself, without additional text or buttons.

- If a slide has a destination, make the entire visible slide/image one tappable hit area that opens that specific slide's destination. Do not add a separate button inside the image; each slide keeps its own destination mapping.
- If a slide has no configured destination, do not invent one; it remains an image-only carousel item.
- Preserve horizontal swipe/drag to move between slides. Distinguish a deliberate tap from a drag so a swipe does not accidentally open the slide destination.
- The sample CTA labels `Join now`, `Play now`, and `Remind me` are present in the current Figma instances but are superseded for implementation by this override. If a reminder operation is still required, it needs a separate product interaction decision because the visible CTA is being removed.
- The three sample event names identify the current Figma instances; they are not fixed runtime content. The destination for each slide remains individually unresolved until a canonical event destination is supplied.

The tour describes this area as "Live events": tournaments and events rotate automatically; users can drag to flip through them and tap one to join. Retain the carousel behavior, but implement the tap on the whole image/slide rather than on a text/button CTA. The user-approved image-only override takes precedence over the current Figma card composition.

### 3.4 Discover games --- sponsored inventory

The section header contains: - Title: Discover games. - AD badge. - Text
action: Why this ad?

The sponsored slider contains four named card instances: - Chess. - 8
Ball Pool. - 9 Kings. - Oh, Snack!

Cards show a Sponsored label, game identity, publisher, and rating in
the sample content. The tour explicitly says studios pay to show games
in this section and directs users to "Why this ad?" for an explanation.

### 3.5 Recommended for You

The horizontal game slider uses compact game cards. The main frame
contains four instances, with three fully visible in the viewport.
Sample games include Sifu, 9 Kings, Dome Keeper, and Oh, Snack!.

The cards show: - Game artwork. - Points reward badge (sample: +250
pts). - Game name. - Studio/publisher. - Rating.

The section header includes View More. No dedicated outgoing Flow Arrow
from this header/button was found in the audited Home flow group. Its
destination remains unresolved.

### 3.6 Event reels

The reel slider contains four named reel cards: - Royale Cup finals:
last 10 seconds. - MONOPOLY night recap. - Chess Week: best move so
far. - Double points run in Sifu.

The visible cards include view/play counts, captions, and game identity.
The section header includes View All.

The Event Reel detail frame (`186176`) contains: - Full-screen reel
video area. - Top and bottom shade overlays. - Reel header. - Right-side
actions: Save and Share (with engagement counts in the sample). -
Game/studio identity and reel caption. - CTA shown in the sample:
`Install · +520 pts`. - Video progress bar.

The tour says a reel can be tapped to watch and View All opens the full
feed. The exact full-feed destination is not identified by a named Home
outgoing arrow.

### 3.7 Multiplayer Games

The section uses one wide "Games Expand Card" within a horizontal slider
and a three-dot pagination indicator. The sample featured game is
MONOPOLY, with: - Large artwork. - Reward badge (+1,500 pts). - Game and
publisher identity. - Play Now CTA. - In-app Purchases disclosure.

The section header contains View More. No dedicated Home Flow Arrow
identifies its destination.

The tour separately describes "Featured game" as a hand-picked game and
says Play Now enters without a download. The featured-game tour target
and the multiplayer card are visually represented within the same Home
content region; the precise relationship between those descriptions
should be verified before implementation. Do not generalize the "no
download needed" statement to every installable game.

### 3.8 Competition Games

The horizontal compact-card slider contains four sample games: - Chess
--- Chess.com. - Hokm --- Toofun Games. - Backgammon --- Easybrain. -
Poker --- Zynga.

Cards show points reward and rating. The header contains View More. No
dedicated outgoing Home Flow Arrow identifies the destination.

The tour describes these as ranked games where every win moves the
player up that game's leaderboard.

### 3.9 Daily Streak

The Home streak card includes: - Title: Daily Streak. - Description:
"Check in today and get 10 Coins." - Reward tag: +10 coins. - Seven day
labels and dates, including Today. - Progress line and day-status
icons. - "Streak details" action. - "Claim Reward" CTA.

The Streak Details frame (`186327`) presents a modal/bottom-sheet
composition over the Home screen: - Title: Daily Streak. - Explanation:
"Check in every day to collect. Miss a day and the streak starts
over." - Seven reward days: - Day 1: +10 - Day 2: +10 - Day 3: +20 - Day
4: +20 - Day 5: +30 - Day 6: +30 - Day 7: +100 - CTA: Got it.

The exact eligibility, reset timezone, missed-day policy beyond the
displayed copy, claim idempotency, and reward transaction behavior are
not defined by this wireframe.

### 3.10 Mission and Quest

The section contains: - Header: Mission and Quest. - Action: View All
Missions. - Horizontal slider with two large game/quest cards. -
Pagination indicators.

The sample card content includes: - Game identity and studio. - Continue
or Start Quest action. - Reward tiers such as +250, +500, and 1,000
pts. - Completion progress (sample: Completed 2 of 3). - Earned/total
points. - Countdown split into days, hours, minutes, seconds.

A second sample card is for 8 Ball Pool. A direct Home-to-Mission Quest
Flow Arrow exists, but the endpoint geometry does not prove which
individual card/button is the trigger. The View All Missions header
action has no separately named arrow in this Home group.

### 3.11 Bottom navigation

The shared navigator shows five destinations: - Home (selected). -
Mission. - Games. - Social. - Store.

Red notification badges appear on Mission and Store in the sample. These
badge values are dynamic and should not be hard-coded. The Home frame
and expanded Home frame both include the navigator.

------------------------------------------------------------------------

## 4. Home-specific detail screens and overlays

### 4.1 Story detail --- `23168:186130`

  -----------------------------------------------------------------------
  Property                            Observed content
  ----------------------------------- -----------------------------------
  Frame size                          402 × 874

  Main layers                         Story Art, Top Shade, Bottom Shade,
                                      Phone Components, Progress, Story
                                      Header, Story Content, Home Slider

  Header sample                       Royale Cup · MyGame Events · 2h ·
                                      LIVE

  Metadata                            Tournament · ends Sunday 23:59

  Title                               Royale Weekend Cup

  Description                         Play Clash Royale this weekend. The
                                      top 100 players share 50,000 pts,
                                      and everyone who joins gets +150
                                      pts.

  CTA                                 Join tournament
  -----------------------------------------------------------------------

### 4.2 Event Reel detail --- `23168:186176`

  -----------------------------------------------------------------------
  Property                            Observed content
  ----------------------------------- -----------------------------------
  Frame size                          402 × 874

  Main layers                         Reel Video, top/bottom shade, phone
                                      components, Reel Header, Actions,
                                      Video Progress, Reel Info

  Header                              Event reels

  Actions                             Save, Share

  Game                                Clash Royale · Supercell

  Caption                             Royale Cup finals: the last 10
                                      seconds of the final round.

  CTA                                 Install · +520 pts
  -----------------------------------------------------------------------

### 4.3 Why This Ad --- `23168:186223`

The frame is a modal/sheet over the Home composition. The Figma frame demonstrates the modal structure and sample content, including the title `Why am I seeing this ad?`, explanatory body copy, and the `Got it` action.

**Product-owner clarification — authoritative content model:** the main content of this section is determined by the server and cached in the app. Therefore, the copy extracted from the Figma frame is not a fixed string contract. The additional sentence `Next time you'll sign in with your account and your password or a one-time code.` is not to be treated as a confirmed design defect or as mandatory ad-disclosure copy. It may be placeholder/sample content from the design exercise. Do not hard-code that sentence or reject the modal layout because of it.

Implementation should keep the modal presentation and dismissal behavior, load the current server-provided content, and use the app's cache when appropriate. The cache lifetime, refresh/invalidation rule, offline fallback, and content versioning are backend/product decisions that are not specified by this wireframe.

### 4.4 Streak Details --- `23168:186327`

A modal/bottom sheet with a seven-day reward calendar and Got it action.
The reward values are the sample design values listed in §3.9.

------------------------------------------------------------------------

## 5. Cross-area navigation from Home

The cross-area arrows are stored in the parent group
`Flow Arrows · Between areas` (`23168:238230`). Eight outgoing arrows
name Home as their source.

  ------------------------------------------------------------------------------------------------------------------------------------------------------
  Flow ID        Named source   Named            Destination frame                                                                      Evidence / note
                                destination                                                                                             
  -------------- -------------- ---------------- -------------------------------------------------------------------------------------- ----------------
  `238241`       Home Page      Account Menu     [`224050`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-224050)   F-G for frame
                                                                                                                                        destination;
                                                                                                                                        source control
                                                                                                                                        likely
                                                                                                                                        avatar/profile

  `238255`       Home Page      Notifications    [`237455`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-237455)   F-N; destination
                                                                                                                                        confirmed, exact
                                                                                                                                        Bell origin not
                                                                                                                                        geometrically
                                                                                                                                        matched

  `238249`       Home Page      Mission Page     [`186464`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186464)   F-G for
                                                                                                                                        destination;
                                                                                                                                        source control
                                                                                                                                        likely Mission
                                                                                                                                        tab

  `238244`       Home Page      Games Page       [`196144`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-196144)   F-G for
                                                                                                                                        destination;
                                                                                                                                        source control
                                                                                                                                        likely Games tab

  `238237`       Home Page      Social Page      [`207296`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-207296)   F-G for
                                                                                                                                        destination;
                                                                                                                                        source control
                                                                                                                                        likely Social
                                                                                                                                        tab

  `238239`       Home Page      Shop Page        [`214243`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-214243)   F-G for
                                                                                                                                        destination;
                                                                                                                                        source control
                                                                                                                                        likely Store tab

  `238240`       Home Page      Game             [`197911`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-197911)   F-G for
                 (Expand)       (Downloadable)                                                                                          destination;
                                                                                                                                        exact game
                                                                                                                                        card/CTA trigger
                                                                                                                                        unresolved

  `238248`       Home Page      Mission Page -   [`188986`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-188986)   F-G for
                 (Expand)       Quest                                                                                                   destination;
                                                                                                                                        exact quest
                                                                                                                                        card/CTA trigger
                                                                                                                                        unresolved
  ------------------------------------------------------------------------------------------------------------------------------------------------------

**Important geometry qualification:** The arrow endpoints are placed at
the destination frame boundaries. This confirms the frame-to-frame
connection. For several long cross-area arrows, the start point is not a
precise hit-target coordinate on the 402 px Home screen. Therefore, the
likely avatar/tab/card mapping is based on the name and visible layout,
not a proven prototype hotspot.

### 5.1 Incoming routes to Home

  -----------------------------------------------------------------------
  Flow ID           Source            Destination       Interpretation
  ----------------- ----------------- ----------------- -----------------
  `238251`          Login with        Home Page         Successful email
                    Email - Welcome                     login returns to
                    Back                                Home

  `238253`          Login with        Home Page         Successful phone
                    Phone - Welcome                     login returns to
                    Back                                Home

  `238256`          Register with     Home Page - Tour  Phone
                    Phone - All Set   Guide 1/13        registration
                                                        enters first Home
                                                        tour step

  `238259`          Register with     Home Page - Tour  Email
                    Email - All Set   Guide 1/13        registration
                                                        enters first Home
                                                        tour step
  -----------------------------------------------------------------------

These are named Figma relationships. Runtime authentication
success/failure handling and persistence are outside this Home audit.

------------------------------------------------------------------------

## 6. Home-local Flow Arrows

All four arrows in `Flow Arrows · Home` (`23168:186457`) are named from
`Home Page (Expand)`.

  --------------------------------------------------------------------------------------------------------------------------------------------------
  Flow ID        Named          Destination frame                                                                      Likely visible Evidence
                 destination                                                                                           trigger        
  -------------- -------------- -------------------------------------------------------------------------------------- -------------- --------------
  `186461`       Home Page -    [`186130`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186130)   Story card     F-G frame
                 Story                                                                                                                destination;
                                                                                                                                      story card
                                                                                                                                      likely

  `186460`       Home Page -    [`186176`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186176)   Reel card      F-G frame
                 Event Reel                                                                                                           destination;
                                                                                                                                      reel card
                                                                                                                                      likely

  `186459`       Home Page -    [`186223`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186223)   Why this ad?   F-G frame
                 Why This Ad                                                                                                          destination;
                                                                                                                                      this trigger
                                                                                                                                      is named in
                                                                                                                                      the UI

  `186458`       Home Page -    [`186327`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186327)   Streak details F-G frame
                 Streak Details                                                                                                       destination;
                                                                                                                                      this trigger
                                                                                                                                      is named in
                                                                                                                                      the UI
  --------------------------------------------------------------------------------------------------------------------------------------------------

The arrow group uses a consistent visual style: grey solid stroke,
approximately `#A1A1AB`, 5 px weight, 100% opacity, dash pattern
`[16, 12]`. This is a visual observation, not a product-semantic legend.

------------------------------------------------------------------------

## 7. First-entry Home Tour --- all 13 steps

The Home tour section contains 13 frames, all 402 × 874 px. The path is
the numbered sequence in the frame names. No separate Flow Arrow was
found between tour steps. Each tour card contains Skip and Next; the
final step uses Got it.

  ----------------------------------------------------------------------------------------------------------------------------------------------
                   Step Frame node                                                                             Title            Description /
                                                                                                                                instructional
                                                                                                                                copy
  --------------------- -------------------------------------------------------------------------------------- ---------------- ----------------
                   1/13 [`184777`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184777)   Your account     Your profile,
                                                                                                                                wallet, settings
                                                                                                                                and the ticket
                                                                                                                                center open from
                                                                                                                                here.

                   2/13 [`184881`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184881)   Your wallet      Points you earn
                                                                                                                                from games and
                                                                                                                                quests show up
                                                                                                                                here. Coins
                                                                                                                                unlock extras,
                                                                                                                                tap + to top up.

                   3/13 [`184985`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184985)   Help on every    Lost on a page?
                                                                                                               page             Tap ? and you
                                                                                                                                get a short tour
                                                                                                                                of that page.

                   4/13 [`185089`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185089)   Stories          News from games
                                                                                                                                and events. Tap
                                                                                                                                the sides to
                                                                                                                                move through a
                                                                                                                                story, drag
                                                                                                                                sideways for the
                                                                                                                                next one.

                   5/13 [`185193`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185193)   Live events      Tournaments and
                                                                                                                                events turn over
                                                                                                                                on their own.
                                                                                                                                Drag to flip
                                                                                                                                through them,
                                                                                                                                tap one to join.

                   6/13 [`185297`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185297)   Sponsored games  Studios pay to
                                                                                                                                show these games
                                                                                                                                here. "Why this
                                                                                                                                ad?" tells you
                                                                                                                                why you see
                                                                                                                                them.

                   7/13 [`185401`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185401)   Points on every  The badge shows
                                                                                                               game             how many points
                                                                                                                                a game pays out,
                                                                                                                                the star is its
                                                                                                                                rating from
                                                                                                                                other players.

                   8/13 [`185505`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185505)   Event reels      Short clips from
                                                                                                                                tournaments and
                                                                                                                                events. Tap one
                                                                                                                                to watch, View
                                                                                                                                All opens the
                                                                                                                                full feed.

                   9/13 [`185609`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185609)   Featured game    A hand-picked
                                                                                                                                game to start
                                                                                                                                with. Tap Play
                                                                                                                                Now and you are
                                                                                                                                in, no download
                                                                                                                                needed.

                  10/13 [`185713`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185713)   Competition      Ranked games.
                                                                                                               games            Every win moves
                                                                                                                                you up that
                                                                                                                                game's
                                                                                                                                leaderboard.

                  11/13 [`185817`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185817)   Daily streak     Check in once a
                                                                                                                                day to collect
                                                                                                                                coins. After you
                                                                                                                                check in, the
                                                                                                                                button counts
                                                                                                                                down to the next
                                                                                                                                one.

                  12/13 [`185921`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-185921)   Missions and     Clear each step
                                                                                                               quests           before the timer
                                                                                                                                runs out to
                                                                                                                                stack up bonus
                                                                                                                                points on top of
                                                                                                                                your game
                                                                                                                                rewards.

                  13/13 [`186025`](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186025)   Everything else  Missions, all
                                                                                                               lives here       games, friends
                                                                                                                                and the shop. A
                                                                                                                                red badge means
                                                                                                                                something new is
                                                                                                                                waiting for you.
  ----------------------------------------------------------------------------------------------------------------------------------------------

### 7.1 Tour mechanics visible in the design

-   Progress is represented as a 13-step wizard.
-   Steps 1--12 show Skip and Next.
-   Step 13 shows Skip and Got it.
-   A focus ring and dimmed/excluded background highlight a target
    region.
-   The same underlying Home composition is visible beneath the guide.
-   The frame sequence is numbered; actual runtime Next/Skip transitions
    were not exposed as node-level reactions in the read-only
    inspection.

### 7.2 Product rule supplied by the product owner

The Home tour is not a permanent standalone destination in the main
navigation. It is shown by default on the user's first entry to the
relevant area. The tour can be started again from Settings. This product
rule should be implemented even though the Settings-to-Home-Tour trigger
is not represented by a dedicated Home Flow Arrow in the audited group.

Recommended interpretation: - Store tour completion per user and per
area, not as a single global boolean. - On first entry to Home, show the
13-step tour unless the user has already completed or skipped it. - From
Settings, allow the user to replay the Home tour. - Skip should end the
current tour without marking the user as having viewed every step;
product owner should decide whether Skip counts as completed for future
auto-display. - Got it should close the tour after step 13. - Preserve
the user's underlying Home state and return them to the same scroll
position after closing, unless product design decides otherwise.

The per-area persistence key and Skip semantics are implementation
recommendations, not fields explicitly defined in Figma.

------------------------------------------------------------------------

## 8. Suggested functional behavior matrix

This matrix separates (a) named frame relationships, (b) visible affordances, (c) product-owner overrides, and (d) unresolved destinations. A destination arrow does not automatically identify the exact clickable hotspot. Each control below must be implemented only to the level supported by evidence or an explicit product decision.

| UI element / control | Expected behavior | Evidence | Status |
|---|---|---|---|
| Avatar | Open Account Menu | Cross-area Flow Arrow `238241`; avatar/profile is the likely visible control | Destination supported; exact prototype hotspot not independently verified |
| Points balance | Open points/wallet view | Home Tour step 2 describes wallet/points | No direct Home-to-Wallet arrow; keep `Unmapped` until Wallet flow is cross-checked |
| Coins balance / plus | Open coin details or top-up flow | Tour copy describes tapping `+` to top up | Exact destination/payment flow not established; `Unmapped` |
| Notification bell | Open Notifications | Flow Arrow `238255` names Notifications | Destination confirmed; exact bell hotspot remains unverified |
| Bottom tab — Mission | Open Mission Page | Flow Arrow `238249` | Destination confirmed |
| Bottom tab — Games | Open Games Page | Flow Arrow `238244` | Destination confirmed |
| Bottom tab — Social | Open Social Page | Flow Arrow `238237` | Destination confirmed |
| Bottom tab — Store | Open Shop Page | Flow Arrow `238239` | Destination confirmed |
| Story item | Open Story viewer | Flow Arrow `186461` | Destination supported; exact card/hotspot not independently verified |
| Story viewer — Join tournament | Continue to the relevant tournament flow | CTA visible in Story detail `186130` | Destination not specified by the Home audit; `Unmapped` |
| Event Banner — Royale Weekend Cup slide | Image-only slide; tap the whole image to open its configured destination, if one exists | Figma instance `184715`; product-owner override | Presentation behavior confirmed; destination unresolved |
| Event Banner — Double points in Sifu slide | Image-only slide; tap the whole image to open its configured destination, if one exists | Figma instance `184716`; product-owner override | Presentation behavior confirmed; destination unresolved |
| Event Banner — MONOPOLY night slide | Image-only slide; tap the whole image to open its configured destination, if one exists | Figma instance `184717`; product-owner override | Presentation behavior confirmed; destination unresolved |
| Event Banner carousel gesture | Horizontal swipe/drag changes the active slide; a drag must not be mistaken for a tap | Figma Tour step 5 and product-owner override | Preserve carousel gesture; validate tap-vs-drag behavior |
| Discover games / sponsored card | Open the relevant game destination | Sponsored card instances and Tour step 6 | No unique Home arrow maps a specific card to a destination; resolve through canonical game destination |
| Why this ad? | Open the disclosure sheet | Flow Arrow `186459`; detail frame `186223` | Destination supported; content body is server-managed and cached |
| Recommended game card | Open the selected game's details or relevant game flow | Game card instances | No named Home arrow uniquely identifies the card/destination; `Unmapped` until cross-checked with Games |
| Recommended for You — View More (`184657`) | Browse more recommendations | Header action exists | `Unmapped`; do not assume it opens Games Page |
| Event reels — View All (`184664`) | Open the full reel feed | Header action and Tour step 8 | `Unmapped`; the full-feed destination frame is not identified here |
| Reel card | Open Reel viewer | Flow Arrow `186460` | Destination supported; exact card/hotspot not independently verified |
| Reel viewer — Install · +520 pts | Continue to the game installation/launch flow | CTA visible in Reel detail `186176` | Exact destination depends on the canonical game entity and install state |
| Multiplayer Games — Play Now | Launch the featured game | CTA and Tour step 9 | The Tour describes the featured experience as no-download; verify game type and actual launch behavior |
| Multiplayer Games — View More (`184671`) | Browse more multiplayer games | Header action exists | `Unmapped`; do not infer a destination |
| Competition Games — View More (`184679`) | Browse more competitive games | Header action exists | `Unmapped`; do not infer a destination |
| Streak details | Open the seven-day reward explanation | Flow Arrow `186458` | Destination supported |
| Claim Reward | Claim today's check-in reward | Visible CTA in Daily Streak | Claim result/error states and backend contract are not shown |
| Mission and Quest — View All Missions (`184687`) | Open the full mission list | Header action exists; separate Mission tab and Quest arrow also exist | `Unmapped`; do not conflate this control with the bottom Mission tab or Quest card |
| Quest card / Continue / Start Quest | Open or resume the relevant quest | Flow Arrow `238248` points to Mission Page - Quest | Destination frame supported; exact source card/CTA unresolved |
| Tour Skip / Next / Got it | Advance or close the 13-step Tour | Text and numbered Tour frame sequence | Product rule confirms first-entry and Settings replay; exact prototype reactions and Skip persistence semantics remain to be implemented/confirmed |
| Why This Ad content | Load current server-defined copy and use app cache | Product-owner clarification | Server is authoritative; cache invalidation/TTL and offline behavior need a backend contract |

**Five separate View More / View All controls must remain separate navigation records:** Recommended for You (`184657`), Event reels (`184664`), Multiplayer Games (`184671`), Competition Games (`184679`), and Mission and Quest (`184687`). None should be assigned a destination by analogy with another section.

------------------------------------------------------------------------

## 9. Issues, inconsistencies, and unresolved decisions

### 9.1 High-priority mapping questions

1.  **Notifications arrow origin:** the destination is Notifications, but the vector's start point does not prove that the Bell itself is the exact prototype hotspot.
2.  **Downloadable Game (`238240`):** the destination is Game (Downloadable), but the start point does not identify a unique game card or CTA. Confirm whether it originates from a recommended card, sponsored card, or another content tile.
3.  **Mission Quest (`238248`):** the destination is Mission Page - Quest, but the source does not uniquely identify View All Missions versus an individual quest card. Keep the exact trigger unresolved.
4.  **Five separate View More / View All controls:** `184657` Recommended for You, `184664` Event reels, `184671` Multiplayer Games, `184679` Competition Games, and `184687` Mission and Quest. Each needs its own approved destination; do not infer that all open the same Games or Mission screen.
5.  **Points and coins in App Bar:** the Tour describes wallet behavior, but this Home cross-area group has no explicit points/coins-to-Wallet arrow. Cross-check the Wallet document and keep the direct Home trigger `Unmapped` until confirmed.
6.  **Event Banner image destinations:** the product-owner override defines the whole slide image as the tap target when a destination exists. The destination for each of the three slides (`184715`, `184716`, `184717`) is still unresolved and must be mapped independently.
7.  **Event Banner tap-versus-swipe:** preserve horizontal carousel movement while ensuring a swipe does not activate the slide's navigation action.
8.  **Story and Reel CTAs:** `Join tournament` and `Install · +520 pts` are visible in the detail frames, but their exact downstream destinations belong to the Tournament and canonical Game flows respectively.
### 9.2 Tour inconsistencies

-   Step 1 is titled "Your account" and describes profile, wallet,
    settings, and ticket center.
-   Step 2 is titled "Your wallet" and describes points/coins. The first
    two steps may intentionally focus on separate parts of the app bar,
    but the exact focus-ring targets should be checked visually.
-   Step 3 says users can tap `?` on every page to open a short tour.
    The Home audit does not establish the placement or availability of
    this help affordance on every page.
-   Step 9 says the featured game launches without a download. Do not
    apply this promise to every game on Home.
-   Step 13 says red badges mean something new is waiting. The exact
    badge rules and destinations are not defined here.

### 9.3 Content/data questions

-   Sample wallet balances, reward points, ratings, view counts,
    countdowns, and unread badges must be dynamic.
-   Determine whether empty states hide a section, show a placeholder,
    or show a call to action.
-   Determine sponsored inventory fallback if no campaign is eligible.
-   Determine whether cards are personalized, editorially curated,
    ranked, or mixed by section.
-   Define ordering and pagination for each carousel.
-   Define behavior when a reel, event, game, or quest becomes
    unavailable while Home remains open.
-   Confirm how the Home feed refreshes and whether pull-to-refresh
    exists; no pull-to-refresh behavior is established by this audit.

### 9.4 Streak business rules

-   Define the server's authoritative day boundary and timezone.
-   Define missed-day reset behavior and whether a grace period exists.
-   Define whether Claim Reward is idempotent and how duplicate taps are
    handled.
-   Define states: available, claiming, claimed, already claimed,
    expired, network failure, and server rejection.
-   Confirm whether the seven-day rewards shown (+10, +10, +20, +20,
    +30, +30, +100) are final product values or examples.

### 9.5 Why This Ad — server-managed content and caching

The product owner clarified that the main content of this modal is determined by the server and cached in the app. The extra sign-in sentence visible in the current Figma layer text is therefore **not a confirmed design defect** and must not be treated as mandatory fixed copy.

Implementation requirements:
- Keep the Figma modal/sheet structure and its dismissal affordance.
- Render the current server-provided content rather than hard-coding the extracted sample sentences.
- Cache the content in the app and refresh it according to the backend/product cache policy.
- Define cache lifetime or versioning, refresh/invalidation, and offline fallback with the backend team.
- Do not use the extra sign-in sentence as a reason to reject the modal design or as fixed ad-disclosure text.

------------------------------------------------------------------------

## 10. Data requirements for implementation

The wireframe demonstrates content shape, not a final API schema. The
following is a suggested data contract inventory to discuss with
backend/product teams; it must not be treated as an existing endpoint
contract.

  -----------------------------------------------------------------------
  Home area                           Suggested data fields
  ----------------------------------- -----------------------------------
  App bar                             user avatar, points balance, coin
                                      balance, unread notification count

  Stories                             story ID, title, artwork,
                                      publisher, timestamp, live status,
                                      progress/media, CTA label and
                                      destination

  Event Banner image carousel          event ID, image/artwork asset,
                                      optional destination key/URI,
                                      slide order and availability;
                                      no overlaid title/body/badge or
                                      separate CTA in the approved UI

  Sponsored games                     campaign ID, game ID, sponsored
                                      disclosure, artwork, title,
                                      publisher, rating, reward, click
                                      destination

  Recommendations                     game ID, artwork, title, studio,
                                      rating, points reward, game type,
                                      availability, destination

  Why This Ad                         server-managed localized content,
                                      content version/updated time,
                                      cache policy and fallback

  Event reels                         reel ID, media URL, poster,
                                      caption, game/studio, views, likes,
                                      save/share state, destination/CTA

  Multiplayer                         featured game ID, artwork, studio,
                                      points reward, play destination,
                                      in-app purchase disclosure

  Competition                         game ID, title, studio, artwork,
                                      rating, points reward, leaderboard
                                      destination

  Daily streak                        current day, check-in state,
                                      available reward, seven-day reward
                                      schedule, next claim time, claim
                                      status

  Missions/quests                     quest ID, game ID, studio, status,
                                      progress, reward tiers,
                                      earned/total points, deadline, CTA
                                      state

  Navigation badges                   destination key, unread count or
                                      attention state
  -----------------------------------------------------------------------

### 10.1 Data ownership and reuse

-   A game, studio, event, quest, reel, or campaign should have one
    canonical backend identity.
-   Reuse the same entity and destination link wherever it appears on
    Home; do not independently hard-code the same studio URL or game
    destination into multiple cards/buttons.
-   Keep UI labels, artwork, and reward values driven by the relevant
    response payload where appropriate.
-   For the Event Banner, the approved UI override is image-only: render
    artwork without overlay text, badge, timer, or CTA button; bind an
    optional destination to the whole slide image.
-   For Why This Ad, the server owns the main copy and the app caches it;
    do not hard-code the Figma sample text as the content contract.
-   Do not infer that every game card shares one installation/launch
    behavior; game type and install state must be represented
    explicitly.
-   Cache stable content carefully, but refresh balances, claim state,
    unread counts, and time-sensitive event/quest status according to
    product requirements.

------------------------------------------------------------------------

## 11. Implementation and QA acceptance checklist

### Structure and visual fidelity

-   [ ] Reproduce the 402 × 874 reference viewport and safe areas.
-   [ ] Keep app bar and bottom navigation in their intended positions.
-   [ ] Make the body vertically scrollable without scrolling the fixed
    bottom navigation.
-   [ ] Preserve the section order and spacing from the Figma source.
-   [ ] Reuse the project's existing shared components before creating
    new ones.
-   [ ] Match card dimensions, image ratios, text hierarchy, badges,
    radii, and pagination where applicable; the Event Banner follows
    the explicit image-only override below.
-   [ ] Support horizontal scrolling for Stories, Event Banner slides,
    sponsored cards, recommendations, reels, multiplayer, competition,
    and quest cards.
-   [ ] Render Event Banner slides as image-only items: no badge, timer,
    title, description, reward text, or separate CTA button.
-   [ ] If an Event Banner slide has a destination, make the entire image
    the single tap target; if it has no destination, do not invent one.
-   [ ] Ensure a horizontal drag/swipe changes slides without triggering
    the slide's tap navigation.
-   [ ] Ensure carousels do not steal vertical scrolling gestures.
-   [ ] Preserve the design's existing transition conventions; avoid
    abrupt visual changes.

### Navigation and state

-   [ ] Avatar opens Account Menu.
-   [ ] Bell opens Notifications.
-   [ ] Each bottom navigation item opens the correct destination and
    selected state.
-   [ ] Story opens the Story viewer and its progress/next behavior
    works.
-   [ ] Reel opens the Reel viewer; Save and Share work or are
    explicitly disabled when unavailable.
-   [ ] Why this ad opens the disclosure sheet and Got it closes it.
-   [ ] Why This Ad body copy is loaded from the server and cached; the
    Figma sample sentence is not hard-coded as mandatory content.
-   [ ] Streak details opens the seven-day explanation and Got it closes
    it.
-   [ ] Streak claim handles success, duplicate tap, already claimed,
    expired, and failure states.
-   [ ] Game cards route according to the game's actual type/install
    state.
-   [ ] Quest card and View All Missions route to the product-approved
    destinations.
-   [ ] Each of the five View More / View All controls has its own
    explicit, approved destination; do not reuse a destination by guess.
-   [ ] Each Event Banner slide has an explicit destination or is
    intentionally non-navigating.
-   [ ] Tour starts on first Home entry according to the product rule,
    can be replayed from Settings, and persists state correctly.

### Data and resilience

-   [ ] No sample balances, ratings, counts, reward values, or
    countdowns are hard-coded as live data.
-   [ ] Loading, empty, error, offline, and stale-data states are
    defined.
-   [ ] Expired events and unavailable games are handled.
-   [ ] Images/media load progressively and use placeholders/fallbacks.
-   [ ] Repeated entities reuse canonical IDs and destination URLs.
-   [ ] Long lists and carousels remain smooth and avoid unnecessary
    rebuilds.

### Accessibility and usability

-   [ ] All icon-only controls have semantic labels.
-   [ ] Cards and CTAs have clear, non-overlapping hit targets.
-   [ ] Focus/selection state is visible.
-   [ ] Tour text remains readable over the dimmed screen and target
    highlight.
-   [ ] Dynamic counts and reward states are announced accessibly.
-   [ ] Motion respects reduced-motion settings where supported.

------------------------------------------------------------------------

## 12. Recommended implementation sequence

1.  **Foundation:** confirm shared App Bar, bottom Navigation Bar,
    section headers, game cards, sponsored cards, reel cards, event
    cards, badges, and carousel components already available in the
    project.
2.  **Static Home composition:** build the screen hierarchy and
    scrolling behavior using Figma as the visual source of truth.
3.  **Navigation wiring:** connect only the destinations supported by
    the confirmed Home flow map; keep unresolved controls explicitly
    `Unmapped` rather than guessing. Treat each View More / View All
    action and each Event Banner slide as a separate navigation record.
4.  **Dynamic data:** bind each section to canonical backend entities
    and wallet/notification/mission data.
5.  **Special views:** implement Story, Event Reel, Why This Ad, and
    Streak Details using shared overlays/navigation patterns. Load and
    cache Why This Ad content from the server.
6.  **Event Banner:** implement the image-only carousel; make the whole
    slide image tappable only when it has a configured destination.
7.  **Tour:** implement the 13-step per-area first-entry guide and
    Settings replay path.
8.  **Resilience and QA:** loading/empty/error states, gesture
    conflicts, deep scroll, dynamic badges, cached server copy, and
    device-size validation.

### Project-wide engineering rules to retain

-   Re-read all project Rules before implementation.
-   Use component-driven development; reuse existing components first.
-   Assign new components IDs using the project's established naming/ID
    convention.
-   Keep architecture modular.
-   Treat Figma as the authority for visuals and the HTML reference as
    the authority for navigation where applicable, except where an
    explicit product-owner override is recorded in the specification.
-   Drive content from backend data rather than duplicating static
    values.
-   Source shared entities and destination links once, then reuse them
    consistently across UI.
-   Optimize for smooth scrolling, media loading, and low unnecessary
    rebuilds.
-   Use the project's default transitions; avoid abrupt interactions
    that need extra animation to conceal them.

------------------------------------------------------------------------

## 13. Final audit result

The Home design is sufficiently mapped to begin the structural UI
implementation and the clearly supported navigation paths. The audit
identifies two main Home representations, the full 12-section content
hierarchy (including app bar and navigation), four detail frames, a
13-step first-entry tour, four Home-local arrows, eight outgoing
cross-area arrows, and four incoming authentication/registration arrows.

It is **not** yet a complete interaction specification. The
highest-priority unresolved items are the exact Notifications hotspot;
the source control for Downloadable Game and Mission Quest; the separate
destinations for the five View More / View All controls; direct Wallet
navigation from the App Bar; per-slide destinations for the image-only
Event Banner; and Streak claim outcomes. The previous concern about the
extra Why This Ad sentence is closed: it is not treated as a confirmed
design defect or fixed copy. The modal's main content is server-managed
and cached by the app.

The Event Banner image-only behavior is an explicit product-owner
override and takes precedence over the current Figma composition. The
whole slide image is the tap target when a destination is configured;
the separate Figma text/button overlay is not part of the approved
implementation.

------------------------------------------------------------------------

## Revision summary — V2

This revision edits the existing specification rather than replacing its
original analysis. The original frame inventory, Tour inventory, Flow
Arrow IDs, incoming/outgoing route tables, and detail-frame descriptions
are retained.

| Area | V2 update |
|---|---|
| Event Banner | Product-owner override: image-only slides; no text, badge, timer, or separate CTA; whole slide is tappable only when a destination exists |
| Event Banner destinations | Three slides tracked independently; destinations remain unresolved until confirmed |
| Why This Ad | Server-managed content cached by the app; extracted sign-in sentence is not a confirmed defect or fixed copy |
| View More / View All | All five controls listed separately and kept `Unmapped` pending destination confirmation |
| Wallet | Points and coin/top-up actions remain separate unresolved navigation questions |
| Navigation evidence | Named Flow Arrows remain distinct from exact prototype hotspots and trigger/action configuration |
| QA / implementation | Added checks for image-only carousel, tap-versus-swipe, server content caching, and per-control destinations |

No Figma nodes were changed during this document update.

## Appendix A --- Key Figma links

-   [Home
    section](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184625)
-   [Home
    Page](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184627)
-   [Home Page
    (Expand)](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184701)
-   [Home Tour
    section](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184775)
-   [Home Flow
    Arrows](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186457)
-   [Between Areas Flow
    Arrows](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-238230)
-   [Story
    detail](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186130)
-   [Event Reel
    detail](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186176)
-   [Why This
    Ad](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186223)
-   [Streak
    Details](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-186327)
-   [Event Banner — Royale Weekend Cup slide](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184715)
-   [Event Banner — Double points in Sifu slide](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184716)
-   [Event Banner — MONOPOLY night slide](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-184717)
