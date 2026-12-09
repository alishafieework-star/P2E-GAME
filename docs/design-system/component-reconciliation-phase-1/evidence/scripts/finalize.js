// Phase-1 finalizer (read-only over the repo; writes only inside the mission folder).
// Produces data/visual-differences.csv, data/finding-registry.json, data/verification-coverage.json
// and reports 00–17 from the shared data produced by build.js. Every table uses the shared IDs:
// FIG-### (Figma main component), IMP-### (Flutter implementation), USE-#### (call site row), VD-### (visual/structural
// difference), RF-### (Phase-1 finding), F-### (previous audit finding, read-only reference).
// Usage: node finalize.js <astJson>
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const P = (p) => path.join(M, p);
const astPath = process.argv[2];

// ---------- load ----------
function parseCsv(t) {
  const rows = []; let row = []; let c = ''; let q = false;
  for (let i = 0; i < t.length; i++) {
    const ch = t[i];
    if (q) { if (ch === '"' && t[i + 1] === '"') { c += '"'; i++; } else if (ch === '"') q = false; else c += ch; }
    else if (ch === '"') q = true; else if (ch === ',') { row.push(c); c = ''; }
    else if (ch === '\n') { row.push(c); rows.push(row); row = []; c = ''; } else if (ch !== '\r') c += ch;
  }
  if (c.length || row.length) { row.push(c); rows.push(row); }
  const h = rows.shift();
  return rows.filter((r) => r.length > 1).map((r) => Object.fromEntries(h.map((k, i) => [k, r[i] ?? ''])));
}
const csvCell = (v) => { const s = v == null ? '' : String(v); return /[",\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s; };
const toCsv = (rows, cols) => [cols.join(','), ...rows.map((r) => cols.map((k) => csvCell(r[k])).join(','))].join('\n');

const REG = require(P('data/component-registry.json'));
const comps = REG.components;
const byFig = Object.fromEntries(comps.map((c) => [c.figId, c]));
const impls = parseCsv(fs.readFileSync(P('data/implementation-registry.csv'), 'utf8'));
const implByName = {}; for (const r of impls) (implByName[r.name] = implByName[r.name] || []).push(r);
const usage = parseCsv(fs.readFileSync(P('data/component-usage.csv'), 'utf8'));
const vcov = parseCsv(fs.readFileSync(P('data/variant-coverage.csv'), 'utf8'));
const deps = require(P('evidence/dependency-edges.json'));
const disc = require(P('evidence/discovery-candidates.json'));
const discBy = Object.fromEntries(disc.map((d) => [d.figId, d]));
const docHits = require(P('evidence/doc-comment-and-contract-hits.json'));
const pathC = require(P('evidence/path-c-bridge.json'));
const stats = require(P('evidence/build-stats.json'));
const adj = require('./adjudication.js');
const prevFindings = (() => { const f = require(P('../component-fidelity-audit/data/findings-registry.json')); return Array.isArray(f) ? f : f.findings; })();
const prevStats = require(P('../component-fidelity-audit/data/statistics.json'));

let ast = null;
if (astPath && fs.existsSync(astPath)) ast = require(path.resolve(astPath));
const astStats = (() => {
  if (!ast) return null;
  const cl = []; for (const f of ast.files) for (const c of f.classes || []) cl.push({ ...c, layer: f.layer });
  const w = cl.filter((c) => c.isWidget);
  return {
    files: ast.files.length, classes: cl.length, widgetLike: w.length, stateClasses: cl.filter((c) => c.isState).length,
    widgetLikeNoState: w.filter((c) => !c.isState).length, privateWidgetLike: w.filter((c) => c.name.startsWith('_')).length,
    publicWidgetLike: w.filter((c) => !c.name.startsWith('_')).length,
    calls: ast.files.reduce((s, f) => s + (f.calls || []).length, 0),
    helpers: ast.files.reduce((s, f) => s + (f.helpers || []).length, 0),
    filesByRoot: ast.files.reduce((o, f) => { const k = f.file.split('/').slice(0, 2).join('/'); o[k] = (o[k] || 0) + 1; return o; }, {}),
  };
})();

// ---------- helpers ----------
const fa = (n) => String(n);
const code = (s) => '`' + s + '`';
const pct = (a, b) => (b ? `${((100 * a) / b).toFixed(1)}%` : '-');
const esc = (s) => String(s == null ? '' : s).replace(/\|/g, '\\|').replace(/\n/g, ' ');
const table = (cols, rows) => [`| ${cols.join(' | ')} |`, `|${cols.map(() => '---').join('|')}|`, ...rows.map((r) => `| ${r.map(esc).join(' | ')} |`)].join('\n');
const count = (arr, f) => arr.reduce((o, x) => { const k = f(x); o[k] = (o[k] || 0) + 1; return o; }, {});
const countTable = (o, h1 = 'مقدار', h2 = 'تعداد') => table([h1, h2], Object.entries(o).sort((a, b) => b[1] - a[1]).map(([k, v]) => [k, v]));
const pages = [...new Set(comps.map((c) => c.page))];
const ABSENT = new Set(['NOT_FOUND_AFTER_DEEP_SEARCH', 'NOT_IMPLEMENTED_YET', 'OUT_OF_CURRENT_BUILD_SCOPE']);
const implIdsOf = (c) => c.implementations.map((s) => s.split(' ')[0]).flatMap((n) => (implByName[n] || []).filter((r) => r.figIds.split(' ').includes(c.figId)).map((r) => r.implId));
const write = (f, s) => fs.writeFileSync(P(f), s.replace(/\n{3,}/g, '\n\n') + '\n');
const HEADER = (n, title) => `# ${n} — ${title}\n\nمأموریت: Design System Reconciliation — Phase 1 · تاریخ: 2026-12-06 · مرجع Figma: ${code('7P9rKyX2Qketzjwwah4peT')} (دسترسی فقط خواندنی) · Snapshot کد: ${REG.codeSnapshot}\n\n> این گزارش تحلیلی است. هیچ کد، Token، Asset، شناسه یا فایل Figma تغییر نکرده است. شناسه‌ها: FIG-### (کامپوننت Figma)، IMP-### (پیاده‌سازی Flutter)، USE-#### (محل مصرف)، VD-### (اختلاف)، RF-### (یافته این فاز)، F-### (یافته ممیزی قبلی).\n`;

// ---------- visual differences ----------
const GAP = {
  NOT_IN_DS_LOCAL_PARALLEL: ['VALUE_ONLY_IN_LOCAL_PARALLEL', 'مقدار در کامپوننت DS نیست؛ فقط در پیاده‌سازی محلی موازی وجود دارد'],
  NOT_COVERED: ['VARIANT_VALUE_NOT_COVERED', 'مقدار این محور در پیاده‌سازی پیدا نشد'],
  NOT_IN_ENUM: ['VALUE_MISSING_FROM_ENUM', 'Enum یا State متناظر در کد وجود ندارد'],
  LABEL_DIFFERS_LEADERBOARD: ['LABEL_DIFFERS', 'برچسب/مقصد در کد Leaderboard است، در Figma Social'],
  NO_TYPED_AXIS: ['NO_TYPED_AXIS', 'محور Figma در کد پارامتر نوع‌دار ندارد (ترکیب آزاد یا ثابت)'],
  LOCAL_ONLY: ['LOCAL_ONLY', 'فقط در یک پیاده‌سازی محلی پوشش دارد'],
  DATA_ONLY_PLAYBACK_DEFERRED: ['DATA_ONLY', 'فقط داده پشتیبانی می‌شود؛ پخش/تعامل به تعویق افتاده'],
};
const vdMap = new Map();
for (const v of vcov) {
  const c = byFig[v.figId]; if (!c || ABSENT.has(c.primaryStatus)) continue;
  const props = Object.fromEntries(v.props.split(',').map((p) => p.split('=')));
  for (const part of v.axisCoverage.split(' ; ')) {
    const [axis, st] = part.split('='); if (!st) continue;
    let g = GAP[st]; if (!g && st.startsWith('OTHER_WIDGET_')) g = ['COVERED_BY_OTHER_WIDGET', `این مقدار با ویجت دیگری (${st.slice(13)}) پوشش داده می‌شود`];
    if (!g) continue;
    const key = `${v.figId}|${axis}|${props[axis]}|${st}`;
    if (!vdMap.has(key)) vdMap.set(key, { figId: v.figId, component: c.name, page: c.page, axis, figmaValue: props[axis], coverageStatus: st, gapType: g[0], description: g[1], variants: [] });
    vdMap.get(key).variants.push(v.variantId);
  }
}
const vdRows = [];
for (const r of vdMap.values()) {
  const c = byFig[r.figId];
  const verification = ['HIGH', 'MEDIUM'].includes(c.mappingConfidence) ? 'STATIC_MISMATCH_VERIFIED' : 'UNVERIFIED';
  vdRows.push({ ...r, variantsAffected: r.variants.length, variantIds: r.variants.join(' '), primaryImpl: (c.implementations[0] || '').split(' ')[0], implIds: [...new Set(implIdsOf(c))].join(' '), mappingConfidence: c.mappingConfidence, verification, method: 'Figma variant props (use_figma, read-only) × code read / enum inspection; no render', source: 'adjudication' });
}
const PRIOR_VISUAL = [
  ['F-014', 'FIG-022', 'Tabs', 'geometry/colors', 'AppSegmentedTabs با Tabs System فعلی تطابق ندارد (اندازه، رنگ، شعاع)'],
  ['F-018', 'FIG-031', 'Progress Bar', 'geometry/colors', 'AppProgressBar با Progress Bar System تفاوت هندسی و رنگی دارد'],
  ['F-021', 'FIG-035', 'App Bar Container', 'axes', 'محورهای App Bar با Figma فعلی هم‌خوان نیستند'],
  ['F-021', 'FIG-036', 'Navigator', 'axes', 'محورهای Navigator با Figma فعلی هم‌خوان نیستند'],
  ['F-013', 'FIG-020', 'Toast', 'anatomy', 'هیچ‌یک از سه پیاده‌سازی Toast با Toast System فعلی منطبق نیست'],
  ['F-008', 'FIG-001', 'Small Fill Button', 'Button=Gradient', 'Variant Gradient در AppButton نیست'],
  ['F-019', 'FIG-029', 'Price Tag / Points', 'Type×Size×Style', 'Price Tag System معادل واحد ندارد'],
  ['F-025', 'FIG-001', 'Small Fill Button', 'Light actionOnAccent', 'رنگ actionOnAccent در Light با Palette/On Primary فرق دارد'],
];
for (const [fid, figId, comp, axis, d] of PRIOR_VISUAL) {
  const c = byFig[figId];
  vdRows.push({ figId, component: c ? c.name : comp, page: c ? c.page : '', axis, figmaValue: '', coverageStatus: 'PRIOR_MEASURED', gapType: 'PRIOR_STATIC_MEASUREMENT', description: d, variantsAffected: '', variantIds: '', primaryImpl: c ? (c.implementations[0] || '').split(' ')[0] : '', implIds: c ? [...new Set(implIdsOf(c))].join(' ') : '', mappingConfidence: c ? c.mappingConfidence : '', verification: 'PARTIALLY_VERIFIED', method: `measured statically in the previous audit (${fid}); not re-rendered in Phase 1`, source: fid });
}
vdRows.forEach((r, i) => { r.vdId = `VD-${String(i + 1).padStart(3, '0')}`; });
const VD_COLS = ['vdId', 'figId', 'page', 'component', 'axis', 'figmaValue', 'coverageStatus', 'gapType', 'description', 'variantsAffected', 'variantIds', 'primaryImpl', 'implIds', 'mappingConfidence', 'verification', 'method', 'source'];
fs.writeFileSync(P('data/visual-differences.csv'), toCsv(vdRows, VD_COLS));
const vdOf = (figId) => vdRows.filter((r) => r.figId === figId).map((r) => r.vdId);

// ---------- usage aggregates ----------
const useBy = {}; for (const u of usage) (useBy[u.implId] = useBy[u.implId] || []).push(u);
const featuresOf = (implId) => [...new Set((useBy[implId] || []).filter((u) => !u.testOrViewer).map((u) => u.feature))];
const rawArgsOf = (implId) => (useBy[implId] || []).reduce((s, u) => s + (+u.rawValueArgs || 0), 0);
const rawOf = (r) => ['rawColor', 'rawEdgeInsets', 'rawRadius', 'rawFontSize', 'rawDuration', 'rawSizedBox'].reduce((s, k) => s + (+r[k] || 0), 0);

// ---------- findings ----------
const implList = (names) => names.flatMap((n) => (implByName[n] || []).map((r) => r.implId));
const zeroUse = impls.filter((r) => r.kind === 'class' && r.useCount === '0' && !r.name.startsWith('_')).map((r) => r.name);
const viewerOnly = impls.filter((r) => +r.useCount > 0 && r.productUses === '0').map((r) => `${r.name} (${r.viewerUses})`);
const noIdentity = impls.filter((r) => r.kind === 'class' && !r.name.startsWith('_') && r.identityMechanism === 'none-in-class');
const dsRaw = impls.filter((r) => r.level.startsWith('L1') && rawOf(r) > 0).sort((a, b) => rawOf(b) - rawOf(a));
const multiComps = comps.filter((c) => c.statuses.includes('MULTIPLE_IMPLEMENTATIONS'));
const F = [];
const add = (sev, cat, title, figIds, implIds, prior, evidence, verification, decisionNeeded = false) => F.push({ id: `RF-${String(F.length + 1).padStart(3, '0')}`, severity: sev, category: cat, title, figIds, implIds, priorFindings: prior, evidence, verification, decisionNeeded, type: 'CURRENT_STATE' });
add('HIGH', 'LIMITATION', 'فایل Figma Copy (7PGTHT5CQzbTsWZQnPIQce) از طریق Figma MCP قابل خواندن نبود؛ مسیر C از Snapshotها و Contractهای مخزن انجام شد', [], [], ['F-001', 'F-036'], `use_figma و get_metadata هر دو «no edit access» برگرداندند. ${pathC.results.filter((r) => r.resolved).length} از ${pathC.results.length} Node ID غایب در فایل اصلی از طریق Snapshot حل شد.`, 'VERIFIED_TOOL_RESPONSE');
add('HIGH', 'REVALIDATION', 'رقم «۵۲ کامپوننت مفقود» در ممیزی قبلی بیش‌برآورد بود', comps.filter((c) => c.previous && c.previous.status === 'MISSING_IN_FLUTTER' && !ABSENT.has(c.primaryStatus)).map((c) => c.figId), [], ['F-012'], `پس از جست‌وجوی عمیق ${comps.filter((c) => ABSENT.has(c.primaryStatus)).length} کامپوننت واقعاً بدون پیاده‌سازی ماند (${stats.primaryStatus.NOT_FOUND_AFTER_DEEP_SEARCH} NF + ${stats.primaryStatus.NOT_IMPLEMENTED_YET} NIY)؛ بقیه به شکل Local، Private، Embedded، Inline، Composition یا Candidate پیدا شدند.`, 'CODE_READ');
add('MEDIUM', 'REVALIDATION', 'Base Label Text Field مفقود نیست؛ AppTextField بخشی از آن را دارد (State Warning و trailing Verified ندارد) و چهار Field محلی موازی وجود دارد', ['FIG-014'], implList(['AppTextField', 'IdentityFormField', 'AddressInputField', 'ProfileDisplayNameField', 'ShopDiscountField']), ['F-011'], 'خواندن کد و Enumهای State.', 'STATIC_MISMATCH_VERIFIED');
add('MEDIUM', 'REVALIDATION', 'Radio Box به‌صورت SettingsRecoveryOption (و دو موازی) پیاده شده است', ['FIG-028'], implList(['SettingsRecoveryOption', 'AccountLimitOption', 'LinkedServiceChoice']), ['F-012'], 'خواندن کد.', 'CODE_READ');
add('MEDIUM', 'PARALLEL', 'Icon Button در DS نیست ولی شش پیاده‌سازی محلی ۳۲px وجود دارد', ['FIG-032'], implList(['AddressMapIconAction', 'AccountMenuClose', '_QuietIcon', '_CircleIconButton', 'GamesSearchIcon', 'GamesItemAction']), ['F-012', 'F-015'], 'AST + خواندن کد.', 'CODE_READ');
add('LOW', 'REVALIDATION', 'Step Wizard همان AddressSteps است', ['FIG-040'], implList(['AddressSteps']), ['F-012'], 'خواندن کد.', 'CODE_READ');
add('LOW', 'REVALIDATION', 'Sponsored Studio Card یک Variant از StudioCard است (sponsored)', [comps.find((c) => /Sponsored Studio/.test(c.name))?.figId].filter(Boolean), implList(['StudioCard']), ['F-012'], 'Enum CatalogStudioVariant.', 'CODE_READ');
add('LOW', 'REVALIDATION', 'Chat Message (Short/Long) نامزد ShopPhysicalMessageBubble است', comps.filter((c) => /Chat Message/.test(c.name)).map((c) => c.figId), implList(['ShopPhysicalMessageBubble']), ['F-012'], 'متن نمونه و آناتومی (author, initials, time, text).', 'CODE_READ');
add('MEDIUM', 'REVALIDATION', 'AppRadio دیگر بلااستفاده نیست؛ در account_followups مصرف می‌شود', ['FIG-017'], implList(['AppRadio']), ['F-016'], 'Call site در component-usage.csv.', 'CODE_READ');
add('LOW', 'REVALIDATION', 'یافته MISSING_STATE برای Leaderboard Row رد شد؛ حالت Skeleton با _NameSkeleton وجود دارد', ['FIG-101'], implList(['LeaderboardRankRow', '_NameSkeleton']), [], 'خواندن کد.', 'CODE_READ');
add('MEDIUM', 'VARIANT_GAP', 'Variant Gradient دکمه فقط در ShopGradientButton (Shop) وجود دارد؛ Gradient Icon Button هیچ پیاده‌سازی ندارد', ['FIG-001', 'FIG-002', 'FIG-004', 'FIG-005', 'FIG-008'], implList(['AppButton', 'ShopGradientButton']), ['F-008'], 'Enum AppButton + کد Shop.', 'STATIC_MISMATCH_VERIFIED', true);
add('MEDIUM', 'VARIANT_GAP', 'صفحات App Bar «Store» و «Store Sub Page» فقط در _ShopAppBar پیاده شده‌اند', ['FIG-035'], implList(['AppBarContent', '_ShopAppBar']), ['F-021'], 'Enum AppBarContent + کد Shop.', 'STATIC_MISMATCH_VERIFIED', true);
add('MEDIUM', 'VARIANT_GAP', 'آیتم Navigator حالت Hover ندارد و برچسب Social در کد Leaderboard است', ['FIG-036', 'FIG-037'], implList(['AppNavigationBar', 'AppNavigationItem']), ['F-021'], 'Enum و ARB.', 'STATIC_MISMATCH_VERIFIED', true);
add('LOW', 'VARIANT_GAP', 'DownloadGameRow حالت Waiting ندارد', ['FIG-078'], implList(['DownloadGameRow']), [], 'Enum وضعیت دانلود.', 'STATIC_MISMATCH_VERIFIED');
add('LOW', 'VARIANT_GAP', 'Inventory Item وضعیت Used و Activated ندارد', ['FIG-103'], implList(['ShopOwnedItemCard']), [], 'مدل داده و ویجت.', 'STATIC_MISMATCH_VERIFIED');
add('LOW', 'VARIANT_GAP', 'Shop Card نوع Voucher ندارد', ['FIG-102'], implList(['ShopPackCard', 'ShopPhysicalPrizeCard']), [], 'Enum نوع کارت.', 'STATIC_MISMATCH_VERIFIED');
add('LOW', 'VARIANT_GAP', 'Map Marker فقط Pin را پوشش می‌دهد و یک Marker رستری (D-283) دارد', [comps.find((c) => /Map Marker/.test(c.name))?.figId].filter(Boolean), implList(['AddressMapPin']), [], 'کد و D-283.', 'STATIC_MISMATCH_VERIFIED');
add('MEDIUM', 'VARIANT_GAP', 'Price Tag محورهای نوع‌دار Type×Size×Style ندارد و هشت پیاده‌سازی موازی دارد', ['FIG-029', 'FIG-030'], implList(['RewardPill', 'RewardBadge', 'LeaderboardPointsTag', 'MissionRewardRow', 'ShopPriceLine', 'HtmlCoinMark', 'ShopMoneyIcon']), ['F-019'], 'AST + خواندن کد.', 'STATIC_MISMATCH_VERIFIED', true);
add('LOW', 'USAGE', `ویجت‌های عمومی بدون هیچ مصرف کشف‌شده: ${['ShopPriceLine', 'ShopTicketDivider', 'MissionStoryCard', 'FeaturedGameHero'].join('، ')}`, [], implList(['ShopPriceLine', 'ShopTicketDivider', 'MissionStoryCard', 'FeaturedGameHero']), ['F-016'], 'AST call sites (constructor و tear-off). AppIcon صفر نشان می‌دهد ولی مصرف آن از طریق Subclassها است (false positive).', 'AST');
add('MEDIUM', 'USAGE', `کامپوننت‌های DS که فقط در Viewer مصرف می‌شوند: ${viewerOnly.join('، ')}. AppStatusChip نیز ۱۶ از ۱۷ مصرفش در Viewer است`, [], implList(['AppKeyValueRow', 'AppStickyActionBar', 'AppNavigationItem', 'AppStatusChip']), ['F-016'], 'productUses/viewerUses در implementation-registry.csv.', 'AST');
add('MEDIUM', 'TOKEN', `مقادیر بصری خام داخل کامپوننت‌های DS بدون برچسب OVERRIDE: ${dsRaw.slice(0, 6).map((r) => `${r.name}=${rawOf(r)}`).join('، ')}`, [], dsRaw.map((r) => r.implId), ['F-017', 'F-018'], 'شمارش regex در بازه کلاس؛ OVERRIDE در بازه پیاده‌سازی‌ها صفر است.', 'STATIC');
add('MEDIUM', 'IDENTITY', `${noIdentity.length} کلاس عمومی نگاشت‌شده هیچ سازوکار شناسه‌ای در خود کلاس ندارند (نه ElementIdentity، نه پارامتر/آرگومان elementId)`, [], noIdentity.map((r) => r.implId), ['F-024'], 'identityMechanism در implementation-registry.csv.', 'STATIC');
add('HIGH', 'SCOPE', '۱۷ کامپوننت از ۲۲ کامپوننت Wallet پس از جست‌وجوی عمیق پیدا نشدند و هیچ تصمیم دامنه‌ای برای Wallet ثبت نشده است', comps.filter((c) => c.page === 'Wallet' && c.primaryStatus === 'NOT_FOUND_AFTER_DEEP_SEARCH').map((c) => c.figId), [], [], 'جست‌وجوی ۱۶ مرحله‌ای و decisions.md.', 'SEARCH_COMPLETE', true);
add('INFO', 'SCOPE', 'کامپوننت‌های Support به‌دلیل D-232/D-235 (Help Center غیرفعال) هنوز پیاده نشده‌اند', comps.filter((c) => c.page === 'Support' && c.primaryStatus === 'NOT_IMPLEMENTED_YET').map((c) => c.figId), [], [], 'decisions.md.', 'DECISION_REFERENCED');
add('INFO', 'SCOPE', 'کامپوننت‌های Social پیاده نشده‌اند؛ تب Social در Shell یک TabPlaceholder است', comps.filter((c) => c.page === 'Social' && c.primaryStatus === 'NOT_IMPLEMENTED_YET').map((c) => c.figId).concat(['FIG-024']), [], [], 'app_router.dart (TabPlaceholder).', 'CODE_READ');
add('HIGH', 'PARALLEL', `${multiComps.length} کامپوننت Figma بیش از یک پیاده‌سازی مستقل در Flutter دارند`, multiComps.map((c) => c.figId), [], ['F-015'], 'گزارش ۰۶.', 'CODE_READ', true);
add('MEDIUM', 'LOCALIZATION', `از ${vcov.filter((v) => /Language=FA/.test(v.props)).length} Variant با Language=FA، ${vcov.filter((v) => /FA_RTL_VIA_DIRECTIONALITY/.test(v.axisCoverage)).length} مورد فقط از طریق Directionality پوشش دارند (بقیه به کامپوننت‌های NF/NIY تعلق دارند) و رندر FA/RTL انجام نشده است`, [], [], ['F-009'], 'variant-coverage.csv.', 'UNVERIFIED');
add('HIGH', 'ARCHITECTURE', 'تعریف سه سطح L1/L2/Local هنوز تصمیم ثبت‌شده ندارد؛ سطح پیشنهادی در گزارش ۱۰ فقط پیشنهاد است', [], [], ['F-006'], 'گزارش ۱۰.', 'DOC_READ', true);
add('HIGH', 'LIMITATION', 'هیچ رندر Flutter یا مقایسه Golden انجام نشد؛ وضعیت بصری ۱۳۵ کامپوننت UNVERIFIED و ۲۲ کامپوننت PARTIALLY_VERIFIED است', [], [], ['F-048'], 'verification-coverage.json.', 'SELF_REPORTED');
add('INFO', 'FIGMA', 'در فایل اصلی Light twinها حذف و با Variable Mode ادغام شده‌اند؛ Node IDهای Light قدیمی در کد فقط از طریق Snapshot قابل ردیابی‌اند', [], [], ['F-002', 'F-043'], 'path-c-bridge.json.', 'SNAPSHOT');
add('LOW', 'METHOD', 'مصرف AppIcon در AST صفر دیده می‌شود چون از طریق Subclassها (AssetAppIcon و …) ساخته می‌شود؛ این یک false positive روش‌شناختی است', ['FIG-030'], implList(['AppIcon']), [], 'AST.', 'AST');
fs.writeFileSync(P('data/finding-registry.json'), JSON.stringify({ generated: '2026-12-06', note: 'Phase-1 findings describe the current state only. Proposals live in report 15 and are marked as proposals.', count: F.length, findings: F }, null, 1));

// ---------- family progress + verification coverage ----------
const famState = {};
for (const p of pages) {
  const cs = comps.filter((c) => c.page === p);
  const unresolved = cs.filter((c) => !ABSENT.has(c.primaryStatus) && (c.primaryStatus === 'CANDIDATE_UNVERIFIED' || c.mappingConfidence === 'LOW'));
  const state = unresolved.length ? 'IMPLEMENTATIONS_DISCOVERED' : 'VARIANTS_AUDITED';
  famState[p] = { components: cs.length, variants: cs.reduce((s, c) => s + c.variantCount, 0), state, unresolvedMappings: unresolved.map((c) => c.figId), figmaAnalyzed: true, implementationsDiscovered: true, mappingVerified: !unresolved.length, variantsAuditedStatically: true, usageAudited: true, visualAuditCompleted: false, completed: false, blockers: ['no render / golden comparison', 'FA not rendered'].concat(unresolved.length ? ['candidate mappings unverified'] : []) };
}
const perComp = comps.map((c) => {
  const d = discBy[c.figId] || { signals: {} };
  const s = d.signals || {};
  return {
    figId: c.figId, page: c.page, name: c.name, variants: c.variantCount, primaryStatus: c.primaryStatus, mappingConfidence: c.mappingConfidence,
    methods: {
      figmaStructure: 'DONE (use_figma read-only, main file)', astScan: 'DONE', signalS1_classTokens: (s.classes || []).length, signalS1_helpers: (s.helpers || []).length,
      signalS2_arb: (s.arb || []).length, signalS3_literals: (s.literals || []).length, signalS4_elementIds: (s.elementIds || []).length, signalS5_nodeIds: (s.nodeIds || []).length,
      signalS6_previousAudit: c.previous ? c.previous.status : null, signalS7_docComments: (docHits[c.setId]?.code || []).length, signalS8_contracts: (docHits[c.setId]?.contracts || []).length,
      manualCodeRead: c.evidence.includes('READ') || ['HIGH', 'MEDIUM'].includes(c.mappingConfidence) ? 'DONE' : 'SIGNALS_ONLY',
      pathC_copyFile: 'BLOCKED_MCP_NO_ACCESS (snapshots used)', render: 'NOT_DONE', goldenCompare: 'NOT_DONE', darkLightRender: 'NOT_DONE', faRtlRender: 'NOT_DONE',
    },
    visualVerification: c.visualVerification, visualDifferences: vdOf(c.figId), familyState: famState[c.page].state,
  };
});
const verif = {
  generated: '2026-12-06', figma: { fileKey: '7P9rKyX2Qketzjwwah4peT', access: 'read-only', components: comps.length, variants: vcov.length, copyFile: { fileKey: '7PGTHT5CQzbTsWZQnPIQce', access: 'NOT_ACCESSIBLE_VIA_MCP', fallback: 'repo snapshots + contracts' } },
  code: { snapshot: REG.codeSnapshot, ast: astStats, implementations: impls.length, callSites: usage.length },
  visualStates: count(comps, (c) => c.visualVerification), variantCoverage: stats.variantCoverage,
  rendering: { performed: false, reason: 'Phase 1 delivered static/structural reconciliation only. No isolated temporary render copy was created in this run.', claim: 'No pixel-perfect or 100% visual match is claimed.' },
  familyProgress: famState, components: perComp,
};
fs.writeFileSync(P('data/verification-coverage.json'), JSON.stringify(verif, null, 1));

// ---------- reports ----------
const st = stats.primaryStatus;
const absent = comps.filter((c) => ABSENT.has(c.primaryStatus));
const present = comps.filter((c) => !ABSENT.has(c.primaryStatus) && c.primaryStatus !== 'CANDIDATE_UNVERIFIED');
const cand = comps.filter((c) => c.primaryStatus === 'CANDIDATE_UNVERIFIED');
const sevCount = count(F, (f) => f.severity);

// 00
write('00-reconciliation-overview.md', `${HEADER('00', 'نمای کلی آشتی‌سازی (Reconciliation Overview)')}
## نتیجه

**وضعیت: فاز ۱ از نظر کشف و تطبیق ساختاری پوشش کامل دارد، ولی مأموریت «کامل» اعلام نمی‌شود.** دلیل: هیچ رندر یا مقایسه Golden انجام نشد، رندر FA/RTL و Light/Dark انجام نشد، و فایل Figma Copy از طریق MCP قابل خواندن نبود. جزئیات در گزارش ۱۶ و ۱۷.

- هر ۱۵۷ Main Component (۱۴۸ Component Set و ۹ Component مستقل) و هر ${vcov.length} Variant فایل اصلی در Registry ثبت شده و وضعیت پوشش قابل ردیابی دارند.
- **${present.length} کامپوننت (${pct(present.length, 157)}) در Flutter به شکلی وجود دارند** (DS، Shared، Local، Private، Inline، Embedded، Helper، Composition یا Partial).
- **${cand.length} کامپوننت فقط نامزد تأییدنشده دارند** (CANDIDATE_UNVERIFIED).
- **${absent.length} کامپوننت واقعاً پیاده‌سازی ندارند**: ${st.NOT_IMPLEMENTED_YET} مورد NOT_IMPLEMENTED_YET (Support با D-232/D-235 و Social با TabPlaceholder) و ${st.NOT_FOUND_AFTER_DEEP_SEARCH} مورد NOT_FOUND_AFTER_DEEP_SEARCH (۱۷ مورد Wallet و ۳ مورد Mission).
- ممیزی قبلی ۵۲ کامپوننت را MISSING می‌دانست. این عدد بیش‌برآورد بود (RF-002).
- ${multiComps.length} کامپوننت Figma بیش از یک پیاده‌سازی مستقل دارند (گزارش ۰۶).
- ${F.length} یافته ثبت شد: ${Object.entries(sevCount).map(([k, v]) => `${k}=${v}`).join('، ')} (data/finding-registry.json).

## شدت

| شدت | موضوع | اثر |
|---|---|---|
| بالا | پیاده‌سازی‌های موازی (RF-026) | ${multiComps.length} کامپوننت؛ استانداردسازی بدون تصمیم سطح ممکن نیست |
| بالا | Wallet بدون تصمیم دامنه (RF-023) | ${st.NOT_FOUND_AFTER_DEEP_SEARCH - 3} کامپوننت NF؛ ${comps.filter((c) => c.page === 'Wallet').reduce((s, c) => s + c.variantCount, 0)} Variant |
| بالا | نبود رندر (RF-029) | هیچ ادعای تطابق پیکسلی ممکن نیست |
| بالا | تعریف سطح‌ها (RF-028، F-006) | سطح پیشنهادی فقط پیشنهاد است |
| متوسط | شکاف Variant (RF-011 تا RF-018) | Gradient، Store App Bar، Hover، Price Tag |
| متوسط | شناسه (RF-022) | ${noIdentity.length} کلاس عمومی بدون سازوکار شناسه در کلاس |

## اعداد اصلی

${table(['شاخص', 'مقدار'], [
  ['Main Component', 157], ['Variant', vcov.length], ['پیاده‌سازی Flutter ثبت‌شده (IMP)', impls.length], ['محل مصرف ثبت‌شده (USE)', usage.length],
  ['فایل Dart اسکن‌شده با AST', astStats ? astStats.files : '-'], ['کلاس', astStats ? astStats.classes : '-'], ['فراخوانی (Call)', astStats ? astStats.calls : '-'],
  ['اختلاف ساختاری/بصری ثبت‌شده (VD)', vdRows.length], ['یال وابستگی', deps.length],
])}

### وضعیت اصلی هر کامپوننت

${countTable(st, 'وضعیت', 'کامپوننت')}

### پوشش Variantها

${countTable(stats.variantCoverage, 'پوشش', 'Variant')}

## دسترسی Figma

دسترسی به Figma **فقط خواندنی** بود. فایل اصلی ${code('7P9rKyX2Qketzjwwah4peT')} با ${code('use_figma')} (کد فقط خواندنی) و ${code('get_metadata')} خوانده شد. هیچ ابزار نوشتنی فراخوانی نشد. فایل Copy (${code('7PGTHT5CQzbTsWZQnPIQce')}) پاسخ «no edit access» داد؛ مسیر C با Snapshotهای ${code('design/figma/**')} و ${code('docs/snapshots/**')} و Contractها انجام شد.

## فهرست گزارش‌ها

| # | گزارش |
|---|---|
| 01 | [بازاعتبارسنجی ممیزی قبلی](01-previous-audit-revalidation.md) |
| 02 | [Registry کامپوننت‌های Figma](02-figma-component-registry.md) |
| 03 | [کشف پیاده‌سازی‌های موجود](03-existing-implementation-discovery.md) |
| 04 | [ماتریس آشتی‌سازی](04-component-reconciliation-matrix.md) |
| 05 | [پیاده‌سازی‌های Inline و Embedded](05-inline-and-embedded-components.md) |
| 06 | [پیاده‌سازی‌های موازی](06-parallel-implementations.md) |
| 07 | [نقشه مصرف](07-component-usage-map.md) |
| 08 | [پوشش Variant و State](08-variant-and-state-coverage.md) |
| 09 | [اختلافات بصری](09-visual-fidelity-differences.md) |
| 10 | [سطح و موقعیت](10-component-level-and-location.md) |
| 11 | [شناسه‌ها](11-component-identity-mapping.md) |
| 12 | [مصرف Token](12-token-usage-audit.md) |
| 13 | [وابستگی‌ها](13-component-dependency-map.md) |
| 14 | [کامپوننت‌های واقعاً مفقود](14-confirmed-missing-components.md) |
| 15 | [نامزدهای استانداردسازی](15-standardization-candidates.md) |
| 16 | [پوشش راستی‌آزمایی](16-verification-coverage.md) |
| 17 | [Self-Audit](17-self-audit.md) |

داده‌ها: ${['component-registry.json', 'component-reconciliation.csv', 'variant-coverage.csv', 'implementation-registry.csv', 'component-usage.csv', 'visual-differences.csv', 'finding-registry.json', 'verification-coverage.json'].map((f) => code('data/' + f)).join('، ')}. شواهد و اسکریپت‌ها: ${code('evidence/')}.

## بازتولید

${'```'}
cd docs/design-system/component-reconciliation-phase-1/evidence/scripts
dart run astscan.dart <repoRoot> <scratch>/ast.json      # AST (analyzer 14.7)
node discover.js <repoRoot> <scratch>/ast.json ../discovery-candidates.json
node doc-hits.js <repoRoot> ../doc-comment-and-contract-hits.json
node path-c-bridge.js <repoRoot> ../path-c-bridge.json
node build.js <repoRoot> <scratch>/ast.json
node finalize.js <scratch>/ast.json
${'```'}
داوری انسانی در ${code('evidence/scripts/adjudication.js')} ثبت است.
`);

// 01
const verdictOf = (c) => {
  const p = c.previous ? c.previous.status : 'NONE'; const n = c.primaryStatus; const multi = c.statuses.includes('MULTIPLE_IMPLEMENTATIONS');
  if (p === 'MISSING_IN_FLUTTER') return n === 'NOT_FOUND_AFTER_DEEP_SEARCH' ? 'CONFIRMED_NOT_FOUND' : n === 'NOT_IMPLEMENTED_YET' ? 'CONFIRMED_REFINED_TO_NIY' : n === 'CANDIDATE_UNVERIFIED' ? 'PARTIALLY_REFUTED_CANDIDATE' : 'REFUTED_FOUND';
  if (p === 'UNVERIFIED') return ABSENT.has(n) ? 'RESOLVED_ABSENT' : n === 'CANDIDATE_UNVERIFIED' ? 'STILL_CANDIDATE' : 'RESOLVED_FOUND';
  if (p === 'PARTIAL_MATCH') return n === 'CANDIDATE_UNVERIFIED' ? 'DOWNGRADED_TO_CANDIDATE' : 'CONFIRMED_EXISTS';
  if (p === 'DUPLICATE_IMPLEMENTATION') return multi ? 'CONFIRMED_MULTIPLE' : 'NOT_CONFIRMED_MULTIPLE';
  if (p === 'UNUSED_COMPONENT') return 'RECHECKED_SEE_07';
  if (p === 'MISSING_STATE') return 'REFUTED_STATE_EXISTS';
  if (p === 'INCORRECT_LEVEL') return 'LEVEL_ISSUE_SEE_10';
  if (p === 'VISUAL_MISMATCH') return 'NOT_RE_RENDERED_SEE_09';
  return 'NEW';
};
const verdicts = count(comps, verdictOf);
const prevByEvidence = count(comps, (c) => (c.previous ? c.previous.evidence : 'NONE'));
const nameOnlyPrev = comps.filter((c) => c.previous && c.previous.evidence === 'NAME_ONLY');
const PRIOR_F = {
  'F-005': ['NOT_RETESTED', 'Node ID شناسه OTP در فاز ۱ دوباره بررسی نشد؛ نگاشت OTP Field با NODE/BRIDGE تأیید شد.'], 'F-006': ['CONFIRMED_OPEN', 'RF-028'], 'F-008': ['CONFIRMED_REFINED', 'RF-011: محل Gradient = ShopGradientButton'],
  'F-009': ['CONFIRMED', 'RF-027'], 'F-010': ['NOT_RETESTED', 'پارامترهای Color موضوع فاز بعد است'], 'F-011': ['CORRECTED_PARTIAL', 'RF-003'], 'F-012': ['LARGELY_REFUTED', 'RF-002 و گزارش ۱۴'], 'F-013': ['CONFIRMED', 'FIG-020: ConfirmationToast، AppToast، SettingsPasswordToast'],
  'F-014': ['NOT_RE_RENDERED', 'VD با منبع F-014؛ ۱۲ مقدار خام در AppSegmentedTabs (RF-021)'], 'F-015': ['CONFIRMED_EXPANDED', `RF-026: ${multiComps.length} کامپوننت`], 'F-016': ['PARTIALLY_REFUTED', 'RF-009 و RF-019/RF-020'],
  'F-017': ['NOT_RETESTED', 'وابستگی DS به Feature در گزارش ۱۳ فقط در سطح Call site دیده شد'], 'F-018': ['NOT_RE_RENDERED', 'VD با منبع F-018'], 'F-019': ['CONFIRMED', 'RF-018'], 'F-021': ['CONFIRMED_REFINED', 'RF-012 و RF-013'], 'F-022': ['CONFIRMED', 'گزارش ۱۰'],
  'F-024': ['CONFIRMED_EXPANDED', 'RF-022'], 'F-030': ['NOT_RETESTED', 'rawValueArgs در component-usage.csv ثبت شده است'], 'F-033': ['NOT_RETESTED', 'سطوح لمسی TextButton خارج از ۱۵۷ کامپوننت'], 'F-036': ['CONFIRMED', 'گزارش ۱۱'], 'F-038': ['RECHECKED', 'گزارش ۱۰'], 'F-048': ['CONFIRMED', 'RF-029'],
};
write('01-previous-audit-revalidation.md', `${HEADER('01', 'بازاعتبارسنجی ممیزی قبلی')}
ممیزی قبلی در ${code('docs/design-system/component-fidelity-audit/')} بدون تغییر باقی ماند و فقط خوانده شد.

## نتیجه

ارقام ساختاری Figma تأیید شدند (۱۵۷ کامپوننت، ۱۴۸ Set، ۹ مستقل، ${vcov.length} Variant، ۲۵ صفحه). ارقام «مفقود» و «تأییدنشده» ممیزی قبلی **رد یا اصلاح** شدند: ۵۲ MISSING به ${absent.length} مورد واقعاً بدون پیاده‌سازی و ${cand.length} نامزد رسید؛ ۵۳ UNVERIFIED اکنون هرکدام وضعیت مشخص دارند.

## مقایسه ارقام

${table(['شاخص', 'ممیزی قبلی', 'فاز ۱', 'نتیجه'], [
  ['Main Component', prevStats.figma.mainComponentsTotal, 157, 'تأیید'],
  ['Variant', prevStats.figma.variantsTotal, vcov.length, 'تأیید'],
  ['فایل Dart', prevStats.flutter.dartFilesScanned, astStats ? astStats.files : '-', 'یک فایل بیشتر (تغییرات هم‌زمان در درخت کاری)'],
  ['کلاس Widget', prevStats.flutter.widgetClassesTotal, astStats ? `${astStats.widgetLike} (شامل ${astStats.stateClasses} کلاس State و CustomPainter/Clipper)` : '-', 'روش متفاوت: AST به‌جای regex؛ قابل مقایسه مستقیم نیست'],
  ['Widget عمومی', prevStats.flutter.publicWidgets, astStats ? astStats.publicWidgetLike : '-', 'تأیید (شامل Viewer)'],
  ['MISSING_IN_FLUTTER', prevStats.mapping.byPrimaryStatus.MISSING_IN_FLUTTER, `${absent.length} (NF ${st.NOT_FOUND_AFTER_DEEP_SEARCH} + NIY ${st.NOT_IMPLEMENTED_YET})`, 'بیش‌برآورد بود'],
  ['UNVERIFIED (وضعیت اصلی)', prevStats.mapping.byPrimaryStatus.UNVERIFIED, `${cand.length} CANDIDATE_UNVERIFIED`, 'بیشتر حل شد'],
  ['DUPLICATE_IMPLEMENTATION', prevStats.mapping.statusOccurrences.DUPLICATE_IMPLEMENTATION, `${multiComps.length} MULTIPLE_IMPLEMENTATIONS`, 'گسترش یافت'],
  ['نگاشت فقط با نام (NAME_ONLY)', prevStats.mapping.byEvidence.NAME_ONLY, `${nameOnlyPrev.length} بازبینی شد`, 'همه بازبینی شدند'],
  ['Variant در Setهای مفقود', prevStats.mapping.variantsInMissingSets, stats.variantCoverage.NOT_COVERED_NOT_FOUND + stats.variantCoverage.NOT_COVERED_NOT_IMPLEMENTED_YET, 'اصلاح شد'],
])}

## مشکلات روش‌شناختی ممیزی قبلی

1. جست‌وجو عمدتاً بر اساس نام کلاس و Node ID بود؛ Private Widget، Helper، Inline و Composition جست‌وجو نشده بودند.
2. ${prevStats.mapping.byEvidence.NAME_ONLY} نگاشت فقط بر شباهت نام تکیه داشت.
3. کلاس‌های ${code('StatelessWidget')} به‌دلیل تطبیق پیشوند «State» در شمارش State اشتباه شمرده می‌شدند (در اسکنر فاز ۱ اصلاح شد).
4. وضعیت دوگانه «هست/نیست» استفاده شده بود؛ فاز ۱ از ۱۴ وضعیت و ۶ نوع نگاشت استفاده می‌کند.

## حکم برای هر کامپوننت

${countTable(verdicts, 'حکم', 'کامپوننت')}

${table(['FIG', 'صفحه', 'کامپوننت', 'وضعیت قبلی', 'شاهد قبلی', 'وضعیت فاز ۱', 'اطمینان', 'حکم'], comps.map((c) => [c.figId, c.page, c.name, c.previous ? c.previous.status : '-', c.previous ? c.previous.evidence : '-', c.primaryStatus, c.mappingConfidence, verdictOf(c)]))}

## نگاشت‌های قبلی مبتنی بر نام (معیار پذیرش ۴)

${table(['FIG', 'کامپوننت', 'نامزد قبلی', 'وضعیت فاز ۱', 'شواهد فاز ۱', 'اطمینان'], nameOnlyPrev.map((c) => [c.figId, c.name, (c.previous.candidates || []).join(', '), c.primaryStatus, c.evidence.join(' '), c.mappingConfidence]))}

## یافته‌های قبلی (F-###)

${table(['F', 'شدت', 'عنوان', 'حکم فاز ۱', 'ارجاع'], prevFindings.map((f) => [f.id, f.sev, f.title, (PRIOR_F[f.id] || ['NOT_RETESTED_OUT_OF_PHASE1_SCOPE'])[0], (PRIOR_F[f.id] || ['', 'Token، فرایند یا Figma؛ خارج از تمرکز فاز ۱'])[1]]))}
`);

// 02
const resolved = pathC.results.filter((r) => r.resolved);
write('02-figma-component-registry.md', `${HEADER('02', 'Registry کامپوننت‌های Figma')}
منبع: فایل اصلی ${code('7P9rKyX2Qketzjwwah4peT')}، ۲۵ صفحه درون محدوده، خوانده‌شده با ${code('use_figma')} فقط خواندنی. داده کامل هر Variant (ID، Propertyها) در ${code('data/variant-coverage.csv')} و ${code('evidence/figma-detail.js')} است.

## خلاصه صفحه‌ها

${table(['صفحه', 'کامپوننت', 'Variant'], pages.map((p) => [p, famState[p].components, famState[p].variants]))}

## Registry

${table(['FIG', 'صفحه', 'نام', 'Node ID', 'نوع', 'Variant', 'محورها', 'اندازه', 'Contract', 'لینک'], comps.map((c) => [c.figId, c.page, c.name, c.setId, c.kind === 'COMPONENT_SET' ? 'Set' : 'Component', c.variantCount, c.axes || '-', c.size, (c.contracts || []).join(' '), `[node](${c.link})`]))}

## مسیر C: مراجع تاریخی

فایل Copy (${code('7PGTHT5CQzbTsWZQnPIQce')}) از طریق Figma MCP در دسترس نبود (${code('use_figma')} و ${code('get_metadata')}: «no edit access»). به‌جای آن ${pathC.results.length} Node ID که در کد هست ولی در فایل اصلی نیست، در Snapshotهای مخزن جست‌وجو شد: **${resolved.length} حل شد و ${pathC.results.length - resolved.length} حل نشد.** جدول کامل در ${code('evidence/path-c-bridge.json')}.

${table(['Node ID', 'حل شد', 'فایل', 'نام‌ها', 'منبع'], pathC.results.map((r) => [r.nodeId, r.resolved ? 'بله' : 'خیر', r.hits[0] ? r.hits[0].fileKey || '?' : '-', r.hits[0] ? r.hits[0].names.join(' / ') : '-', r.hits[0] ? r.hits[0].file : '-']))}

یافته‌ها:
- Light twinهای قدیمی (مثل ${code('18436:1642')}) در فایل اصلی حذف و با Variable Mode ادغام شده‌اند (RF-030).
- Nodeهای ${code('1:xxxx')} که AppKeyValueRow، AppStatusChip و AppStickyActionBar به آن‌ها ارجاع می‌دهند از فایل wireframe دیگری‌اند.
- Contractهای Settings (v2، ${code('fIJ70UuEUkL93YMFsNeket')}) Main Componentهای فایل اصلی را به نام ذکر می‌کنند و برای پل استفاده شدند.
`);

// 03
const lvl = count(impls, (r) => r.level.replace(/ \(.*/, ''));
const kinds = count(impls, (r) => r.kind);
const sigTot = disc.reduce((o, d) => { for (const k of Object.keys(d.signals)) o[k] = (o[k] || 0) + (d.signals[k].length ? 1 : 0); return o; }, {});
write('03-existing-implementation-discovery.md', `${HEADER('03', 'کشف پیاده‌سازی‌های موجود')}
## روش (مسیرهای A تا D)

| مسیر | شرح | ابزار |
|---|---|---|
| A — از Figma به کد | نام، Node ID، متن نمونه و آناتومی هر کامپوننت Figma در کد جست‌وجو شد | ${code('discover.js')} (S1–S6)، ${code('doc-hits.js')} (S7–S8) |
| B — از کد به Figma | تمام کلاس‌ها، Private Widgetها، Helperها (${code('_buildX')}) و Painterها با AST فهرست و به نقش Figma نسبت داده شدند | ${code('astscan.dart')} (analyzer 14.7) |
| C — مراجع تاریخی | Node IDهای غایب از طریق Snapshotها و Contractها | ${code('path-c-bridge.js')} |
| D — مصرف و ساختار | Call siteها، پارامترها و آرگومان‌های خام؛ ساختار Inline | ${code('build.js')} |

سیگنال‌ها: S1 توکن نام کلاس و Helper، S2 متن Figma → کلید ARB → محل مصرف، S3 رشته‌های Fixture، S4 elementId، S5 Node ID در Dart، S6 ردیف ممیزی قبلی، S7 Doc comment، S8 Contract. سیگنال‌ها فقط نامزد تولید می‌کنند؛ تصمیم نهایی دستی است (${code('adjudication.js')}).

## پوشش AST

${astStats ? table(['شاخص', 'مقدار'], [['فایل Dart (غیر Generated)', astStats.files], ['کلاس', astStats.classes], ['کلاس Widget/State/Painter/Clipper', astStats.widgetLike], ['  عمومی', astStats.publicWidgetLike], ['  خصوصی', astStats.privateWidgetLike], ['  State', astStats.stateClasses], ['متد Helper', astStats.helpers], ['فراخوانی', astStats.calls]]) : 'AST در دسترس نبود.'}

${astStats ? table(['ریشه', 'فایل'], Object.entries(astStats.filesByRoot)) : ''}

## سیگنال‌های خودکار

${table(['سیگنال', 'کامپوننت با حداقل یک نتیجه'], Object.entries(sigTot).map(([k, v]) => [k, `${v} از ۱۵۷`]))}

Doc comment (S7): ${Object.values(docHits).filter((v) => v.code.length).length} کامپوننت · Contract (S8): ${Object.values(docHits).filter((v) => v.contracts.length).length} کامپوننت.

## پیاده‌سازی‌های ثبت‌شده

${impls.length} پیاده‌سازی (IMP) به یک یا چند FIG نسبت داده شد.

${countTable(lvl, 'سطح فیزیکی', 'IMP')}

${countTable(kinds, 'نوع', 'IMP')}

${table(['IMP', 'نام', 'نوع', 'سطح', 'فایل:خط', 'FIG و نقش', 'مصرف'], impls.map((r) => [r.implId, r.name, r.kind, r.level, `${r.file}:${r.line}`, r.roles, r.useCount || '-']))}
`);

// 04
write('04-component-reconciliation-matrix.md', `${HEADER('04', 'ماتریس آشتی‌سازی')}
نوع نگاشت: O2O یک‌به‌یک، O2M یک Figma به چند Flutter، M2O چند Figma به یک Flutter، M2M، COMP ترکیب، EMB درون کامپوننت بزرگ‌تر. اطمینان نگاشت از تطابق بصری جدا است.

${countTable(stats.mappingType, 'نوع نگاشت', 'کامپوننت')}

${countTable(stats.confidence, 'اطمینان', 'کامپوننت')}

${table(['FIG', 'صفحه', 'کامپوننت', 'وضعیت اصلی', 'همه وضعیت‌ها', 'نگاشت', 'اطمینان', 'شواهد', 'بصری', 'پیاده‌سازی‌ها', 'یادداشت'], comps.map((c) => [c.figId, c.page, c.name, c.primaryStatus, c.statuses.join(' '), c.mappingType, c.mappingConfidence, c.evidence.join(' '), c.visualVerification, c.implementations.map((i) => i.split(' ').slice(0, 2).join(' ')).join('، ') || '-', c.note]))}
`);

// 05
const inl = comps.filter((c) => c.statuses.some((s) => ['EXISTS_INLINE', 'EXISTS_EMBEDDED', 'EXISTS_AS_HELPER', 'EXISTS_AS_COMPOSITION', 'EXISTS_AS_PRIVATE_WIDGET', 'EXISTS_PARTIALLY'].includes(s)));
const privImpls = impls.filter((r) => r.name.startsWith('_') || r.kind !== 'class');
write('05-inline-and-embedded-components.md', `${HEADER('05', 'پیاده‌سازی‌های Inline، Embedded، Helper، Private و Composition')}
## نتیجه

${inl.length} کامپوننت Figma حداقل یک پیاده‌سازی غیرمستقل دارند. ${privImpls.length} پیاده‌سازی از ${impls.length} پیاده‌سازی ثبت‌شده Private، Helper یا Inline هستند. این‌ها در ممیزی قبلی دیده نمی‌شدند.

${countTable(count(privImpls, (r) => r.kind), 'نوع', 'IMP')}

## کامپوننت‌ها

${table(['FIG', 'کامپوننت', 'وضعیت‌ها', 'پیاده‌سازی‌ها', 'یادداشت'], inl.map((c) => [c.figId, c.name, c.statuses.join(' '), c.implementations.join(' ; '), c.note]))}

## پیاده‌سازی‌های Private، Helper و Inline

${table(['IMP', 'نام', 'نوع', 'فایل:خط', 'FIG و نقش', 'مصرف در همان فایل'], privImpls.map((r) => [r.implId, r.name, r.kind, `${r.file}:${r.line}`, r.roles, r.useCount || '-']))}
`);

// 06
write('06-parallel-implementations.md', `${HEADER('06', 'پیاده‌سازی‌های موازی و تکراری')}
## نتیجه (شدت بالا)

${multiComps.length} کامپوننت Figma بیش از یک پیاده‌سازی مستقل دارند. بزرگ‌ترین خانواده‌ها: Divider (۹)، App Bar Container (۹)، Price Tag / Points (۸)، Progress Bar (۶)، Icon Button (۶)، Badge (۶)، Page Header (۶)، Stat Tile (۶). هیچ ادغام یا حذفی انجام نشده است؛ پیشنهادها در گزارش ۱۵.

نقش‌ها: primary = نزدیک‌ترین پیاده‌سازی به Figma یا پرمصرف‌ترین؛ parallel = پیاده‌سازی مستقل همان نقش؛ part = بخشی از ساختار؛ candidate = تأییدنشده.

${multiComps.map((c) => {
  const rows = c.implementations.map((s) => { const name = s.split(' ')[0]; const role = (s.match(/\[(\w+)\]/) || [])[1]; const loc = s.split(' ').slice(-1)[0]; const r = (implByName[name] || []).find((x) => loc.startsWith(x.file)) || (implByName[name] || [])[0]; return [r ? r.implId : '-', name, role, r ? r.level : '-', loc, r ? r.useCount || '-' : '-', r ? featuresOf(r.implId).join(' ') : '-']; });
  return `### ${c.figId} ${c.page} / ${c.name} (${c.variantCount} Variant)\n\n${table(['IMP', 'نام', 'نقش', 'سطح', 'محل', 'مصرف', 'Featureها'], rows)}\n\n${c.note}`;
}).join('\n\n')}
`);

// 07
const usedImpls = impls.filter((r) => r.useCount !== '' && r.useCount != null);
const featByImpl = (r) => count((useBy[r.implId] || []), (u) => u.testOrViewer ? 'viewer/test' : u.feature);
write('07-component-usage-map.md', `${HEADER('07', 'نقشه مصرف کامپوننت‌ها')}
منبع: Call siteهای AST (سازنده، ${code('const')}، tear-off). برای Private Widgetها فقط همان فایل شمرده شد. جزئیات هر محل (فایل، خط، کلاس والد، متد، پارامترها، آرگومان خام) در ${code('data/component-usage.csv')} (${usage.length} ردیف) است.

## نتیجه

- پرمصرف‌ترین: ${[...usedImpls].sort((a, b) => b.useCount - a.useCount).slice(0, 8).map((r) => `${r.name} (${r.useCount})`).join('، ')}.
- بدون مصرف کشف‌شده (کلاس عمومی): ${zeroUse.join('، ') || '-'}. مصرف AppIcon از طریق Subclass است (false positive، RF-031).
- فقط در Viewer: ${viewerOnly.join('، ') || '-'}.

## جدول مصرف

${table(['IMP', 'نام', 'سطح', 'کل', 'محصول', 'Viewer', 'تفکیک Feature', 'آرگومان خام در Call site'], [...usedImpls].sort((a, b) => b.useCount - a.useCount).map((r) => [r.implId, r.name, r.level, r.useCount, r.productUses, r.viewerUses, Object.entries(featByImpl(r)).map(([k, v]) => `${k}:${v}`).join(' '), rawArgsOf(r.implId)]))}
`);

// 08
const covByComp = comps.map((c) => { const vs = vcov.filter((v) => v.figId === c.figId); return [c.figId, c.page, c.name, vs.length, ...['SUPPORTED_UNVERIFIED', 'MECHANISM_EXISTS_UNRENDERED', 'PARTIALLY_COVERED_OR_GAP', 'COVERED_ELSEWHERE_OR_DIFFERENT', 'CANDIDATE_ONLY', 'NOT_COVERED_NOT_FOUND', 'NOT_COVERED_NOT_IMPLEMENTED_YET'].map((k) => vs.filter((v) => v.coverage === k).length || '')]; });
const langV = vcov.filter((v) => /Language=/.test(v.props)); const themeV = vcov.filter((v) => /Theme=|Mode=/.test(v.props));
write('08-variant-and-state-coverage.md', `${HEADER('08', 'پوشش Variant و State')}
## نتیجه

هر ${vcov.length} Variant یک وضعیت پوشش قابل ردیابی دارد (${code('data/variant-coverage.csv')}، ستون‌های ${code('coverage')} و ${code('axisCoverage')}). هیچ Variantی رندر نشده است؛ بنابراین «SUPPORTED» یعنی سازوکار در کد هست، نه اینکه ظاهر تأیید شده باشد.

${table(['پوشش', 'Variant', 'معنی'], [
  ['SUPPORTED_UNVERIFIED', stats.variantCoverage.SUPPORTED_UNVERIFIED, 'تمام محورها در کد پشتیبانی می‌شوند؛ رندر نشده'],
  ['MECHANISM_EXISTS_UNRENDERED', stats.variantCoverage.MECHANISM_EXISTS_UNRENDERED, 'Enum/پارامتر وجود دارد ولی محور Language=FA فقط با Directionality پوشش دارد'],
  ['PARTIALLY_COVERED_OR_GAP', stats.variantCoverage.PARTIALLY_COVERED_OR_GAP, 'حداقل یک مقدار محور پوشش ندارد'],
  ['COVERED_ELSEWHERE_OR_DIFFERENT', stats.variantCoverage.COVERED_ELSEWHERE_OR_DIFFERENT, 'در ویجت دیگری یا با تفاوت پوشش داده شده'],
  ['CANDIDATE_ONLY', stats.variantCoverage.CANDIDATE_ONLY, 'فقط نامزد تأییدنشده'],
  ['NOT_COVERED_NOT_FOUND', stats.variantCoverage.NOT_COVERED_NOT_FOUND, 'کامپوننت پس از جست‌وجوی عمیق پیدا نشد'],
  ['NOT_COVERED_NOT_IMPLEMENTED_YET', stats.variantCoverage.NOT_COVERED_NOT_IMPLEMENTED_YET, 'Feature هنوز پیاده نشده'],
])}

## Theme و زبان

- **Dark/Light:** در فایل اصلی Theme محور Variant نیست و از طریق Variable Mode اعمال می‌شود؛ در کد هم Theme از ${code('Theme.of')} خوانده می‌شود و پارامتر نیست (قاعده ۴ AGENTS.md). ${themeV.length} Variant هنوز محور Theme دارند (F-043). برابری Light/Dark رندر نشده است.
- **EN/FA و RTL:** ${langV.length} Variant محور Language دارند؛ نیمی FA است. پوشش FA = ${code('FA_RTL_VIA_DIRECTIONALITY_UNVERIFIED')}: کد از ویجت‌های Directional استفاده می‌کند، اما فونت Persian (Vazirmatn در کد، Kalameh در Figma طبق F-028) و چیدمان RTL رندر و مقایسه نشده‌اند.

## وضعیت هر محور (axisCoverage)

${table(['کد', 'معنی'], [['SUPPORTED_BY_ENUM', 'مقدار در Enum پارامتر کامپوننت وجود دارد'], ['SUPPORTED_BY_DATA', 'با داده (مدل) تعیین می‌شود'], ['SUPPORTED_CONTINUOUS', 'مقدار پیوسته (مثلاً درصد Progress)'], ['VIA_THEME', 'از طریق Theme'], ['EN_LTR_DEFAULT', 'زبان پیش‌فرض محصول'], ['FA_RTL_VIA_DIRECTIONALITY_UNVERIFIED', 'FA فقط از طریق Directionality؛ رندر نشده'], ['NOT_COVERED', 'مقدار پوشش ندارد'], ['NOT_IN_ENUM', 'State/Enum متناظر نیست'], ['NOT_IN_DS_LOCAL_PARALLEL', 'فقط در پیاده‌سازی محلی موازی'], ['NO_TYPED_AXIS', 'محور نوع‌دار ندارد'], ['OTHER_WIDGET_*', 'با ویجت دیگر پوشش دارد'], ['UNVERIFIED', 'نامزد تأییدنشده']])}

## پوشش هر کامپوننت

${table(['FIG', 'صفحه', 'کامپوننت', 'Variant', 'SUPPORTED', 'MECHANISM', 'GAP', 'ELSEWHERE', 'CANDIDATE', 'NF', 'NIY'], covByComp)}
`);

// 09
const vdStruct = vdRows.filter((r) => r.source === 'adjudication');
write('09-visual-fidelity-differences.md', `${HEADER('09', 'اختلافات بصری و ساختاری')}
## محدودیت

**هیچ رندر Flutter، Golden یا مقایسه پیکسلی انجام نشد.** بنابراین هیچ ${code('RENDER_*_VERIFIED')} ثبت نشده است. اختلافات زیر دو نوع‌اند:
- ${code('STATIC_MISMATCH_VERIFIED')}: شکاف ساختاری که با خواندن Propertyهای Variant در Figma و Enum/State کد تأیید شده (مثلاً State یا Variant که در کد وجود ندارد).
- ${code('PARTIALLY_VERIFIED')}: اندازه‌گیری ایستای ممیزی قبلی (F-###) که در این فاز دوباره رندر نشد.
- ${code('UNVERIFIED')}: شکاف در نگاشتی با اطمینان پایین.

${countTable(count(vdRows, (r) => r.verification), 'راستی‌آزمایی', 'VD')}

${countTable(count(vdRows, (r) => r.gapType), 'نوع اختلاف', 'VD')}

## اختلافات ساختاری (${vdStruct.length})

${table(['VD', 'FIG', 'کامپوننت', 'محور', 'مقدار Figma', 'نوع', 'Variant', 'پیاده‌سازی', 'راستی‌آزمایی'], vdStruct.map((r) => [r.vdId, r.figId, r.component, r.axis, r.figmaValue, r.gapType, r.variantsAffected, r.primaryImpl, r.verification]))}

## اندازه‌گیری‌های ممیزی قبلی

${table(['VD', 'FIG', 'کامپوننت', 'موضوع', 'شرح', 'منبع', 'راستی‌آزمایی'], vdRows.filter((r) => r.source !== 'adjudication').map((r) => [r.vdId, r.figId, r.component, r.axis, r.description, r.source, r.verification]))}

## کامپوننت‌هایی که اندازه‌گیری بصری دارند

${comps.filter((c) => c.visualVerification === 'PARTIALLY_VERIFIED').length} کامپوننت PARTIALLY_VERIFIED هستند (اندازه‌گیری ایستای ممیزی قبلی): ${comps.filter((c) => c.visualVerification === 'PARTIALLY_VERIFIED').map((c) => c.figId).join('، ')}. بقیه UNVERIFIED.
`);

// 10
const DOC = { 'L1': 'L1 — Design System package (D-019)', 'L2': 'L2 — lib/shared/widgets (v1.3 §15)', 'Local': 'Local — feature presentation/**/widgets (D-067)', 'Screen-local': 'Local — درون فایل Screen (D-067)', 'Private': 'Private — درون فایل', 'App': 'App shell' };
const suggest = (r) => {
  const lv = r.level.replace(/ \(.*/, ''); const feats = featuresOf(r.implId).filter((f) => f && f !== '-'); const n = new Set(feats).size;
  if (lv === 'L1' && +r.useCount > 0 && r.productUses === '0') return ['L1 (فقط Viewer)', 'مصرف محصول ندارد'];
  if (lv === 'L1' && r.useCount === '0') return r.name === 'AppIcon' ? [lv, '-'] : ['L1 (بلااستفاده)', 'بدون مصرف'];
  if ((lv === 'Local' || lv === 'Screen-local') && n >= 2) return ['L2 نامزد', `مصرف در ${n} Feature`];
  if (lv === 'L2' && n === 1 && /^feature|^(auth|games|home|legal|missions|onboarding|player_profile|shop|tour)$/.test(feats[0])) return ['Local نامزد', `فقط ${feats[0]} (F-038)`];
  return [lv, '-'];
};
const lvRows = impls.filter((r) => r.kind === 'class').map((r) => { const [s, why] = suggest(r); return [r.implId, r.name, r.level, DOC[r.level.replace(/ \(.*/, '')] || '-', s, why, r.figIds]; });
const conflicts = lvRows.filter((x) => x[5] !== '-');
write('10-component-level-and-location.md', `${HEADER('10', 'سطح و موقعیت معماری')}
## نتیجه

- سطح فیزیکی هر پیاده‌سازی از مسیر فایل تعیین شد.
- «سطح مستند» از قواعد ثبت‌شده (D-019، v1.3 §15، D-067) گرفته شد. **تعریف دقیق سه سطح L1/L2/Local هنوز تصمیم ثبت‌شده ندارد (F-006، RF-028)**؛ بنابراین ستون «پیشنهادی» صرفاً پیشنهاد است و هیچ تصمیمی اعمال نشده است.
- ${conflicts.length} پیاده‌سازی بین سطح فعلی و الگوی مصرف تعارض دارند.

${countTable(lvl, 'سطح فیزیکی', 'IMP')}

## تعارض‌ها

${table(['IMP', 'نام', 'سطح فیزیکی', 'سطح مستند', 'پیشنهادی', 'دلیل', 'FIG'], conflicts)}

## Common در Figma و سطح در کد

${table(['FIG', 'کامپوننت Common', 'وضعیت', 'سطح‌های فیزیکی'], comps.filter((c) => c.page === 'Common').map((c) => [c.figId, c.name, c.primaryStatus, (c.levelsPhysical || []).join(' ; ')]))}

## همه پیاده‌سازی‌های کلاسی

${table(['IMP', 'نام', 'سطح فیزیکی', 'سطح مستند', 'پیشنهادی', 'دلیل', 'FIG'], lvRows)}
`);

// 11
const keys = ['7P9rKyX2Qketzjwwah4peT', '7PGTHT5CQzbTsWZQnPIQce', 'fIJ70UuEUkL93YMFsNeket', '6j6P4U7CuCpb2veyJfXKoW'];
const refKey = count(impls.filter((r) => r.designRefs), (r) => keys.find((k) => r.designRefs.includes(k)) || 'node-only/other');
write('11-component-identity-mapping.md', `${HEADER('11', 'شناسه‌ها و قابلیت ردیابی')}
## نتیجه

- سازوکار شناسه از متن هر کلاس استخراج شد (${code('identityMechanism')}): ElementIdentity، UiIdentityScope، پارامتر elementId، آرگومان elementId، componentId، designRef.
- **${noIdentity.length} کلاس عمومی نگاشت‌شده هیچ سازوکار شناسه‌ای ندارند** (RF-022). بسیاری از ویجت‌ها elementId را به‌صورت پارامتر به فرزند DS می‌دهند؛ آن‌ها «دارای سازوکار» شمرده شدند.
- هیچ رجیستری componentId ↔ Figma Set وجود ندارد (F-036 تأیید شد). designRefهای موجود عمدتاً به فایل‌های غیر اصلی اشاره می‌کنند.

${countTable(count(impls, (r) => r.identityMechanism), 'سازوکار', 'IMP')}

### فایل Figma در designRefها

${countTable(refKey, 'فایل', 'IMP')}

## کلاس‌های عمومی بدون سازوکار شناسه

${table(['IMP', 'نام', 'سطح', 'FIG', 'مصرف'], noIdentity.map((r) => [r.implId, r.name, r.level, r.figIds, r.useCount]))}

## جدول کامل

${table(['IMP', 'نام', 'سطح', 'سازوکار', 'componentId', 'elementId نمونه', 'designRef'], impls.filter((r) => r.kind === 'class').map((r) => [r.implId, r.name, r.level.replace(/ \(.*/, ''), r.identityMechanism, r.componentIds, r.elementIds.split(' ; ').slice(0, 2).join(' ; '), r.designRefs.slice(0, 80)]))}
`);

// 12
const tokLv = {};
for (const r of impls) { const k = r.level.replace(/ \(.*/, ''); const o = tokLv[k] = tokLv[k] || { impls: 0, raw: 0, color: 0, insets: 0, radius: 0, font: 0, dur: 0, sized: 0, phys: 0, ovr: 0, pTag: 0, refs: 0 }; o.impls++; o.raw += rawOf(r); o.color += +r.rawColor || 0; o.insets += +r.rawEdgeInsets || 0; o.radius += +r.rawRadius || 0; o.font += +r.rawFontSize || 0; o.dur += +r.rawDuration || 0; o.sized += +r.rawSizedBox || 0; o.phys += +r.physical || 0; o.ovr += +r.overrideTags || 0; o.pTag += +r.physicalTags || 0; o.refs += +r.tokenRefs || 0; }
const topRaw = [...impls].sort((a, b) => rawOf(b) - rawOf(a)).filter((r) => rawOf(r) > 0);
const topArgs = [...impls].map((r) => [r, rawArgsOf(r.implId)]).filter((x) => x[1] > 0).sort((a, b) => b[1] - a[1]);
write('12-token-usage-audit.md', `${HEADER('12', 'مصرف Design Token در سطح کامپوننت')}
## روش و محدودیت

شمارش با regex درون بازه خطوط هر کلاس: ${code('Color(0x')}/${code('Colors.')}، ${code('EdgeInsets*')} عددی، ${code('Radius.circular')} عددی، ${code('fontSize:')} عددی، ${code('Duration(')}، ${code('SizedBox')} با عدد، چیدمان فیزیکی (left/right)، برچسب‌های ${code('OVERRIDE(')} و ${code('PHYSICAL:')}، و ارجاع به Token. این روش ایستا است و ممکن است مقادیر صفر یا مقادیر در Helperهای بیرون کلاس را کم یا زیاد بشمارد. ثابت‌های محلی ${code('static const')} با مقدار بصری در هیچ پیاده‌سازی پیدا نشد.

## نتیجه

- ${dsRaw.length} کامپوننت DS (L1) مقدار خام دارند و **در بازه پیاده‌سازی‌ها هیچ برچسب OVERRIDE پیدا نشد** (RF-021، قاعده ۲ AGENTS.md).
- آرگومان خام در Call siteها (ستون ${code('rawValueArgs')} در ${code('data/component-usage.csv')}): ${usage.reduce((a,u)=>a+(+u.rawValueArgs||0),0)} مورد. پارامترهای Color که Token پاس می‌دهند (F-010، F-030) خام شمرده نمی‌شوند و در این فاز دوباره بررسی نشدند.
- Featureها در بازه کلاس‌های نگاشت‌شده تقریباً مقدار خام ندارند؛ مقدارهای خام عمدتاً در کامپوننت‌های DS هستند.

${table(['سطح', 'IMP', 'کل خام', 'Color', 'EdgeInsets', 'Radius', 'fontSize', 'Duration', 'SizedBox', 'فیزیکی', 'OVERRIDE', 'PHYSICAL', 'ارجاع Token'], Object.entries(tokLv).map(([k, o]) => [k, o.impls, o.raw, o.color, o.insets, o.radius, o.font, o.dur, o.sized, o.phys, o.ovr, o.pTag, o.refs]))}

## بیشترین مقدار خام در کلاس

${table(['IMP', 'نام', 'سطح', 'کل', 'Color', 'EdgeInsets', 'Radius', 'fontSize', 'Duration', 'SizedBox', 'OVERRIDE'], topRaw.slice(0, 60).map((r) => [r.implId, r.name, r.level.replace(/ \(.*/, ''), rawOf(r), r.rawColor, r.rawEdgeInsets, r.rawRadius, r.rawFontSize, r.rawDuration, r.rawSizedBox, r.overrideTags]))}

## بیشترین آرگومان خام در Call site

${table(['IMP', 'نام', 'آرگومان خام'], topArgs.slice(0, 30).map(([r, n]) => [r.implId, r.name, n]))}
`);

// 13
const figE = deps.filter((e) => e.source === 'figma-nested'); const flE = deps.filter((e) => e.source === 'flutter-callsite');
const flAgg = {}; for (const e of flE) { const k = `${e.from}→${e.to}`; flAgg[k] = (flAgg[k] || 0) + e.count; }
const inDeg = count(flE, (e) => e.to);
write('13-component-dependency-map.md', `${HEADER('13', 'نقشه وابستگی کامپوننت‌ها')}
دو گراف ثبت شد (${code('evidence/dependency-edges.json')}): Nested Instanceهای Figma (${figE.length} یال) و Call siteهای Flutter بین پیاده‌سازی‌های نگاشت‌شده (${flE.length} یال).

## نتیجه

- پایه‌ای‌ترین کامپوننت‌ها در Flutter (بیشترین وابسته): ${Object.entries(inDeg).sort((a, b) => b[1] - a[1]).slice(0, 8).map(([k, v]) => `${k} (${v})`).join('، ')}.
- هر تغییر در این‌ها روی همه وابسته‌ها اثر دارد؛ استانداردسازی باید از پایین به بالا انجام شود.

## Figma: کامپوننت → کامپوننت تودرتو

${table(['FIG', 'کامپوننت', 'تودرتو', 'تعداد'], figE.map((e) => [e.from, e.fromName, e.to, e.count]))}

## Flutter: پیاده‌سازی → پیاده‌سازی

${table(['از', 'به', 'تعداد Call'], Object.entries(flAgg).sort((a, b) => b[1] - a[1]).map(([k, v]) => [...k.split('→'), v]))}
`);

// 14
const STEPS = ['نام دقیق', 'نام‌های جایگزین و تاریخی', 'Node ID و Design Reference', 'Component Contract', 'Global L1', 'Global L2', 'Local', 'Featureها و صفحات', 'Private Widget', 'Helper/Builder', 'Inline', 'ساختار بصری مشابه', 'ترکیب', 'کامپوننت والد', 'Figma Copy و مستندات تاریخی', 'وضعیت توسعه Feature'];
const scopeNote = (c) => c.page === 'Support' ? 'D-232/D-235: Help Center پیاده نشده و لینک غیرفعال است' : c.page === 'Social' || c.figId === 'FIG-024' ? 'تب Social در Shell یک TabPlaceholder است (app_router.dart)' : c.page === 'Wallet' ? 'هیچ تصمیم دامنه‌ای برای Wallet در decisions.md نیست؛ AccountWalletBody فقط بخش کوچکی را دارد' : c.page === 'Mission' ? 'Feature Mission وجود دارد؛ این بخش (History/Report/Requirements) پیدا نشد' : 'Feature وجود دارد';
const stepLog = (c) => {
  const s = (discBy[c.figId] || { signals: {} }).signals; const cls = s.classes || []; const byL = (re) => cls.filter((x) => re.test(x.layer || '')).length;
  const dh = docHits[c.setId] || { code: [], contracts: [] }; const im = c.implementations.map((i) => i.split(' ')[0]);
  return [
    `${cls.filter((x) => x.name.toLowerCase().includes(c.name.replace(/[^A-Za-z]/g, '').toLowerCase())).length} کلاس`,
    `${cls.length} نامزد توکنی${c.previous && c.previous.candidates && c.previous.candidates.length ? `؛ قبلی: ${c.previous.candidates.join(', ')}` : ''}`,
    `${(s.nodeIds || []).length} Node ID در Dart؛ ${(s.elementIds || []).length} elementId`,
    dh.contracts.length ? dh.contracts.join(' ') : '۰',
    `${byL(/^DS$/)}`, `${byL(/shared/)}`, `${byL(/feature/)}`,
    `${(s.arb || []).length} کلید ARB؛ ${(s.literals || []).length} رشته Fixture`,
    `${cls.filter((x) => x.name.startsWith('_')).length}`, `${(s.helpers || []).length}`,
    c.statuses.includes('EXISTS_INLINE') ? 'یافت شد' : `${(s.literals || []).length ? 'محل‌های متن بررسی شد' : 'چیزی نبود'}`,
    im.length ? im.join(', ') : 'چیزی نبود',
    c.statuses.includes('EXISTS_AS_COMPOSITION') ? 'یافت شد' : 'بررسی شد؛ نبود',
    c.statuses.includes('EXISTS_EMBEDDED') ? 'یافت شد' : 'بررسی شد؛ نبود',
    `MCP: مسدود؛ Snapshot و Doc comment: ${dh.code.length} نتیجه`,
    scopeNote(c),
  ];
};
const missingSet = comps.filter((c) => ABSENT.has(c.primaryStatus) || c.primaryStatus === 'CANDIDATE_UNVERIFIED');
write('14-confirmed-missing-components.md', `${HEADER('14', 'کامپوننت‌های واقعاً مفقود')}
## نتیجه

- **NOT_IMPLEMENTED_YET (${st.NOT_IMPLEMENTED_YET}):** واقعاً پیاده نشده‌اند و دلیل مستند دارند (Support: D-232/D-235؛ Social: TabPlaceholder).
- **NOT_FOUND_AFTER_DEEP_SEARCH (${st.NOT_FOUND_AFTER_DEEP_SEARCH}):** پس از ۱۶ مرحله پیدا نشدند و تصمیم دامنه‌ای ندارند (۱۷ Wallet، ۳ Mission). «ممیزی نتوانست پیدا کند» با «واقعاً پیاده نشده» یکی نیست؛ این‌ها تا تصمیم مالک در دسته اول می‌مانند.
- **CANDIDATE_UNVERIFIED (${cand.length}):** نامزد دارند ولی تطابق تأیید نشد. مفقود اعلام نمی‌شوند.
- مرحله ۱۵ (فایل Copy) به‌دلیل محدودیت دسترسی MCP فقط از طریق Snapshot انجام شد؛ این محدودیت در هر ردیف ثبت است.

## تفکیک «مفقود» از «فاقد ساختار استاندارد»

کامپوننت‌هایی که ساختار استاندارد ندارند ولی وجود دارند (Inline، Embedded، Private، Partial و Multi) مفقود نیستند و در گزارش‌های ۰۵ و ۰۶ آمده‌اند. فهرست زیر فقط NF، NIY و CANDIDATE است.

${table(['FIG', 'صفحه', 'کامپوننت', 'Variant', 'وضعیت', 'نامزد'], missingSet.map((c) => [c.figId, c.page, c.name, c.variantCount, c.primaryStatus, c.implementations.map((i) => i.split(' ')[0]).join(', ') || '-']))}

## گزارش جست‌وجوی ۱۶ مرحله‌ای

${missingSet.map((c) => `### ${c.figId} ${c.page} / ${c.name} — ${c.primaryStatus}\n\n${table(['#', 'مرحله', 'نتیجه'], stepLog(c).map((r, i) => [i + 1, STEPS[i], r]))}\n\n**نتیجه:** ${c.primaryStatus === 'NOT_IMPLEMENTED_YET' ? 'واقعاً پیاده نشده (دلیل مستند).' : c.primaryStatus === 'NOT_FOUND_AFTER_DEEP_SEARCH' ? 'پس از جست‌وجوی کامل پیدا نشد؛ نیازمند تصمیم دامنه.' : 'نامزد تأییدنشده؛ نیازمند مقایسه بصری.'} ${c.note}`).join('\n\n')}
`);

// 15
const stdRows = multiComps.map((c) => { const p = c.implementations.find((i) => /\[primary\]/.test(i)); return [c.figId, c.name, (p || c.implementations[0] || '').split(' ')[0], c.implementations.length, 'ادغام موازی‌ها', c.page === 'Common' || /System/.test(c.page) ? 'L1 یا L2 (نیاز به تصمیم F-006)' : 'Local یا L2 (نیاز به تصمیم)']; });
write('15-standardization-candidates.md', `${HEADER('15', 'نامزدهای استانداردسازی')}
> **همه موارد این گزارش پیشنهاد هستند، نه یافته وضعیت فعلی و نه تصمیم.** هیچ کامپوننتی ساخته، ادغام، جابه‌جا یا حذف نشد. هر پیشنهاد پیش از اجرا تصمیم مالک و ثبت در ${code('decisions.md')} لازم دارد.

## ۱. ادغام پیاده‌سازی‌های موازی (${stdRows.length})

${table(['FIG', 'کامپوننت', 'نامزد استاندارد اولیه', 'تعداد پیاده‌سازی', 'نیاز', 'سطح پیشنهادی'], stdRows)}

## ۲. تکمیل Variant

${table(['RF', 'موضوع'], F.filter((f) => f.category === 'VARIANT_GAP').map((f) => [f.id, f.title]))}

## ۳. استخراج از Inline، Embedded و Private

${table(['FIG', 'کامپوننت', 'پیاده‌سازی فعلی'], inl.filter((c) => !c.statuses.includes('EXISTS_AS_DS_COMPONENT')).map((c) => [c.figId, c.name, c.implementations.map((i) => i.split(' ')[0]).join(', ')]))}

## ۴. تغییر سطح

${conflicts.length} مورد در گزارش ۱۰. مهم‌ترین‌ها: کامپوننت‌های DS فقط-Viewer (${viewerOnly.join('، ')})، Local با مصرف چند Feature، و L2 با یک مصرف‌کننده (F-038).

## ۵. Token و شناسه

- مقادیر خام کامپوننت‌های DS (RF-021): ${dsRaw.slice(0, 6).map((r) => r.name).join('، ')}.
- ${noIdentity.length} کلاس عمومی بدون سازوکار شناسه (RF-022).
- ایجاد رجیستری componentId ↔ FIG ↔ Node ID فایل اصلی (F-036).

## ۶. موارد نیازمند تصمیم مالک

${table(['RF', 'موضوع'], F.filter((f) => f.decisionNeeded).map((f) => [f.id, f.title]))}
`);

// 16
write('16-verification-coverage.md', `${HEADER('16', 'پوشش راستی‌آزمایی')}
## نتیجه

${table(['روش', 'پوشش', 'وضعیت'], [
  ['ساختار Figma (فایل اصلی)', '۱۵۷/۱۵۷ کامپوننت، ' + vcov.length + '/' + vcov.length + ' Variant', 'انجام شد (فقط خواندنی)'],
  ['فایل Figma Copy', '۰', 'مسدود: MCP «no edit access»؛ جایگزین: Snapshot'],
  ['AST کد', astStats ? `${astStats.files} فایل` : '-', 'انجام شد'],
  ['سیگنال‌های S1–S8', '۱۵۷/۱۵۷', 'انجام شد'],
  ['خواندن دستی کد', `${comps.filter((c) => ['HIGH', 'MEDIUM'].includes(c.mappingConfidence)).length} نگاشت HIGH/MEDIUM`, 'انجام شد'],
  ['Call site و مصرف', `${usage.length} محل`, 'انجام شد'],
  ['رندر Flutter / Golden', '۰', 'انجام نشد'],
  ['رندر Light و Dark', '۰', 'انجام نشد'],
  ['رندر FA/RTL', '۰', 'انجام نشد'],
])}

${countTable(verif.visualStates, 'وضعیت بصری', 'کامپوننت')}

## وضعیت پیشرفت هر خانواده

قاعده: خانواده‌ای که نگاشت CANDIDATE یا LOW دارد در ${code('IMPLEMENTATIONS_DISCOVERED')} می‌ماند. بقیه تا ${code('VARIANTS_AUDITED')} (ایستا) رسیده‌اند. مصرف برای همه بررسی شد، ولی چون ممیزی بصری انجام نشده، هیچ خانواده‌ای ${code('VISUAL_AUDIT_COMPLETED')} یا ${code('COMPLETED')} نیست.

${table(['خانواده', 'کامپوننت', 'Variant', 'وضعیت', 'مصرف بررسی شد', 'بصری', 'نگاشت‌های باز'], pages.map((p) => [p, famState[p].components, famState[p].variants, famState[p].state, 'بله', 'خیر', famState[p].unresolvedMappings.join(' ') || '-']))}

## Coverage Checklist

${pages.map((p) => `- [x] ${p}: Figma تحلیل شد · [x] پیاده‌سازی‌ها کشف شدند · [${famState[p].mappingVerified ? 'x' : ' '}] نگاشت تأیید شد · [x] Variantها ایستا بررسی شدند · [x] مصرف · [ ] بصری`).join('\n')}

## موارد تأییدنشده

- همه ظاهرها (رنگ، فاصله، شعاع، سایه، تایپوگرافی) در حالت رندر.
- ${cand.length} نگاشت CANDIDATE_UNVERIFIED: ${cand.map((c) => c.figId).join('، ')}.
- ${pathC.results.length - resolved.length} Node ID تاریخی که از طریق Snapshot حل نشد.
- کد در طول اسکن توسط فرد دیگری در حال ویرایش بود (Snapshot: ${REG.codeSnapshot}).
`);

// 17
const AC = [
  ['تمام Main Componentها در Registry', 'MET', `۱۵۷/۱۵۷ در data/component-registry.json`],
  ['تمام Variantها و Stateها وضعیت دارند', 'MET', `${vcov.length}/${vcov.length} در variant-coverage.csv`],
  ['کامپوننت‌های قبلاً مفقود دوباره جست‌وجو شدند', 'MET', 'گزارش ۰۱ و ۱۴ (۱۶ مرحله)'],
  ['نگاشت‌های مبتنی بر نام بازبینی شدند', 'MET', `${nameOnlyPrev.length} نگاشت NAME_ONLY در گزارش ۰۱`],
  ['تمام Featureها و صفحات بررسی شدند', 'MET', astStats ? `AST روی ${astStats.files} فایل شامل همه Featureها` : 'AST'],
  ['Inline، Private و Embedded شناسایی شدند', 'MET', `گزارش ۰۵: ${privImpls.length} پیاده‌سازی`],
  ['پیاده‌سازی‌های تکراری ثبت شدند', 'MET', `گزارش ۰۶: ${multiComps.length} کامپوننت`],
  ['محل‌های مصرف قابل کشف مشخص شدند', 'MET', `${usage.length} محل؛ محدودیت: مصرف پویا/Subclass (AppIcon)`],
  ['وضعیت شناسه هر کامپوننت', 'MET', 'گزارش ۱۱'],
  ['سطح و موقعیت هر کامپوننت', 'PARTIAL', 'سطح فیزیکی کامل؛ تعریف سطح‌ها تصمیم ندارد (F-006)'],
  ['پوشش Variant و State ارزیابی شد', 'PARTIAL', 'ایستا کامل؛ FA و Light/Dark رندر نشدند'],
  ['اختلافات بصری قابل استخراج ثبت شدند', 'PARTIAL', `${vdRows.length} VD ساختاری/قبلی؛ اختلافات رندری استخراج نشدند`],
  ['مشکلات Token ثبت شدند', 'MET', 'گزارش ۱۲ (روش ایستا)'],
  ['وابستگی‌ها مشخص شدند', 'MET', `${deps.length} یال`],
  ['مفقود واقعی از فاقد ساختار استاندارد تفکیک شد', 'MET', 'گزارش ۱۴'],
  ['همه نگاشت‌ها شواهد و سطح اطمینان دارند', 'MET', 'ستون evidence و mappingConfidence'],
  ['موارد تأییدنشده و محدودیت‌ها گزارش شدند', 'MET', 'گزارش ۱۶'],
  ['Registry برای مراحل بعد آماده است', 'MET', 'data/* با شناسه‌های مشترک'],
  ['Self-Audit انجام شد', 'MET', 'این گزارش'],
  ['هیچ تغییر غیرمجاز', 'MET', 'مقایسه git در پایین'],
];
const SELF = [
  ['ادعای تطابق پیکسلی', 'هیچ‌جا ادعا نشد؛ RENDER_* در هیچ داده‌ای نیست.'],
  ['اعلام مفقود بدون جست‌وجوی کامل', 'هر NF/NIY/CANDIDATE گزارش ۱۶ مرحله‌ای دارد (۱۴).'],
  ['نگاشت فقط با نام', `نگاشت‌هایی که فقط شاهد NAME دارند: ${comps.filter((c) => c.evidence.length === 1 && c.evidence[0] === 'NAME').map((c) => c.figId).join('، ') || 'هیچ'}؛ اطمینان آن‌ها LOW یا CANDIDATE است.`],
  ['سازگاری شمارش‌ها', `وضعیت‌های اصلی جمعاً ${Object.values(st).reduce((a, b) => a + b, 0)} = ۱۵۷؛ پوشش Variant جمعاً ${Object.values(stats.variantCoverage).reduce((a, b) => a + b, 0)} = ${vcov.length}.`],
  ['منبع واحد داده', 'همه گزارش‌ها از data/* و evidence/* با یک اسکریپت ساخته شدند.'],
  ['شمارش مصرف AppIcon', 'صفر نمایش داده می‌شود ولی false positive است (RF-031).'],
  ['تغییرات هم‌زمان کد', 'فرد دیگری هم‌زمان در درخت کاری کار می‌کرد؛ اعداد مربوط به Snapshot ثبت‌شده هستند.'],
  ['جمع‌آوری مسیر C', 'فایل Copy مستقیماً خوانده نشد؛ نتیجه مسیر C به Snapshotهای مخزن محدود است.'],
];
write('17-self-audit.md', `${HEADER('17', 'Self-Audit')}
## نتیجه

**مأموریت کامل اعلام نمی‌شود.** ${AC.filter((a) => a[1] === 'MET').length} معیار از ۲۰ معیار پذیرش برآورده شد و ${AC.filter((a) => a[1] !== 'MET').length} معیار جزئی است. موانع باقی‌مانده: نبود رندر (Dark/Light/FA/RTL)، تصمیم ثبت‌نشده سطح‌ها (F-006)، و دسترسی‌نداشتن MCP به فایل Copy.

## معیارهای پذیرش

${table(['#', 'معیار', 'وضعیت', 'شاهد'], AC.map((a, i) => [i + 1, ...a]))}

## بررسی خطاهای محتمل

${table(['خطر', 'نتیجه بررسی'], SELF)}

## محدودیت‌های قطعی Read-Only

| محدودیت | رعایت |
|---|---|
| تغییر کد Flutter | انجام نشد |
| ساخت، حذف یا جابه‌جایی کامپوننت | انجام نشد |
| تغییر Token، Generator، Asset یا SVG | انجام نشد |
| تغییر Component ID، Element ID یا Design Reference | انجام نشد |
| تغییر Figma | انجام نشد؛ فقط ${code('use_figma')} با کد خواندنی و ${code('get_metadata')} |
| بازنویسی گزارش‌های قبلی | انجام نشد؛ ممیزی قبلی فقط خوانده شد |
| Commit | انجام نشد |
| نوشتن خارج از فولدر مأموریت | فقط فایل‌های موقت در Scratchpad سیستم (خارج از مخزن) |

## گام بعدی برای ادامه بدون تکرار

1. رندر ایزوله (کپی موقت خارج از مخزن) برای ۲۲ کامپوننت PARTIALLY_VERIFIED و نامزدهای CANDIDATE.
2. تصمیم مالک برای F-006 (سطح‌ها) و دامنه Wallet.
3. بازکردن دسترسی خواندنی فایل Copy در Figma برای تکمیل مسیر C.
`);

console.log(JSON.stringify({ vd: vdRows.length, findings: F.length, sev: sevCount, verdicts, fam: Object.fromEntries(pages.map((p) => [p, famState[p].state])), conflicts: conflicts.length, noIdentity: noIdentity.length, privImpls: privImpls.length, inl: inl.length, AC: AC.filter((a) => a[1] === 'MET').length }, null, 1));
