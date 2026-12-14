# Text ownership of the Login, Register and Home contracts (D-498)

Kinds: **A** server-authored, shown as sent. **B** optional server label, server value when present and non-empty, otherwise
the named ARB default in the user's language. **C** fixed interface copy, ARB only.

## Home (`apps/player/home-layout/Get` and section reads, `lib/features/home/src/data/remote/home_codec.dart`)

| Field (codec line) | Kind | ARB default (B) / note |
|---|---|---|
| Section `title` (62) | B | by source: `homeStoriesTitle`, `homeEventsTitle`, `homeReelsTitle`, `homeStreakTitle`, `homeSectionQuests`, `homeSectionRecommended` (already in `server_home_body.dart:370-382`) |
| Section "view all" action label | C | `homeViewAll` / `homeWhyThisAd`; the server sends only the action |
| Info sheet `title`, item `text` (83, 86) | A | |
| Info item `icon` (89) | — | not text |
| Story circle `name` (129) | A | |
| Story item `title`, `text` (157-158) | A | absent stays `null` (no empty label rendered) |
| Banner `title` (194) | A | |
| Reel `caption`, `title` (game), `studioName` (226-228) | A | |
| Reel `button` (235) | B | `homePlayNow`. Today `''` makes an empty CTA (G14). |
| Streak `title` (252) | B | `homeStreakTitle` |
| Streak `line`, `restartedText`, day `line` (253-254, 262) | A | absent stays `null` |
| Quest `title` (305) | B | `homeSectionQuests` (already applied in presentation) |
| Quest `gameTitle` (306), game `title`, `studioName`, `categoryTitle` (333-341) | A | |
| Badges: Ad, Sponsored, Live, ratings, units, CTA "Play now", streak buttons, quest states | C | existing `home*` keys |

## Auth (`docs/reports/Backend/auth/02-api-contract.md`)

| Field | Kind | Note |
|---|---|---|
| Error responses | C | mapped from error codes to ARB; server message text is not shown |
| Username suggestions | A | Latin by contract (`^[a-z][a-z0-9]{2,15}$`), shown in Outfit as Figma does |
| Masked destination (phone or email) | A | shown LTR; phone mask keeps the LRM rule |
| Welcome bonus amount | A (number) | formatted by the client (`formatWelcomeBonus`) |
| Every other auth text | C | ARB |

## Changes this needs (P1 step 4)

- Codec keeps omitted A and B fields as `null` (no `?? ''`) for: story `title`/`text`, reel `caption`/`button`, streak
  `title`/`line`, day `line`.
- Presentation applies the B default: reel button → `homePlayNow`; streak title → `homeStreakTitle`.
