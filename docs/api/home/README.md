# Home and Welcome API (provisional, analysis stage)

Client-facing notes for connecting Flutter Home and Welcome to the real backend. Source of truth is the backend code; the
player web panel (`MainCode/Fronts/front_panelplayer`) is the reference client. Implementation started 2026-12-14; see `08-implementation-report.md`.

| File | Content |
|---|---|
| `01-audit-1-analysis.md` | Audit 1: endpoint map, Home layout model, section catalogue, caching rules, notifications, Flutter gaps, plan, open questions |
| `02-audit-2-scenarios.md` | Audit 2: edge cases, "if the backend does X, Flutter must do Y", with severity and evidence |
| `03-audit-3-security.md` | Audit 3: session/token security, expiry mid-flow, logout, CSRF, IDOR, hostile data, notifications, gateway |
| `04-connection-plan.md` | Phased plan (P0–P7) with tests and live acceptance scenarios |
| `05-final-review.md` | Final review: test-content tools, backend-driven presentation field map, corrections, plan revision 2 |
| `06-audit-4-modules.md` | Audit 4: each backend field mapped to the exact Flutter component and state, missing states, wrong extras, 15 card/layout pairs |
| `07-audit-5-network-behaviour.md` | Audit 5: behaviour the backend sends for Home, network loss/slow/flapping, actions interrupted mid-flight |
| `08-implementation-report.md` | What was built, live checks with screenshots, what is not done |

Short contract:

- Home: `GET /api/apps/player/home-layout/Get` (ETag / `If-None-Match` / 304) → ordered `sections[]`, each with `source`,
  `skeleton`, `request`, optional `title`, `layout`, `card`, `viewAll`. Then all section `request`s in parallel, each failing alone.
- App bar: `wallet/player/wallet/My/Summary` (currency 3 Points, 2 Coins), `persons/player/profile/Mine` (`idAvatar`, `level`),
  `notification/player/inbox/Unread`.
- Bell polling: `notification/player/notice-prefs/Latest?afterId=` every 45 s in foreground and on resume. No push exists.
- Welcome: bonus from `missions/player/mission-reward/History` (`sourceType 10`), balance from Wallet Summary.
