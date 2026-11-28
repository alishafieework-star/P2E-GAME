# Games Flutter validation baseline

Recorded 2026-11-24 against the current worktree. Full page validation is pending implementation in this checkout.

## Observed scope

The third stateful shell branch still builds `TabPlaceholder` at `/games`. The existing `/missions/games` screen belongs to Missions. The Studio route still builds a placeholder. The component previews and existing Game Details are available as baseline test targets.

## Checks performed

| Check | Observed result |
|---|---|
| `node tool/tokens/generate_games_components.cjs --check` | Exit 0 |
| Root Flutter suites for Games, Home, shell and Mission Games | Exit 1. Ten suite load errors and zero tests executed |
| Design System `test/fields/app_search_field_test.dart` | Exit 1. One suite load error and zero tests executed |
| `adb devices -l` | Exit 1. ADB daemon could not start on TCP 5037, so device availability was not established |

The configured Flutter SDK cache lock was inaccessible from the current environment. Running the installed Flutter tool snapshot with the existing workspace-local Flutter root reached `flutter_tester`. Its loopback connection to `127.0.0.1` failed with Windows error 10057 before the suites loaded.

## Follow-up checkout audit

The registered worktree is on `feat/html5-game-stage` at `7035f335`. Targeted Dart analysis of `lib/features/games/src/presentation/widgets` returned exit 0 with no issues. The scoped diff whitespace check returned exit 0 with CRLF accepted. Both app bindings still install `JsonGameBookmarkStore`, so server-backed Bookmark acceptance is pending. The only existing device integration suites cover Missions and the Account menu.

## Evidence required after page implementation

- Run the Games suites and Home, shell, Missions and Design System regressions on a runner with working loopback.
- Exercise the live Flutter routes and Back stack with the mock backend, including Bookmark and saved Reel isolation, Follow/Perk, search result races, chart filters, ad explanation dismissal and disabled Reel View All.
- Compare actual Flutter screen captures against the cited Figma nodes, including responsive layout, RTL, large text and theme states. Record provisional assets and states separately.
- Verify real Reel playback and lifecycle on devices. Capture controller counts, background behavior and representative profile-mode traces.
- Record the checkout revision, commands, results, device or runner details and outstanding gaps in the final validation report.
