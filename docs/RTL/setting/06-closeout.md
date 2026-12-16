# Settings Persian program: closeout (P7, 2026-12-16)

All 89 FA frames of the Settings & Menu section are Persian, RTL and ticked in `05-frame-tracker.md`
(P1 16, P2 6, P3 22, P4 15, P5 13, P6 17). One implementation serves `en` and `fa`; no per-language screens.

## Commits (branch `feat/persian-rtl`, not pushed)

| Phase | Commit | Scope |
|---|---|---|
| P1 | `cc1b3ca5`, `d157ce9a`, `828fd7a5` | Menu shell, Profile, sheets, Persian line heights |
| P2 | `3ed7b405` | Settings hub, Appearance, Language (D-505), Sound |
| P3 | `64bb5a7e` | Password, Data & storage, Devices, Two-step, Privacy |
| P4 | `7c47fe8e`, `9dcb55f2` | Linked accounts, Terms & Privacy, Responsible play; daily limit enforcement (D-507, PE-023) |
| P5 | `2d9d1bf0`, `83a801b5` | Addresses, Delete account (D-508, E-175 resolved) |
| P6 | `f1432c42` | Identity verification |
| P7 | this commit | Locale-profile cleanup, remaining Settings `fa` keys, 320@2× Persian sweeps, this report |

## Checks at closeout

- `flutter test` root (`test/app`, `test/shared`, `test/features`), `flutter analyze`, `dart format`,
  `tool/check_architecture.dart`, `sync_agent_files --check`: pass.
- 320×640 at 2.0× in Persian, no overflow: Settings/Security destinations (existing test), every P2–P5 page
  (`Persian Settings pages render at 320 2x without overflow`), the whole identity flow
  (`Persian identity verification reaches verified at 320 2x`) and Delete account code entry with the keyboard open.
- Working flows tested in Persian: language switch and persistence, theme, sound, daily limit lock and reminders
  (HTML5 and installed Android games), address save with Persian digits, Delete account wrong code / confirmed
  deletion, identity verification to Verified, In review and Rejected.
- Style branches on `languageCode == 'fa'|'en'` in Settings now read `AppLocaleProfile` (script). The only
  remaining comparisons pick the checked row and the current-language name in the Language picker.

## Motion (gate T)

Per owner scope (2026-12-15) motion is implemented but not tested in this program; T stays ◇ on all 89 frames.

| Motion | Where | RTL behaviour | Status |
|---|---|---|---|
| Page push/pop | All Settings routes | `CupertinoPageTransitionsBuilder` and `PageMotion` mirror the slide | implemented, untested |
| Sheet enter/exit, scrim | Account sheets, birth-date sheet, daily limit sheet | vertical, no mirroring needed | implemented, untested |
| Press and hover feedback | Buttons, rows | direction-free | implemented, untested |
| Switch, segment, progress, storage ring | Settings rows, steps bars, storage usage | fill starts at the start side | checked in captures, untested as motion |
| Face check ring and pose chips | Identity face camera | pose direction is physical (the user's head) | implemented, untested |
| Keyboard reveal | Address, password, deletion code, identity forms | `reveal_focused_field` | checked at 320@2× with insets |

## Needs the owner

1. **E-172 and E-173 (medium, open):** FA Help & Support, Sign Out and Profile frames swap button roles or show
   «انصراف» on the primary button, the same pattern as E-175. The app keeps the EN roles. If the D-508 rule
   should apply to these too, they can be closed the same way.
2. **Backend text:** documents, identity result rows, addresses and legal content come from the server; the dev
   fakes return English. They must arrive in Persian from the real backend (D-184).
3. **Persian copy not in Figma** written by Claude (error, empty, offline and camera states): review wording.
4. **Head-turn order:** FA Figma says right then left; the server asks left then right; copy follows the server.
5. **Goldens:** none created; DS goldens remain pending review.
6. **Out of this program:** 7 `fa` keys still missing for Shop delivery (owned by the Shop program).
