# Settings Phase03 — accepted implementation plan

Date: 2026-12-01
Status: owner accepted and explicitly requested implementation.
Canonical implementation sources: settings-implementation-prd-v2.md and settings-wireframe-navigation-audit-v2.md, consulted together at every step. Read Phase02 report and closeout before proceeding. Figma is read-only and alone owns new appearance.

## Confirmed navigation — D-243

Successful Save returns to the actual Edit entry. Cancel and Back discard unsaved changes and return to that entry, including Profile and Manage account. No discard-confirmation modal is added. Remaining source-silent media or dedicated chart behavior is resolved with the owner before the affected implementation.

# Accepted implementation order

At the start of every step, consult both the PRD and navigation audit, the preceding phase report and current decisions. Verify each changed family before building the next dependent family. Run the full project checks once at Phase03 closeout; repeat only checks affected by later fixes.

## 1. Confirm source, actual routes and reusable components

Read all 11 Figma representations and required assets through read-only tools. Record source revision, layout measurements, component/slot mapping and active-arrow ownership. Inspect the actual /profile route, which renders AccountProfileBody through AccountDestinationScreen; PlayerHubScreen is a legacy HTML screen and is not the v2 migration target. Inventory callers for /profile, /account/edit, achievements, games and invite before replacing them.

Reuse compatible DS contracts and existing AccountSubpageBar/AppSheet components. Keep single-owner sections in player_profile widgets; promote components only with demonstrated reuse. Any DS extension includes its contract, tokens, ElementIdentity/spec, Gallery case and relevant checks.

Done: all 11 representations have source evidence and component owners; each current route has retain/replace/alias/retire disposition. Missing Figma access blocks visual acceptance and source-dependent implementation, not unrelated planning.

## 2. Deliver Profile as the first complete family

Extend the existing authenticated development data contracts narrowly for the source slots, then compose the two Profile representations from presentational widgets. Server data owns names, photos, statistics, achievements and game content; do not embed sample business data in widgets. Support account-scoped image delivery/cache and retain the existing isolation guards.

Wire Profile's Edit, Achievements and My Games destinations. Inventory Settings, Profile Privacy and Wallet targets; preserve real existing destinations and their callers without silently implementing later phases or inventing a deferral. An unavailable target needs an owner decision.

Done: actual /profile renders the new source appearance at viewport and full-scroll positions; loading/error/offline behavior follows existing approved contracts or receives approval before implementation. Verify caller navigation and delayed responses after account changes.

## 3. Deliver Edit Profile and the complete avatar path

Implement the three Edit representations, keyboard/focus/scroll behavior and a form draft independent from asynchronous profile refresh. Keep username discoverability independent from online status. Save uses authenticated server confirmation; the proposed failure rule preserves the draft with a retry. Successful Save and Cancel return to the actual entry page, as approved by the owner.

Extend the existing selected-image port with a platform camera capability and selective permission handling under P-02. PlayerAvatar currently lacks server-photo rendering, so add the required rendering/cache capability rather than treating the existing initials/character renderer as sufficient. Uploads and responses remain account-scoped. Cancel/denial preserves the current image. Resolve missing source-specific media choices before building their UI.

Done: test both Profile and Manage-account entry, successful/failed validation and saves, late profile refresh, selection cancellation, denied permission, upload progress and account switch/logout during upload. Exercise real camera/permission behavior on available iOS/Android targets; mocks do not certify native behavior.

## 4. Deliver Achievements and My Games

Implement Achievements viewport/full scroll and My Games from source artwork and typed server lists. Retain existing game-launch contracts. Handle variable list lengths and already-approved loading/empty/error/offline states.

Inspect chart/progress content before animation. Use the approved shared page/AppSheet motion; obtain a measured or owner-approved contract for any dedicated chart animation.

Done: compare all three representations against source, test empty/short/long lists, real route callers and launch behavior, text growth and interrupted/repeated navigation.

## 5. Deliver Invite Friends and QR overlay

Implement Invite viewport/full scroll and the QR overlay. Fetch code, share link, progress/activity and QR through the authenticated data contract; cache permitted media per account. Reuse existing copy/share capabilities and enable actions only when their required data is available.

Preserve the Invite host and scroll while showing/dismissing QR. Match original QR dimensions and quiet area; do not embed a fabricated QR in the widget. Resolve any source-silent dismissal/share feedback before implementing it.

Done: compare three representations, test changing server payloads, absent code/link/QR, copy/share availability, account cache isolation and overlay dismissal/restoration.

## 6. Close Phase03 with consolidated evidence

Maintain a source/runtime comparison for every one of the 11 representations, including 402px source width at 1.0 text scale, full-scroll content and keyboard state. Verify English/Persian RTL, Compact 1x/2x text, approved adaptive layouts, existing Light regression and Reduced Motion.

Run format, root/DS/Viewer analyze and tests, architecture checks and agent-sync checks. Do not update product golden baselines without authorization. Record separate visual, functional, motion, automated and native outcomes, with actual commands/evidence and unresolved failures.

Update D:/projects/My-Game/docs/reports/setting/settings-phase-03-report.md and the component/frame/flow coverage records. PASS requires the phase's required evidence; an unavailable gate remains unverified. D-242's Phase02 exception does not grant a Phase03 exception or waive final integration requirements. Phase04 starts only after the applicable gate is satisfied.

## Plan persistence

The owner accepted the six-step plan in chat and requested implementation. The companion Page retained its draft because Page editing was rejected by the tool permission policy. This local implementation record preserves the accepted sequence and subsequent navigation decisions; it does not supersede the PRD or original audit.

