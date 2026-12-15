# Settings — Persian copy gap (ARB)

Measured 2026-12-15 on `feat/persian-rtl`: `l10n/app_en.arb` has 2005 keys, `app_fa.arb` is missing **483**; **474** of them are Settings/Account keys (list: `data/missing_fa_keys.txt`).
The Account menu, Profile and Edit Profile copy is already in `fa`; the missing copy is the deeper Settings screens.

| Area (key prefix) | Missing fa keys | Figma sections |
|---|---:|---|
| accountIdentity* | 103 | Identity verification (all steps, Result, Date of birth) |
| accountResponsible* | 77 | Responsible play, Take a break, Limit reached |
| accountStorage* | 58 | Data & storage, Storage usage |
| accountAudio* | 41 | Sound & haptics |
| accountAddress* | 41 | Addresses (map, details, manual) |
| accountDeletion* | 33 | Delete account |
| accountPassword* | 29 | Password & security › Change password |
| accountPrivacy* | 27 | Profile privacy |
| accountDevices* | 20 | Devices |
| accountTwo* (two-step) | 16 | Two-step verification |
| accountLinked* | 10 | Linked Accounts |
| accountAppearance* | 8 | Appearance |
| accountSettings* | 4 | Settings |
| accountData* | 2 | Data & storage |
| legalContents / legalDocument | 2 | Terms & Privacy |
| accountEdit / accountRequest / accountInvite | 3 | Edit Profile / Invite |
| **Settings total** | **474** | |
| shopDelivery*, sessionLogoutRecovery* (not Settings) | 9 | outside this task |

Rules that apply to every key (from `docs/RTL/01-rulebook.md`): vocabulary follows the FA Figma frames (copy must be read from `21061:171287`, never invented), ZWNJ and standard spelling, every key needs a `@description` in the English template, Persian digits through `lib/shared/formatting`, server text is shown as received (rule A).

Known layout differences from this scan: 14 Expand frames are taller in FA than EN (Account Menu +12, Profile Page +105, Edit Profile +16, Achievements +16, Invite Friends +196, Terms & Privacy +224, Privacy Policy +256, Settings +129, Sound & haptics +149, Data & storage +115, Storage usage +43, Devices +82, Privacy +49, Responsible play +163). These are the places to check for wrapping, not new layout.
