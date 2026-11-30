# Phase01 live foundation recheck

Date:2026-11-29. All Figma access was read-only. Sources and text context are retained in `figma-foundation-recheck.json`; the direct standard-row screenshot is `23168-224146.png`.

## Verified source continuity

The current standard-row PNG SHA256 is `6EAD01A77A9FCCB9298102E7C93CCEB3670D075E8CC54472B5ED651E53C690FC`, exactly equal to the earlier retained source. Live design context still specifies Outfit Medium500,16/20, tracking-4%, English/Variant/Body-Large; inline18/block16 padding, gap14, icon24. This confirms source continuity, not acceptance of the recorded runtime raster difference.

## Reuse checks

- **Standard row:** scoped generated metrics/text agree with the live instance. All six row regressions now pass in `../../local-settings-verified.log`, including keyboard/disabled semantics and actual X/Y press scale. Eight fresh PNG/JSON cases are retained in `../../local-verified-runtime/`. Original local Person artwork is retained; latest source SVG byte equivalence is still unverified. The specific low raster residual is accepted by owner D-236, this pair only.
- **Badge:** live224148 uses Large Badge geometry22 high, padding8/4, radius6, Outfit60012/14 tracking-4%. Existing large tonal BadgeSpec18437:2282 has those dimensions/type, but its paints are Surface Container/Base and On Surface/Emphasis. The new instance instead uses Palette/Primary Container (rgba0,166,244,0.1) and Palette/Primary (#00a6f4). Reuse of unmodified AppBadge is therefore NOT compatible. Matching a color's numeric value to an unrelated semantic role does not authorize remapping. A scoped source contract/presentation is required before its integration; no global badge was restyled.
- **Sheet host:** source Switch Account224175 has top radius24, Overlay/Scrim80 and source-specific handle/header/content/CTA spacing. Existing AppSheet strong scrim uses0.8 and retains approved motion, while its current surface top radius is28. Its standard padding/handle cannot be claimed source-equivalent. The existing routeTransition motion remains reusable; source-specific surface composition/handle artwork still requires implementation and comparison. No global host change was made.
- **Avatar:** Account Card48/letter22 coincides with PlayerAvatar.medium dimensions. Its source text is22/28 with tracking-4%; the existing renderer forces height1/tracking0, so dimension equality is not typography acceptance. Switch Account's40/letter18 also has no exact existing PlayerAvatar size (small38, medium48). Do not reuse a merely nearby size or certify the old avatar as v2.
- **Sheet buttons:** source Close has46 height,12 radius, Outfit60016/20 tracking-4%; source paints are Surface Container/High and On Surface/Emphasis. Existing Medium Fill geometry is a candidate, but exact variant/paint/source bindings and native scaled/disabled behavior must be checked before acceptance. Sign Out's Exit uses the source destructive paint, which must not be guessed from the old accent appearance.

## Tool limitations

The reauthenticated connector returned successful read-only design context, source screenshots and asset URLs. A direct SVG download failed DNS resolution. A targeted read-only Plugin API export was rejected by automatic tool review: approval policy is never. No document mutation, repeated rejected call or security change was attempted. Neither limitation is a visual PASS. There is no need to reconnect Figma again for ordinary context/screenshot reads.

## Remaining gate

The owner copied the public test cache, offline resolution completed with original enforced lockfiles, and actual local execution now passes the11 Settings regressions,8 captures,4 font probes,619 DS tests and38 Viewer tests. All three analyzers pass. The source-specific badge/avatar/sheet compositions remain integration obligations before their use in Phase02; the old visuals are not source-compatible by assumption. Final ordinary verification173448988Z now passes whole-root1313, analysis, format/architecture and generated sync. D-235 resolves required Phase02 actions/deferrals and D-236 accepts the identified low row residual. Phase01 is PASS after joint evidence review with full run172348351Z. See `../../../../settings-phase-01-report.md` for current results. No final source representation or route is marked accepted.
