# Mission frame repair progress

## گزارش ۰۰۱ — 2026-11-29 — آماده‌سازی Mission Hub

- فریم `23115:58748` و Expand آن `23115:58887` انتخاب شدند. وضعیت **باز، بدون تأیید** است.
- اختلاف **high** در کد فعلی تأیید شد. مدل و Codec ماژول Sponsored quest ندارند و Mock ریشه فقط slider، categories، ready و waiting ارسال می‌کند. تصویر قبلی برای شناخت اختلاف نگه داشته می‌شود و به Build فعلی نسبت داده نمی‌شود.
- ADB در بررسی تازه نتوانست Server را راه‌اندازی کند. ساخت Build پیش از اصلاح و بررسی قرارداد اکشن‌های Sponsored quest در جریان است.
- شواهد [رجیستری](mission-flutter-audit-ledger.json)، [تصویر مرجع](evidence/figma/23115-58748.png)، [Mock فعلی](../../../lib/features/missions/src/data/missions_api.dart)، [Codec فعلی](../../../lib/features/missions/src/data/missions_codec.dart).

## گزارش ۰۰۲ — 2026-11-29 — اصلاح تعداد اسلاید نمونه مرجع

- فریم `23115:58748` همچنان **در حال اصلاح، بدون تأیید تصویری** است. Mock نمونه مرجع اکنون سه اسلاید و نمونه beta پنج اسلاید می‌فرستد. تعداد اسلاید در Renderer از payload خوانده می‌شود.
- اجرای مستقیم Handler پاسخ هر دو نمونه و حفظ ترتیب متفاوت ماژول‌ها را تأیید کرد. انتظار تست HTTP موجود هم به‌روز شد. [نتیجه بررسی](evidence/repair-stage001/slider-probe.log)
- انتخاب قبلی مالک درباره مرجع ظاهری جدید در D-221 ثبت شد. اکشن‌های Start Quest و Why this ad? پیش از سیم‌کشی برای تعیین تکلیف سؤال شدند.
- Build تازه روی فایل قفل Gradle در مسیر خارج از workspace خطای دسترسی داد. Sync فایل‌های Agent نیز روی مسیر فقط‌خواندنی `.agents/rules` متوقف شد. این موانع به‌عنوان نتیجه موفق ثبت نشده‌اند. [Build](evidence/repair-stage001/build-before.log) · [Agent Sync](evidence/repair-stage001/agent-sync.log)

## Report 003 — 2026-11-29 — Sponsored quest contract and actions

- Frame `23115:58748`: in progress; visual acceptance remains pending. Added the server-selected Sponsored quest module, strict decoder, reference fixture and card composition. Start Quest uses the supplied game through the existing launch port; Why this ad uses shared AdExplanationContent and backend copy (D-222).
- The owner confirmed the two +5 T sample rewards (E-138). The renderer accepts an ordered reward list rather than hard-coding their count or currency. The Games compatibility export preserves its API and source identity.
- Direct handler/codec probe passed for expand and beta, variable reward lists, the matching launch target, four rejected invalid payloads and unauthenticated rejection. [Evidence](evidence/repair-stage001/sponsored-contract-probe.log). Architecture check passed. Root analysis reported only the existing unrelated `games_tour.dart:245` warning.
- Flutter tests failed before suite loading with localhost SocketException errno10057, so no test pass is claimed. Original Sponsored glyph download failed DNS resolution; Bell/History behavior is awaiting owner input. Fresh build, image comparison, accessibility and motion acceptance remain open. [Tests](evidence/repair-stage001/sponsored-tests.log) · [Analysis](evidence/repair-stage001/analyze-sponsored.log) · [Architecture](evidence/repair-stage001/architecture-sponsored.log)

## Report 004 — 2026-11-29 — Header source and verification gates

- Root `23115:58748` / Expand `23115:58887` remain in progress, unaccepted. Read-only header context confirms distinct 48x48 History/Notification envelopes; source facts and the pending composition contract are saved. Bell is not implemented.
- D-223 retains Shop History at the owner's explicit request. Bell enables notifications without navigation; whether that means OS permission, backend preference or both is still awaiting the owner. No Mission History route or local notification preference was invented.
- Modified Dart formatting passed (13 files, zero changes); Architecture and token-generator checks passed. Design System/Viewer analysis passed; product analysis retains only the unrelated Games Tour warning. Root and Viewer suites failed before loading; DS was stopped after 40 identical suite-load socket failures. Whole-repo formatter check reports 14 pre-existing paths; generated Agent sync remains blocked by read-only access. [Checks](evidence/repair-stage001/checks.json)
- A fresh ADB attempt still cannot start/connect to its daemon. Direct Gradle with writable local cache also cannot connect to its daemon. No fresh APK, screenshot or Profile motion result exists. Source Sponsored SVG download failed DNS; original Bell artwork is pending. [ADB](evidence/repair-stage001/adb-final.log) · [Build](evidence/repair-stage001/build-local-cache.log) · [Source assets](evidence/repair-stage001/source-assets.json)

## Report 005 — 2026-11-29 — Bell permission wiring and typed header

- Root `23115:58748` / Expand `23115:58887`: added typed MissionAppBar with independent History and Notification envelopes, source identity and existing wallet geometry. D-224 records the owner's OS-permission-only answer. Bell calls the existing shared permission port, coalesces pending taps and changes neither routes nor backend preferences. History remains Shop.
- Added localized Collections Gallery preview and LTR/RTL chrome-cap action/identity/48px measurement tests. Added a product regression for pending-tap coalescing and permission denial retaining the Mission page. Shared explanation Sheet also has a nested-Navigator dismissal regression. No new golden baseline was created.
- Architecture passed; Design System/Viewer analysis passed. Final product analysis has only the existing unrelated Games Tour warning. Modified Dart formatting passed. Fresh targeted tests in all three projects still fail before suite loading on localhost SocketException, so runtime behavior is not certified. [Product analysis](evidence/repair-stage001/analyze-final-product.log) · [DS analysis](evidence/repair-stage001/analyze-final-ds.log) · [Viewer analysis](evidence/repair-stage001/analyze-header-viewer.log)
- Original Sponsored glyph and complete Notification artwork/indicator are still missing. The registry Bell glyph is present but does not establish a match for the complete source artwork. The frame remains unticked; fresh APK/screenshots, Inspector, accessibility and Profile motion evidence are pending the build/ADB/socket blockers. [Root tests](evidence/repair-stage001/header-tests-product.log) · [DS tests](evidence/repair-stage001/header-tests-ds.log) · [Viewer tests](evidence/repair-stage001/header-tests-viewer.log)

## Report 006 — 2026-11-29 — Direct Flutter execution and Sponsored comparison

- Root `23115:58748`, Sponsored section `23115:58764`: direct headless Flutter execution found an unavailable Skin role reference in the new card. Reused the existing generated Cyan badge paints matching the read-only source; card construction now succeeds. Reward amount/unit spacing now uses the source 2px gap and the amount retains LTR direction.
- A direct engine runner with the normal project font configuration executed 79 tests successfully, including all Mission screen tests, non-golden App Bar tests, shared ad explanation, codec and 48 layout combinations (2 brightness x 2 locales x 2 scales x 3 widths x 2 Reduced Motion). Normal CLI localhost harness remains blocked; this is real headless Flutter execution, not Android Profile evidence. [Results](evidence/repair-stage001/direct-matrix-run.log)
- Saved a fresh 402x354 section render with bundled fonts, server reference data and original local Pool/Token media. The raster capture resolves media locally; it does not test HTTP delivery. Side-by-side, RGB Diff and overlay remain visibly different (6.17% pixels before restoring the missing-glyph slot). Main card/panel/CTA boundaries match this section capture. Original Sponsored glyph is absent; retain its source slot while pending instead of shifting the label. [Comparison](evidence/repair-stage001/sponsored-comparison-headless.png)
- A further no-daemon Gradle attempt lost its process handle with no completion result or APK; process inspection found no Java process. No build success is claimed. Full root/Expand, source artwork, Inspector and Android interaction/motion acceptance are still open; no frame tick was added.

## Report 007 — 2026-11-29 — Full Hub capture and category defects

- Captured the actual MissionScreen with the server reference page and shared header/navigation components, using real fonts and local original media. These are headless captures; native status/gesture artwork, live HTTP and Android Profile are not simulated as passing evidence. [Viewport](evidence/repair-stage001/hub-before-category-874.png) · [Expanded capture](evidence/repair-stage001/hub-before-category-2190.png)
- High: the category rail collapses to zero width at zero progress, or to the filled segment under loose Column constraints. A regression test reproduced width0 instead of155 at value0. Force the shared track to occupy its available width. Platform rewards also need bottom alignment with the source summary row. [Before failure](evidence/repair-stage001/category-before.log)
- The source reference fixture progress is 65/155,135/155,86/346,95/155,25/155 for Games/Apps/Platform/QA/Surveys. Correct these mock inputs rather than deriving visual progress from counters or fixing widths in widgets. Restore source reward pill radius, directional4/6px insets and2px amount/unit gap from existing generated facts.
- Ready/Waiting sample counts, the Ready track/completion display, original Sponsored glyph and full Notification artwork/indicator remain different. Expand source is2188.5px (PNG2189); future captures will use2189 and source-aligned54/12 system insets without drawing iOS system chrome. Root/Expand remain unticked.

## Report 008 — 2026-11-29 — Verified rail repair, full Hub matrix and approved contracts

- Root `23115:58748` / Expand `23115:58887`: full-width progress rails, Platform bottom reward alignment, source pill geometry and reference fixture fractions are repaired. The zero-progress regression failed before the fix and passes afterward. New whole-Hub matrix scrolls through every server module in24 theme/locale/scale/width combinations; Sponsored covers48 motion/layout combinations.
- The saved reproducible headless runner compiled the current source and passed119 tests, including existing Mission geometry/screen tests and non-golden App Bar regressions. The count includes two capture cases. It uses the normal product font configuration and original local media; no Android, native OS permission, HTTP or Profile performance pass is claimed. [Run](evidence/repair-stage001/headless-current.log) · [Reproducer](evidence/repair-stage001/run_headless_repair.ps1) · [Provenance](evidence/repair-stage001/HEADLESS.md)
- D-225 records the owner-approved first-visit/account persistence and D-220 motion for all18 Mission tours; implementation remains open. D-226/E-139 retain the exact Ready sample: all three steps green, display label Completed2 of3. The existing server presentation note now carries that label independently of artwork state; codec/renderer regressions and direct handler probe confirm it.
- Fresh source-aligned headless Viewport/Expand comparisons remain different. Sponsored missing-glyph space is preserved; original glyph, complete Bell/indicator, Ready card geometry/artwork, Waiting badge and sample shelf counts are open. Native status/gesture artwork is not drawn and navigation badge data is not injected by this capture host. [Viewport comparison](evidence/repair-stage001/23115-58748-headless-comparison.png) · [Expand comparison](evidence/repair-stage001/23115-58887-headless-comparison.png)
- Figma now requests reauthentication; a new Ready design-context request could not complete. Existing130 reference PNGs and Metadata remain evidence. Fresh APK/ADB/Profile motion and Agent-file regeneration remain blocked. No frame accepted.

## Report 009 — 2026-11-29 — Live Ready geometry before repair

- The owner reconnected Figma. Read-only get_design_context for Ready card `23115:58868` succeeded and is saved. The live source confirms312px card /166px panel, equal flex segments between28px nodes, track row top56px and bottom24px, source10px image radius, registered creator mark and a20px gift CTA glyph.
- The current Mission card reuses Home's fixed50px intermediate segments and150px panel. Pixel scans independently found the source marker centers at approximately62/155/247/340 versus capture62/140/218/340; divider source1573 versus capture1557.
- Repair will select a typed Mission presentation for the existing QuestPanel/QuestProgress, leaving Home's default geometry intact. Source top56 is expressed as22px inset +22px reward row +12px gap above28px nodes; bottom24 remains source24. Enlarge content at2x rather than clipping. [Live source](evidence/repair-stage001/ready-design-context.txt)
- Figma access is read-only. Curl still cannot resolve the Figma asset host; original Claim Reward/Sponsored/Notification SVG downloads remain pending. No visual tick is added.

## Report 010 — 2026-11-29 — Ready geometry recheck and Waiting source

- Ready geometry repair passed123 headless tests. Mission uses equal segments and a166px panel /312px face; explicit LTR/RTL tests confirm Home retains its previous segment geometry. Fresh capture shows the corrected node positions and source panel boundary. Creator mark and source image radius are now being wired from the existing display contracts.
- Reconnected read-only Figma also supplied Waiting context and a fresh402x2189 Expand PNG. The live PNG differs from the prior reference only on its last402-pixel bottom edge row; the product content matches. Source Waiting card is274px with a128px progress panel. The instance code response incorrectly surfaces a166px base panel; retain the actual rendered instance geometry rather than expanding it to the code response's base size.
- Waiting is missing the Cyan Apps tag, creator mark and source100% sample rail. Its source progress panel uses12px vertical inset,24px title row and16px internal gaps. Reuse that composition between Sponsored and Waiting, with backend text/progress and a shared feature-level tag. Missing original glyph slots remain explicitly unaccepted.
- Original Claim Reward SVG download still fails DNS even though the Figma connector is reauthenticated. No original artwork has been replaced with an invented icon. Root and Expand remain open.

## Report 011 — 2026-11-29 — Ready motion, source tags and asset verification

- D-227 records the owner's instruction: Mission fills once, then stays solid green. The Mission presentation neither schedules a repeating stripe controller nor paints static stripes. Tests check no recurring frames after completion and uniform source-green pixels. Home card/track regressions also pass.
- Ready now has source image radius/creator mark, equal node spacing, full-width CTA with original20px gift slot reserved, and backend-selected per-step sign formatting so the last sample reward displays1,000 without a plus. Waiting now renders the Apps tag, creator mark, source progress-panel anatomy and backend100% rail while staying waiting/disabled.
- The reproducer passed130 cases:127 behavior/geometry/layout regressions and3 capture cases. These are not130 accepted frames. [Run](evidence/repair-stage001/headless-current.log)
- A possible existing Shop gift SVG was rendered and compared; its filled/outline shape differs and it was rejected. No replacement asset was used. Original download still fails DNS; the read-only Plugin API export requires approval, unavailable under the current never policy. Connected Figma reads work. [Gift verification](evidence/repair-stage001/gift-verification.json)
- Original Sponsored/Apps/Claim/Notification artwork, reference shelf counts, Tours, Inspector and Android APK/Profile evidence remain open. No frame tick is added.

## Report 012 — 2026-11-29 — Hub Tour source and approved Shop copy

- Compared all six Hub Tour tip contexts and focus bounds with the read-only source. Saved source IDs, target geometry, original wording and pointer bounds in `design/engineering/mission_tours.json`; generated comparison/adaptation facts through the normal token pipeline. This covers six steps of one Tour, not all18 Tours.
- D-228/E-140 record the owner's choice to teach Shop History in step1. EN/FA runtime copy now describes purchases/redemptions, status and receipts; original Quest-history wording remains in evidence. Tip/focus appearance is unchanged by this approved wording override.
- Added stable server-module anchors and active-Tour finite layout support to the Mission Hub. The coordinator, cancellation/persistence, source placement and fresh runtime comparison are the next repair work. Pointer artwork and Android Profile remain open; no frame is accepted.

## Report 013 — 2026-11-29 — Hub Tour runtime and first comparison

- Wired the Hub Tour around the real shell so its scrim covers the Navigator. Extracted the existing D-220 coordinator for reuse; Games API, preference keys and default presentation stay stable. Mission uses a separate per-account/per-tour namespace and the approved Shop copy.
- Six-stop completion, Skip/account isolation, readiness/missing-target preservation, route cancellation, transition locks and Reduced Motion passed direct Flutter cases. All six messages also passed EN/FA, Light/Dark,1x/2x at320/402/700 widths. These are behavior/layout results, not frame acceptance.
- Fresh actual-MissionScreen captures for steps1/2 reproduce source focus/tip positions. Remaining differences include original pointer artwork, source progress-dot paint extending beyond its layout slot, and existing Hub artwork/system chrome. Repair/recheck continues; screenshots remain unticked.
- Existing Games motion tests exposed a450ms floating-point boundary in the old coordinator too, reproduced against read-only HEAD. The test now crosses that boundary by1 microsecond. Raster assertions compare exact8-bit ARGB bytes rather than unequal source floating-point Color objects; no pixel tolerance was introduced.

## Report 014 — 2026-11-29 — Step1 `23115:62222` focus correction

- Before: the65x65 History focus was incorrectly classified as circular. Explicit read-only context `23115:62227` confirms20.5px outer/17.5px grey radii around a12px target. Corrected the generated source packet and typed control shape; no owner behavior choice was invented.
- The approved Shop copy is localized, and the measured focus/tip rectangles match the source. Re-render is required after the radius correction. Original pointer, footer text/button metrics and inherited Hub artwork/system chrome remain different. Step1 stays unticked. [Source](evidence/repair-stage002-tour/23115-62227-focus-context.txt)
