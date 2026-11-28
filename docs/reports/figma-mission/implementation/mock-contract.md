# Temporary `/v1/missions` contract

D-197. This is the development mock used by `tool/fake_backend/server.dart` and the in-app loopback. Both call `DevMissionsApi.handle`. Production uses `RemoteMissionsRepository` and does not call these paths.

Every route requires a valid `AuthToken` cookie from the existing dev sign-in. There is no second token.

| Method | Path | Result |
|---|---|---|
| GET | `/v1/missions/page?placement=` | Ordered modules, wallet, and the Home quest board. `placement=mission` is the Expand sample. `placement=games` is the games module. |
| GET | `/v1/missions/quests/:id` | One quest, with `active` or `completed` |
| GET | `/v1/missions/tasks/:id` | The selected task's rows and confirmation steps |
| GET | `/v1/missions/apps/:id` | Partner app state. `soon` is not a state |
| GET | `/v1/missions/qa/:id` | `open` or `full` |
| GET | `/v1/missions/campaigns/:id` | Joined flag and launch target |
| POST | `/v1/missions/campaigns/:id/join` | Body `{requestId}` |
| GET | `/v1/missions/filters/:surface` | Group and option ids. `games` and `platform` differ |
| POST | `/v1/missions/filters/:surface` | Body `{selection}`. Returns the server's item ids |
| POST | `/v1/missions/claims` | Body `{rewardId, requestId}` |
| GET | `/v1/missions/operations/:requestId` | The stored result of that request id |
| POST | `/v1/missions/surveys/:id/start` | Body `{requestId}` |
| POST | `/v1/missions/surveys/:attemptId/answers` | Body `{requestId, questionId, optionId}` |

Dev-only headers, never sent by product UI: `x-mission-fixture` (`expand` or `beta`), `x-mission-read` (`empty`, `slow`, `offline`, `serverError`), `x-mission-claim` (`timeout-before`, `timeout-after`, `server-error`), `x-mission-outcome` (`screenedOut`, `completed`, `review`).

A repeated request id returns the stored result and does not apply a reward again. The first successful read is `fresh`; later reads of that id are not. `timeout-before` stores nothing. `timeout-after` stores the success and returns 504, so the client must look the id up. Pending and already-claimed rewards do not change the wallet.

## Repair additions — D-199–D-201

`GET /v1/missions/launch-targets/:id` resolves HTML5/native/web targets through the same authenticated transport. `GET/POST /v1/missions/profile` reads composition and records an idempotent stars/skip review. `GET /v1/missions/surveys/:attemptId` resumes question/answer history. App download/cancel use POST `/v1/missions/apps/:id/download` and `/cancel`; progress is server elapsed time.

Presentation supports pageSubtitle, badgeKind, panels, and typed plain/instructions/receipt/surveyInstructions sections. The server supplies receipt rows/footer and original media URLs. Wallet revision prevents a delayed earlier read from replacing a later confirmed balance. Operation and read generation guards reject results across logout/account change.

The media origin serves known public `/partner-apps/*.html` fixtures without player data. They are deliberately separate from authenticated API routes and the HTML5 game score bridge. Native fixture packages are illustrative; absence is a visible failure, never a substituted app.
