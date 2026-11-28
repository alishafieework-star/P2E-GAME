# Repair baseline — 2026-11-21

Read status, manifest, prior phase reports and canonical rules before repair. The owner explicitly approved correcting/completing existing implementation, preserving the deferred scope.

## Verified current defects

- Existing screens/routes/mock/components are present; status.md's not-started screen entries are stale.
- Mission root renders sliders vertically instead of a manually paged carousel.
- Mission category rewards incorrectly use the badge count; categories lack their source glyph/summary and wide Platform presentation.
- Mission headers use text Back/History controls instead of the source App Bar.
- The application launch adapter silently ignores app/web/native launches.
- HttpMissionsRepository shares a page request ticket across unrelated placements, allowing concurrent reads to invalidate one another.
- Claim flows are duplicated and some swallow failures; the root claim error uses Back text in its Close slot.
- App/Games/Quest/Campaign/QA/Survey/Platform bodies require substantial visual completion. Existing widget tests are behavior evidence, not visual approval.

All Figma reads remain read-only. Existing source geometry was re-read for root cards: outer inset16, category padding12/gap12/radius16, category width179 with12 gap, wide Platform370, root banner370x180, task outer radius20. Source frame19007:31414.

No original worktree changes were reverted. Required tests and live validation will be recorded with actual results. An initial sandboxed Flutter invocation returned no output and was stopped; it is not a passing baseline.
