// Generates reports 00–14 and components/FAM-xx.md from data/component-master-registry.json (single source).
// Usage: node reports.js
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const R = require(path.join(M, 'data/component-master-registry.json'));
const A = require(path.join(M, 'evidence/analysis.json'));
const C = R.counts;
const comps = R.components;
const fams = R.families;
const out = (f, s) => fs.writeFileSync(path.join(M, f), s.trim() + '\n');
const tbl = (cols, rows) => `| ${cols.join(' | ')} |\n|${cols.map(() => '---').join('|')}|\n` + rows.map((r) => `| ${r.map((x) => String(x ?? '').replace(/\|/g, '/').replace(/\n/g, ' ')).join(' | ')} |`).join('\n');
const pct = (a, b) => (b ? Math.round((100 * a) / b) + '%' : '—');
const cnt = (arr, f) => arr.reduce((o, x) => { const k = f(x); o[k] = (o[k] || 0) + 1; return o; }, {});
const csvRows = (name) => { const t = fs.readFileSync(path.join(M, 'data', name), 'utf8').trim().split('\n'); return t.length - 1; };
const HEAD = R.codeHead || 'unknown';
const LEGEND = '> برچسب‌ها: **[واقعیت]** = مستقیم از کد/Figma/داده خوانده شده؛ **[فرضیه]** = استنتاج با شواهد ناقص؛ **[کاندید]** = گزینه پیشنهادی برای بررسی؛ **[پیشنهاد]** = اقدام آینده که هنوز تصویب نشده.';
const RO = '> دسترسی Figma در این مأموریت فقط خواندنی بود (use_figma با کد بدون تغییر، get_metadata، get_screenshot). هیچ کد Flutter، Token، Generator، Asset، ID، گزارش قبلی یا Commit تغییر نکرد.';

const b = C.buckets; const pb = C.phase1Buckets;
const existsFinal = (b.EXISTS || 0) + (b.PARTIAL || 0) + (b.NONSTANDARD || 0);
const existsP1 = (pb.EXISTS || 0) + (pb.PARTIAL || 0);
const inner = C.inner;
const innerImplRows = A.inner.filter((r) => r.parentImpl);
const innerStd = inner.USES_CANONICAL_CHILD || 0;
const fkeys = C.codeIdentityFileKeys;
const fkTotal = fkeys.reduce((s, k) => s + k.occurrences, 0);
const L = cnt(comps, (c) => c.targetLevel);
const changed = comps.filter((c) => c.statusChanged);

// =============================== 00 overview
out('00-final-audit-overview.md', `
# ممیزی نهایی Phase 1.5 — نمای کلی

تاریخ: 2026-12-06 · فایل Figma مرجع: \`${R.figmaFile}\` · Commit کد: \`${HEAD.slice(0, 12)}\` (به‌علاوه تغییرات کاری هم‌زمان دیگران، بدون دست‌کاری)

${RO}

## نتیجه در یک نگاه (شدت از بالا به پایین)

1. **بالا — Identity همه پیاده‌سازی‌ها به فایل‌های قدیمی Figma اشاره می‌کند.** [واقعیت] ${fkTotal} ارجاع \`fileKey\` در کد هست و **هیچ‌کدام** به فایل مرجع \`${R.figmaFile}\` اشاره نمی‌کند (${fkeys.map((k) => `\`${k.fileKey.slice(0, 7)}…\` ${k.occurrences}`).join('، ')}). از ${C.implementations} پیاده‌سازی، ${C.identity.NONE || 0} هیچ Identity ندارند، ${C.identity.PARTIAL_ELEMENTID_ONLY || 0} فقط elementId دارند و ${(C.identity.STANDARD_LEGACY_FILEKEY || 0) + (C.identity.STANDARD_DYNAMIC_FILEKEY || 0)} ElementIdentity کامل با fileKey قدیمی/پویا دارند. ردیابی Figma↔کد در عمل قطع است.
2. **بالا — L1 به Tokenهای دامنه‌ای وابسته است (نقض قانون L1).** [واقعیت] ${C.dsTokenCoupling} import در کامپوننت‌های \`packages/design_system\` از فایل‌های Token با نام فیچر (games/shop/mission/auth/html_journey) است؛ مثلاً AppSwitch و AppProgressBar از \`games_components.g.dart\` و AppTextField از \`auth_entry_tokens\` و \`shop_components_tokens\`. ${C.dsFeatureTokenExports} فایل Token فیچری هم از API عمومی DS export می‌شود. (تکمیل F-003)
3. **بالا — پیاده‌سازی موازی گسترده است.** [واقعیت] ${C.parallelImplementations} پیاده‌سازی «موازی» در برابر ${C.independentImplementations - C.parallelImplementations} پیاده‌سازی «اصلی» وجود دارد؛ ${C.migrationTargets} نقطه مهاجرت (call site + اجزای داخلی) شناسایی شد.
4. **بالا — اجزای داخلی Composite ها معمولاً از کامپوننت استاندارد استفاده نمی‌کنند.** [واقعیت] از ${innerImplRows.length} رابطه «والد×جزء داخلی» که والد پیاده‌سازی کلاسی دارد، فقط ${innerStd} (${pct(innerStd, innerImplRows.length)}) از فرزند Canonical استفاده می‌کنند؛ ${inner.USES_NON_CANONICAL_CHILD || 0} از نسخه غیراستاندارد، ${(inner.REBUILT_INLINE || 0) + (inner.REBUILT_AS_OTHER_CLASS || 0)} بازسازی‌شده (Inline یا کلاس دیگر) و ${(inner.NOT_FOUND_IN_SUBTREE || 0) + (inner.NOT_IN_SUBTREE_SLOT_POSSIBLE || 0)} بدون ردی از آن جزء.
5. **متوسط — آمار Phase 1 اصلاح شد.** [واقعیت] موجود ${existsP1} → **${existsFinal}**، Candidate ${pb.CAND} → **0** (همه تعیین تکلیف شدند)، NF ${pb.NF} → **${b.NF}**، NIY ${pb.NIY} → **${b.NIY}**، خارج از محدوده با تصمیم **${b.OOS}** (D-223). جزئیات: 01.
6. **متوسط — الگوهای پنهان.** [واقعیت] ${C.unmappedWidgetClasses} کلاس ویجت عمومی/خصوصی که به هیچ کامپوننت Figma نگاشت نشده‌اند (${C.unmappedReused2} با ≥۲ مصرف)؛ ${C.hiddenPatternClasses} مورد با ۱۶ الگوی تکراری Figma که کامپوننت نیستند منطبق شد (Sheet، Avatar، Reward pill، Tour-Tip و…). ${C.duplicateSubtreeGroups} گروه زیردرخت تکراری (${C.duplicateCrossFeature} بین‌فیچری).
7. **متوسط — اعتبارسنجی بصری کامل نیست.** [واقعیت] ۷۰ تست Golden پکیج DS در کپی ایزوله پاس شد، ولی Baselineها «pending review» (D-047) هستند و با Figma مقایسه پیکسلی نشده‌اند. فقط یک مقایسه کیفی Render↔Figma (Large Badge Base) انجام شد. هیچ ادعای FULL_MATCH یا Pixel-perfect وجود ندارد.

## معماری هدف (مصوب مالک)
L1 = \`packages/design_system\` (پایه، بدون دامنه) · L2 = \`lib/shared/widgets\` (ترکیب محصولی چندفیچری) · Local = \`lib/features/<f>\`. سطح هدف ${C.components} کامپوننت: L1 = ${L.L1 || 0}، L2 = ${L.L2 || 0}، Local = ${L.Local || 0}. (07)

## پوشش واقعی (خلاصه؛ کامل در 14)
${tbl(['بُعد', 'کل', 'بررسی‌شده', 'درصد'], [
  ['خانواده', C.families, C.families, '100%'],
  ['کامپوننت Figma', C.components, C.components, '100%'],
  ['Variant', C.variants, C.variants + ' (نگاشت متنی/Enum؛ نه Render)', '100% نگاشت / ~0% Render'],
  ['پیاده‌سازی (IMP)', C.implementations, C.implsStillPresent, pct(C.implsStillPresent, C.implementations)],
  ['جزء داخلی (والد×فرزند)', C.innerRows, C.innerRows, '100%'],
  ['فایل Dart', C.ast.files, C.ast.files, '100% (AST)'],
  ['Call site', C.uses, C.uses, 'از Phase 1؛ دوباره اسکن نشد (فقط وجود IMPها تأیید شد)'],
  ['اعتبارسنجی بصری Render↔Figma', C.components, 1, pct(1, C.components)],
])}

## فهرست خروجی‌ها
00…14 در همین پوشه، \`components/FAM-01…FAM-32.md\` (Dossier هر خانواده)، \`data/\` (منبع واحد: \`component-master-registry.json\`)، \`evidence/\` (اسکریپت‌ها، AST، Figma، Golden).

${LEGEND}
`);

// =============================== 01 revalidation
out('01-previous-audits-revalidation.md', `
# 01 — اعتبارسنجی مجدد دو ممیزی قبلی

${RO}

## آمار Phase 1 در برابر Head فعلی
${tbl(['شاخص', 'Phase 1', 'Phase 1.5', 'توضیح'], [
  ['کامپوننت', 157, C.components, 'بدون تغییر در Figma مرجع'],
  ['Variant', 1023, C.variants, 'بدون تغییر'],
  ['پیاده‌سازی', 253, C.implementations, `همه ${C.implsStillPresent} هنوز در کد موجودند (AST جدید)`],
  ['Usage', 1004, C.uses, `${C.productUses} محصولی؛ بقیه Viewer/Test`],
  ['موجود (به هر شکل)', existsP1, existsFinal, `+${existsFinal - existsP1}: ۱۰ Candidate تأیید/جزئی، FIG-024`],
  ['Candidate', pb.CAND, 0, 'همه تعیین تکلیف شدند'],
  ['NF', pb.NF, b.NF, '−FIG-067 (D-223)، +۴ Candidate رد شده'],
  ['NIY', pb.NIY, b.NIY, '−FIG-024 (کامپوننت در DS هست)'],
  ['OOS با تصمیم', 0, b.OOS, 'FIG-067'],
  ['پیاده‌سازی موازی', '60 Multi', C.parallelImplementations + ' نقش parallel', 'Phase 1 «کامپوننت دارای چند پیاده‌سازی» را شمرده بود، نه تعداد پیاده‌سازی موازی؛ هر دو گزارش شد'],
  ['کلاس عمومی بدون Identity', 75, `${C.identity.NONE} IMP بدون Identity`, 'معیار جدید روی IMPها؛ شامل خصوصی‌ها'],
])}

## تغییر وضعیت‌ها (${changed.length} مورد)
${tbl(['FIG', 'کامپوننت', 'Phase 1', 'نهایی', 'اطمینان', 'شاهد'], changed.map((c) => [c.figId, c.name, c.phase1Status, c.status, c.confidence, c.revalidation]))}

## تمایز «ناموجود»
${tbl(['دلیل', 'تعداد', 'FIGها'], Object.entries(cnt(comps.filter((c) => c.absenceReason), (c) => c.absenceReason)).map(([k, v]) => [k, v, comps.filter((c) => c.absenceReason === k).map((c) => c.figId.slice(4)).join(' ')]))}

- [واقعیت] Wallet فیچر و Route ندارد (\`lib/features\`: auth, games, home, legal, missions, onboarding, player_profile, shop, tour). ۱۷ کامپوننت NF والت **نقص DS نیستند**؛ تا تصمیم محدوده Wallet، «فیچر توسعه‌نیافته»اند.
- [واقعیت] Social: تب چهارم \`TabPlaceholder\` است؛ Support: D-232/D-235. این‌ها هم نقص DS نیستند.
- [واقعیت] واقعاً NF در فیچرهای ساخته‌شده: FIG-018 Chat Composer، FIG-051 Map Callout، FIG-064 Requirements Card، FIG-065 Requirement Row، FIG-066 Report Row، FIG-092 Campaign List Card.

## یافته‌های قبلی (F-### و RF-###)
- F-001/F-002 (Drift فایل و Theme collection): هنوز باز. [واقعیت] کد حتی یک ارجاع به فایل مرجع ندارد (08).
- F-003 (Pipeline تکه‌تکه Token): تأیید و تشدید — ${C.dsTokenCoupling} وابستگی L1→Token فیچری.
- F-006 (عدم تصمیم سطح): **حل‌شده توسط مالک** (L1/L2/Local). هنوز در \`decisions.md\` ثبت نشده؛ ثبت آن نیاز به اجازه مالک دارد.
- RF-001…RF-031: معتبر می‌مانند مگر در جدول بالا. شناسه‌های FIG/IMP/USE/VD/RF حفظ شده‌اند.

## محدودیت ممیزی‌های قبلی که اکنون پوشش داده شد
- تشخیص Inline/Embedded در Phase 1 بر اساس نام و Bridge بود؛ اکنون AST کامل (${C.ast.calls} فراخوانی، ${C.ast.shapes} زیردرخت) و تجزیه بازگشتی اجزا اضافه شد.
- Identityهای Parent-passed و پویا: ${A.identity.filter((i) => i.form === 'forwarded' || i.form === 'forwarded-property').length} ارسال از والد، ${A.identity.filter((i) => i.form === 'interpolated').length} رشته Interpolated، ${A.identity.filter((i) => i.form === 'expression').length} عبارت پویا (08).
`);

// =============================== 02 master registry
out('02-component-master-registry.md', `
# 02 — رجیستری اصلی کامپوننت‌ها

منبع واحد: \`data/component-master-registry.json\` (CSVهای \`data/\` از آن مشتق شده‌اند). ستون‌ها: وضعیت نهایی، سطح فعلی/هدف، Canonical، موازی‌ها، Call siteهای مهاجرت، ریسک.

${fams.map((f) => `## ${f.familyId} — ${f.family}\n\n${tbl(['FIG', 'کامپوننت', 'Var', 'وضعیت', 'سطح فعلی → هدف', 'Canonical', 'موازی', 'مهاجرت', 'ریسک', 'اطمینان'], comps.filter((c) => c.family === f.familyId).map((c) => [`[${c.figId}](${c.link})`, c.name, c.variantCount, c.status, `${c.currentLevels.join('/') || '—'} → ${c.targetLevel}`, c.canonical || '—', c.parallelCount, c.migrationCallSites, c.regressionRisk, c.confidence]))}`).join('\n\n')}
`);

// =============================== 03 recursive anatomy
const innerByParent = {};
for (const r of A.inner) (innerByParent[r.parentFig] = innerByParent[r.parentFig] || []).push(r);
const childAgg = {};
for (const r of A.inner.filter((x) => x.parentImpl)) { const o = childAgg[r.child] = childAgg[r.child] || { child: r.child, parents: new Set(), rows: 0, canon: 0, non: 0, rebuilt: 0, none: 0 }; o.parents.add(r.parent); o.rows++; if (r.status === 'USES_CANONICAL_CHILD') o.canon++; else if (r.status === 'USES_NON_CANONICAL_CHILD') o.non++; else if (/REBUILT/.test(r.status)) o.rebuilt++; else if (/NOT_/.test(r.status)) o.none++; }
const childRows = Object.values(childAgg).sort((a, b) => b.parents.size - a.parents.size);
out('03-recursive-component-anatomy.md', `
# 03 — تجزیه بازگشتی Composite ها

روش: [واقعیت] درخت تودرتوی هر Component Set از Figma (\`evidence/figma-anatomy.json\`، کدگذاری F/FH/FV=Frame، T=Text، V=Vector، I<Set>=Instance) × گراف کلاس‌های Flutter (State ادغام‌شده با Widget، Private resolve شده در همان فایل، بستار تا عمق ۸) × Heuristic کلیدواژه منبع. وضعیت‌ها:

- **USES_CANONICAL_CHILD**: والد (مستقیم/غیرمستقیم) پیاده‌سازی اصلی فرزند را صدا می‌زند.
- **USES_NON_CANONICAL_CHILD**: یک پیاده‌سازی دیگرِ نگاشت‌شده به همان فرزند.
- **REBUILT_AS_OTHER_CLASS / REBUILT_INLINE**: کلاس دیگر یا Primitive/متن منبع معادل (بازسازی).
- **NOT_FOUND_IN_SUBTREE / NOT_IN_SUBTREE_SLOT_POSSIBLE**: ردی نیست؛ در حالت دوم ممکن است از طریق پارامتر Widget/Slot داده شود.
- **PARENT_NOT_IMPLEMENTED / PARENT_HAS_NO_CLASS_IMPL / LIBRARY_ASSET**.

${tbl(['وضعیت', 'تعداد'], Object.entries(inner).map(([k, v]) => [k, v]))}

## جزء‌های داخلی پرتکرار (در چند Composite)
${tbl(['جزء', 'تعداد والد Figma', 'ردیف‌ها', 'Canonical', 'غیر Canonical', 'بازسازی', 'بدون رد', 'نتیجه'], childRows.slice(0, 25).map((o) => [o.child, o.parents.size, o.rows, o.canon, o.non, o.rebuilt, o.none, o.canon / o.rows > 0.5 ? 'عمدتاً استاندارد' : o.parents.size >= 3 ? '[پیشنهاد] Extraction/یکسان‌سازی توجیه دارد' : 'ارزیابی موردی']))}

## نمونه شاخص: Mission Card (FIG-060)
[واقعیت] Figma: \`Mission Card\` → Thumbnail، Large Badge Base، Small Button، Mission Item ×4 (→ Progress Bar، Price Tag / Points ×2 → Price Tag / Icon)، Timer، Small Fill Button.
${tbl(['IMP والد', 'جزء', 'وضعیت', 'از طریق'], (innerByParent['FIG-060'] || []).map((r) => [`${r.parentImpl} ${r.parentClass}`, r.child, r.status, r.via]))}

[فرضیه] شش پیاده‌سازی Mission Card تصویر را Inline (Image+ClipRRect) بازسازی می‌کنند و فقط QuestCard به Countdown (Timer) می‌رسد. [پیشنهاد] Thumbnail (FIG-062، L1) و Timer (FIG-063، L2) استخراج شوند؛ Mission Item لازم نیست کلاس مستقل شود مگر Mission Card یکپارچه شود.

## همه Compositeها
${Object.entries(innerByParent).map(([fig, rows]) => `### ${fig} ${rows[0].parent}\n${tbl(['IMP', 'جزء', 'وضعیت', 'از طریق / Canonical'], rows.map((r) => [r.parentImpl ? `${r.parentImpl} ${r.parentClass} (${r.role})` : '—', r.child, r.status, (r.via || '') + (r.canonicalChild ? ` · canon: ${r.canonicalChild}` : '')]))}`).join('\n\n')}

## محدودیت
[واقعیت] Heuristicها می‌توانند مثبت/منفی کاذب داشته باشند (مثلاً «badge» در نام یک متغیر). همه ردیف‌ها در \`data/inner-part-coverage.csv\` با ستون \`via\` قابل بازبینی‌اند. هیچ ردیفی بدون شاهد «موجود» اعلام نشده است.
`);

// =============================== 04 hidden
const hs = fs.readFileSync(path.join(M, 'data/hidden-pattern-summary.csv'), 'utf8').trim().split('\n').slice(1).map((l) => l.split(','));
const topUnm = A.unmapped.filter((u) => u.uses >= 3).sort((a, b) => b.uses - a.uses).slice(0, 40);
out('04-hidden-and-inline-patterns.md', `
# 04 — الگوهای پنهان، Inline و فریم‌های غیرکامپوننتی

## در Figma: فریم‌های تکرارشونده که کامپوننت نیستند
[واقعیت] از \`evidence/figma-screens-en-v02.json\` (EN Dark v0.2: ${scr672()} صفحه): Tour-Tip (۲۶۰ صفحه)، Modal Frame (۵۵)، Check Box (۴۶)، Search Box (۲۶)، Category Card (۷۴)، Pagination (۱۵۱)، Campaign Banner (۴۷)، Avatar (۷۸)، Laurel/Rate، Reward pill، Receipt Machine، Status timeline، Base Label Text Field جداشده (۳۰)، Filter Tabs، Games Slider، Sheet.
[واقعیت] چهار Set قدیمی خارج از ۱۵۷ هنوز در Shop استفاده می‌شوند: Small Fill Button - Dark Mode (۲۱۸)، Small Button - Dark Mode (۲۴)، Navigator Bar Container - Dark (۱۶)، Vertical Navigation Item - Dark (۶۰).

## در Flutter: کلاس‌های بدون نگاشت منطبق با این الگوها
${tbl(['ID', 'الگو', 'وضعیت Figma', 'کلاس‌ها', 'لایه‌ها', 'Call site'], hs.map((r) => [r[0], r[1], r[2], r[3], r[4], r[5]]))}

جزئیات هر کلاس: \`data/hidden-patterns.csv\`.

### برداشت‌ها
- [واقعیت] **Sheet:** AppSheet (DS، ۲۸ مصرف) کنار AccountSheetHost/AccountSheetSurface/ShopSheet و ۱۸ کلاس *Sheet محلی. [پیشنهاد] AppSheet Canonical؛ Surfaceهای محلی به Slot محتوا تبدیل شوند.
- [واقعیت] **Avatar:** AccountAvatar (L2) + AccountMenuAvatar، ProfileEditAvatar، _JourneyAvatar، _AvatarChoice، _Avatar(home). [کاندید] یک PlayerAvatar در L2.
- [واقعیت] **Reward / Coin:** ۱۹ کلاس (ShopCoin*، _CoinValue، ProfileInviteReward، MissionRewardButton…) کنار ۸ پیاده‌سازی موازی Price Tag. [پیشنهاد] همه زیر خانواده FAM-11.
- [واقعیت] **Reel pager** در games و home دو بار پیاده شده (_ReelPager×۲، ReelHeader/HomeReelHeader؛ DUP-010).
- [واقعیت] **Error/Empty:** SectionError (L2، ۲۴ مصرف) و MissionLoadFailure (۱۰) و _Failure (shop)؛ Figma طراحی ندارد (شکاف رفتاری، نه بصری).

## کلاس‌های پرمصرف بدون نگاشت Figma (≥۳ call site)
${tbl(['کلاس', 'لایه', 'Call site', 'فرزندان'], topUnm.map((u) => [u.name, u.layer, u.uses, u.children.join(' ')]))}

[واقعیت] بعضی (PressAction، ElementIdentity، PageScaffold، ButtonHitRegion) زیرساخت هستند و نباید به Figma نگاشت شوند. فهرست کامل ${C.unmappedWidgetClasses} کلاس: \`data/unmapped-widget-classes.csv\`.
`);
function scr672() { return 672; }

// =============================== 05 duplication
out('05-duplication-and-reuse-audit.md', `
# 05 — تکرار چندسطحی و استفاده مجدد

هر سطح جداگانه شمرده شده تا شمارش دوگانه نشود: یک پیاده‌سازی موازی کامل در سطح ۱ شمرده می‌شود و زیردرخت‌های داخل آن دوباره در سطح ۴ شمرده نمی‌شوند (گروه‌هایی که کاملاً داخل گروه بزرگ‌تر بودند حذف شدند).

${tbl(['سطح', 'معنا', 'تعداد', 'منبع'], [
  ['۱. Full parallel', 'پیاده‌سازی مستقل کامل یک کامپوننت Figma', C.parallelImplementations, 'implementation-registry-final.csv (roleKinds=parallel)'],
  ['۲. Partial / Part', 'بخشی از کامپوننت در کلاس دیگر', A.inner && comps.reduce((s, c) => s + c.implementations.filter((i) => i.role === 'part').length, 0), 'master registry'],
  ['۳. Inner part rebuilt', 'جزء داخلی بازسازی‌شده به‌جای کامپوننت', C.innerRebuiltDuplicates, 'inner-part-coverage.csv'],
  ['۳b. Inner part non-canonical', 'جزء داخلی از نسخه غیر Canonical', inner.USES_NON_CANONICAL_CHILD || 0, 'inner-part-coverage.csv'],
  ['۴. Subtree/Layout', 'زیردرخت ≥۶ گره با اسکلت یکسان در ≥۲ کلاس', C.duplicateSubtreeGroups, 'duplicate-subtrees.csv'],
  ['۴b. Cross-feature', 'همان، بین فیچرها/لایه‌ها', C.duplicateCrossFeature, 'duplicate-subtrees.csv'],
  ['۵. Token', 'Token فیچری مصرف‌شده در L1', C.dsTokenCoupling, 'layer-violations.csv'],
  ['۶. Hidden by name', 'کلاس بدون نگاشت منطبق با الگوی Figma', C.hiddenPatternClasses, 'hidden-patterns.csv'],
])}

## خانواده‌ها: پیاده‌سازی مستقل و موازی
${tbl(['خانواده', 'IMP', 'مستقل (primary+parallel)', 'موازی', 'جزء بازسازی‌شده', 'Call site مهاجرت'], fams.map((f) => [`${f.familyId} ${f.family}`, f.implementations, f.independentImplementations, f.parallelImplementations, f.innerRebuilt, f.migrationCallSites]))}

## تمایز موازی واقعی از Wrapper/Variant/Composition معتبر
- [واقعیت] نقش‌ها از Phase 1 (\`adjudication.js\`) حفظ شده‌اند: \`primary\`، \`parallel\` (موازی واقعی)، \`part\`/\`embedded\` (جزء معتبر Composite)، \`candidate\`.
- [فرضیه] برخی «parallel»ها Wrapper معتبرند (مثلاً AccountSubpageBar روی AppBarContent). در Dossier هر خانواده، این موارد «MERGE_INTO_CANONICAL» علامت خورده‌اند ولی ریسک و نوع (Wrapper یا بازنویسی) باید در گام اجرا بررسی شود.

## گروه‌های تکرار زیردرخت (۲۰ بزرگ‌ترین)
${tbl(['DUP', 'اندازه', 'تکرار', 'لایه‌ها', 'اسکلت', 'محل‌ها'], A.dup.slice(0, 20).map((d) => [d.dupId, d.size, d.occurrences, d.layers, '`' + d.skeleton.slice(0, 110) + '`', d.sites.slice(0, 3).join('<br>')]))}

[واقعیت] نمونه‌های مهم: DUP-003 دکمه دایره‌ای Close با ButtonStyle دستی در دو کلاس Account؛ DUP-005/DUP-034 «Pill Action» با Border و Padding دستی در سه فیچر؛ DUP-010 هدر Reel در games و home؛ DUP-026 TextButton.styleFrom مشابه در Shop و DS.
`);

// =============================== 06 visual
const vis = cnt(comps, (c) => c.visualVerification);
out('06-visual-and-variant-verification.md', `
# 06 — اعتبارسنجی بصری و Variant

${RO}

## آنچه واقعاً انجام شد
1. [واقعیت] **Golden در محیط ایزوله:** پکیج \`packages/design_system\` به Scratchpad کپی شد (بدون build/.dart_tool/failures) و \`flutter test test/goldens\` اجرا شد: **۷۰ از ۷۰ پاس** (\`evidence/ds-golden-run-isolated.txt\`). یعنی Render فعلی = Baselineهای ثبت‌شده. این Baselineها طبق D-047 «initial Windows references, pending review» هستند و **با Figma مقایسه نشده‌اند**.
2. [واقعیت] **مقایسه کیفی Render↔Figma برای Large Badge Base (18437:2275):** Screenshot فقط‌خواندنی Figma (\`evidence/figma-large-badge-base-18437-2275.png\`) و Golden \`badge-en-dark-1.0-product-402.png\`:
   - Figma محورهای \`Button\` (Filled/Tonal/Outlined/Text/Disable) × \`Language\` دارد و آیکن Edit همیشه حاضر است (EN در ابتدا، FA در انتها).
   - کد محور اضافه \`icon = none/fill/outline\` و \`size\` دارد. حالت‌های «none» و «outline» در Figma وجود ندارند (Variant اضافه، نه نقص).
   - [فرضیه، اطمینان پایین] در Golden، آیکن Tonal/Outline صورتی و Text/Outline سبز Render می‌شود، در حالی که Figma آیکن را هم‌رنگ متن نشان می‌دهد. نیاز به بررسی با بزرگ‌نمایی و مقادیر Token.
   - متن نمونه متفاوت است («Continue» در برابر «Text Label»)؛ مقایسه Overlay پیکسلی ممکن نبود.
3. [واقعیت] **ایستا:** ${C.variants} Variant از Phase 1 به Enum/پارامتر کد نگاشت شده (\`variant-coverage.csv\` Phase 1)، ${R.components.reduce((s, c) => s + c.visualDiffs.length, 0)} تفاوت بصری ثبت‌شده (VD-001…) معتبر مانده‌اند.

## وضعیت اعتبارسنجی بصری کامپوننت‌ها
${tbl(['وضعیت', 'تعداد'], Object.entries(vis).map(([k, v]) => [k, v]))}

- \`GOLDEN_EXISTS_NOT_FIGMA_COMPARED\`: Golden خانواده‌های Button، Badge، TextField، Password، OTP، Radio، App Bar، Navigator وجود دارد و پاس می‌شود، ولی مقایسه با Figma نشده.
- هیچ کامپوننتی \`RENDER_MATCH_VERIFIED\` یا FULL_MATCH ندارد.

## چرا Overlay کامل انجام نشد
[واقعیت] Overlay معتبر نیاز به Render با همان داده، اندازه، Theme، Locale و Text scale دارد. Gallery شیت‌ها داده نمونه متفاوت («Continue») و چیدمان شبکه‌ای دارند و Figma فقط Variantها را با «Text Label» نشان می‌دهد. ساخت Harness مخصوص (کد تست جدید) در محیط ایزوله ممکن است، ولی نیاز به تعریف داده نمونه منطبق با Figma دارد. [پیشنهاد] گام بعد: Harness ایزوله با داده Figma برای ۹ کامپوننت L1 پایه، با DPR ۱ و فونت باندل، و Diff پیکسلی.

## تفاوت‌های ثبت‌شده (از Phase 1، معتبر)
${tbl(['VD', 'FIG', 'محور', 'مقدار Figma', 'نوع شکاف', 'پیاده‌سازی'], require('fs').readFileSync(path.join(M, '../component-reconciliation-phase-1/data/visual-differences.csv'), 'utf8').trim().split('\n').slice(1).slice(0, 43).map((l) => l.split(',')).map((r) => [r[0], r[1] + ' ' + r[3], r[4], r[5], r[7], r[11]]))}
`);

// =============================== 07 target architecture
const levelMoves = comps.flatMap((c) => c.implementations.filter((i) => /PROMOTE|MOVE/.test(i.action)).map((i) => [c.figId, c.name, `${i.implId} ${i.name}`, i.level, i.action, c.targetWhy]));
out('07-target-architecture-mapping.md', `
# 07 — نگاشت به معماری هدف (L1 / L2 / Local)

قوانین مالک (2026-12-06): L1 بدون وابستگی به L2/Local/فیچر؛ L2 فقط L1؛ Local از L1/L2 و خود فیچر. معیار فقط تعداد مصرف نیست؛ حضور در صفحه DS Figma خودبه‌خود L1 نمی‌سازد؛ Composite همه اجزایش را استخراج نمی‌کند.

## روش تعیین سطح هدف [واقعیت + قضاوت]
1. فهرست صریح L1 (کنترل‌های پایه بدون دامنه: Button، Icon Button، Badge، Text Field، Radio، Switch، Chip، Tabs، Progress، Toast/Notification، Media Thumbnail، Step dot/Focus ring/Pager، App Bar، Navigator، Page/Section Header، Divider).
2. بقیه: اگر در ≥۲ بخش Figma یا ≥۲ فیچر کد استفاده شود → L2؛ وگرنه Local.
3. استثنا: Price Tag (Points/Icon) دامنه‌ای (ارز/امتیاز) است → L2 با وجود استفاده در همه‌جا.

${tbl(['سطح هدف', 'کامپوننت'], Object.entries(L).map(([k, v]) => [k, v]))}

## Canonical و اقدام هر پیاده‌سازی
Canonical با امتیاز ترکیبی انتخاب شد (نه فقط تعداد مصرف): نقش primary (+۴)، سطح L1/L2 (+۳/+۲)، Identity استاندارد (+۲)، سهم Token به Raw (تا +۲)، log مصرف (تا +۲)، Candidate (−۳).
${tbl(['اقدام', 'تعداد IMP'], Object.entries(cnt(comps.flatMap((c) => c.implementations), (i) => i.action)).map(([k, v]) => [k, v]))}

## جابه‌جایی‌های سطح پیشنهادی [پیشنهاد]
${tbl(['FIG', 'کامپوننت', 'Canonical فعلی', 'سطح فعلی', 'اقدام', 'دلیل'], levelMoves)}

## نقض‌های فعلی سطح
${tbl(['نوع', 'قانون', 'تعداد'], Object.entries(C.layerViolations).map(([k, v]) => ['', k, v]))}
- [واقعیت] Local→فیچر دیگر: \`home_screen.dart\` از games و missions import می‌کند؛ \`game_events_section.dart\` از missions (از طریق API عمومی فیچر، نه src). مطابق قانون Local مجاز نیست؛ [پیشنهاد] کامپوننت‌های مشترک (Mission Card، Game Compact Card) به L2 منتقل شوند.
- [واقعیت] L1→Token فیچری: ${C.dsTokenCoupling} مورد (08).
- [واقعیت] L2 (\`lib/shared/widgets\`) هیچ import مستقیم از فیچرها ندارد.

## زیرساخت (پیش از همه)
- Theme: F-002 (Theme collection با Mode) هنوز در Pipeline نیامده. [واقعیت]
- Token Pipeline: ${C.dsFeatureTokenExports} فایل Token فیچری از API عمومی DS export می‌شود. [پیشنهاد] تفکیک \`core/semantic\` (L1) از \`feature\` Tokenها (انتقال به لایه L2/فیچر یا پکیج جدا).
- Typography: سبک‌ها با نام کامل؛ فارسی معلق (R-003). [واقعیت]
- Identity: fileKey قدیمی در همه‌جا (08).
- ترتیب: زیرساخت → پایه (L1) → Composite (L2) → صفحه‌ها (12).
`);

// =============================== 08 token & identity
const tokImpl = fs.readFileSync(path.join(M, 'data/token-usage-by-implementation.csv'), 'utf8').trim().split('\n').slice(1).map((l) => l.split(','));
const rawHeavy = tokImpl.filter((r) => Number(r[5]) > 0).sort((a, b) => Number(b[5]) - Number(a[5])).slice(0, 20);
const idForms = cnt(A.identity, (i) => `${i.kind}:${i.form || i.name || ''}`);
out('08-token-and-identity-audit.md', `
# 08 — Token و Identity

## Identity
### fileKey در کد [واقعیت]
${tbl(['fileKey', 'فایل مرجع؟', 'ارجاع', 'فایل‌ها', 'نمونه'], fkeys.map((k) => ['`' + k.fileKey + '`', k.isMaster ? 'بله' : 'خیر', k.occurrences, k.files, k.sampleFiles]))}

- [واقعیت] فایل مرجع \`${R.figmaFile}\` در هیچ فایل کد/Tool/Design ارجاع ندارد. ۳۹۶ ارجاع \`7PGTHT5…\` در Specهای تولیدشده (JSON داخل Dart) است.
- [واقعیت] \`7BurKbCwclcabEGJ7cLcKz\` (AppSegmentedTabs و ۴ مورد دیگر) و \`zfeAauxjuQsZW3ymibOIFi\` در هیچ سند قبلی ذکر نشده بودند. [فرضیه] فایل‌های کاری دیگر طراح.

### وضعیت Identity پیاده‌سازی‌ها
${tbl(['وضعیت', 'IMP'], Object.entries(C.identity).map(([k, v]) => [k, v]))}

### شکل‌های Identity در فراخوانی‌ها (AST)
${tbl(['نوع:شکل', 'تعداد'], Object.entries(idForms).map(([k, v]) => [k, v]))}
- forwarded/forwarded-property = Identity از والد عبور داده شده (Parent-passed)؛ interpolated = ID پویا با متغیر؛ literal = ثابت.

## Token
### L1 وابسته به Token فیچری [واقعیت]
${tbl(['فایل DS', 'Token وارد شده'], fs.readFileSync(path.join(M, 'data/layer-violations.csv'), 'utf8').trim().split('\n').slice(1).map((l) => l.split(',')).filter((r) => r[0] === 'TOKEN_COUPLING').map((r) => [r[1], r[4]]))}

### پیاده‌سازی‌ها با بیشترین مقدار Raw (ایستا) [واقعیت]
${tbl(['IMP', 'نام', 'سطح', 'Token', 'Raw', 'نمونه'], rawHeavy.map((r) => [r[0], r[1], r[3], r[4], r[5], (r.slice(8).join(',') || '').slice(0, 120)]))}

[واقعیت] شمارش از آرگومان‌های بصری AST (${C.ast.calls} فراخوانی). «Raw» = عدد، Color(0x…)، Colors.* یا EdgeInsets/Radius عددی؛ «Token» = ارجاع به Tokens/Skin/Theme/Spec. Tokenهای محلی const در فایل (مثلاً \`AuthEntryTokens.pillRadius\`) Token حساب شده‌اند حتی اگر فیچری باشند. جدول کامل: \`data/token-usage-by-implementation.csv\`.
`);

// =============================== 09 dependency graph
const famEdges = {};
const figOfImplName = {};
for (const c of comps) for (const i of c.implementations) if (i.role !== 'candidate') (figOfImplName[i.name.split('#')[0].split('.')[0] + '@' + i.file] = figOfImplName[i.name.split('#')[0].split('.')[0] + '@' + i.file] || new Set()).add(c.family);
for (const [k, m] of Object.entries(A.edges)) { const fa = figOfImplName[k]; if (!fa) continue; for (const ck of Object.keys(m)) { const fb = figOfImplName[ck]; if (!fb) continue; for (const x of fa) for (const y of fb) if (x !== y) famEdges[x + '>' + y] = (famEdges[x + '>' + y] || 0) + 1; } }
const fe = Object.entries(famEdges).sort((a, b) => b[1] - a[1]);
out('09-component-dependency-graph.md', `
# 09 — گراف وابستگی کامپوننت‌ها

[واقعیت] ${C.ast.edges} یال کلاس→کلاس ویجت (\`data/class-dependency-edges.csv\`، با لایه مبدأ/مقصد). در زیر، یال‌های بین خانواده‌ها (از نگاشت IMP→FIG):

\`\`\`mermaid
graph LR
${fe.slice(0, 60).map(([k, v]) => { const [a, b2] = k.split('>'); return `  ${a.replace('-', '')}["${a} ${(fams.find((f) => f.familyId === a) || {}).family}"] -->|${v}| ${b2.replace('-', '')}["${b2} ${(fams.find((f) => f.familyId === b2) || {}).family}"]`; }).join('\n')}
\`\`\`

## وابستگی Figma (Instance تودرتو) در برابر کد
${tbl(['جزء Figma', 'Composite های والد در Figma'], Object.entries(R.components.reduce((o, c) => { for (const n of c.nestedFigmaChildren) (o[n] = o[n] || []).push(c.name); return o; }, {})).sort((a, b) => b[1].length - a[1].length).slice(0, 20).map(([k, v]) => [k, v.length + ': ' + v.join('، ')]))}

## یال‌های بین سطحی نامعتبر
${tbl(['نوع', 'فایل', 'از', 'به', 'جزئیات'], fs.readFileSync(path.join(M, 'data/layer-violations.csv'), 'utf8').trim().split('\n').slice(1).map((l) => l.split(',')).map((r) => [r[0], r[1], r[2], r[3], r[4]]))}
`);

// =============================== 10 migration
const migRows = fs.readFileSync(path.join(M, 'data/migration-targets.csv'), 'utf8').trim().split('\n').slice(1);
const migByComp = cnt(comps.filter((c) => c.migrationCallSites), (c) => c.figId);
out('10-migration-target-map.md', `
# 10 — نقشه هدف مهاجرت

[پیشنهاد] هیچ کدام اجرا نشده است. ${migRows.length} ردیف مهاجرت در \`data/migration-targets.csv\` (MIG-###): هر ردیف = یک call site از پیاده‌سازی موازی → Canonical، یا یک جزء داخلی بازسازی‌شده → فرزند Canonical.

${tbl(['FIG', 'کامپوننت', 'Canonical (مقصد)', 'سطح هدف', 'موازی‌ها', 'Call site', 'ریسک'], comps.filter((c) => c.parallelCount).sort((a, b) => b.migrationCallSites - a.migrationCallSites).map((c) => [c.figId, c.name, c.canonical, c.targetLevel, c.implementations.filter((i) => i.action === 'MERGE_INTO_CANONICAL').map((i) => i.name).join('، '), c.migrationCallSites, c.regressionRisk]))}

## معیار ریسک
HIGH: بیش از ۲۰ call site یا ≥۳ فیچر؛ MEDIUM: بیش از ۵ یا ۲ فیچر؛ LOW: بقیه. Golden موجود ریسک را کم نمی‌کند چون Baselineها تأیید طراحی نشده‌اند.

## نکته‌های مهاجرت
- [واقعیت] Canonical بعضی کامپوننت‌ها سطح پایین‌تر از هدف دارد (مثلاً Icon Button: AddressMapIconAction محلی؛ Page Header: ProfilePageHeading). اقدام: «PROMOTE»؛ یعنی ابتدا ساخت/ارتقای نسخه L1/L2 با Identity و Token استاندارد، سپس مهاجرت.
- [فرضیه] برای Icon Button، پایه احتمالی AppButton حالت Icon-only (FIG-007…009) است.
`);

// =============================== 11 backlog
const BL = [];
const add = (prio, phase, area, title, ev, accept, risk) => BL.push({ id: 'BL-' + String(BL.length + 1).padStart(3, '0'), prio, phase, area, title, ev, accept, risk });
add('P0', 'Infrastructure', 'Identity', 'تصمیم مالک: fileKey مرجع برای Identity و Spec ها (7P9rK…) و نگاشت nodeIdهای قدیمی', `${fkTotal} ارجاع به فایل‌های قدیمی؛ ۰ به مرجع (08)`, 'یک fileKey مرجع ثبت در decisions.md؛ نقشه node قدیم→جدید', 'HIGH: کل Inspector');
add('P0', 'Infrastructure', 'Architecture', 'ثبت قانون سطوح L1/L2/Local در decisions.md (با اجازه مالک)', 'F-006 حل شده در پیام مالک؛ در رجیستر نیست', 'D-### جدید', 'LOW');
add('P0', 'Infrastructure', 'Token', 'جدا کردن Token فیچری از L1 (F-003)', `${C.dsTokenCoupling} import L1→Token فیچری؛ ${C.dsFeatureTokenExports} export`, 'هیچ فایل components/ در DS Token با نام فیچر import نکند', 'HIGH: AppTextField/AppSheet/AppSwitch');
add('P0', 'Infrastructure', 'Theme', 'پیاده‌سازی Theme collection با Mode (F-002)', 'Phase 0', 'Generator از Theme collection می‌خواند', 'HIGH');
add('P1', 'Infrastructure', 'Visual', 'Harness ایزوله Render↔Figma برای L1 و تأیید Baselineهای D-047', '۷۰ Golden پاس ولی pending review', 'Diff پیکسلی مستند برای ۹ L1', 'LOW');
for (const c of comps.filter((c) => c.targetLevel === 'L1' && c.parallelCount)) add('P1', 'Base (L1)', c.familyName, `یکسان‌سازی ${c.name} روی ${c.canonical || '—'}`, `${c.parallelCount} موازی، ${c.migrationCallSites} call site`, 'همه call siteها از Canonical؛ Identity استاندارد؛ Golden بازبینی‌شده', c.regressionRisk);
for (const c of comps.filter((c) => c.targetLevel === 'L1' && c.implementations.some((i) => /PROMOTE/.test(i.action)))) add('P1', 'Base (L1)', c.familyName, `ارتقا/ساخت ${c.name} در L1 از ${c.canonical}`, 'Canonical فعلی محلی است', 'کامپوننت L1 با Enum محورهای Figma', c.regressionRisk);
for (const c of comps.filter((c) => c.targetLevel === 'L2' && (c.parallelCount || c.implementations.some((i) => /PROMOTE/.test(i.action))))) add('P2', 'Composite (L2)', c.familyName, `${c.implementations.some((i) => /PROMOTE/.test(i.action)) ? 'انتقال به L2 و ' : ''}یکسان‌سازی ${c.name}`, `${c.parallelCount} موازی، ${c.migrationCallSites} call site، بخش‌های Figma: ${Object.keys(c.figmaSections).join(' ')}`, 'یک پیاده‌سازی در lib/shared/widgets، اجزای داخلی از L1', c.regressionRisk);
for (const o of childRows.filter((o) => o.parents.size >= 3 && o.canon / o.rows <= 0.5)) add('P2', 'Composite (L2)', 'Inner parts', `استفاده از ${o.child} استاندارد در Composite ها`, `${o.parents.size} والد، ${o.rebuilt} بازسازی، ${o.non} غیر Canonical`, 'جزء داخلی از Canonical', 'MEDIUM');
add('P2', 'Composite (L2)', 'Hidden', 'Canonical برای Sheet، Avatar، Reward/Coin', `${C.hiddenPatternClasses} کلاس پنهان (04)`, 'تصمیم Canonical برای هر الگو', 'MEDIUM');
for (const c of comps.filter((c) => c.targetLevel === 'Local' && c.parallelCount)) add('P3', 'Screens / Local', c.familyName, `ادغام ${c.name}`, `${c.parallelCount} موازی`, 'یک پیاده‌سازی محلی', c.regressionRisk);
add('P3', 'Screens / Local', 'Architecture', 'حذف import بین فیچری (home→games/missions، games→missions)', '3 import', 'از طریق L2', 'MEDIUM');
add('P3', 'Scope', 'Wallet', 'تصمیم محدوده Wallet (۱۷ کامپوننت NF)', 'فیچر وجود ندارد', 'تصمیم ثبت‌شده', 'N/A');
add('P3', 'Scope', 'NF', 'تصمیم برای NF واقعی: Chat Composer، Map Callout، Requirements Card/Row، Report Row، Campaign List Card', '01', 'ساخت یا OOS', 'N/A');
const blCsv = ['id,prio,phase,area,title,evidence,acceptance,risk', ...BL.map((x) => [x.id, x.prio, x.phase, x.area, x.title, x.ev, x.accept, x.risk].map((v) => /[",\n]/.test(String(v)) ? '"' + String(v).replace(/"/g, '""') + '"' : v).join(','))].join('\n') + '\n';
fs.writeFileSync(path.join(M, 'data/remediation-backlog.csv'), blCsv);
out('11-remediation-backlog.md', `
# 11 — Backlog اصلاح

[پیشنهاد] همه موارد پیشنهادند و هیچ‌کدام اجرا نشده‌اند. ${BL.length} مورد؛ CSV: \`data/remediation-backlog.csv\`.

${tbl(['ID', 'اولویت', 'مرحله', 'حوزه', 'عنوان', 'شاهد', 'معیار پذیرش', 'ریسک'], BL.map((x) => [x.id, x.prio, x.phase, x.area, x.title, x.ev, x.accept, x.risk]))}
`);

// =============================== 12 roadmap
out('12-standardization-roadmap.md', `
# 12 — نقشه راه استانداردسازی

[پیشنهاد] ترتیب وابستگی: زیرساخت → پایه → Composite → صفحه. هر مرحله فقط پس از تأیید مالک.

## مرحله ۰ — تصمیم‌ها (بدون کد)
1. fileKey مرجع Identity و نقشه node (BL-001).
2. ثبت L1/L2/Local در decisions.md (BL-002).
3. محدوده Wallet و NFهای واقعی (01).

## مرحله ۱ — زیرساخت
- Theme collection با Mode (F-002)، Generator تک‌منبع از snapshot مرجع.
- جداسازی Token فیچری از L1 (${C.dsTokenCoupling} import). معیار: \`packages/design_system/lib/src/components\` فقط Token هسته/معنایی.
- Identity: تولید ElementIdentity از Spec مرجع؛ ${C.identity.NONE} IMP بدون Identity.
- Harness بصری ایزوله و بازبینی ۷۰ Baseline.

## مرحله ۲ — پایه (L1، ${L.L1 || 0} کامپوننت)
خانواده‌ها به ترتیب تعداد call site و وابستگی: Buttons/Icon Buttons → Badges → Text Fields → Radio/Switch/Chip → Progress → Tabs → Headers/Divider → App Bar/Navigator → Media Thumbnail/Toast/Steps.

## مرحله ۳ — Composite (L2، ${L.L2 || 0} کامپوننت)
Price Tag → List/Settings/Menu rows → Details/Receipt/Bottom CTA → Mission Card + Timer + Thumbnail → Game cards/rows → Leaderboard → Signed-in Account، Stat Tile، Choice Row.

## مرحله ۴ — صفحه‌ها و Local (${L.Local || 0} کامپوننت)
ادغام موازی‌های محلی، حذف importهای بین‌فیچری، Shop/Home/Map/Profile.

## معیار پایان هر مرحله
Identity به فایل مرجع، بدون Raw جدید (یا O-### ثبت‌شده)، Golden بازبینی‌شده، تست‌ها و \`check_architecture\` سبز، Directional، EN/FA و Light/Dark.
`);

// =============================== 13 unresolved
out('13-unresolved-items.md', `
# 13 — موارد حل‌نشده

${tbl(['#', 'موضوع', 'وضعیت', 'نیاز'], [
  [1, 'fileKey مرجع Identity', 'باز', 'تصمیم مالک'],
  [2, 'ثبت قانون سطوح در decisions.md', 'باز', 'اجازه مالک'],
  [3, 'محدوده Wallet (۱۷ NF)', 'باز', 'تصمیم مالک'],
  [4, 'NF واقعی: FIG-018، 051، 064، 065، 066، 092', 'باز', 'ساخت یا OOS'],
  [5, 'اعتبارسنجی بصری Render↔Figma', `فقط ۱ از ${C.components} کیفی`, 'Harness ایزوله با داده Figma'],
  [6, 'رنگ آیکن Badge در Tonal/Text-Outline', 'فرضیه با اطمینان پایین', 'بررسی Token + بزرگ‌نمایی'],
  [7, `${(inner.NOT_FOUND_IN_SUBTREE || 0)} جزء داخلی بدون رد`, 'نیاز به بازبینی دستی', 'ممکن است داده‌محور یا حذف عمدی باشد'],
  [8, `${inner.NOT_IN_SUBTREE_SLOT_POSSIBLE || 0} جزء احتمالاً از Slot`, 'بررسی call siteها', 'بازبینی'],
  [9, 'fileKeyهای ناشناخته 7BurK… و zfeAaux…', 'منشأ نامعلوم', 'تأیید طراح'],
  [10, 'Legacy Dark sets در Shop (۴ Set، ۳۱۸ instance)', 'خارج از ۱۵۷', 'Figma: جایگزینی با Variable mode (طراح)'],
  [11, 'Wrapper معتبر در برابر موازی واقعی', 'نقش‌ها از Phase 1', 'بررسی موردی هنگام اجرا'],
  [12, 'Persian typography', 'R-003', 'طراح'],
])}
`);

// =============================== 14 coverage & self-audit
const visDone = 1;
out('14-coverage-and-self-audit.md', `
# 14 — پوشش و خودارزیابی

${RO}

## پوشش مستقل هر بُعد
${tbl(['بُعد', 'کل', 'پوشش', 'روش', 'محدودیت'], [
  ['خانواده', C.families, C.families, 'گروه‌بندی دستی + داده', '—'],
  ['کامپوننت', C.components, C.components, 'Phase 1 + اعتبارسنجی مجدد ۱۶ مورد', 'Candidateها با آناتومی تعیین تکلیف شدند'],
  ['Variant', C.variants, C.variants, 'نگاشت Enum/پارامتر (Phase 1)', 'Render نشده'],
  ['پیاده‌سازی', C.implementations, C.implsStillPresent, 'AST + خواندن بازه کلاس', '—'],
  ['جزء داخلی', C.innerRows, C.innerRows, 'Figma tree × گراف کلاس × Heuristic', `${(inner.NOT_FOUND_IN_SUBTREE || 0) + (inner.NOT_IN_SUBTREE_SLOT_POSSIBLE || 0)} بدون نتیجه قطعی`],
  ['صفحه Figma', '672 (EN v0.2)', 672, 'شمارش Instance و فریم تکراری', 'FA v0.2 فقط شمارش کل'],
  ['فایل Dart', C.ast.files, C.ast.files, 'AST analyzer 14.7.0', 'فایل‌های تولیدی کنار گذاشته شدند'],
  ['Usage', C.uses, C.uses, 'Phase 1 + کنترل وجود IMP', 'call siteها دوباره اسکن نشدند'],
  ['اعتبارسنجی بصری', C.components, visDone, 'Golden ایزوله (۷۰ پاس) + ۱ مقایسه کیفی', '۹۹% بدون مقایسه Render↔Figma'],
])}

## معیارهای مأموریت
${tbl(['معیار', 'وضعیت'], [
  ['بازخوانی AGENTS، قوانین، تصمیم‌ها و دو ممیزی', 'انجام شد'],
  ['۲۰ NF دوباره جستجو', 'انجام شد: ۱ OOS، ۱۹ باقی + ۴ از Candidate'],
  ['۱۴ Candidate تعیین تکلیف', 'انجام شد'],
  ['۲۱ NIY اعتبارسنجی', 'انجام شد: FIG-024 موجود'],
  ['تجزیه بازگشتی Composite ها', 'انجام شد (256 ردیف)'],
  ['تکرار چندسطحی بدون شمارش دوگانه', 'انجام شد'],
  ['Identity پویا/Parent-passed', 'انجام شد'],
  ['معماری هدف، Canonical، مهاجرت، ریسک', 'انجام شد (پیشنهاد)'],
  ['Dossier هر خانواده', `انجام شد (${C.families})`],
  ['اعتبارسنجی بصری با Render و Overlay', '**ناقص**: فقط Golden ایزوله و ۱ مقایسه کیفی'],
  ['git قبل و بعد، تفکیک تغییرات', 'انجام شد (پایین)'],
])}

**نتیجه خودارزیابی:** ممیزی ساختاری کامل است؛ **اعتبارسنجی بصری کامل نیست** و بنابراین مأموریت «کامل» اعلام نمی‌شود.

## نمونه‌گیری کنترلی (دستی)
- RewardPill: AST فرزند Price Tag / Icon را نیافت؛ خواندن کد نشان داد Inline است (DecoratedBox + AssetAppIcon(crown)) و fileKey آن \`7PGTHT5…\` است → Heuristic اصلاح و دوباره اجرا شد.
- AppSegmentedTabs: وجود در DS و مصرف در account_destinations.dart:1471 دستی تأیید شد.
- Countdown: کلاس در missions موجود و فقط از QuestCard و quest_home_section مصرف می‌شود (تأیید دستی).

## Git
${fs.readFileSync(path.join(M, 'evidence/git-comparison.md'), 'utf8').trim()}
`);

// =============================== dossiers
fs.mkdirSync(path.join(M, 'components'), { recursive: true });
for (const f of fams) {
  const cs = comps.filter((c) => c.family === f.familyId);
  const impls = new Map(); for (const c of cs) for (const i of c.implementations) impls.set(i.implId, { ...i, figs: [...((impls.get(i.implId) || {}).figs || []), c.figId] });
  const mig = migRows.filter((l) => l.split(',')[3] === f.familyId).length;
  out(`components/${f.familyId}.md`, `
# ${f.familyId} — ${f.family}

${LEGEND}

## خلاصه
${tbl(['شاخص', 'مقدار'], [['کامپوننت / Variant', `${f.components} / ${f.variants}`], ['موجود / جزئی / غیراستاندارد / NF / NIY / OOS', `${f.exists} / ${f.partial} / ${f.nonstandard} / ${f.nf} / ${f.niy} / ${f.oos}`], ['پیاده‌سازی (مستقل / موازی)', `${f.implementations} (${f.independentImplementations} / ${f.parallelImplementations})`], ['سطح فعلی → هدف', `${f.currentLevels || '—'} → ${f.targetLevels}`], ['Instance در Figma (EN v0.2)', f.figmaInstances], ['ردیف مهاجرت', mig], ['ریسک', f.risk]])}

## کامپوننت‌ها
${cs.map((c) => `### ${c.figId} — ${c.name}
- Figma: [${c.setId}](${c.link}) · صفحه ${c.page} · ${c.variantCount} Variant · محورها \`${c.axes}\`
- وضعیت: **${c.status}** (Phase 1: ${c.phase1Status}) · اطمینان ${c.confidence}${c.absenceReason ? ' · دلیل نبود: ' + c.absenceReason : ''}
${c.revalidation ? '- [واقعیت] اعتبارسنجی مجدد: ' + c.revalidation : ''}
- بخش‌های Figma: ${Object.entries(c.figmaSections).map(([k, v]) => `${k} ${v}`).join('، ') || '—'} · فیچرهای کد: ${c.codeFeatures.join('، ') || '—'}
- درخت داخلی Figma: ${c.nestedFigmaChildren.join('، ') || '— (اتمی)'}${c.reusedAsChildBy.length ? ' · فرزندِ: ' + c.reusedAsChildBy.join('، ') : ''}
- سطح هدف: **${c.targetLevel}** — ${c.targetWhy}
- [کاندید] Canonical: ${c.canonical || '—'}
- بصری: ${c.visualVerification}${c.visualDiffs.length ? ' · ' + c.visualDiffs.join(' ') : ''}

${c.implementations.length ? tbl(['IMP', 'نام', 'نقش', 'سطح', 'فایل', 'مصرف', 'Identity', 'Token/Raw', 'امتیاز', '[پیشنهاد] اقدام'], c.implementations.map((i) => [i.implId, i.name, i.role, i.level, `${i.file}:${i.line}`, i.uses, i.identityStatus, `${i.tokenRefs}/${i.rawVisuals}`, i.score, i.action])) : '_پیاده‌سازی ندارد._'}
${c.innerParts.length ? '\n**اجزای داخلی:**\n\n' + tbl(['جزء', 'IMP والد', 'وضعیت', 'از طریق'], c.innerParts.map((r) => [r.child, r.parentImpl || '—', r.status, r.via])) : ''}
`).join('\n')}

## [پیشنهاد] اصلاح، استخراج و ادغام
${cs.filter((c) => c.parallelCount || c.implementations.some((i) => /PROMOTE|MOVE/.test(i.action))).map((c) => `- ${c.name}: ${c.implementations.filter((i) => i.action !== 'KEEP_AS_PART' && i.action !== 'KEEP').map((i) => `${i.name} → ${i.action}`).join('، ')} (${c.migrationCallSites} call site، ریسک ${c.regressionRisk})`).join('\n') || '- اقدام ادغامی لازم نیست.'}

## وابستگی‌ها و معیار پذیرش
- پیش‌نیاز: BL-001 (Identity)، BL-003 (Token فیچری) ${f.targetLevels.includes('L2') ? '، خانواده‌های L1 فرزند' : ''}.
- معیار پذیرش: یک Canonical در سطح هدف، Identity با fileKey مرجع، بدون Raw ثبت‌نشده، Golden بازبینی‌شده، EN/FA و Light/Dark، همه call siteهای \`data/migration-targets.csv\` این خانواده مهاجرت‌شده.
- ریسک: ${f.risk}. شواهد: \`data/component-master-registry.json\`، \`data/inner-part-coverage.csv\`، \`evidence/figma-anatomy.json\`.
`);
}
console.log('reports written; backlog', BL.length);
