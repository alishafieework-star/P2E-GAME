# Visual comparison with the FA Figma frames (first pass)

Date: 2026-12-15. Read-only Figma (owner's draft copy, same node ids as Master). Method: app screenshot at 402×874, Dark,
Persian, next to `get_screenshot` of the FA frame (left = Figma, right = app). Evidence: `docs/RTL/visual/`.
Tests render without images from the network and without the iOS status bar and keyboard, so the checks cover text,
alignment, order, spacing and icons, not photography.

## Coverage

| Screen | Figma frame | Compared | Result |
|---|---|---|---|
| Login entry | `21061:2445` | yes | two Persian bugs fixed, small spacing differences left |
| Password | `21061:3615` | yes | differences left (below) |
| OTP, Username, Welcome Back, Create password | `21061:3781`, `3882`, `3655`, `3950` | Figma rendered, side-by-side not reviewed | open |
| Avatar | `21061:4058` | yes | `@username` fixed, spacing differences left |
| Notifications | `21061:4109` | yes | layout differences left |
| All Set | `21061:4160` | yes | layout differences left |
| Home | `21036:3` | top part, App Bar and stories | structure matches; the rest uses English fixture data |
| Home tour, Story, Reel, Why This Ad, Streak Details | `21061:5124…6674` | no | open |

So 6 of the 69 frames were compared in this pass. The rest are still open.

## Fixed because of this comparison

1. **Plus sign in point pills.** The welcome-bonus pill and Price Tag forced the number left to right, which put the plus
   on the left (`+۳٬۵۰۰`). Figma and the RTL rules page show it on the right (`۳٬۵۰۰+`). The forced direction was removed
   (`reward_pill.dart`, `price_tag.dart`).
2. **Order of the two legal links.** Flutter lays inline widgets left to right inside an RTL paragraph, together with the
   words between them, so the privacy link came first. The run between the first and last link is reversed in RTL
   (`LinkText`), so the text reads «شرایط استفاده و سیاست حریم خصوصی» as in Figma. Focus order keeps the logical order.
   Any other RTL text that mixes several inline widgets has the same issue.
3. **`@username` on Avatar** showed the `@` on the wrong side. It is one left-to-right unit (`@ardeshir_r`).

## Fixed in the second pass (English differences, owner: "بله تفاوت‌های انگلیسی رو هم اصلاح کن")

- Journey pages (Notifications, All Set, Welcome Back) start below the status bar, use a 16px CTA inset, 24/16 row padding,
  outline row icons, emerald verified tiles, a 52px reward tile, a small blue Not Now, a white check on the verified badge and
  no static pulse rings under Reduced Motion.
- Avatar and Username forms start 16px below the header, 16px CTA inset, outline edit-square badge.
- Create password: strength bar above its label, 8px between fields, 16px insets (also OTP and Password pages).
- English SMS code page title is "Check Your Messages"; the email title stays "Check Your Inbox" (own key).
- Remember me: the owner decided not to build it and to remove it from Figma.

## Third pass: Home tour and Streak Details

- Home tour tip follows the Figma Tour-Tip: 370px wide, 12px padding, 16px radius, step dots and buttons in one row
  (`docs/RTL/visual/sbs-tour-fa.png`). The Persian copy also fits on one row now.
- Daily Streak details sheet is rebuilt as in Figma: seven day tiles in rows of four and three, a check or a coin, a blue
  frame on today and a gold frame on the last day, tonal Got it button (`visual/sbs-streak-sheet-en.png`). New key
  `homeStreakDayNumber` ("Day {number}" / «روز {number}»).
- Why This Ad is rebuilt as in Figma: a title, one card with a row per server reason (icons by row index), tonal Got it
  (`visual/sbs-why-this-ad-en.png`). The megaphone and lock icons are not in the registry; nearest glyphs stand in (E-171).
- Story and Event Reel viewers already have Figma chrome tests (`home_viewer_test.dart`); their photos do not load in tests, so
  they were not compared by image. The email variants reuse the same screens as the phone variants.

## Home (English)

The Home frames were compared at the top: App Bar, stories, App Bar balances and Discover games match in structure. The event
slider and its spacing differ from Figma by design (D-453: image-only slides, pagination directly under the slider). The
sections below use fixture data that has no images in tests, so the card art cannot be compared there. Home layout was not
changed.

## Differences still open

Persian-specific:
- Welcome-bonus pill is about 10px narrower than Figma. The FA frame keeps the English label width (99px) inside the pill,
  which looks like a Figma artefact (E-169); not copied.
- The Back app bar has a Help `?` at the start in the app; the FA frames show only the back arrow (E-170).

General (also in English, from the HTML journey, not caused by Persian):
- Avatar: Figma shows letter avatars while the app uses character avatars (D-496).
- Notifications: the third row icon (money stack) is not in the icon registry, so a poker chip stays; "Not Now" is a 36px
  small button, Figma's text button is 18px high.
- Welcome Back: the subtitle wraps at 354px, Figma wraps earlier.

## Next

Compare the remaining 63 frames the same way, in this order: OTP and Username, Create password and Welcome Back, then the
email variants, then Home sections with a Persian fixture, then the tour and overlays. Apply the Master FA component values
(Badge and field heights) once the component pages are read.
