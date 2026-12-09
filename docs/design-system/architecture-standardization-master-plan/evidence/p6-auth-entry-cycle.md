# P6 W2 row 35 remainder: Auth Entry against Master (D-441)

Owner decision: "طبق Master بازطراحی" (2026-12-08). Figma access read-only
(`get_metadata`, `get_design_context` on Master `7P9rKyX2Qketzjwwah4peT`).

## 1. Source
- Idle: Body of "Authentication - Need Help" `20433:179901` (sheet closed): hero 180, Body `20433:179908`.
- Keyboard: "Login with Phone" `20433:179857`.
- Snapshot: `docs/snapshots/2026-12-08_master-auth-entry/body.json` (node rects as read).
- Generated: `AuthEntryMasterTokens` in `auth_entry_tokens.g.dart` (`tool/tokens/generate_auth_entry.cjs`).

## 2. Comparison (Before → After)
| Part | Before (old file) | Master / After |
|---|---|---|
| Heading | `AuthIntro` Headline-Large + Title-Small, inset 24 all | `AppPageHeader` 24/30 + 16/20, padding 24/16 |
| Welcome Bonus | inset 20 / 8 | inset 16 all |
| Form | inset 20, CTA gap 24 | inset 16, gap 12 |
| Divider | 32 horizontal | 24 / 8 |
| Social | inset 24, min height 129 | inset 16, flexes |
| Legal | inset 24 all, after Social | 24 / 16, pinned to the bottom |
| Body inset | 1px stroke inset | none |
| Keyboard CTA | inset 20, width 362 | inset 16, width 370 |
| Page background | #141218 (Material default backdrop) | Surface/Base #0a0a0a |

## 3. Not in Master
- Remember me (D-144) has no Master twin. The owner keeps it between field and CTA ("بماند", 2026-12-08): a sanctioned difference.

## 4. Evidence
`p6-auth-entry-before-after/` (EN/FA, idle and keyboard, Dark, DPR 1, 402×874),
from `test/features/auth/p6_auth_entry_capture_test.dart`. Pixel diff 75% idle / 86% keyboard:
mostly the background colour change, then the layout shift.

## 5. Tests
- `figma_conformance_test.dart`: heading, field, CTA and legal asserted against Master geometry.
- `tap_visibility_test.dart`: the fully-offscreen fixture uses height 400 (at 480 the CTA is now partly visible, so D-062 correctly reveals it).
- `test/features/auth`: 524 passed.
