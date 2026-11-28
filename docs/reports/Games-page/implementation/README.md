# Games remaining implementation

Owner-approved plan: six stages, external host mock, Android product runtime and read-only Figma verification. See D-219 for the new account preference scope. Do not treat renderer captures as Android acceptance.

## Repeatable external mock run

From the repository root, with the installed Flutter and Android SDKs:

```powershell
./tool/run_games_emulator.ps1 -FlutterRoot D:/tools/flutter -AndroidSdk D:/Android/sdk
```

If the original SDK is read-only, the current workspace contains an untracked working copy at `.dart_tool/flutter-sdk` with the same Flutter 3.47.7 engine/framework. The launcher selects it automatically when `-FlutterRoot` is omitted. It does not change the global SDK installation or Android AVD.

The launcher verifies API and media HTTP responses, selects or opens the emulator, waits for Android boot and runs the product entrypoint with `config/dev-emulator.json`. It starts only absent mock processes and stops only the processes it started. It never kills a process owning an occupied port or deletes AVD/SDK locks. `-DeviceId` chooses between multiple running emulators. `-CheckOnly` validates readiness without launching the product. This mode may start the selected emulator if none is online.

API/media are `http://10.0.2.2:8787` and `http://10.0.2.2:8788` from Android. Host probes use `127.0.0.1`. An externally started API must use `FAKE_MEDIA_BASE=http://10.0.2.2:8788`. Bootstrap skips embedded binders for these external origins. No tunnel or `adb reverse` is part of this topology.

## Account preference contract

`GET /v1/games/account/download-preferences` returns the existing `{"ids": [...]}` shape. The only valid preference id is `auto_update_wifi`. POST accepts the existing `{"id":"auto_update_wifi","enabled":true|false}` body. The existing authenticated transport supplies the account token; unauthenticated requests fail. New mock accounts start off. The value remains account-scoped for the life of the mock process.

The client disables interaction while loading or saving and displays confirmed server state. Failure keeps that state and opens the existing error sheet. Account changes clear pending UI ownership and hide the previous account value. An old completion cannot update or unlock a new operation. This contract does not execute background downloads or activate a production endpoint.

## Current evidence and limits

Read-only metadata on 2026-11-28 contains 84 direct frames: 79 page/state/Tour frames and five navigation-arrow frames. All 79 scope ids are present in the coverage ledger; 43 are Tour stops. `source-20261128/frames.json` preserves that extraction, and `downloads.context.txt` preserves the received Downloads design context. Temporary asset URLs in source evidence are not runtime URLs.

SDK startup-lock access was resolved by the workspace copy. Stage 62 root/Viewer Flutter analysis and package Dart analysis reported no issues, and its direct frontend/test-engine harness produced separate results. Those historical passes do not validate the later tour repair. Current Stage 64 tooling cannot read Pub-cache source dependencies or fetch the Flutter test tooling dependency, so analysis/tests and a fresh compile are blocked. Architecture continues to pass. See the current [tour repair evidence](tour-motion-20261128/README.md).

Stage 63 reconnected Figma and read Search `23115:70273` successfully without modifying the design. The context is saved in `source-20261128/search.context.txt`; its reference screenshot is `../captures/games-search-figma-en-dark-stage63.png`. Recent chips now select the source-backed `gamesRecent` variant in Compact Dark. The mock supplies the source Search suggestions and Popular chart ranks, ratings and known package sizes. Search sponsored cards support optional server-owned `badgeLabel`; missing values retain the existing catalog label. This preserves old payloads and keeps the header's AD label independent from each placement's Sponsored copy.

Stage 63's launcher attempt failed inspecting/probing host networking, and ADB could not start its daemon. An isolated `p2e_games_verify` AVD was created under `.dart_tool/android-games-avd`, leaving the owner's AVD intact. The former lock issue was resolved for that run, but both normal and software launches exited before boot. Stage 64 later observed usable WHPX and a working ADB daemon; another startup attempt exited at library loading. The latest observation now shows **emulator-5554 online with sys.boot_completed=1**. It is left running. A current repair APK still cannot be built because dependency access is blocked, so no new Android visual evidence is accepted. No Windows security/hypervisor settings or existing device data were changed.

Original Search, Wi-Fi, chart-filter and sponsor SVG downloading remains blocked by network access. The separate read-only Figma script export was refused because tool approval is unavailable; it was not retried through a permission workaround. Wi-Fi remains an empty pending slot; the legacy Search artwork remains a known mismatch. Off/Light Switch and focus visuals remain provisional under D-215/R-122. Renderer tests and fresh screenshots document specific corrections, not final Android or 79-frame acceptance.
