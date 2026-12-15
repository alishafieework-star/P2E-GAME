# Settings Persian — frame tracker

One row per FA frame. A frame is **done** when C, L, V, M and R are ticked. **T (tests) is deferred by the owner (2026-12-15: "for now only build the appearance; implement the animation, do not test it yet")**, shown as ◇; it is run later for all frames in one pass. M means the motion is implemented and mirrors correctly, not that it was measured. Tick by editing the box; `node data/generate_tracker.cjs` keeps ticks when it is rerun.

Gates: **C** copy in ARB (fa+en) · **L** RTL layout (directional, mirrored items, icons) · **V** visual match with the FA frame at 402×874 (side-by-side) · **M** motion checked · **T** tests (fa RTL + en LTR, 402 and 320@2×) · **R** reviewed (analyze + architecture checks pass, no parallel implementation).

## P1

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
| x | `21061:171289` | Account Menu | Main page | ☑ | ☑ | ☑ | ☑ | ◇ | ☑ |
| x | `21061:171351` | Account Menu (Expand) | Main page | ☑ | ☑ | ☑ | ☑ | ◇ | ☑ |
|   | `21061:171414` | Account Menu - Switch Account | Switch Account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171506` | Profile Page | Profile | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171585` | Profile Page (Expand) | Profile | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171719` | Account Menu - Help & Support | Help & Support | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171794` | Account Menu - Sign Out | Sign Out | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171869` | Profile - Edit Profile | Profile › Edit Profile | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171931` | Profile - Edit Profile · Keyboard | Profile › Edit Profile | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:171993` | Profile - Edit Profile (Expand) | Profile › Edit Profile | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172056` | Profile - Achievements | Profile › Achievements | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172125` | Profile - Achievements (Expand) | Profile › Achievements | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172195` | Profile - My Games | Profile › My Games | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172231` | Profile - Invite Friends (Expand) | Profile › Invite Friends | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172545` | Profile - Invite Friends | Profile › Invite Friends | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:172859` | Profile - Invite Friends · QR | Profile › Invite Friends | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |

## P2

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
|   | `21061:174913` | Settings (Expand) | Settings | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174977` | Settings | Settings | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175042` | Sound & haptics (Expand) | Settings › Sound & haptics | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175145` | Sound & haptics | Settings › Sound & haptics | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176663` | Settings · Appearance | Settings › Appearance | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176691` | Settings · Language | Settings › Language | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |

## P3

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
|   | `21061:173422` | Password & security | Settings › Password & security | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175249` | Data & storage (Expand) | Settings › Data & storage | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175293` | Data & storage | Settings › Data & storage | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175337` | Storage usage (Expand) | Settings › Data & storage | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175417` | Storage usage | Settings › Data & storage | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175498` | Devices (Expand) | Settings › Devices | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175536` | Devices | Settings › Devices | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175574` | Devices · Sign out session | Settings › Devices | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175626` | Two-step verification | Settings › Two-step verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175658` | Two-step verification · Turn off | Settings › Two-step verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175703` | Two-step verification · Change password | Settings › Two-step verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175754` | Two-step verification · Change password · Keyboard | Settings › Two-step verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175807` | Profile privacy (Expand) | Profile › Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175851` | Profile privacy | Profile › Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175895` | Profile privacy · Points & level | Profile › Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176782` | Profile - Password & Security · Change Password | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176831` | Profile - Password & Security · Change Password · Keyboard | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176881` | Profile - Password & Security · Reset Password | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176924` | Profile - Password & Security · Verify Email | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176950` | Profile - Password & Security · Verify Phone | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176976` | Profile - Password & Security · Set New Password | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:177030` | Profile - Password & Security · Toast · Password Changed | Settings › Password & security › Change password | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |

## P4

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
|   | `21061:173453` | Profile - Linked Accounts | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173480` | Profile - Linked Accounts · Link Account | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173522` | Profile - Linked Accounts · Sign In | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173574` | Profile - Linked Accounts · Linked | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173603` | Profile - Linked Accounts · Disconnect | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173643` | Profile - Linked Accounts · Sign In · Keyboard | Settings › Linked Accounts | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173696` | Profile - Terms & Privacy | Settings › Terms & Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173837` | Profile - Terms & Privacy (Expand) | Settings › Terms & Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:173978` | Profile - Terms & Privacy · Privacy Policy | Settings › Terms & Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174108` | Profile - Terms & Privacy · Privacy Policy (Expand) | Settings › Terms & Privacy | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:175959` | Responsible play (Expand) | Settings › Responsible play | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176038` | Responsible play | Settings › Responsible play | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176117` | Responsible play · Daily limit | Settings › Responsible play | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176235` | Responsible play · Limit reached | Settings › Responsible play | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176329` | Responsible play · Take a break | Settings › Responsible play | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |

## P5

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
|   | `21061:174554` | Profile - Addresses | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174569` | Profile - Addresses · Pick on map | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174595` | Profile - Addresses · Details | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174627` | Profile - Addresses · Manual | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174652` | Profile - Addresses · Details · Keyboard | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174686` | Profile - Addresses · Manual · Keyboard | Profile › Addresses | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176432` | Settings · Delete account · Reason | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176464` | Settings · Delete account · Confirm it’s you | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176486` | Settings · Delete account · Code · Empty | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176512` | Settings · Delete account · Code · Filled | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176538` | Settings · Delete account · Code · Error | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176564` | Settings · Delete account · Deleted | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176588` | Settings · Delete account | Settings › Delete account | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |

## P6

| Done | FA node | Frame | Section | C | L | V | M | T | R |
|---|---|---|---|---|---|---|---|---|---|
|   | `21061:174239` | Profile - Identity verification · Intro | Profile › Identity verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174292` | Profile - Identity verification · Document | Profile › Identity verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174322` | Profile - Identity verification · Front tips | Profile › Identity verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174368` | Profile - Identity verification · Camera · Front | Profile › Identity verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174370` | Profile - Identity verification · Check front | Profile › Identity verification | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174418` | Profile - Identity verification · Camera · Back | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174420` | Profile - Identity verification · Selfie tips | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174479` | Profile - Identity verification · Camera · Face | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174481` | Profile - Identity verification · Your name | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174498` | Profile - Identity verification · ID details | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174515` | Profile - Identity verification · Your name · Keyboard | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174534` | Profile - Identity verification · ID details · Keyboard | Profile › Identity verification › Back, selfie & details | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174714` | Profile - Identity verification · Checking | Profile › Identity verification › Result | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174763` | Profile - Identity verification · Verified | Profile › Identity verification › Result | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174814` | Profile - Identity verification · In review | Profile › Identity verification › Result | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:174863` | Profile - Identity verification · Rejected | Profile › Identity verification › Result | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |
|   | `21061:176716` | Profile - Identity verification · ID details · Date of birth · Sheet | Profile › Identity verification › Date of birth | ☐ | ☐ | ☐ | ☐ | ◇ | ☐ |


## Notes per frame

- `21061:171289` Account Menu and `21061:171351` Expand (2026-12-15): six labels now follow the FA frame («مدیریت حساب بازی‌من», «دریافت بازی‌من پلاس», «پروفایل تو», «همین حالا احراز کن», «صندوقچه», «خروج»); the contact line is a phone grouped by `formatPhoneInput` (D-503) with locale digits, any other contact (email) is shown as received. Compared on the emulator (fake stack) with `visual/menu-figma-fa.png` and `visual/menu-app-fa.png`: row heights, icon column, badge pills and the bottom group match. **Open, not a menu bug:** the wallet pill shows the server currency through intl (`$۱۲٫۰۰` with the fake USD data); Figma shows compact rials «۱.۲ میلیون ریال» — needs the IRR compact format when the real wallet value arrives. M: page transitions already mirror in RTL (Cupertino slide and `PageMotion` both read `Directionality`); T is deferred by the owner. The Light theme still uses the legacy menu (D-231). The live Docker backend has no `account-menu` endpoint, so all Settings comparisons run on the in-app fake stack (`APP_ENV=dev`, default backend mode, OTP `P12345`).
