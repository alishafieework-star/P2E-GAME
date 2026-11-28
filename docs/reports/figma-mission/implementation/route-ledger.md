# Mission route ledger

Status: **routes and scoped states implemented; repair verification in phase10, visual acceptance open**. Paths are locked by D-196 so the next phase does not invent a second map.

Drill-down routes for Ready, Waiting, the five categories and Campaign now exist and cover the shell. Their appearance is not accepted. Sheets and modals are not routes.

| Path | Kind | Back / dismiss | Preserves |
|---|---|---|---|
| `/missions` | tab root | tab change uses the existing branch motion | tab state |
| `/missions/ready` | page | pop to Mission | list scroll |
| `/missions/waiting` | page | pop to Mission | list scroll |
| `/missions/games` | page, tabs `forYou` and `all` | pop to Mission | each tab's scroll |
| `/missions/apps` | page | pop to Mission | list scroll |
| `/missions/apps/:id` | page; downloading and the other app conditions are states | pop to Apps | detail state |
| `/missions/qa` | page | pop to Mission | list scroll |
| `/missions/qa/:id` | page; `open` and `full` are states | pop to QA | scroll |
| `/missions/surveys` | page | pop to Mission | list scroll |
| `/missions/surveys/:attemptId` | page; question index, leave modal, completed and screened-out are states | pop to Surveys only from a terminal disabled control's parent, not by inventing Done's destination | answers and question index |
| `/missions/platform` | page | pop to Mission | scroll and filter |
| `/campaign/:id` | shared root page | pop to the real origin | origin tab, filter and scroll |
| `/quest/:id` | existing root page; `active` and `completed` are states. Play calls the launch port. Claim is a separate control | pop to the real origin. View Quests goes to `/missions/games` | origin context |
| `/profile` | shared root page, HTML You | pop to the real origin | origin context; account-scoped review |
| Partner web stage | platform page, resolved URL | shared slide/pop | origin context; no game HUD/bridge |
| `/shop/history` | existing page | pop to the real origin | origin context |

| Overlay | Opens from | Dismiss |
|---|---|---|
| Mission detail sheet | a Mission card | Close, or Claim when the server confirms |
| Waiting detail sheet | a waiting card | Got it |
| Game, Apps and Platform filter sheet | the filter control on that page | Apply commits the draft. Dismiss without Apply keeps the last applied selection. Clear resets the draft only |
| Profile Playtime sheet | the approved Profile rank row | shared sheet dismiss; original rank data |
| Invite sheet | the approved Platform action | Close. Share stays disabled |
| Claim-error modal | a failed claim | Close keeps the origin. Try Again retries the same request id after the status lookup |
| Survey leave modal | an attempt to leave the question | Keep Answering returns to that question. Leave stays disabled |

A deep link with only an id loads that id. If the load fails, the fallback is the parent in the table above, not a new placeholder page. Repeating one CTA must not push twice or start two mutations.

Game launch and app launch are ports wired in `lib/app`. The Mission widget does not import the game or shop implementation.
