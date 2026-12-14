# Audit 5 (last): network conditions and the behaviour the backend sends for Home (2026-12-14)

Read-only. Two questions: (A) does the backend send **behaviour** for Home (order, refresh rules, cache headers, timers,
retry hints), and what exactly; (B) what must happen when the network drops, is slow, flaps or dies in the middle of an
action. Paths: backend relative to `MainCode`, Flutter relative to `D:\projects\My-Game`.

## A. Behaviour the backend sends for Home

### A1. What the backend decides (complete list)

| Behaviour | Sent by | Field / header | Client must |
|---|---|---|---|
| Which modules, in which order | `home-layout/Get` | `sections[]` order; hidden sections omitted | Render exactly this order; nothing else decides order |
| Layout changed or not | same | `ETag "hl-{version}.{rev}"`, `Cache-Control: no-cache`, `304` | Revalidate on every Home open; 304 → keep copy |
| Placeholder before data | same | `skeleton {shape, card, count}` | Draw it, same size as content |
| Module variant | same | tagBlock `layout`, `card` | Pick the component (audit 4 §7) |
| Module title | same | `title` (except Mission & Quest, D-493) | Show it |
| "View all" behaviour | same | `viewAll.action`; `reelViewer.seconds` (3–60) | Open the target; reel dwell from server |
| Info sheet content and colour | same | `infoSheet.items[{icon, color, text}]` | D-494 mapping |
| Story ad rotation | `studio-story/Row` | fixed per player for `AdWindowSeconds` (30 s) | Any refresh inside 30 s shows the same ads |
| Story order and seen state | same | array order, `opened`, `openedCount` | Start at first unopened |
| Campaign countdown on story | same | `campaignEndsAt` | Countdown (Tehran time) |
| Banner list and order | `home-banner/List` | array order (admin `sortOrder`), show window on the server, 60 s server cache | Show in order; count decides single vs slider |
| Streak day boundary | `streak/State` | `nextDayAt`, `secondsToNextDay` (Tehran midnight, server clock) | Reload at 0, ignore device clock |
| Streak popup | same | `showPopup`; after showing → `POST PopupShown` | Show once, after the tour (D-492) |
| Quest timer | `mission/Quests` | `secondsLeft` (null = no end), steps `claimSecondsLeft` | Count down from server seconds |
| Reel order, CTA text and target | `discover/Reels` | order (newest first), `button`, `link` | Use as given |
| Bell | `inbox/Unread` | `count` | Badge |
| New notices while open | `notice-prefs/Latest` | `items`, `lastId`, `quietNow`, `pausedNow`, `urgent` | Alert rules (D-494 poll 45 s) |
| Notification list grouping and age text | `inbox/List` | `isToday`, `timeText` | Use server text |
| Public images | FileManagement `general/*` | `Cache-Control: public, max-age=2592000, immutable` | Images may be cached on disk for 30 days |
| Retry hint | Auth middleware 503, 429 | `Retry-After` (5 s on `AUTH_UNAVAILABLE`) | Wait that long |

### A2. What the backend does **not** send (verified by grep: no `Cache-Control`, `ETag`, `Retry-After` on any other
Home player endpoint; only `home-layout/Get`, FileManagement and auth have them)

| Missing | Consequence | Client rule (proposal) |
|---|---|---|
| Refresh interval / max-age for sections | No server rule when to re-read stories, banners, streak, quests, rails | Re-read on Home open, pull to refresh, resume after > 5 min (D-494 plan), Tehran day change, and after the user's own actions |
| "Data changed" push (layout publish, new banner) | Changes appear only on next read | Same triggers; no polling of Home |
| Banner dwell | — | D-453 5 s (D-494) |
| Story dwell in viewer | — | Client constant, provisional |
| Poll interval for notifications | — | 45 s foreground (D-494) |
| Request timeout guidance | Gateway (Ocelot) has no QoS timeout configured → Ocelot/HttpClient default (unverified, ~90 s); Authentication check has 5 s | Client deadline (below) |
| Offline/maintenance signal | none; gateway gives text 502/503/504 when a service is down | Treat as "service unavailable" per section |

**Answer to the owner:** yes, the backend sends the order and the shape of Home, but only through the layout response
(order, presence, variant, title, skeleton, view-all). It sends **no** refresh schedule, no change notifications and no
timing for sliders/stories; those are client rules recorded in D-494 and this audit.

## B. Network scenarios

Flutter facts used below:
- One deadline per request: **8 s total** including reading the body (`lib/app/platform/json_http_transport.dart:338`).
- Read providers retry transient failures 4 times: 200, 400, 800, 1600 ms (`lib/core/errors/retry_policy.dart`), so a
  dead network reports an error after about **5 attempts in ~11 s** (each attempt up to 8 s → worst case ~43 s).
- `ServerFailure` (5xx) is retried the same way; `Retry-After` is not read.
- No connectivity listener (no package), no offline banner on Home, no refresh on app resume for Home.
- Images use `NetworkImage`/`Image.network` (memory cache only, no disk cache, no timeout).
- A response that arrives after the deadline is still absorbed for its cookie (`:397-402`).
- Session-changing late responses are dropped by the revision check.

### B1. Reading Home

| # | Scenario | Backend | Required Flutter behaviour | Today | Sev |
|---|---|---|---|---|---|
| R1 | Cold start, **no network**, layout cached | — | Show cached layout + cached sections at once, offline banner, retry when the network returns | Nothing cached (no repositories); sections hidden/error | H |
| R2 | Cold start, no network, **nothing cached** | — | Full-page "no connection" with Retry (not "server error") | Generic error | H |
| R3 | **Slow network** (3G, high latency) | normal | Skeletons stay; layout first, sections fill one by one; a section that misses the 8 s deadline shows its own retry row; already shown data stays | No skeletons; 8 s deadline may be short for layout on a very slow link | M |
| R4 | Layout OK, then network drops before sections | — | Sections with cache show cache; others show per-section retry; when network returns, retry automatically once | Provider retry burns 5 tries quickly then error | M |
| R5 | **Flapping** network (drops every few seconds) | — | No storm: one in-flight request per URL (dedupe, as the panel does), backoff, no duplicate POSTs | No GET dedupe | M |
| R6 | Network returns | — | Re-read failed sections only; no full reload | No connectivity signal → only manual pull | M |
| R7 | App resumes after > 5 min | — | Silent revalidate of layout (ETag) and sections | Not implemented for Home | M |
| R8 | Wi-Fi with **captive portal** (HTML 200 or redirect) | — | Non-JSON 200 or 3xx → "no connection", never decode as data, never send cookies on redirect | Redirects not followed ✅; non-JSON 200 must be rejected by the classifier (Phase 1.4) | M |
| R9 | DNS failure / host unreachable | — | Same as offline | `SocketException` → `OfflineFailure` ✅ | — |
| R10 | TLS failure (wrong clock, proxy) | — | "Secure connection failed" message, no retry storm | `HandshakeException` → `NetworkFailure`, retried 4× | L |
| R11 | Gateway up, one service down | text 502/503/504 | Only that section errors | Needs Phase 1.4 classifier | M |
| R12 | Auth service down | 503 `AUTH_UNAVAILABLE` + `Retry-After: 5` | All sections "temporarily unavailable"; one retry after 5 s; session kept | `Retry-After` ignored; retried at 200 ms… | M |
| R13 | Server very slow (> 8 s) | answers later | Section times out → retry row; late answer's cookie absorbed ✅ | ✅ partly | L |
| R14 | Layout 304 but local copy lost | 304 | Re-request without `If-None-Match` | Phase 3.1 | M |
| R15 | Images on slow/offline network | 30-day immutable | Disk cache of public images; placeholder on failure, keep layout size | Memory cache only; `errorBuilder` → empty | M |
| R16 | Large layout (30 sections) on slow link | — | Request sections lazily as they come near the viewport, not all 30 at once | All at once (panel too) | L |

### B2. Network drops in the middle of an action

Idempotency (verified in audits 2 and 3):

| Action | Safe to resend? | Required Flutter behaviour on timeout / drop | Sev |
|---|---|---|---|
| Streak `Claim` | **Yes**: one claim per player per Tehran day; resend returns `replayed=true`; Wallet pays once (`payKey`) | Keep button in "checking" state; resend once when network returns; then reload `State`. Never show "claimed" before the server says so; never add coins locally | H |
| Streak `Claim` → 503 `STREAK_CLAIM_UNCONFIRMED` | Yes, same day | "Being confirmed"; Claim stays available; resend later the same day | H |
| Streak `PopupShown` | Yes | Fire and forget; the popup never re-opens in this session even if it failed | L |
| Story `Opened` / `Tapped` | Yes (one per player/story) | Fire and forget, one silent retry | L |
| Reel `Like` / `SaveReel` (`{id, on}`) | Yes (set, not toggle) | Optimistic UI; on failure revert; resend with the final value only | M |
| Reel `Share` | **No**: counter +1 per call | Never auto-retry | M |
| Reel `View` | Yes (once per player) | Fire and forget | L |
| Inbox `Read` / `MarkUnread` / `Hide` / `Unhide` | Yes (set state) | Optimistic; revert on failure | M |
| Inbox `ReadAll` | Effect yes; but a resend returns `undoKey: null` (nothing left unread) | If the first answer was lost, hide "Undo" rather than offer a broken one | M |
| `UndoReadAll {key}` | Yes | — | L |
| `profile/Update` avatar | Yes | Retry once; avatar cache only after success | M |
| Registration `Complete` with `idAvatar` | Covered by auth contract (`requestId` replay) | — | — |

| # | Scenario | Required behaviour | Sev |
|---|---|---|---|
| A1 | Drop **after** the server applied Claim, before the answer arrived | Resend → `replayed=true` → show claimed; balance from Wallet re-read | H |
| A2 | Drop during Claim and the app is killed | On next open `State` shows `claimedToday` or `claimPending` → UI follows server | H |
| A3 | Claim pending across **Tehran midnight** | Backend gap (no retry worker, audit 2 K5); client shows the new day's State | H (B) |
| A4 | Double tap Claim on a slow network | One request in flight; button disabled until answer | M |
| A5 | Token rotates in a response that is lost | Grace window 30 s returns the same new token on the next call ✅; after 30 s the old token gets 401 → one retry rule (Phase 1.3) | M |
| A6 | Logout while requests are in flight | Abort them; ignore late answers (revision check ✅) | H (S6 in audit 3) |
| A7 | Notification poll times out | Skip this tick; next tick in 45 s; no error UI | L |
| A8 | Poll returns after the user signed out | Dropped by revision check; `lastId` reset per account | H |
| A9 | Device clock wrong | Countdowns from server seconds, not device time; TLS failure possible (R10) | M |

### B3. Background and lifecycle

| # | Scenario | Required behaviour |
|---|---|---|
| L1 | App in background | Stop notification poll (D-494); no Home requests |
| L2 | Resume | Poll `Latest` + `Unread` at once; revalidate Home if > 5 min |
| L3 | OS kills the app mid-claim | A2 |
| L4 | Low memory | Persisted layout + section cache let Home redraw without network |

## C. Changes to the plan (Revision 5)

- **Phase 1** adds: connectivity signal (online/offline events) feeding a single "network state" provider; GET de-duplication
  of identical in-flight requests; honour `Retry-After`; classifier rejects non-JSON 200 (captive portal); per-request
  deadline configurable (layout 15 s, sections 8 s, POST 10 s; proposal); no automatic retry for non-idempotent POSTs
  (`Share`).
- **Phase 3** adds: persisted per-account section cache (last good payload per section key) so cold start offline shows
  Home; offline banner; retry failed sections automatically when the network returns; resume revalidation.
- **Phase 4** adds per-action rules from B2 (Claim in-flight lock and resend, optimistic Like/Save with revert, ReadAll undo
  hiding, Share never retried).
- **Images:** disk cache for public FileManagement images (they are immutable for 30 days) with fixed-size placeholders.
- **Tests:** a fault-injecting fake transport in unit tests (offline, timeout, flapping, 502 text, 503 + Retry-After,
  captive-portal HTML, late answer, lost answer after server success) and two live checks on hub: airplane mode during
  Claim, and Campaigns container stopped (E7).

## D. Backend notes (to discuss)

1. No section-level freshness hints (`max-age`/ETag) except the layout.
2. No change signal for layout publish or new content (push/polling hint).
3. Gateway has no request timeout configured.
4. Streak pending across midnight (repeat of audit 2 K5).
5. `ReadAll` resend loses the undo key.
