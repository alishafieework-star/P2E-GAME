# Settings — routes and flow edges

## How the flow was extracted

The Figma "Flow Arrows · Settings & Menu" group (FA `21061:177061`, EN `20433:203224`) holds **69 plain VECTOR nodes in both languages and no connector objects**, so arrows carry no start/end node ids. The reliable flow source is the existing EN flow ledger (`docs/reports/setting/settings-flow-coverage-v2.csv`, 78 edges). Its node ids come from an older Figma copy; I resolved them to frame names through the frame ledger, which matches the current frames 1:1 by name. Edges whose endpoints are inner nodes (buttons, rows) inside a frame stay shown as raw ids.

FA and EN have an identical arrow count and section geometry (same x/y/size for every section), so **the FA flow is the same graph as EN**: no flow difference between the languages was found in the structure.

## Edges (EN ledger, resolved by frame name)

| # | Scope | From | To | Trigger |
|---|---|---|---|---|
| 1 | internal | Profile - Invite Friends (Expand) | Profile - Invite Friends · QR | Show QR opens over the active Invite page for a decodable server PNG. Barrier and system Back preserve scroll. |
| 2 | internal | Profile - Linked Accounts · Link Account | Profile - Linked Accounts · Sign In | D-275 isolated browser; operation ticket/state plus app-held proof; server callback/finalize/readback required |
| 3 | internal | Profile - Linked Accounts · Sign In | Profile - Linked Accounts · Linked | D-275 isolated browser; operation ticket/state plus app-held proof; server callback/finalize/readback required |
| 4 | internal | Profile - Linked Accounts | Profile - Linked Accounts · Link Account | D-274 real Linked Accounts route and source chooser; draft selection never writes a connection |
| 5 | internal | Profile - Linked Accounts · Linked | Profile - Linked Accounts · Disconnect | D-274 confirmed service opens Disconnect; Cancel/failure preserve state; successful explicit server readback s |
| 6 | internal | Profile - Terms & Privacy (Expand) | Profile - Terms & Privacy · Privacy Policy | D-273 shared Legal; selected initial Terms/Privacy tab; same-page tab switch; Back preserves originating route |
| 7 | internal | Profile - Identity verification · Intro | Profile - Identity verification · Document | Intro Start awaits the authenticated draft before opening Document. |
| 8 | internal | Profile - Identity verification · Document | Profile - Identity verification · Front tips | Confirmed server document selection advances to Front tips. |
| 9 | internal | Profile - Identity verification · Camera · Front | Profile - Identity verification · Check front | Front shutter opens local Review before the upload. |
| 10 | internal | Profile - Identity verification · Front tips | Profile - Identity verification · Camera · Front | Front tips opens the rear camera after the P-01 access check and server Continue ACK. |
| 11 | internal | Profile - Identity verification · Selfie tips | Profile - Identity verification · Camera · Face | Selfie tips opens front recording after access and the server Continue ACK. |
| 12 | internal | Profile - Identity verification · Your name | Profile - Identity verification · ID details | Name Continue sends confirmed first and last name and awaits Details ACK. |
| 13 | internal | Profile - Identity verification · Camera · Back | Profile - Identity verification · Selfie tips | Back capture advances to Selfie tips after its upload ACK. |
| 14 | internal | Profile - Identity verification · Camera · Face | Profile - Identity verification · Your name | Server capture completion and clip acknowledgement open Name. |
| 15 | internal | Profile - Addresses | Profile - Addresses · Pick on map | D-277 list Add opens Map only when a real renderer/lookup capability is installed; ordinary app remains inacti |
| 16 | internal | Profile - Addresses · Pick on map | Profile - Addresses · Manual | Enter address manually pushes Manual; Cancel restores Map; confirmed Save is forwarded to caller. |
| 17 | internal | Profile - Addresses · Pick on map | Profile - Addresses · Details | Ready renderer and matching authenticated selection/readback precede Details; typed Save returns through Map t |
| 18 | internal | Profile - Identity verification · Checking | Profile - Identity verification · Verified | Server Checking read selects Verified and exposes Done. |
| 19 | internal | Profile - Identity verification · Checking | Profile - Identity verification · In review | Authenticated Checking status read selects In review under D-329. |
| 20 | internal | Profile - Identity verification · Checking | Profile - Identity verification · Rejected | Authenticated Checking status read selects Rejected. Retake requests a fresh attempt and opens the back captur |
| 21 | internal | Data & storage (Expand) | Storage usage | Data overview Storage usage opens actual Storage; source Back preserves overview scroll. |
| 22 | internal | Devices (Expand) | Devices · Sign out session | An active other-session row opens the source modal on Devices. |
| 23 | internal | Two-step verification | Two-step verification · Turn off | Turn off opens the live confirmation. |
| 24 | internal | Two-step verification | Two-step verification · Change password | Change password opens the current-password sheet. |
| 25 | internal | Profile privacy (Expand) | Profile privacy · Points & level | D-270 source Points audience sheet; Profile/Settings callers with Back restoration |
| 26 | internal | Responsible play (Expand) | Responsible play · Take a break | D337_explicit_start_or_not_now |
| 27 | internal | Responsible play (Expand) | Responsible play · Daily limit | D338_save_explicit_minute_and_action_draft |
| 28 | internal | Responsible play · Daily limit | Responsible play · Limit reached | D338_remind_or_lock_as_chosen_by_user |
| 29 | internal | Settings · Delete account · Reason | Settings · Delete account · Confirm it’s you | D319 actual Settings intro/reason/channel/challenge routes; source Back/Cancel preserve caller and valid match |
| 30 | internal | Settings · Delete account · Confirm it’s you | Settings · Delete account · Code · Empty | D319 actual Settings intro/reason/channel/challenge routes; source Back/Cancel preserve caller and valid match |
| 31 | internal | Settings · Delete account · Code · Error | Settings · Delete account · Deleted | Only a valid Code-family server ACK leads to Deleted; the drawn Error-family endpoint never accepts a wrong co |
| 32 | internal | Settings · Delete account | Settings · Delete account · Reason | D319 actual Settings intro/reason/channel/challenge routes; source Back/Cancel preserve caller and valid match |
| 33 | internal | Profile - Password & Security · Reset Password | Profile - Password & Security · Verify Email | Select Email and Send Code. D-261 session-bound flow; cancellation clears the draft. |
| 34 | internal | Profile - Password & Security · Reset Password | Profile - Password & Security · Verify Phone | Select Phone and Send Code; existing native SMS consent. D-261 session-bound flow; cancellation clears the dra |
| 35 | internal | Profile - Password & Security · Verify Email | Profile - Password & Security · Set New Password | Server-confirmed Email code. D-261 session-bound flow; cancellation clears the draft. |
| 36 | internal | Profile - Password & Security · Verify Phone | Profile - Password & Security · Set New Password | Server-confirmed Phone code; native autofill or manual input. D-261 session-bound flow; cancellation clears th |
| 37 | internal | Profile - Password & Security · Change Password | Profile - Password & Security · Reset Password | Forgot your password. D-261 session-bound flow; cancellation clears the draft. |
| 38 | internal | Profile - Password & Security · Set New Password | Profile - Password & Security · Toast · Password Changed | Confirmed password commit; host success toast. D-261 session-bound flow; cancellation clears the draft. |
| 39 | internal | Profile - Password & Security · Change Password | Profile - Password & Security · Set New Password | Confirmed current password. D-261 session-bound flow; cancellation clears the draft. |
| 40 | internal | Password & security | Profile - Password & Security · Change Password | Actual Security Change password row. D-261 session-bound flow; cancellation clears the draft. |
| 41 | internal | Password & security | Devices | Security opens /account/devices and Back returns to Security. |
| 42 | internal | Password & security | Two-step verification | Security opens /account/two-step and Back returns to Security. |
| 43 | internal | Settings (Expand) | Settings · Appearance | Settings opens /account/appearance and Back returns to Settings. |
| 44 | internal | Settings (Expand) | Settings · Delete account | D319 actual Settings intro/reason/channel/challenge routes; source Back/Cancel preserve caller and valid match |
| 45 | internal | Settings (Expand) | Profile - Terms & Privacy | D-273 shared Legal; selected initial Terms/Privacy tab; same-page tab switch; Back preserves originating route |
| 46 | internal | Settings (Expand) | Data & storage | Settings Data & storage row opens the actual Data overview; repeated taps coalesce; source Back restores Setti |
| 47 | internal | Settings (Expand) | Profile - Linked Accounts | D-274 real Linked Accounts route and source chooser; draft selection never writes a connection |
| 48 | internal | Settings (Expand) | Profile privacy | D-270 source Points audience sheet; Profile/Settings callers with Back restoration |
| 49 | internal | Settings (Expand) | Password & security | Source Settings row opens /account/security. Back restores Settings scroll. |
| 50 | internal | Settings (Expand) | Responsible play | D339_D340_visible_synchronized_entrance_and_empty_week |
| 51 | internal | Settings (Expand) | Settings · Language | Settings opens /account/language and Back returns to Settings. |
| 52 | internal | Settings (Expand) | Sound & haptics | D-230/D-258 |
| 53 | internal | Profile - Identity verification · ID details | Profile - Identity verification · ID details · Date of birth · Sheet | Details opens the source Solar Hijri Sheet and Done adopts a local civil date. |
| 54 | internal | Profile - Identity verification · ID details | Profile - Identity verification · Checking | Details Submit awaits the server Checking snapshot. |
| 55 | internal | Account Menu (Expand) | Account Menu - Sign Out | D-232/D-237/D-241: shared confirmation on current menu; server failure preserves account/modal; after confirme |
| 56 | internal | Account Menu (Expand) | Settings | The real Account Menu opens /account/settings. |
| 57 | internal | Account Menu (Expand) | Profile - Invite Friends | Account Menu Invite friends opens /account/invite; Back restores Menu scroll |
| 58 | internal | Account Menu (Expand) | Profile - Addresses | D-288 actual Menu Addresses opens the real family when supported renderer plus lookup exist; ordinary unavaila |
| 59 | internal | Account Menu (Expand) | Profile - Identity verification · Intro | Dark Account Menu opens KYC when the authenticated payload requires verification and the development gateway i |
| 60 | internal | Account Menu (Expand) | Profile Page | Account Menu profile row opens /profile and Back restores Menu scroll |
| 61 | internal | Account Menu (Expand) | Account Menu - Switch Account | requires_design_or_owner_confirmation |
| 62 | internal | Profile Page (Expand) | Profile - My Games | Profile My games row opens /account/games; Back restores Profile scroll |
| 63 | internal | Profile Page (Expand) | Profile - Achievements | Both Profile achievement rows open /account/achievements; Back restores Profile scroll |
| 64 | internal | Profile Page (Expand) | Profile - Edit Profile | Profile Edit CTA opens /account/edit; confirmed Save and discard return to the respective Profile or Manage ac |
| 65 | internal | Profile - Identity verification · Check front | Profile - Identity verification · Camera · Back | Front Review confirms and uploads the image before opening the rear camera for Back. |
| 66 | internal | Settings (Expand) | Devices | Settings opens /account/devices and Back returns to Settings. |
| 67 | internal | Settings (Expand) | Two-step verification | Settings opens /account/two-step. |
| 68 | internal | Profile Page (Expand) | Settings | requires_design_or_owner_confirmation |
| 69 | internal | Profile Page (Expand) | Profile privacy | D-270 source Points audience sheet; Profile/Settings callers with Back restoration |
| 70 | external | node 23168:218167 | Profile - Identity verification · Intro | Shop Verify first opens shared Intro. Return refreshes the same account's prize reference. |
| 71 | external | node 23168:218188 | Profile - Addresses · Pick on map | D-281 source Delivery host renders saved-address selection; only Add218208 opens capability-gated Map; confirm |
| 72 | external | node 23168:184627 | Account Menu | requires_design_or_owner_confirmation |
| 73 | external | node 23168:229893 | Profile - Terms & Privacy | D-273 shared Legal; selected initial Terms/Privacy tab; same-page tab switch; Back preserves originating route |
| 74 | external | Account Menu (Expand) | node 23168:230083 | D-232 eventual direct Help Center; D-235 owner temporarily disables Help & FAQ |
| 75 | external | Account Menu (Expand) | node 23168:233228 | requires_design_or_owner_confirmation |
| 76 | external | Settings (Expand) | node 23168:237888 | requires_design_or_owner_confirmation |
| 77 | external | Settings (Expand) | node 23168:230083 | requires_design_or_owner_confirmation |
| 78 | external | Profile Page (Expand) | node 23168:233228 | Profile Wallet row opens the existing /account/wallet and returns to Profile scroll |

## Route table (runtime, current code)

Static routes in `lib/app/router/app_router.dart` and `lib/shared/navigation/app_locations.dart`:

| Route | Screen / host | Figma sections |
|---|---|---|
| `/account` | AccountMenuScreen (menu) | Main page |
| `/profile` | AccountDestinationScreen(profile) | Profile |
| `/account/identity-verification` | IdentityVerificationFlow (all internal steps, redirect to /home without gateway) | Identity verification (+ Back/selfie/details, Result, Date of birth) |
| `/account/<slug>` | AccountDestinationScreen for each `AccountDestination` slug (edit, games, invite, settings, language, appearance, sound, data-storage, storage-usage, help, switch, signout, achievements, security, devices, two-step, privacy, addresses, address-manual, address-details, address-map, change-password, other-devices, linked-accounts, responsible-play, take-a-break, delete-account, delete-reason, delete-confirm, delete-code, support-chat) | Most Settings and Profile sections |
| `/account/password/reset, /verify, /new` | AccountPasswordSheet / AccountPasswordPage | Settings › Password & security › Change password |
| `/account/delete-reason, /delete-confirm, /delete-code, /deleted` | Account deletion flow | Settings › Delete account |
| `/notifications/settings` | NotificationSettingsScreen | not in this Figma section |
| `/help …` | Help center (separate feature) | "Help & Support" frame is a sheet from the menu |

Sheets (`AccountDestination.sheet`): help, switch, signout, top-up, change-password, other-devices, take-a-break, delete-account.
