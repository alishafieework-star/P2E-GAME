# Phase 4 — Games, Quest and Campaign repair

Read phase6 and D-193–D-201 before editing. Appearance is Figma first; the root/terminal states are not interchangeable.

Games has source36px tabs, distinct For you/All payloads, independent retained scroll controllers and300ms crossfade. Rapid switching cannot attach one controller to multiple fading lists. The reusable filter keeps draft selection until Apply; its choices come from the API. Quest header/panel and game launch are separate targets.

Active Quest19167:22711 uses checklist completion counts, the named-game36px CTA, Steps heading and42px source art in66px rows. Completed19167:23152 is a terminal page with the original52px mark,22/28 title, four-row receipt and separate View Quests/Claim controls. It has no player header or active checklist. View Quests returns to Mission Games; completion never claims automatically.

Campaign19191:23569 reuses the promoted shared EventOfferCard, source160px hero, server rows/panels and receipt. Join is full width, waits for confirmation, shows only Confetti/toast, and crossfades to full-width Continue. Figma composition stays after Join. Continue resolves the actual native Clash of Clans target, rather than launching an unrelated sample. No production game endpoint or installed package is fabricated.

All drill-down push/pop uses the existing shared directional500ms transition. Filter/sheets/dialogs use the shared tokens. Reduced Motion skips spatial effects. Duplicate launch is blocked through stage return; logout/account change invalidates unresolved launches.

Verification includes rapid tabs, claim separation, completed terminal structure, account-change launch guards and the layout matrix. Final captures/timing are in phase10. Suggested See All and Campaign help remain disabled.
