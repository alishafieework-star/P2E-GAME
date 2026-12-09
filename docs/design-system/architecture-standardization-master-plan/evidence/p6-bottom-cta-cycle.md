# P6 W1 player_profile: Bottom CTA (D-411)

Date: 2026-12-08. Figma access was read-only: `get_metadata` on the Master
`7P9rKyX2Qketzjwwah4peT` page "EN - Dark Version - v0.2" (`20433:178352`),
and `get_design_context` on `20688:197688` (Settings CTA Section) and
`20635:196623` (KYC Front tips CTA).

## What Master shows

| Master layer | Kind | Content |
|---|---|---|
| Settings (Expand) "CTA Section" `20688:197688` | Instance of Bottom CTA `21056:320` (EN `19856:37751`) | Padding 16, gap 12. Hug-width Medium Button "Delete Account", Rose/500 text. Medium Fill Button "Log Out", Rose/500 fill, Alpha/White text, fills the rest. |
| KYC footers "CTA" (Intro, Document, Front tips, Check front, Selfie tips, Name, Details, Result) | Plain frame | Vertical: Medium Fill Button (Filled, Palette/Primary) over an optional Text button; padding 16/12, gap 8. |

## Code before

| Widget | Use | Difference from Master |
|---|---|---|
| Local `SettingsActions` | Settings footer | Same layout, but both labels gray (D-374); its own class with an older-file node id. |
| Local `IdentityActionFooter` | 5 KYC sites | Matches the Master KYC CTA frame. |
| L2 `BottomCta` | No users yet | No enlarged-text handling. |

## Changes

1. Settings composes `BottomCta` with two `AppButton`s. `SettingsActions`
   is deleted. Element ids are kept.
2. `BottomCta` lets the secondary shrink when text is enlarged, so the pair
   fits at 2.0. At 1.0 the secondary keeps its own width, as in Master.
3. `IdentityActionFooter` is unchanged: Master has no component for it.

## Visible effect (severity low)

- Settings "Delete Account" turns from gray to Rose/500.
- The "Log Out" label turns from gray to white.
- At 2.0 the delete label wraps between words instead of inside them.

## Evidence

`p6-bottom-cta-before-after/` holds Before and After for EN and FA (Dark,
DPR 1) at text scale 1.0 and 2.0.
Test: `test/features/player_profile/p6_bottom_cta_capture_test.dart`.
