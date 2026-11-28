# Persian Login, Register and Home implementation

## Baseline

The existing English routes and their component contracts are the reference.
The preceding phase reported 490 focused passes. The baseline rerun uses
the existing Auth entry and OTP fixtures and Home fixture at the same viewport
in both locales. No full-screen golden is introduced.
The baseline rerun passed 19 selected cases using the Windows isolate runner.

## Login and passwords

D-209 records the written colloquial Persian rule. Login and password copy
use the existing ARB keys. Login, new-password and confirmation editors use
explicit LTR entry. The password value and the route contracts are preserved.
At 320 px with 2× text, a longer Persian action caused a remembered-account
row overflow. The action is now shorter and account text can wrap. The
password test opens visibility after entering a mixed-character password and
checks the unchanged value and selection. Legal tests tap both links separately
at 320 px and verify the destination and return.

## OTP and registration

D-209 keeps the same OTP shape in both locales. The segmented formatter
already normalizes digits. The six-character formatter now normalizes before
filtering, preserving selection and composing for same-length replacements.
Username copy describes the actual Latin-only rule and the editor is LTR.
The local Router tests cover OTP through username, password, the avatar
sheet, notification deferral, All Set, and Home in both languages. The
password tests cover rejection, Welcome Back and Home, and submitting the
reset form with the local repository in both languages. The six-cell test records the normalized
code at the repository boundary. The Persian username test checks rejection
of Persian letters and the taken-name suggestion at 320 px and 2×.

## Home

Revised local Home interface copy keeps existing layout, fixtures, and routing.
The paired shelf tests exercise direction and forward/back movement for the
three game sections. The multiplayer indicator is checked after a real fling.
The Persian quest regression checks forward/back and both page announcements.
Help and Add Coins still use their existing press-only callbacks.
Visual review found that the leading digit in `9 Kings` moved behind the
Latin word inside the Persian compact card. Game and studio names now use
their first strong character for paragraph direction, with alignment still
following the card. The Persian Home test checks the mixed-script fixture.

## Verification

- Paired PNG capture is opt-in with `CAPTURE_PERSIAN_AUTH_HOME=true`. Captures
  are written under `build/persian-auth-home/` and are review evidence, separate
  from golden baselines. The Login, OTP, password and Home pairs use 402 px
  at 1×. Username, avatar, notifications, All Set and Welcome Back use 320 px
  at 2×. The Home fixture's external artwork is unavailable to the widget
  runner. Its images are blank, so the capture verifies text and geometry
  only. The standalone Home host has no bottom Navigator.
  [Login en](../../build/persian-auth-home/login-en-dark-402-1x.png) ·
  [Login fa](../../build/persian-auth-home/login-fa-dark-402-1x.png) ·
  [Home en](../../build/persian-auth-home/home-en-dark-402-1x.png) ·
  [Home fa](../../build/persian-auth-home/home-fa-dark-402-1x.png)
- The canonical translation rule is updated. The agent-file generator is
  blocked by access denied on `.agents/rules/p2e-l10n-rtl.md`. The three
  derived l10n rule copies still need the standard sync.
- The final focused widget and formatter run passed 359 tests with zero
  failures and zero skips. Two additional Router tests verified the five-tab
  shell and its fixture badges in both locales. The ARB files have 856 matching
  keys. The architecture check still reports existing Auth/startup debug
  dependencies and the shared scroll debug import.
  Scoped analysis reported zero diagnostics in 16 files.
- Full native keyboard/AutoFill, every Home
  Tour stop, and all per-section loading/empty/error and badge-count combinations
  remain unverified. The fixture registration journey starts on OTP, while
  separate Login tests cover entry and stored-identifier handling.
