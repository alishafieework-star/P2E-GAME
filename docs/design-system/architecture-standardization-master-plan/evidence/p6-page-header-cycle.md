# P6 W1 player_profile: Page Header (D-410)

Date: 2026-12-08. Figma access was read-only: `get_metadata` on the Master
`7P9rKyX2Qketzjwwah4peT` page "EN - Dark Version - v0.2" (`20433:178352`),
and `get_design_context` on `20703:204167` (Page Header instance) and
`20635:196386` (KYC Title Container).

## What Master shows

| Master layer | Kind | Geometry |
|---|---|---|
| Body "Header" in Settings, Password & security, Data & storage, Edit Profile, Achievements, Linked Accounts; "Page Header" in Addresses and identity steps | Instance of Page Header `21056:26` (EN `19866:51565`) | Fill width, padding 24/16; Headline-Small title On Surface/Emphasis; Body-Large subtitle On Surface/Base. 62 high with title only, 82 with one subtitle line. |
| KYC Intro / Selfie tips / Result "Title Container" | Plain frame, not a component | Centered text, padding 24/8, gap 8. |

## Code before

| Widget | Use | Difference from Master |
|---|---|---|
| L2 `ProfilePageHeading` | 13 player_profile sites, Shop 2, Legal 1 | Same geometry, but its own class; Settings used a uniform gray tone; FA subtitle line height 20 (Master FA 24); per-page node ids from an older file. |
| Local `IdentityIntroTitle` | KYC intro and capture steps | Matches the Master Title Container. |
| L1 `AppPageHeader` | Auth, Games, Missions | Column used start alignment with min width, so under a loose parent it shrank to its text and centered. |

## Changes

1. The 13 player_profile `ProfilePageHeading` sites use `AppPageHeader`.
2. `AppPageHeader` stretches to the available width (Master fill container).
3. `IdentityIntroTitle` is unchanged: no Master component to migrate to.
4. `ProfilePageHeading` stays for Shop and Legal (Expand-Contract).

## Visible effect (severity low)

- Settings page title and subtitle change from gray to Emphasis/Base.
- FA subtitles gain 4px of line height per line.
- Other player_profile headings render the same.

## Evidence

`p6-page-header-before-after/` holds Before and After for EN and FA (Dark,
DPR 1): rows are source tone, Settings gray tone, and title only.
Test: `test/features/player_profile/p6_page_header_capture_test.dart`.
