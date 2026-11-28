# Authentication — Figma and Flutter

Comparison of the EN Dark authentication canvas with the Flutter journey, made on 2026-11-28 after the read-only structure pass in `01-figma-structure.md`.

Figma stays as drawn. This document says where Flutter already follows it, where Flutter should change, and where a Figma mistake must not be copied.

The server fork is the product rule: `ResolvePlayerIdentifier` decides. An identifier the server knows opens Enter Your Password. An identifier it does not know opens registration. The player never chooses "login" or "register" on the entry screen.

## What already matches

The shared entry is one screen, `AuthEntryScreen`, not a stack of routes. It covers the Figma states:

- empty field, Continue, social row, legal line
- remembered email or remembered phone, with Change
- focused field while the keyboard is open
- written phone and written email, including the helpers and the buttons Continue With Phone and Continue With Email

Splash, three onboarding pages, the help sheet, Enter Your Password (Remember me, Forgot password, error), Welcome Back and All Set all exist.

On the remote client, `UsersApiClient._rememberIdentifier` maps `exists == true` to `registeredWithPassword` and `exists == false` to `notRegistered`. Continue therefore opens the password screen for a known phone or email, and the registration OTP for an unknown phone. That is the Figma fork.

Unknown-phone order matches the phone register section:

verify → username → create password → avatar → notifications → All Set

`AllSetScreen` sets `homeTourPending`. `WelcomeBackScreen` does not. Home shows the tour only while that flag is set (`HomeTour`). The tour itself is the five-stop HTML tour (wallet, featured, score, quests, navigator), not the thirteen Figma Tour Guide frames. Those thirteen frames were not part of this comparison.

Username availability already follows the server. Continue and the Available badge require `CheckUserName` with `available: true` (D-161). Taken shows only the suggestions in that response. The badge text is Available or Not Available from that result.

All Set already chooses its checklist line from the journey: `authAllSetEmail` ("Email address verified") when the journey has an email, otherwise `authAllSetPhone` ("Phone number verified").

## Flutter should change

### Email registration order — high

Figma, unknown email:

username → create password → avatar → Verify Email Address → notifications → All Set

Flutter, unknown email (`AuthEntryController.submit`):

`requestVerification` → OTP → username → create password → avatar → notifications → All Set

The email player meets the code first. Figma asks for the code after the avatar and before notifications.

The remote source cannot send that code today. `RemoteEmailSignInSource.requestVerification` is unconfigured, with the note that registration `SendCode` takes a mobile number. An unknown email on the real server has no working first step.

Flutter target:

- Keep the Figma email order: username, password, avatar, then the email code, then notifications, then All Set.
- Use the email code frame for that step: title Check Your Inbox, button Verify Email Address, line Wrong Email?.
- Leave the phone order unchanged: the code stays first.
- Do not send an unknown email into the phone OTP screen while `SendCode` accepts only a mobile number. The email step needs a real email challenge before it can be the fourth registration step. Until that contract exists, the gap is both order and capability.

D-139 described one registration order for both channels, taken from the HTML prototype: verify, then username, password, avatar, notifications, All Set. The current Figma file splits the order by channel. This document follows that file.

### One OTP screen wears the phone-registration frame — high

`AuthOtpScreen` uses one set of strings for almost every code step.

| | Figma | Flutter now |
|---|---|---|
| Phone registration and phone reset title | Check Your Messages | Check Your Inbox (`authOtpTitle`) for every step |
| Phone registration button | Verify Phone Number | Verify Phone Number (`authOtpVerify`) |
| Phone reset button | Reset Password | Verify Phone Number, because the reset flag is only `EmailResetFlowResult` |
| Email registration button | Verify Email Address | Verify Phone Number |
| Email registration change line | Wrong Email? | Wrong Phone? (`authOtpWrongPhone`) |
| Email reset | Check Your Inbox, Reset Password, Wrong Email? | Matches (`authResetAction`, `authResetWrongEmail`) |

Phone reset is `PhoneResetFlowResult`. The screen treats only `EmailResetFlowResult` as a reset, so a phone reset shows the registration button and the inbox title.

Flutter target: pick the title, the primary button and the change line from the step.

| Step | Title | Button | Change line |
|---|---|---|---|
| Phone registration | Check Your Messages | Verify Phone Number | Wrong Phone? |
| Phone reset | Check Your Messages | Reset Password | Wrong Phone? |
| Email registration | Check Your Inbox | Verify Email Address | Wrong Email? |
| Email reset | Check Your Inbox | Reset Password | Wrong Email? |

The subtitle "Enter the code we sent to …" can stay. Phone destinations stay the number the player typed. Email destinations stay the shortened address (`compactEmail` already does this for email reset).

Field errors should use the Figma sentences:

- password: "That password doesn’t match." Flutter currently uses `authPasswordInvalid`: "That password is not correct. Please try again."
- code: "That Code doesn’t match." Flutter currently uses `authOtpInvalid`: "That code is not correct. Please try again."

### Phone entry helper promises a text before the server answers — medium

Login with Phone `23115:55593` says "We'll text you a one-time code". The same frame has an arrow to Enter Your Password. Flutter copies that helper onto every recognized phone (`authPhoneHelper`), including a known phone whose next screen is the password screen.

The email helper is already conditional: "You'll enter your password next if you register before."

Flutter target: after the field is a valid phone number, the helper stays neutral until `ResolvePlayerIdentifier` returns. A known phone opens the password screen and is not described as an SMS step. An unknown phone opens Verify Phone Number, and that screen is where the text-message copy belongs.

## Figma bugs, and the Flutter behavior to keep

These are mistakes in the file. Flutter is already on the right side of the first two. The third is a missing frame, and Flutter should keep the screen the button asks for.

### Reset has no new-password frame

Both arrows go from the forgot-password code to Welcome Back:

- Login with Phone - Forgot Password → Login with Phone - Welcome Back
- Login with Email - Forgot Password → Login with Email - Welcome Back

The button on those code frames is Reset Password. The register sections are the only place that draws Set a New Password.

Flutter already inserts Set a New Password. `AuthOtpController` turns `EmailResetFlowResult` and `PhoneResetFlowResult` into `EmailNewPasswordResult` / `PhoneNewPasswordResult`, and `AuthCreatePasswordScreen` then opens Welcome Back. D-075 is the decision that put that screen on both the reset path and the new-account path.

Flutter target: keep Set a New Password between a successful reset code and Welcome Back. Do not delete it to match the arrow. The arrow skips a step the button names.

The separate server gap remains: D-152 and D-154 leave reset `notConfigured` on the remote client. Forgot password cannot finish against the current Users service until that endpoint exists. That is a capability gap, not a reason to drop the screen.

### Email All Set says the phone was verified

Register with Email - All Set `23115:55540` contains the visible line "Phone number verified". The phone All Set frame `23115:54922` is the frame that should say that. The email path's verification step is Verify Email Address.

Flutter target: keep the current split in `AllSetScreen`. An email journey shows "Email address verified". A phone journey shows "Phone number verified". Do not copy the email frame's checklist line.

### Available username frame says Not available

Register with Phone - Create Username - Available `23115:54651` is the success state in the arrow (Available → Create Password). The visible status text collected from that frame is "Not available". It does not list the ideas that the Not Available frame lists.

Register with Email - Create Username - Available `23115:55187` also contains the visible string "Not available", and it additionally shows "Other available nicknames" with ardeshir_79, ardeshir_1080 and ardeshir_rash. The Not Available frames use the title-case label "Not Available" plus "Need ideas?".

Flutter target: keep the D-161 badge. `available: true` shows Available and enables Continue. `available: false` shows Not Available and the server suggestions only. Do not render "Not available" on a name the server accepted. Do not invent suggestions when the name is free.

## Differences that stay, because the server contract says so

These disagree with the sample copy in Figma. Changing Flutter back to the Figma sentence would disagree with Users.

| | Figma sample | Flutter | Why it stays |
|---|---|---|---|
| Username length | "3–16 letters or numbers" and "Too short. Use 3–16 characters." | 5–20 after trim, `[A-Za-z][A-Za-z0-9]{4,19}` (`authUsernameRule`, `authUsernameShort`) | D-161. Users accepts 5–20. |
| Password length | "8+ characters" on the strength card | "11–128 characters" (`PasswordRules.longEnough`) | D-152. The other three rules stay: a number, both cases, a symbol. |
| Password strength labels | Weak, Good, Strong across three frames | Weak, Fair, Good, Strong | The extra Fair level is the HTML meter (empty 0, any input at least Weak). Worth a later visual pass. It is not the order bug above. |

## Code path the canvas does not draw

`PhoneAccountStatus` has a third value, `registered`, meaning the phone exists and has no password yet. `AuthEntryController` then sends an OTP and, after a successful code, opens Welcome Back.

The development fake uses that status for numbers that are not a known password account and do not end in 2222 (`otp_api.dart`). The remote resolver never returns it: every `exists == true` becomes `registeredWithPassword`.

Figma draws two phone outcomes only: password, or registration starting at Verify Phone Number. There is no "known phone, sign in with a code" frame in this canvas. `canUseOtp` is read by the client and is not a third entry destination.

Flutter target for the remote app: keep the two Figma outcomes. A known phone opens Enter Your Password. An unknown phone opens registration. The fake-only `registered` OTP login is a development branch, not a Figma frame to add.

## Social and legal

Playstation, Xbox and Google are buttons on the empty Authentication frame. The section has no frames after them. Flutter calls `socialRequested` and surfaces `social_unavailable`. That matches a control with no designed destination.

Terms and Privacy in Figma arrow to Profile - Terms & Privacy. Flutter opens the in-app legal reader (D-141). The destination screen differs. The entry control exists. This comparison does not treat the legal reader as an authentication-order bug.

## Target journey, after the Flutter fixes

```mermaid
flowchart TD
  entry[Authentication]
  resolve{ResolvePlayerIdentifier}
  phonePass[Phone password]
  emailPass[Email password]
  resetCode[Reset code]
  newPass[Set a New Password]
  welcome[Welcome Back]
  home[Home]
  phoneVerify[Verify Phone Number]
  phoneName[Phone username]
  phoneCreate[Phone new password]
  phoneAvatar[Phone avatar]
  phoneAlerts[Phone notifications]
  phoneDone[Phone All Set]
  emailName[Email username]
  emailCreate[Email new password]
  emailAvatar[Email avatar]
  emailVerify[Verify Email Address]
  emailAlerts[Email notifications]
  emailDone[Email All Set]
  tour[Home tour]
  entry --> resolve
  resolve -->|phone exists| phonePass
  resolve -->|email exists| emailPass
  phonePass --> welcome
  emailPass --> welcome
  phonePass --> resetCode
  emailPass --> resetCode
  resetCode --> newPass --> welcome --> home
  resolve -->|phone unknown| phoneVerify
  phoneVerify --> phoneName --> phoneCreate --> phoneAvatar --> phoneAlerts --> phoneDone --> tour
  resolve -->|email unknown| emailName
  emailName --> emailCreate --> emailAvatar --> emailVerify --> emailAlerts --> emailDone --> tour
```

Phone registration verifies the number first and does not show Verify Email Address. Email registration verifies the address after the avatar. Both All Set endings open the Home tour. Welcome Back opens Home.

Set a New Password on the reset path is the screen Figma omitted. It stays.
