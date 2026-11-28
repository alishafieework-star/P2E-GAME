# Authentication — Figma structure

Read-only inspection of the EN Dark authentication canvas on 2026-11-28.
Nothing in the file was edited.

The relationships below come from the named Flow Arrow vectors on the canvas.
Prototype reactions were not read. A named arrow is the designer's stated link.
Where a control's label implies a return and no arrow is drawn, this document says so.

## Source

| | |
|---|---|
| File | `fIJ70UuEUkL93YMFsNeket` — MY-P2E Copy |
| Page | EN - Dark Version `23115:47194` |
| Section the owner opened | Authentication `23115:54359` |
| Last shared frame the owner named | Authentication (Active Text Field) `23115:114417` |

Canvas order at the authentication band, left to right:

1. Splash `23115:54115`
2. Onboarding `23115:54145`
3. First Login Page `23115:114252`
4. Authentication `23115:54359`

`get_metadata` on the page omitted the children of Splash, Onboarding and First Login Page. The Plugin API lists those children. The frame inventory below uses that listing plus the visible text and field-state names read from each screen.

## How the file is organized

Authentication is one product with two outcomes, registration and login. The player does not pick the outcome. The player enters an email or a phone number. The server then says whether it already knows that identifier.

Phone and email are two channels of the same entry screen. They are drawn as separate frames because the helper, the button and the later steps differ. They are not two products.

Inside Authentication the frames are grouped:

| Section | Node | Role |
|---|---|---|
| Authentication · Phone | `23115:55592` | Identifier written as a phone number |
| Authentication · Phone › Login | `23115:54360` | Known phone |
| Authentication · Phone › Register | `23115:54523` | Unknown phone |
| Authentication · Email | `23115:55614` | Identifier written as an email |
| Authentication · Email › Login | `23115:54974` | Known email |
| Authentication · Email › Register | `23115:55137` | Unknown email |
| Authentication · Need Help | `23115:55636` | Help sheet on the entry screen |

Many frames share one name. A second copy on the same row is the next field state (Focused, then Written). A copy placed below (`y` near 974) is the error state. Those copies are states of one step, not extra steps.

## Shared path

Everything through the identifier screen is one path.

```mermaid
flowchart TD
  splash[Splash]
  ob1[Onboarding 1/3]
  ob2[Onboarding 2/3]
  ob3[Onboarding 3/3]
  entry[Authentication]
  rememberedEmail[Remembered Email]
  rememberedPhone[Remembered Phone]
  active[Active Text Field]
  phone[Login with Phone]
  email[Login with Email]
  splash --> ob1 --> ob2 --> ob3 --> entry
  entry --> rememberedEmail
  entry --> rememberedPhone
  entry --> active
  active --> phone
  active --> email
```

| Step | Frame | Node | What it shows |
|---|---|---|---|
| 1 | Splash | `23115:54116` | Opening frame. No body text was exposed. |
| 2 | Onboarding 1/3 | `23115:54146` | Game shelf. Sample titles include Oh, Snack!, Sifu, 9 Kings. |
| 3 | Onboarding 2/3 | `23115:54180` | Daily quests. "Ends in", mission rows, point rewards. |
| 4 | Onboarding 3/3 | `23115:54234` | Leaderboard. The player row is marked You. |
| 5 | Authentication | `23115:114253` | "Play. Earn. Win." Empty field, State=Default. Welcome bonus +3,500 pts. Continue. Playstation, Xbox, Google. Terms and Privacy. |
| 6 | Authentication - Remembered Email Address | `23115:114307` | Same screen. "Continue as" `me.ardeshir.rashidi@gmail.com` and Change. |
| 7 | Authentication - Remembered Phone Number | `23115:114362` | Same screen. "Continue as" `+98 912 827 9503` and Change. |
| 8 | Authentication (Active Text Field) | `23115:114417` | Same screen. Field State=Focused. Keyboard is open, so the social row and legal line are covered. |

Arrows:

- Splash → Onboarding 1/3 `23115:114447`
- Onboarding 1/3 → Onboarding 2/3, then 2/3 → 3/3, inside `23115:54356`
- Onboarding 3/3 → Authentication `23115:114448`
- Authentication (Active Text Field) → Login with Phone `23115:114439`
- Authentication (Active Text Field) → Login with Email `23115:114440`

The two frames after the focused field are still the entry screen. The value is complete (`State=Written`) and the channel is known:

| Frame | Node | Helper | Button |
|---|---|---|---|
| Login with Phone | `23115:55593` | We'll text you a one-time code | Continue With Phone |
| Login with Email | `23115:55615` | You'll enter your password next if you register before. | Continue With Email Address |

Both keep the title "Play. Earn. Win." and the same subtitle: "Enter your email or phone number and let the games begin."

Continue on those frames is the fork. The arrows leave them toward password when the account exists, and toward registration when it does not.

## Known account — login

Phone and email use the same three steps. The account chip and the OTP title change with the channel.

```mermaid
flowchart LR
  password[Enter Your Password]
  forgot[Forgot-password code]
  welcome[Welcome Back]
  home[Home Page]
  password --> forgot
  password --> welcome
  forgot --> welcome
  welcome --> home
```

Password is the main step. Forgot password is a side step. Welcome Back is the end of login. Lets Play goes to Home Page, without the first-run tour.

### Phone `23115:54360`

| State | Frame | Node | Field / copy |
|---|---|---|---|
| Focused | Login with Phone - Password | `23115:54361` | Password State=Focused - Visibility Off. Login. Remember me. Forgot password? Account chip `+98 912 827 9503`. |
| Written | Login with Phone - Password | `23115:54381` | State=Written - Visibility Off. Same copy. |
| Error | Login with Phone - Password - Error | `23115:54401` | State=Error. "That password doesn’t match." |
| Code, timer | Login with Phone - Forgot Password | `23115:54442` | Title "Check Your Messages". OTP State=Focused. Timer `01:34`. Reset Password. Wrong Phone? / Change it. |
| Code, resend | Login with Phone - Forgot Password | `23115:54468` | OTP State=Written. Resend code. |
| Code, error | Login with Phone - Forgot Password - Error | `23115:54494` | OTP State=Error. "That Code doesn’t match." |
| Done | Login with Phone - Welcome Back | `23115:54421` | "Welcome Back!" and "Good to see you, @ardeshir_r." Points 5,325. Lets Play. |

Arrows inside the section (`23115:54520`):

- Login with Phone - Password → Login with Phone - Forgot Password
- Login with Phone - Forgot Password → Login with Phone - Welcome Back

Arrow from the entry section (`23115:55706`):

- Login with Phone → Login with Phone - Password

There is no Set a New Password frame on this path. The register sections contain the password-creation frames. See the file bugs in `02-figma-flutter-gap.md`.

### Email `23115:54974`

Same states, with the email chip `me.ardeshir.rashidi@gmail.com`.

| State | Frame | Node |
|---|---|---|
| Password, Focused | Login with Email - Password | `23115:54975` |
| Password, Written | Login with Email - Password | `23115:54995` |
| Password, Error | Login with Email - Password - Error | `23115:55015` |
| Code, timer | Login with Email - Forgot Password | `23115:55056` |
| Code, resend | Login with Email - Forgot Password | `23115:55082` |
| Code, error | Login with Email - Forgot Password - Error | `23115:55108` |
| Done | Login with Email - Welcome Back | `23115:55035` |

The email code frames are titled "Check Your Inbox". The destination is shortened to `me.ardes...@gmail.com`. The change line is "Wrong Email?". The button is still Reset Password.

Arrows (`23115:55134`, `23115:55707`, `23115:114450`):

- Login with Email → Login with Email - Password
- Password → Forgot Password → Welcome Back
- Login with Email - Welcome Back → Home Page

## Unknown account — registration

The two channels contain the same kinds of step. The order is different. Phone confirms the number before the profile steps. Email confirms the address after the avatar.

### Phone `23115:54523`

```mermaid
flowchart LR
  verify[Verify Phone Number]
  name[Choose a Username]
  password[Set a New Password]
  avatar[Pick Your Avatar]
  alerts[Allow Notifications]
  done[You're All Set]
  tour[Home tour]
  verify --> name --> password --> avatar --> alerts --> done --> tour
```

| Step | States | Nodes | Notes |
|---|---|---|---|
| Verify Phone Number | Focused `23115:54524`, Written / Resend `23115:54550`, Error `23115:54576` | "Check Your Messages". Button Verify Phone Number. Wrong Phone? / Change it. Error copy "That Code doesn’t match." |
| Choose a Username | Focused `23115:54602`, Error `23115:54616`, Not Available `23115:54630`, Available `23115:54651` | Rule line "3–16 letters or numbers". Error "Too short. Use 3–16 characters." Not Available offers ardeshir_r, ardeshir_1080, ardeshir_rash under "Need ideas?". |
| Set a New Password | Weak `23115:54665`, Good `23115:54719`, Strong `23115:54773` | Two password fields. Rules: 8+ characters, upper and lowercase, a number, a symbol. Button Create Password. |
| Pick Your Avatar | `23115:54827` | @ardeshir_r. Choose an Avatar. Change Theme. Continue. |
| Allow Notifications | `23115:54878` | Allow Notifications and Not Now. Three example alerts. |
| You're All Set | `23115:54922` | Welcome bonus, "Phone number verified", mission-alerts line, Start Playing. |

Arrows (`23115:54968` and `23115:55704`):

- Login with Phone → Register with Phone - Verify Phone Number
- Verify Phone Number → Create Username
- Create Username - Available → Create Password
- Create Password → Pick Avatar
- Pick Avatar → Allow Notifications
- Allow Notifications → All Set
- Register with Phone - All Set → Home Page - Tour Guide 1/13 `23115:114451`

The username error, the taken name, the weak and good passwords, and the OTP timer are states. The arrows skip them and leave the successful state of each step.

### Email `23115:55137`

```mermaid
flowchart LR
  name[Choose a Username]
  password[Set a New Password]
  avatar[Pick Your Avatar]
  verify[Verify Email Address]
  alerts[Allow Notifications]
  done[You're All Set]
  tour[Home tour]
  name --> password --> avatar --> verify --> alerts --> done --> tour
```

| Step | States | Nodes | Notes |
|---|---|---|---|
| Choose a Username | Focused `23115:55138`, Error `23115:55152`, Not Available `23115:55166`, Available `23115:55187` | Same title and 3–16 rule. Available also shows "Other available nicknames" (ardeshir_79, ardeshir_1080, ardeshir_rash). |
| Set a New Password | Weak `23115:55208`, Good `23115:55262`, Strong `23115:55316` | Same rules and Create Password button as the phone frames. |
| Pick Your Avatar | `23115:55370` | Same composition as the phone avatar frame. |
| Verify Email Address | Focused `23115:55421`, Written / Resend `23115:55447`, Error `23115:55473` | "Check Your Inbox". Button Verify Email Address. Wrong Email? / Change it. |
| Allow Notifications | `23115:55499` | Same two actions as the phone frame. |
| You're All Set | `23115:55540` | Same celebration. One checklist line still says "Phone number verified". |

Arrows (`23115:55586`, `23115:55705`, `23115:114452`):

- Login with Email → Register with Email - Create Username
- Create Username - Available → Create Password
- Create Password → Pick Avatar
- Pick Avatar → Verify Email Address
- Verify Email Address → Allow Notifications
- Allow Notifications → All Set
- Register with Email - All Set → Home Page - Tour Guide 1/13

## Side doors on the shared screen

| From | To | Arrow / control | Frames after it |
|---|---|---|---|
| Authentication | Authentication - Need Help `23115:55637` | `23115:114454` | A sheet titled "Need help?" over the entry screen. Two fill buttons. No following journey. |
| Authentication | Profile - Terms & Privacy | `23115:114453` | Leaves this canvas for the profile legal frame. |
| Entry, keyboard closed | Playstation, Xbox, Google | Buttons on `23115:114253` | No following frames in this section. |
| Password and OTP frames | Change / Change it | Button labels | No dedicated return arrow. The label sends the player back to the identifier. |

Need Help reuses the entry composition: same title, welcome bonus, Continue, social row and legal line, with the sheet on top. The field there is State=Default.

## What each ending opens

| Ending | Arrow | Destination |
|---|---|---|
| Login with Phone - Welcome Back | `23115:114449` | Home Page |
| Login with Email - Welcome Back | `23115:114450` | Home Page |
| Register with Phone - All Set | `23115:114451` | Home Page - Tour Guide 1/13 |
| Register with Email - All Set | `23115:114452` | Home Page - Tour Guide 1/13 |

This document does not inventory the thirteen tour frames. The arrow only establishes that a first-run tour starts from All Set, and that Welcome Back opens Home without that arrow.

## File inconsistencies

Three inconsistencies sit inside the file. They are recorded here so the structure is complete. How Flutter should behave is in `02-figma-flutter-gap.md`.

1. Both forgot-password arrows go from the code frame to Welcome Back. Neither login section contains a frame for choosing the replacement password, while the button on the code frame is Reset Password.
2. Register with Email - All Set `23115:55540` includes the visible line "Phone number verified". The phone All Set frame is the one that verifies a phone number. The email path has already shown Verify Email Address.
3. Register with Phone - Create Username - Available `23115:54651` is named Available and its visible status text is "Not available". It does not show the suggestion list that the Not Available frame shows. Register with Email - Create Username - Available `23115:55187` also contains the visible string "Not available", together with "Other available nicknames".

A fourth copy issue sits on the shared screen. Login with Phone `23115:55593` says "We'll text you a one-time code", and the same frame also has an arrow to Enter Your Password. The email helper on `23115:55615` already says the password step happens only if the player registered before.
