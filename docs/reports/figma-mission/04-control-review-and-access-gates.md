# Phase 5 — control occurrence review and access gates

Read `00-progress.md`, the phase4 report and current structured ledgers before starting this phase.

## Source control review

`control-source-dispositions.json` records a disposition for each of the 188 lexical control occurrences previously found. It also resolves active dynamic template slots through their callers and adds a supplemental list for helper-generated controls and mount listeners missed by an attribute-only scan.

| Source disposition | Occurrences | Interpretation |
|---|---:|---|
| Active source control, conditional |120|Present in active source/helper; not an execution claim|
| Superseded renderer or unentered helper |42|Old code remains, but the reviewed final renderer does not use it|
| Placeholder feedback |10|Coming-soon feedback instead of a real destination|
| Inline search or cosmetic toggle |5|DOM-local operation; not a new page|
| Selector reference inside handler |2|Not a rendered control occurrence|
| Prototype scenario toggle |3|Exposes a fixture state, not approved user authority|
| Active template slot resolved by callers |6|Targets vary with supplied helper parameters|

This is a source-review accounting table, not 100% runtime coverage. It deliberately does not turn the 188 regex matches into a complete count of rendered controls. A separate supplemental list covers segmented controls, chips, row parameters, checkbox changes, field validation, calendar/rating listeners, shared header actions and sheet gestures.

Full-file reference searches corroborate that old `wmCard`, `wmCard2`, `wmCardIn`, `questIn`, `wCamp` and `qaTest` usages belong to superseded category renderers or the unentered Mission For You helpers. No final category renderer calls them. The final Games renderer instead uses `gBox`/`qBox`/`cBox`; Apps and Surveys supply their own action parameters. Earlier definitions must remain evidence, not extra discovered pages.

## Resolved dynamic templates

- `cBox` actions from final category callers: wmOpen2, wmOpen, waWait, svWait, plInvite; absent action means noninteractive content. No nonempty go caller was found in those final category definitions.
- `cSide` filters: wgFilters, waFilters, qaFilters, svFilters, plFilters. Help is present for Apps, QA and Surveys; Games and Platform omit that argument.
- Final QA card destinations: wQA, wQAFull, wQAJoined. A second open test uses the same fixed wQA detail, which is already recorded as a prototype limitation.
- Final Survey card destinations: wSvQ or wSvIntro. Waiting uses the inner svWait action; Full has no destination.
- Generic history rows choose whQuest or whOpen according to the row's quest field. All non-quest rows still share fixed breakdown content.

## Current access evidence

1. Figma `create_session` retried in this phase: `UNAUTHORIZED`, reauthentication required. Earlier whoami failed for the same reason. This has recurred across at least three consecutive goal turns.
2. Direct read-only browser access was attempted to the actual Mission URL, `https://www.figma.com/design/6j6P4U7CuCpb2veyJfXKoW/?node-id=19007-31414`. The observed page was **Get started for free to view this file**, with Google/email sign-in controls. No frame or canvas was exposed. No sign-in credentials were entered; no Figma edit occurred.
3. Browser navigation to the supplied local HTML was policy-denied because file URLs are unsupported, with an explicit no-workaround instruction. No serving, proxy, raw-browser or alternate-surface workaround was attempted.
4. Owner has been asked to reauthenticate Figma and, separately, provide an accessible web URL for the HTML if one exists. These are pending external access changes, not design approval requests.
5. Searches for the supplied Mission frame IDs in existing docs/design found only this discovery's own inventory. The canonical `design/figma/LATEST` path does not exist in this worktree. Older component/Home/Game snapshots cannot certify current Mission design.

## Why discovery is not complete

The current graph is a source-linked hypothesis suitable for the next comparison pass. It cannot establish that newer Figma has no additional states, that an HTML-only modal has no Figma equivalent, or that browser behavior matches the inferred event graph. Additional static bookkeeping cannot prove those missing facts.

The two next required evidence sources are live Figma and a permitted interactive instance of this HTML. No production code change, broad test run or unrelated module crawl can substitute for them. Resume from this phase after access changes; retain all existing evidence and do not restart extraction.
