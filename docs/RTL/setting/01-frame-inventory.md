# Settings — FA/EN frame inventory

Source: owner draft `bhvCKliwxvkI59IYMt0MpU`, section "Settings & Menu". FA = `21061:171287` (29 children), EN = `20433:222645` (29 children). Read-only extraction on 2026-12-15.

Every FA frame has exactly one EN twin with the same name (suffix ` · FA`). **89 FA frames ↔ 89 EN frames, 28 sections + 1 arrow group each.** Frame width is 402 everywhere; heights are 874 except Expand frames (taller in FA because Persian text wraps and rows grow).

Columns: FA id · EN id · frame name · FA×EN height · runtime locator and route of the already-built EN screen (from `docs/reports/setting/settings-frame-coverage-v2.csv` joined by frame name; the CSV node ids are from an older Figma copy, so only the names are trusted).


## Main page

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171289` | `20433:222647` | Account Menu | 874 | `account.menu` | /account |
| `21061:171351` | `20433:222711` | Account Menu (Expand) | 1142 / 1130 (**+12**) | `account.menu` | /account |

## Switch Account

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171414` | `20433:222776` | Account Menu - Switch Account | 874 | — | — |

## Profile

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171506` | `20433:222864` | Profile Page | 874 | `profile` | /profile |
| `21061:171585` | `20433:222944` | Profile Page (Expand) | 1728 / 1623 (**+105**) | `profile` | /profile |

## Help & Support

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171719` | `20433:223025` | Account Menu - Help & Support | 874 | `account.help` | /account/help |

## Sign Out

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171794` | `20433:223096` | Account Menu - Sign Out | 874 | `account.signout` | /account/signout |

## Profile › Edit Profile

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:171869` | `20433:223167` | Profile - Edit Profile | 874 | `account.edit` | /account/edit |
| `21061:171931` | `20433:223229` | Profile - Edit Profile · Keyboard | 874 | `account.edit` | /account/edit |
| `21061:171993` | `20433:223291` | Profile - Edit Profile (Expand) | 1164 / 1148 (**+16**) | `account.edit` | /account/edit |

## Profile › Achievements

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:172056` | `20433:223354` | Profile - Achievements | 874 | `account.achievements` | /account/achievements |
| `21061:172125` | `20433:223423` | Profile - Achievements (Expand) | 936 / 920 (**+16**) | `account.achievements` | /account/achievements |

## Profile › My Games

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:172195` | `20433:223493` | Profile - My Games | 874 | `account.games` | /account/games |

## Profile › Invite Friends

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:172231` | `20694:201992` | Profile - Invite Friends (Expand) | 1841 / 1645 (**+196**) | `account.invite` | /account/invite |
| `21061:172545` | `20694:202603` | Profile - Invite Friends | 874 | `account.invite` | /account/invite |
| `21061:172859` | `20694:202917` | Profile - Invite Friends · QR | 874 | `account.invite.qr` | /account/invite (QR sheet) |

## Settings › Password & security

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:173422` | `20703:204161` | Password & security | 874 | `account.security` | /account/security |

## Settings › Linked Accounts

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:173453` | `20433:225114` | Profile - Linked Accounts | 874 | `account.linked-accounts` | /account/linked-accounts |
| `21061:173480` | `20433:225141` | Profile - Linked Accounts · Link Account | 874 | `account.linked-accounts` | /account/linked-accounts |
| `21061:173522` | `20433:225183` | Profile - Linked Accounts · Sign In | 874 | `account.linked.sheet / isolated native browser` | /account/linked-accounts (sheet / browser) |
| `21061:173574` | `20433:225235` | Profile - Linked Accounts · Linked | 874 | `account.linked.success-toast` | /account/linked-accounts (sheet / browser) |
| `21061:173603` | `20433:225264` | Profile - Linked Accounts · Disconnect | 874 | `account.linked-accounts` | /account/linked-accounts |
| `21061:173643` | `20702:203576` | Profile - Linked Accounts · Sign In · Keyboard | 874 | `account.linked.sheet / isolated native browser` | /account/linked-accounts (sheet / browser) |

## Settings › Terms & Privacy

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:173696` | `20433:225439` | Profile - Terms & Privacy | 874 | `legal.reader` | legal reader (in-app) |
| `21061:173837` | `20433:225580` | Profile - Terms & Privacy (Expand) | 2654 / 2430 (**+224**) | `legal.reader` | legal reader (in-app) |
| `21061:173978` | `20433:225721` | Profile - Terms & Privacy · Privacy Policy | 874 | `legal.reader` | legal reader (in-app) |
| `21061:174108` | `20732:203101` | Profile - Terms & Privacy · Privacy Policy (Expand) | 2428 / 2172 (**+256**) | `legal.reader` | legal reader (in-app) |

## Profile › Identity verification

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:174239` | `20635:196310` | Profile - Identity verification · Intro | 874 | `/account/identity-verification` | — |
| `21061:174292` | `20635:196432` | Profile - Identity verification · Document | 874 | `account.identity.document (isolated fixture only; no live route)` | /account/identity-verification (internal step) |
| `21061:174322` | `20635:196607` | Profile - Identity verification · Front tips | 874 | `account.identity.front-tips (fixture only; no public route)` | /account/identity-verification (internal step) |
| `21061:174368` | `20635:196739` | Profile - Identity verification · Camera · Front | 874 | `account.identity.front-camera (diagnostic native/widget host; no public route)` | /account/identity-verification (internal step) |
| `21061:174370` | `20635:196813` | Profile - Identity verification · Check front | 874 | `account.identity.front-review (fixture only; no public route)` | /account/identity-verification (internal step) |

## Profile › Identity verification › Back, selfie & details

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:174418` | `20636:195895` | Profile - Identity verification · Camera · Back | 874 | `account.identity.back-camera (diagnostic native/widget host; no public route)` | /account/identity-verification (internal step) |
| `21061:174420` | `20636:196070` | Profile - Identity verification · Selfie tips | 874 | `account.identity.selfie-tips (fixture only; no public route)` | /account/identity-verification (internal step) |
| `21061:174479` | `20636:196194` | Profile - Identity verification · Camera · Face | 874 | `account.identity.face-camera.page` | /account/identity-verification (internal step) |
| `21061:174481` | `20636:196300` | Profile - Identity verification · Your name | 874 | `account.identity.name` | /account/identity-verification (internal step) |
| `21061:174498` | `20701:202394` | Profile - Identity verification · ID details | 874 | `account.identity.details` | /account/identity-verification (internal step) |
| `21061:174515` | `20701:202572` | Profile - Identity verification · Your name · Keyboard | 874 | `evidence/phase-08/runtime/phase08-first-name-native-ime-d332.png` | — |
| `21061:174534` | `20701:202674` | Profile - Identity verification · ID details · Keyboard | 874 | `evidence/phase-08/runtime/phase08-document-number-native-ime-d332.png` | — |

## Profile › Addresses

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:174554` | `20619:195816` | Profile - Addresses | 874 | `account.addresses` | /account/addresses |
| `21061:174569` | `20619:195947` | Profile - Addresses · Pick on map | 874 | `account.address-map` | /account/address-map |
| `21061:174595` | `20619:196060` | Profile - Addresses · Details | 874 | `account.address-details` | /account/address-details |
| `21061:174627` | `20619:196366` | Profile - Addresses · Manual | 874 | `account.address-manual` | /account/address-manual |
| `21061:174652` | `20702:202907` | Profile - Addresses · Details · Keyboard | 874 | `account.address-details` | /account/address-details |
| `21061:174686` | `20702:203051` | Profile - Addresses · Manual · Keyboard | 874 | — | — |

## Profile › Identity verification › Result

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:174714` | `20636:196540` | Profile - Identity verification · Checking | 874 | `account.identity.checking.page` | /account/identity-verification (internal step) |
| `21061:174763` | `20636:196664` | Profile - Identity verification · Verified | 874 | `account.identity.verified.page` | /account/identity-verification (internal step) |
| `21061:174814` | `20636:196781` | Profile - Identity verification · In review | 874 | `account.identity.in-review.page` | /account/identity-verification (internal step) |
| `21061:174863` | `20636:196896` | Profile - Identity verification · Rejected | 874 | `account.identity.rejected.page` | /account/identity-verification (internal step) |

## Settings

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:174913` | `20688:197612` | Settings (Expand) | 1597 / 1468 (**+129**) | `account.settings` | /account/settings |
| `21061:174977` | `20688:198163` | Settings | 874 | `account.settings` | /account/settings |

## Settings › Sound & haptics

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175042` | `20689:198826` | Sound & haptics (Expand) | 1897 / 1748 (**+149**) | `account.sound` | /account/sound |
| `21061:175145` | `20689:199400` | Sound & haptics | 874 | `account.sound` | /account/sound |

## Settings › Data & storage

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175249` | `20690:199405` | Data & storage (Expand) | 1218 / 1103 (**+115**) | `account.data-storage` | /account/data-storage |
| `21061:175293` | `20690:199833` | Data & storage | 874 | `account.data-storage` | /account/data-storage |
| `21061:175337` | `20690:199877` | Storage usage (Expand) | 1139 / 1096 (**+43**) | `account.storage-usage` | /account/storage-usage |
| `21061:175417` | `20690:200192` | Storage usage | 874 | `account.storage-usage` | /account/storage-usage |

## Settings › Devices

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175498` | `20691:199845` | Devices (Expand) | 1040 / 958 (**+82**) | `account.devices` | /account/devices |
| `21061:175536` | `20691:200168` | Devices | 874 | `account.devices` | /account/devices |
| `21061:175574` | `20691:200206` | Devices · Sign out session | 874 | `account.devices.sign-out-session` | /account/devices (sheet) |

## Settings › Two-step verification

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175626` | `20691:200266` | Two-step verification | 874 | `account.two-step` | /account/two-step |
| `21061:175658` | `20691:200877` | Two-step verification · Turn off | 874 | `account.two-step.confirm-off` | /account/two-step (sheet) |
| `21061:175703` | `20745:203512` | Two-step verification · Change password | 874 | `account.two-step.password` | /account/two-step (sheet) |
| `21061:175754` | `20745:203544` | Two-step verification · Change password · Keyboard | 874 | `account.two-step.password` | /account/two-step (sheet) |

## Profile › Privacy

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175807` | `20691:200931` | Profile privacy (Expand) | 1101 / 1052 (**+49**) | `account.privacy` | /account/privacy |
| `21061:175851` | `20691:201342` | Profile privacy | 874 | `account.privacy` | /account/privacy |
| `21061:175895` | `20691:201386` | Profile privacy · Points & level | 874 | `account.privacy` | /account/privacy |

## Settings › Responsible play

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:175959` | `20693:201315` | Responsible play (Expand) | 1645 / 1482 (**+163**) | `account.responsible-play.page` | /account/responsible-play |
| `21061:176038` | `20693:201793` | Responsible play | 874 | `account.responsible-play.page` | /account/responsible-play |
| `21061:176117` | `20693:201872` | Responsible play · Daily limit | 874 | `account.responsible-play.daily-limit.sheet` | /account/responsible-play (daily-limit sheet) |
| `21061:176235` | `20693:202057` | Responsible play · Limit reached | 874 | `game.daily-limit.reached` | game daily-limit page (outside /account) |
| `21061:176329` | `20703:204562` | Responsible play · Take a break | 874 | `account.take-a-break.sheet` | /account/take-a-break (sheet) |

## Settings › Delete account

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:176432` | `20766:202784` | Settings · Delete account · Reason | 874 | `account.delete-reason.app-bar` | /account/delete-reason |
| `21061:176464` | `20766:203005` | Settings · Delete account · Confirm it’s you | 874 | `account.delete-confirm.page` | /account/delete-confirm |
| `21061:176486` | `20766:203178` | Settings · Delete account · Code · Empty | 874 | `account.delete-code.page` | /account/delete-code |
| `21061:176512` | `20766:203370` | Settings · Delete account · Code · Filled | 874 | `account.delete-code.page` | /account/delete-code |
| `21061:176538` | `20766:203572` | Settings · Delete account · Code · Error | 874 | `account.delete-code.page` | /account/delete-code |
| `21061:176564` | `20766:203778` | Settings · Delete account · Deleted | 874 | `account.deletion.result.surface` | /account/deleted |
| `21061:176588` | `20703:204434` | Settings · Delete account | 874 | `account.deletion.intro` | /account/delete-account (sheet) |

## Settings › Appearance

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:176663` | `20688:198227` | Settings · Appearance | 874 | `account.appearance` | /account/appearance |

## Settings › Language

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:176691` | `20688:198487` | Settings · Language | 874 | `account.language` | /account/language |

## Profile › Identity verification › Date of birth

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:176716` | `20701:202875` | Profile - Identity verification · ID details · Date of birth · Sheet | 874 | `account.identity.birth-date` | /account/identity-verification (internal step) |

## Settings › Password & security › Change password

| FA node | EN node | Frame | Height FA/EN | Runtime locator | Route |
|---|---|---|---|---|---|
| `21061:176782` | `20745:203392` | Profile - Password & Security · Change Password | 874 | `account.password.current` | /account/change-password (sheet) |
| `21061:176831` | `20745:203422` | Profile - Password & Security · Change Password · Keyboard | 874 | `account.password.current-keyboard` | /account/change-password (sheet, keyboard) |
| `21061:176881` | `20745:203452` | Profile - Password & Security · Reset Password | 874 | `account.password.reset` | /account/password/reset (sheet) |
| `21061:176924` | `20433:224965` | Profile - Password & Security · Verify Email | 874 | `account.password.email` | /account/password/verify |
| `21061:176950` | `20433:224991` | Profile - Password & Security · Verify Phone | 874 | `account.password.phone` | /account/password/verify |
| `21061:176976` | `20433:225017` | Profile - Password & Security · Set New Password | 874 | `account.password.new` | /account/password/new |
| `21061:177030` | `20745:203482` | Profile - Password & Security · Toast · Password Changed | 874 | `account.password.changed` | toast over /account/security |

**Total:** 89 frame pairs; 14 Expand frames are taller in FA (text wraps to more lines).
