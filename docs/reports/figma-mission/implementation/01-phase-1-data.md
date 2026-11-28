# Phase 1 — Mission data and mock HTTP

## خلاصه برای مالک

شدت: medium. قرارداد موقت داده و mock ساخته شد و تست سوکت آن سبز است. هنوز هیچ صفحهٔ Mission ساخته نشده است.

ورود dev، خواندن صفحه، claim، یک‌بار اعمال‌شدن پاداش، timeout، دو account و نتیجهٔ Survey از سرور روی HTTP واقعی آزمایش شد. production به این مسیر وصل نیست. هشت خطای قدیمی معماری سر جایشان هستند.

## Outcome

Phase 1 passes its data exit bar. The UI phases are not started.

`flutter test test/features/missions` — 19 tests passed, including the existing quest/countdown tests and the new socket test.

## What was added

- Domain models and `MissionsRepository` in `lib/features/missions`. `QuestsRepository.board()` is unchanged.
- `DevMissionsApi.handle` is the only mock behavior. The host server and `bindDevApiServer` both call it.
- `HttpMissionsRepository` uses `JsonHttpTransport`. Mutations are not retried. A 504 or a transport timeout looks up `/v1/missions/operations/:requestId` before a manual retry with the same id.
- `missionPageProvider` uses `retryTransient`. `submitMissionClaim` does not.
- Dev Home bindings read the last confirmed wallet and quest board from that repository. Until a snapshot exists, the D-102 sample balance and quest board remain. Production bindings use `RemoteMissionsRepository`, which returns `not_configured`.
- Contract: `docs/reports/figma-mission/implementation/mock-contract.md`.

## Socket evidence

One real loopback server, three signed-in clients, dev code `P12345`:

| Check | Result |
|---|---|
| No cookie | 401 `UnauthorizedFailure` |
| Expand module order | slider, categories, ready, waiting |
| Beta fixture | reversed order, five slides, 800 points |
| Claim timeout after the server stored success | one credit, first client result `fresh`, replay not `fresh` |
| Second request id for the same reward | `already_claimed`, balance unchanged |
| Pending reward | `pending`, balance unchanged |
| Two overlapping claims, one request id | one credit |
| Timeout before any stored result, then the same id | first `TimeoutFailure`, manual retry credits once |
| The other account after that credit | its own balance unchanged |
| Games and Platform filters | different option ids; Apply returns server item ids |
| Survey of 1 and 5 questions | count comes from the server |
| Two different answers with the server outcome header | both `screenedOut` |
| Join | one campaign becomes joined; replay is not `fresh`; points unchanged |
| Logout clear, then the same cookie | cache drops, server balance remains |
| Second sign-in on the same client | new account id and the base balance, not the previous claim |
| Read of HTTP 500 | provider performs 5 reads |
| Claim of HTTP 500 | 1 post |

Image URLs in the payload use the media origin. They are not hard-coded widget copy.

## Not claimed

- The host process on port 8787 was not started. Its listener calls the same `handle` as the loopback that was tested.
- No screen, route, Confetti, or Toast was built.
- `MissionLaunchPort` and `MissionInstallPort` are interfaces only. The game adapter is phase 4.
- `check_architecture` still fails on the same eight baseline findings. No new finding was added.
- `flutter analyze` for the whole app, a full `flutter test`, and the live emulator were not run in this phase.
