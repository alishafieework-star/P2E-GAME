# Settings Phase03 — source and component mapping

Date: 2026-12-01
Status: source inventory captured; component reuse remains subject to exact contract checks.
Sources: settings-implementation-prd-v2.md and settings-wireframe-navigation-audit-v2.md, read jointly. Figma file fIJ70UuEUkL93YMFsNeket is read-only.

## Screen ownership and routes — Level 3

- Profile 224267/224346: retain /profile, currently AccountDestinationScreen → AccountProfileBody. PlayerHubScreen is the older HTML screen, not the migrated route.
- Edit 224630/224692/224754: retain /account/edit. Keyboard/Expand are states of one route. D-243 governs entry-preserving return after Save/Cancel/Back.
- Achievements 224817/224886: retain /account/achievements.
- My Games 224956: retain /account/games and current game launch contracts.
- Invite 224992/225306/225620: retain /account/invite; QR is an overlay hosted by Invite, not a separate full page.

All IDs above have prefix 23168. Source context and screenshots are retained in evidence/phase-03/source/. QR225620 initially returned sparse metadata; its Sheet225622 and Groups225875 were read separately and correlated with the full screenshot.

## Shared primitives — Level 1

Existing AppButton, AppTextField, AppSwitch, AppSheet, App Bar, section/progress and icon primitives are reuse candidates. Compare the actual source variants before adoption. No new DS widget or master contract is certified by source capture alone. Required extensions include contract, generated token source, identity/spec, Gallery and DS verification.

The v2 header uses the source Back/notification composition. The legacy Back/help adapter must not silently define its appearance or action. OS status bar, home indicator and native keyboard in reference screenshots are not app artwork.

## Profile sections — Level 2, player_profile

- Avatar Block224352/Avatar224353: ProfileIdentityBlock composes the existing AccountMenuAvatar extended with an explicit source96px/24px Profile usage. Existing character avatars retain their existing renderer. Identity text uses Title-Medium and Muted/Body-Small. Wired to actual Dark Profile; server photo/cache integration remains outstanding.
- Stats Card224368: ProfileStatsCard is wired to actual Dark Profile with server level/points/coins, source padding/radius/dividers and responsive text. It stacks cells when scaled content cannot fit, retaining2x text and whole ordinary amounts. No duplicated local balance authority.
- CTA224386: existing medium tonal button now has an explicit server edit module after stats. Actual-route tests verify its position and Edit destination. Legacy Light retains its existing identity CTA.
- Recently played224387/Games Slider224389: reuse the games public compact-card builder only after geometry/artwork checks; list presence/order/data stay server-driven.
- Play stats224394: feature range controls, Rings224408, legend and highlights224437. Original eight ring/track SVGs must be obtained unchanged. Time/range/highlight values come from the data contract. Recursive motion read returned nodes:[]; inherited/Prototype motion remains unverified.
- Achievements224447/List224456: compose source rows224457/224458, with source icons and server counts/progress.
- Account224459/List224468: source rows224469 My Games,224470 Wallet,224471 Profile privacy,224472 Settings. Profile privacy is disabled under D-245 until Phase06. ProfileSummaryGroup/Row now own these source groups; no Legal substitute. Missing Wallet/privacy originals remain P03-SVG-05.

## Edit sections — Level 2, player_profile

Avatar Block224761 and edit badge224765 compose shared image rendering with feature media orchestration. Name/username/bio use the exact labelled input states; Favourite games224781 uses source chips without inventing extra artwork. Settings rows224807/224808 represent independent leaderboard and discoverability choices. CTA224809 saves through confirmed server outcomes.

ProfileFavouriteGames owns source224781 chip geometry/paint/text without artwork. ProfilePreferenceRow owns224807/224808 and composes AppSwitch with one accessible row action; the original discoverability groups glyph is explicitly unfinished P03-SVG-02. Save uses the original bundled Fill Check and fill-width medium CTA. Dark Edit now uses ProfileDisplayNameField and ProfileUsernameField for source224778/224779. The latter uses a separate Available plate based on server verification for that exact username and reserves the original Number Sign slot (P03-SVG-07). ProfileEditAvatar owns source224761/224765 geometry and receives the same confirmed account-scoped photo as Profile. Its choice callback opens the owner-approved D-247 AppSheet. The feature contracts are in `docs/design-system/contracts/settings_edit_identity_instances.md`.

The lifecycle increment preserves drafts across same-account refresh, replaces drafts at account changes, ignores stale Save completion/error and hides retained Edit content on sign-out. Dark Bio224780 is now ProfileBioField, a source-token Level2 multiline composition with optional label and counter. Existing Light uses its original controls. Native camera, permission and Save verification and full-frame acceptance remain open.

The avatar control opens the shared AppSheet and previews the validated bytes in the existing avatar. Edit owns the pending draft, request state and Save confirmation. The published Profile image still comes from the active account's server data. The app bootstrap binds PE-010. Native photo, camera and permission checks remain open.

## Achievements, My Games and Invite — Level 2, player_profile

Achievement progress224902, Earned list224932 and Locked list224946 use feature rows with typed earned/locked state. Reuse supported badge/progress primitives only when their source contract matches. My Games uses the source list/tabs and existing launch callbacks. Invite composes QR/link/actions, server statistics/rewards/activity and How it works. Sheet225622 contains source QR225629 and Share/Save image actions; actual image export/share capability must be checked before enabling them.

My Games224956 now uses ProfilePageHeading, ProfileGamesList and ProfileGameRow on the actual /account/games route. Source has Installed/Bookmarks sections, not a tab selector. The authenticated development payload supplies librarySections order/presence; variable game entries remain typed server data. Existing package verification/launch contracts determine Open availability, and a missing/unsupported launch kind does not enable it. Loading/error/sign-out does not project retained old library values. ProfileBackBar now replaces the Dark shared legacy header; Bell is disabled under D-245, and original unread marker P03-SVG-04/raster acceptance remain open.

## Verification and blockers

- Every11 representation has source context plus a retained reference screenshot. Focused runtime captures/comparisons now cover the migrated parts/Achievements; full eleven-representation acceptance remains incomplete and accepted frames remain0.
- The asset manifest identifies163 references and62 distinct source names. Direct curl download currently fails DNS. A read-only Figma SVG export attempt required unavailable tool approval; no document mutation was attempted and no assets were fabricated.
- New Light remains deferred under D-231. Existing Light regression remains required.
- D-244 approves Achievements/Invite linear bars only; dedicated Profile ring motion and media-source behavior still need resolution. D-245 keeps Bell and Profile privacy disabled, with privacy activation due in Phase06.


## Verified Achievements/header/summary increment

ProfileSummaryGroup/Row implement Profile224447/224459 with server row order/presence and disabled privacy. ProfileAchievementsList/Row/Reward implement source224902/224932/224946 using AccountAchievementsData; ProfileProgressTrack applies D-244/E-143 actual ratios and approved560ms linear-bar motion. ProfilePageHeading includes Achievements224892. ProfileBackBar implements visible instance224890 for all five Dark families, with real Back and disabled Bell. Source appearance comparison remains EN/Dark only. Contracts: settings_profile_summary_instances.md, settings_achievements_instances.md and settings_back_bar_instance.md under docs/design-system/contracts. Final177-case focused log: evidence/phase-03/achievements-summary-final-regression.log. Original artwork flags03/04/05 and full-frame raster acceptance remain open; Invite composition/QR was still legacy at that increment. No full Phase03 PASS.

## Invite view and QR overlay

Level2 ProfileInviteCard/QR/Groups/Instructions provide the appearance for224992/225306/225620. Reuse ProfilePageHeading, source Back bar, AppButton and shared AppSheet motion. AccountInviteV2Body prepares server values and device callbacks; Gallery storage is app-platform PE-009. D-246 keeps225276 disabled. QR cache shares only the active account response. P03-SVG-06 artwork and P03-QR-01 native checks remain open.

## Recently played and Play stats

ProfileRecentGames owns the source title inset and carousel sizing for224387. The public game card keeps its normal Detailed composition and receives the Profile16px points overlay. ProfilePlayStats owns source filter/legend/highlight presentation for224394. AccountProfilePlayStatsBody selects one typed backend sample and formats the displayed data. The eight original rings/tracks224409–224416 and their dedicated motion remain incomplete. Source context, 402px visual captures and range/route/account regression evidence are retained under evidence/phase-03.
