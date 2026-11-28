# Mission discovery discrepancies and access gaps

These are findings about the supplied HTML and tool evidence. They are not assertions that Figma has the same problem. Figma is the newer design authority. Live matching is pending.

| ID | Severity | Finding and evidence | Effect / disposition |
|---|---|---|---|
| M-001 | High | Figma create_session and whoami return UNAUTHORIZED / reauthentication required | Live frame discovery and appearance matching blocked. Owner notified. Supplied IDs remain hypotheses. |
| M-002 | High | Browser local `file://` navigation rejected by URL security policy; no page loaded | Interactive verification blocked. No workaround attempted. Await an allowed accessible source; static analysis continues. |
| M-003 | Medium | QA, Surveys and Platform filters delegate to App filters (8273,8360,8413) | Wrong category filter content is prototype reuse, not evidence for final category-specific designs. |
| M-004 | Medium | App filter chip handlers only toggle CSS; Clear/Show only dismiss (8221–8223) | No persisted functional filtering. Same limitation affects delegated filters. |
| M-005 | Medium | History waiting strip resets category and toasts; no status predicate (8445) | Do not claim pending-only list works. |
| M-006 | Medium | All non-quest history rows open a fixed Grabby Crab breakdown (8447–8451) | Cannot infer distinct receipt destinations from this implementation. |
| M-007 | Medium | History filter status/reward/date controls mainly toggle CSS; Show closes. Its game picker writes WS.gGame, not a history filter (8452–8464,8196) | Cross-context picker contamination and absent actual history filtering. |
| M-008 | Medium | Survey claims eight questions but SVQ has three; displayed positions jump; several different survey cards open a fixed Gaming habits intro (8364–8385,8548–8550) | Treat content/count as abbreviated fixture; map semantic survey states against Figma. |
| M-009 | Medium | Partner checkout QA card opens hard-coded Grabby Crab `wQA` (8535,8276) | Shared route is established; product-specific detail is not. |
| M-010 | Medium | App confirmation Retry only closes/toasts (8247); attachment only changes markup (8313); Notify only changes button/toasts (8272) | No actual retry, upload or permission operation can be inferred. |
| M-011 | Medium | Generic Games/Shop/Mission exits clear navigation history (5830,6084) | Desired return to originating Mission view requires explicit final behavior; do not certify prototype Back as preserving context. |
| M-012 | Medium | render clears overlays directly (4586); opening a picker replaces parent overlay (4734,7986) | Sudden disappearance is a prototype behavior; compare with approved smooth product motion rather than copying blindly. |
| M-013 | Low | wmAny renders WGX missions but wmClaim only resolves WM (8160,8065) | Current seeded WGX missions are non-ready. Hypothetical future ready WGX path would fail lookup; not a confirmed currently reachable failure. |
| M-014 | Medium | For You Mission helpers remain in source although wrapper says For You removed15Nov (8048–8051) | Source presence is insufficient proof of reachability. Do not count helper-only screens. |
| M-015 | Medium | Quality review uses WS.svFlagNext but no assignment was found by full-file search (8385) | State renderer exists; normal user reachability is unproven. Scenario injection must be labelled if used. |
| M-016 | Medium | QA pause/limit and app-update toggles expose demo-state switches (8295,8346,8238) | Useful for inspecting scenarios, not proof that users should control server decisions. |

Unresolved visual cases will only be labelled HTML-only after a documented live Figma search. Current missing matches are access gaps, not proof that designs do not exist.
