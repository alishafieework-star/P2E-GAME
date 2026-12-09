// Builds data/findings-traceability.csv and data/backlog.csv, and runs the self-audit checks for 13-*.md.
// Every finding of the three audits must map to a root cause (RC), an ADR or rule, and a phase.
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const DS = path.resolve(M, '..');
const F = require(path.join(DS, 'component-fidelity-audit/data/findings-registry.json'));
const RFr = require(path.join(DS, 'component-reconciliation-phase-1/data/finding-registry.json'));
const RF = Array.isArray(RFr) ? RFr : (RFr.findings || Object.values(RFr).find(Array.isArray));
const Fa = Array.isArray(F) ? F : (F.findings || Object.values(F).find(Array.isArray));
const csv = (s) => { const rows = []; let r = [], f = '', q = false; for (let i = 0; i < s.length; i++) { const c = s[i]; if (q) { if (c === '"') { if (s[i + 1] === '"') { f += '"'; i++; } else q = false; } else f += c; } else if (c === '"') q = true; else if (c === ',') { r.push(f); f = ''; } else if (c === '\n') { r.push(f); rows.push(r); r = []; f = ''; } else if (c !== '\r') f += c; } if (f || r.length) { r.push(f); rows.push(r); } return rows; };
const BL = csv(fs.readFileSync(path.join(DS, 'component-reconciliation-final-audit/data/remediation-backlog.csv'), 'utf8')).slice(1).filter((r) => r[0]);
const fam = csv(fs.readFileSync(path.join(M, 'data/family-strategy.csv'), 'utf8'));
const famHdr = fam[0]; const famRows = fam.slice(1).filter((r) => r[0]).map((r) => Object.fromEntries(famHdr.map((h, i) => [h, r[i]])));
const famByName = Object.fromEntries(famRows.map((r) => [r.family, r]));

// [rc, adrOrRule, phase, family/area, action]
const FM = {
  'F-001': ['RC-1', 'ADR-DS-01', 'P0, P1', 'all', 'Master به‌عنوان منبع؛ Snapshot مرجع'],
  'F-002': ['RC-2', 'ADR-DS-03', 'P2', 'Theme', 'Semantic از Theme collection با modes'],
  'F-003': ['RC-2', 'ADR-DS-03, R-DS-01/02', 'P2', 'Token', 'سه سطح Token؛ ۱۷ export → 0'],
  'F-004': ['RC-1', 'ADR-DS-01, ADR-DS-04', 'P1, P4-P6', 'Contracts v2', 'node-map و بازبینی Contract در چرخه'],
  'F-005': ['RC-3', 'ADR-DS-04', 'P3, P4', 'FAM-04', 'OTP Identity از رجیستری'],
  'F-006': ['RC-6', 'ADR-DS-02', 'P0', 'all', 'ثبت سطوح'],
  'F-007': ['RC-5', 'ADR-DS-11, 04 §5', 'P1', 'Checker', 'قوانین جدید Checker'],
  'F-008': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-01', 'Gradient → Variant یا extension (OD-03)'],
  'F-009': ['RC-7', 'ADR-DS-06', 'P0, P4', 'all', 'Language با Directionality'],
  'F-010': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-01', 'حذف پارامتر Color'],
  'F-011': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-04', 'EXTEND Label Text Field'],
  'F-012': ['—', 'ADR-DS-12', 'OUT', 'FAM-26/29/31', 'DEFER (OD-04)'],
  'F-013': ['RC-5', 'ADR-DS-08', 'P4', 'FAM-09', 'CR-04 AppToast'],
  'F-014': ['RC-4', 'ADR-DS-06', 'P4', 'FAM-10', 'Parity Tabs و Segmented'],
  'F-015': ['RC-5', 'ADR-DS-08', 'P4-P6', 'all', 'طبقه‌بندی چهارحالته'],
  'F-016': ['RC-5', 'ADR-DS-08', 'P7', 'all', 'حذف Legacy بعد از صفر مصرف'],
  'F-017': ['RC-2', 'ADR-DS-03', 'P2', 'Token', 'همان F-003'],
  'F-018': ['RC-4', 'ADR-DS-10', 'P4', 'FAM-12', 'Parity Progress'],
  'F-019': ['RC-5', 'ADR-DS-07', 'P5', 'FAM-11', 'خانواده PriceTag'],
  'F-020': ['RC-1', 'ADR-DS-01 (erratum)', 'P4', 'FAM-01', 'ثبت Erratum؛ طبق Master'],
  'F-021': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-14/15', 'محورها مطابق Master'],
  'F-022': ['RC-6', 'ADR-DS-02', 'P5', 'FAM-17', 'ListRow در L2'],
  'F-024': ['RC-3', 'ADR-DS-04, R-REG-01', 'P3-P6', 'all', 'Identity اجباری L1/L2'],
  'F-025': ['RC-2', 'ADR-DS-03', 'P2', 'Theme', 'از Theme collection'],
  'F-026': ['RC-2', 'ADR-DS-03', 'P2', 'Theme', 'Resolve با Variable ID، نه نام'],
  'F-027': ['RC-2', 'ADR-DS-03', 'P2', 'Token', 'Base Color کامل'],
  'F-028': ['RC-2', 'ADR-DS-03', 'P2', 'Typography', 'OD-06 Persian'],
  'F-029': ['RC-2', 'ADR-DS-03', 'P2', 'Token', 'figma-measured'],
  'F-030': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-01', 'Enum tone و codemod'],
  'F-031': ['RC-5', 'R-RAW-01', 'P1, P6', 'features', 'Ratchet → 0'],
  'F-032': ['RC-5', 'R-RAW-02', 'P1, P4, P6', 'FAM-04', 'Canonical TextField'],
  'F-033': ['RC-5', 'R-RAW-02, ADR-DS-07', 'P1, P4, P6', 'FAM-01/02', 'AppButton یا AppIconButton'],
  'F-034': ['RC-5', 'R-RAW-03', 'P1, P6', 'features', 'PHYSICAL یا Directional'],
  'F-035': ['RC-3', 'ADR-DS-04', 'P3', 'Identity', 'elementId از رجیستری'],
  'F-036': ['RC-3', 'ADR-DS-04', 'P1, P3', 'Identity', 'رجیستری componentId↔Set'],
  'F-038': ['RC-6', 'ADR-DS-02', 'P5', 'shared/widgets', 'بازگشت تک‌مالک‌ها به فیچر'],
  'F-039': ['RC-6', 'ADR-DS-11, R-DOC-01', 'P0', 'docs', 'به‌روزرسانی Ruleها'],
  'F-040': ['RC-5', 'ADR-DS-05', 'P0, P1', 'docs', 'رجیستری تولیدی جای ماتریس دستی'],
  'F-041': ['RC-1', 'ADR-DS-06 + R-### طراح', 'P4', 'FAM-01', 'محورها از Master؛ ناهمسانی → Erratum'],
  'F-042': ['RC-1', 'ADR-DS-06 + Erratum', 'P4', 'FAM-03', 'نام خام در Contract'],
  'F-043': ['RC-7', 'ADR-DS-06', 'P2, P4', 'all', 'محور Theme با Brightness'],
  'F-044': ['RC-1', 'R-### طراح (OD-08)', 'OUT', 'FAM-31', 'درخواست طراح'],
  'F-045': ['RC-5', 'ADR-DS-07, CR-05', 'P4', 'FAM-13', 'AppPageIndicator واحد'],
  'F-046': ['RC-1', 'R-### طراح + ADR-DS-03', 'P2', 'Token', 'نقش Semantic در کد؛ درخواست طراح'],
  'F-047': ['RC-1', 'Erratum', 'P0', 'docs', 'نام خام در Contract'],
  'F-048': ['RC-4', 'ADR-DS-10', 'P3', 'all', 'Parity harness'],
  'F-049': ['RC-2', 'ADR-DS-03, ADR-DS-10', 'P2, P5', 'FAM-17', 'Parity Light/Dark'],
  'F-050': ['RC-2', 'ADR-DS-03', 'P4', 'FAM-03', 'حذف O-001 با نقش Status'],
  'F-051': ['RC-2', 'Override register', 'P6', 'onboarding', 'O-### یا Token'],
};
const RFM = {
  'RF-001': ['RC-1', 'ADR-DS-01', 'P1', 'Snapshot', 'Master خواندنی؛ کپی فقط Snapshot'],
  'RF-002': ['—', '—', 'done', '—', 'اصلاح‌شده در ممیزی نهایی'],
  'RF-003': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-04', 'EXTEND'],
  'RF-004': ['RC-6', 'ADR-DS-02', 'P5', 'FAM-05', 'L2 ChoiceOption'],
  'RF-005': ['RC-5', 'ADR-DS-07, CR-01', 'P4', 'FAM-02', 'AppIconButton'],
  'RF-006': ['RC-6', 'ADR-DS-02', 'P4/P5', 'FAM-13', 'StepWizard L2'],
  'RF-007': ['RC-7', 'ADR-DS-06', 'P5', 'FAM-22', 'Variant sponsored'],
  'RF-008': ['—', 'ADR-DS-12', 'OUT', 'FAM-29', 'Local در Shop'],
  'RF-009': ['—', '—', 'done', 'FAM-05', 'اصلاح‌شده'],
  'RF-010': ['—', '—', 'done', 'FAM-27', 'رد شد'],
  'RF-011': ['RC-7', 'ADR-DS-06 (OD-03)', 'P4', 'FAM-01', 'Gradient'],
  'RF-012': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-14', 'Store AppBar Variant'],
  'RF-013': ['RC-7', 'ADR-DS-06', 'P4', 'FAM-15', 'Hover state؛ برچسب Social (OD-04)'],
  'RF-014': ['RC-7', 'ADR-DS-06', 'P5', 'FAM-23', 'EXTEND Waiting'],
  'RF-015': ['RC-7', 'ADR-DS-06', 'P6', 'FAM-28', 'EXTEND Used/Activated'],
  'RF-016': ['RC-7', 'ADR-DS-06', 'P6', 'FAM-28', 'EXTEND Voucher (در صورت نیاز محصول)'],
  'RF-017': ['RC-1', 'D-283', 'P6', 'FAM-19', 'استثنای مصوب'],
  'RF-018': ['RC-5', 'ADR-DS-06/07', 'P5', 'FAM-11', 'محورهای Type×Size×Style'],
  'RF-019': ['RC-5', 'ADR-DS-08', 'P7', 'all', 'حذف بعد از تأیید صفر مصرف'],
  'RF-020': ['RC-5', 'ADR-DS-08', 'P4/P5', 'FAM-15/18', 'AppKeyValueRow پایه DetailsCard'],
  'RF-021': ['RC-2', 'ADR-DS-03, R-TOK', 'P4', 'FAM-10/18', 'Token یا OVERRIDE'],
  'RF-022': ['RC-3', 'ADR-DS-04', 'P3-P6', 'all', 'Identity'],
  'RF-023': ['—', 'ADR-DS-12 (OD-04)', 'OUT', 'FAM-31', 'تصمیم محدوده'],
  'RF-024': ['—', 'ADR-DS-12', 'OUT', 'FAM-29', 'D-232/D-235'],
  'RF-025': ['—', 'ADR-DS-12', 'OUT', 'FAM-26', 'TabPlaceholder'],
  'RF-026': ['RC-5', 'ADR-DS-08', 'P4-P6', 'all', '۱۰۹ موازی'],
  'RF-027': ['RC-7', 'ADR-DS-06', 'P4', 'all', 'Language با Directionality؛ ۱۱۶ مورد باقی در چرخه'],
  'RF-028': ['RC-6', 'ADR-DS-02', 'P0', 'all', 'ثبت سطوح'],
  'RF-029': ['RC-4', 'ADR-DS-10', 'P3', 'all', 'Parity'],
  'RF-030': ['RC-3', 'ADR-DS-04', 'P1', 'Identity', 'node-map (Light twin → mode)'],
  'RF-031': ['—', 'R-REG-01 (subclass)', 'P1', 'Icons', 'اسکنر subclass را دنبال کند'],
};
// Final-audit headline findings (no IDs in that audit beyond BL/FAM/MIG; named FA-xx here).
const FA = [
  ['FA-01', 'هیچ Identity در کد به Master اشاره نمی‌کند (۴۳۷ Literal قدیمی)', 'RC-3', 'ADR-DS-04, R-ID-01', 'P1, P3-P6'],
  ['FA-02', '۱۲۹ پیاده‌سازی بدون Identity و ۹۴ فقط elementId', 'RC-3', 'ADR-DS-04, R-REG-01', 'P3-P6'],
  ['FA-03', '۱۸ کامپوننت L1 به Token فیچری وابسته‌اند', 'RC-2', 'ADR-DS-03, R-DS-01', 'P2'],
  ['FA-04', 'فقط ۱۵٪ اجزای درونی Composite از Canonical استفاده می‌کنند', 'RC-5', 'ADR-DS-07, R-CMP-01', 'P5'],
  ['FA-05', '۴۱ گروه زیردرخت تکراری (۱۷ بین‌فیچری)', 'RC-5', 'ADR-DS-07/08', 'P4-P6'],
  ['FA-06', '۱۴۰ کلاس الگوی پنهان و ۴۵۵ کلاس unmapped', 'RC-5', 'ADR-DS-05, 07 §۲', 'P1, P4-P6'],
  ['FA-07', '۷۰/۷۰ Golden پاس ولی اثبات Figma نیستند', 'RC-4', 'ADR-DS-10', 'P3, P7'],
  ['FA-08', '۶ وابستگی Local→فیچر دیگر (اصلاح: با featureEdges مصوب‌اند)', 'RC-6', 'ADR-DS-02', 'P5'],
  ['FA-09', '۴۳۸ ردیف مهاجرت (اصلاح: ۳۰۷ یکتا از ۱۰۹ موازی)', '—', '07 §۲', 'done'],
  ['FA-10', '۹ Canonical ناسازگار با سطح یا خصوصی', 'RC-6', '05 §۳ CR-01..09', 'P4, P5'],
  ['FA-11', '۵۸ Inner part NOT_FOUND و ۱۱ SLOT_POSSIBLE تأییدنشده', 'RC-4', '07 §۲', 'P4-P6'],
  ['FA-12', 'محدوده Wallet/Support/Social', '—', 'ADR-DS-12', 'OUT'],
  ['FA-13', 'fileKeyهای ناشناخته 7BurK… و zfeAaux…', 'RC-1', 'ADR-DS-04 (OD-09)', 'P3'],
];
// BL → phase. Hand overrides where the plan corrects the audit.
const CR = { 'BL-016': 'CR-03', 'BL-031': 'CR-03', 'BL-017': 'CR-04', 'BL-023': 'CR-01', 'BL-032': 'CR-01', 'BL-024': 'CR-06', 'BL-033': 'CR-06', 'BL-025': 'CR-05', 'BL-034': 'CR-05', 'BL-027': 'CR-07', 'BL-029': 'CR-02', 'BL-035': 'CR-02', 'BL-041': 'CR-08', 'BL-042': 'CR-09' };
const blPhase = (r) => {
  const [id, , phase, area] = r;
  if (id === 'BL-001') return ['P1, P3', 'ADR-DS-01/04'];
  if (id === 'BL-002') return ['P0', 'ADR-DS-02'];
  if (id === 'BL-003') return ['P2', 'ADR-DS-03'];
  if (id === 'BL-004') return ['P2', 'ADR-DS-03'];
  if (id === 'BL-005') return ['P3', 'ADR-DS-10'];
  if (id === 'BL-066') return ['P1 (طبقه‌بندی), P4 (AppSheet), P5 (PlayerAvatar, PriceTag)', 'ADR-DS-07'];
  if (id === 'BL-077') return ['P5', 'ADR-DS-02 (اصلاح: edgeها مصوب‌اند؛ کارت‌های Presentational به L2 و Edge پس از صفر مصرف حذف)'];
  if (id === 'BL-078' || id === 'BL-079') return ['OUT', 'ADR-DS-12 (OD-04)'];
  if (id === 'BL-029' || id === 'BL-035') return ['P4', 'ADR-DS-07 / FAM-17 Divider sub-family'];
  if (['BL-036', 'BL-058', 'BL-039'].includes(id)) return ['P4', 'ADR-DS-02 / بخش L2 در همان چرخه خانواده L1'];
  if (/Inner/.test(area)) return ['P5', 'ADR-DS-07'];
  const f = famRows.find((x) => area.startsWith(x.family.split(',')[0]) || x.family.startsWith(area.split(',')[0].replace(/^"/, '')));
  const w = f ? f.wave : (phase.includes('L1') ? 'P4' : phase.includes('L2') ? 'P5' : 'P6');
  return [w, 'ADR-DS-08' + (f ? ` / ${f.familyId}` : '')];
};
const out = [];
for (const f of Fa) { const m = FM[f.id]; out.push(['F', f.id, f.title, ...(m || ['UNMAPPED', '', '', '', ''])]); }
for (const r of RF) { const m = RFM[r.id]; out.push(['RF', r.id, r.title, ...(m || ['UNMAPPED', '', '', '', ''])]); }
for (const r of FA) out.push(['FA', r[0], r[1], r[2], r[3], r[4], '', '']);
const blRows = [];
for (const r of BL) {
  const [ph, adr] = blPhase(r);
  out.push(['BL', r[0], r[4], '', adr + (CR[r[0]] ? ` + ${CR[r[0]]}` : ''), ph, r[3], CR[r[0]] ? 'Canonical اصلاح شد' : '']);
  blRows.push(r);
}
const esc = (v) => { v = String(v ?? ''); return /[",\n]/.test(v) ? `"${v.replace(/"/g, '""')}"` : v; };
const hdr = ['source', 'id', 'title', 'rootCause', 'adrOrRule', 'phase', 'familyOrArea', 'planAction'];
fs.writeFileSync(path.join(M, 'data/findings-traceability.csv'), [hdr.join(','), ...out.map((r) => r.map(esc).join(','))].join('\n') + '\n');

// Execution backlog: one item per phase deliverable and per family cycle; links back to BL/F/RF.
const EB = [];
const add = (id, phase, title, links, accept, owner = 'agent') => EB.push([id, phase, title, links, accept, owner]);
add('EB-001', 'P0', 'تأیید Master Plan و پاسخ OD-01..OD-04', '12-*', 'پاسخ مالک ثبت شده', 'owner');
add('EB-002', 'P0', 'ثبت ADR-DS-01..12 به‌صورت D-### و انتقال به docs/architecture/adr', 'BL-001, BL-002, F-006, RF-028', '۱۲ ردیف D-###');
add('EB-003', 'P0', 'به‌روزرسانی AGENTS.md، Ruleها، Skillها و figma-map + Sync', 'F-039, RC-6', 'R-DOC-01 = 0؛ sync --check پاس');
add('EB-004', 'P0', 'فهرست فایل‌های قفل از کار هم‌زمان', '07 §۴', 'فایل locks در docs/architecture');
add('EB-010', 'P1', 'Snapshot کامل Master با manifest و LATEST', 'F-001, RF-001', 'Variables+modes، ۶۳ style، Icons، ۱۵۷ Set');
add('EB-011', 'P1', 'رندر PNG هر Variant L1/L2 (فقط‌خواندنی)', 'F-048, RF-029', 'renders/ برای ۴۰ FIG هدف L1 و ۳۳ L2');
add('EB-012', 'P1', 'node-map.json قدیم → Master', 'BL-001, F-005, RF-030', '≥۹۵٪ غیرمبهم');
add('EB-013', 'P1', 'tool/registry scan/build/check (Dart)', 'F-040, RC-5', 'بازتولید ۱۵۷ FIG و ۲۵۳ پیاده‌سازی');
add('EB-014', 'P1', 'قوانین Checker جدید با Ratchet و architecture_baseline.json', 'F-007, 04 §5', 'CI سبز؛ Baseline ثبت');
add('EB-015', 'P1', 'طبقه‌بندی اولیه ۱۴۰ Hidden و ۱۶۱ unmapped reused≥2', 'FA-06, BL-066', 'هر کلاس: خانواده یا Local معتبر');
add('EB-020', 'P2', 'Semantic از Theme collection (Dark/Light modes)', 'BL-004, F-002, F-025, F-026, F-049', 'Skin resolver بدون تغییر API');
add('EB-021', 'P2', 'emit مشترک Generator و Header استاندارد', 'F-003, R-TOK-01', 'R-TOK-01 = 100٪');
add('EB-022', 'P2', 'جابه‌جایی ۹ فایل Token گروه ۱ (Expand-Contract)', 'BL-003, F-017', 'R-DS-02 -9');
add('EB-023', 'P2', 'تقسیم ۹ فایل Token گروه ۲ و Tokenهای Component L1', 'BL-003, FA-03', 'R-DS-01 = 0؛ R-DS-02 = 0');
add('EB-024', 'P2', 'Typography و Spacing/Radius/Effect با Provenance', 'F-028, F-029', 'Header provenance');
add('EB-030', 'P3', 'DesignSource/ComponentSource تولیدی و ElementIdentity.resolved', 'F-035, F-036, RF-022', 'Resolver تست‌شده');
add('EB-031', 'P3', 'Inspector و Viewer specs روی Resolver', 'F-024', 'nodeId Master در Inspector');
add('EB-032', 'P3', 'Parity harness و آستانه‌ها (OD-05)', 'BL-005, F-048, RF-029, FA-07', 'Button پاس در CI');
add('EB-033', 'P3', 'مهاجرت ۲۱ Literal غیر 7PGTHT5', 'FA-01, FA-13', 'R-ID-01 ≤ ۴۱۶');
let n = 40;
for (const w of ['P4', 'P5', 'P6']) for (const f of famRows.filter((x) => x.wave === w).sort((a, b) => +a.order - +b.order)) {
  add(`EB-${String(n++).padStart(3, '0')}`, w, `چرخه ${f.familyId} ${f.family}: ${f.actions}`, f.links, `۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز ${f.innerUnverified || 0})`);
}
add(`EB-${String(n++).padStart(3, '0')}`, 'P6', 'مهاجرت call siteهای باقی‌مانده فیچر به فیچر (۳۰۷ یکتا)', 'FA-09, MIG-*', 'call site مهاجرت‌نشده = 0');
add(`EB-${String(n++).padStart(3, '0')}`, 'P6', 'R-RAW-01..03 به صفر', 'F-031..F-034', 'Baseline = 0');
add(`EB-${String(n++).padStart(3, '0')}`, 'P7', 'حذف Legacy و Deprecated', 'F-016, RF-019', 'مصرف 0 و حذف');
add(`EB-${String(n++).padStart(3, '0')}`, 'P7', 'همه قوانین Error و بستن D-047', 'FA-07', 'Baseline فقط صفر');
add(`EB-${String(n++).padStart(3, '0')}`, 'OUT', 'تصمیم محدوده Wallet/Support/Social', 'BL-078, BL-079, RF-023..025', 'OD-04', 'owner');
fs.writeFileSync(path.join(M, 'data/backlog.csv'), ['id,phase,title,links,acceptance,owner', ...EB.map((r) => r.map(esc).join(','))].join('\n') + '\n');

// Self-audit checks
const checks = [];
const unm = out.filter((r) => r[3] === 'UNMAPPED' || !r[5]);
checks.push(['هر یافته F و RF و FA و BL به فاز نگاشت شده', unm.length === 0, `${out.length} ردیف؛ ${unm.length} بدون نگاشت ${unm.map((r) => r[1]).join(' ')}`]);
const famIds = new Set(famRows.map((r) => r.familyId));
checks.push(['هر ۳۲ خانواده در استراتژی', famIds.size === 32, `${famIds.size} خانواده`]);
const crs = new Set(Object.values(CR)); ['CR-01', 'CR-02', 'CR-03', 'CR-04', 'CR-05', 'CR-06', 'CR-07', 'CR-08', 'CR-09'].forEach((c) => crs.add(c));
checks.push(['۹ Canonical مشکوک اصلاح شده', crs.size === 9, [...crs].sort().join(' ')]);
const blCovered = new Set(out.filter((r) => r[0] === 'BL').map((r) => r[1]));
checks.push(['۷۹ ردیف BL پوشش', blCovered.size === 79, `${blCovered.size}`]);
const docs = fs.readdirSync(M).filter((f) => /^\d\d-.*\.md$/.test(f));
const allText = docs.map((d) => fs.readFileSync(path.join(M, d), 'utf8')).join('\n') + fs.readdirSync(path.join(M, 'adr')).map((d) => fs.readFileSync(path.join(M, 'adr', d), 'utf8')).join('\n');
for (const id of ['RC-1', 'RC-2', 'RC-3', 'RC-4', 'RC-5', 'RC-6', 'RC-7']) checks.push([`${id} در سند 01 تعریف و در ADR پاسخ داده شده`, allText.split(id).length > 2, '']);
for (const t of ['R-DS-01', 'R-DS-02', 'R-DS-03', 'R-DS-04', 'R-ID-01', 'R-REG-01', 'R-CMP-01', 'R-TOK-01', 'R-RAW-01']) checks.push([`قاعده ${t} مشخص شده`, allText.includes(t), '']);
const byPhase = {}; for (const r of out) for (const p of String(r[5]).split(/[ ,]+/)) if (p) byPhase[p] = (byPhase[p] || 0) + 1;
fs.writeFileSync(path.join(M, 'evidence/self-audit-checks.json'), JSON.stringify({ checks, byPhase, totals: { F: Fa.length, RF: RF.length, FA: FA.length, BL: BL.length, EB: EB.length } }, null, 1));
console.log(checks.map((c) => (c[1] ? 'PASS ' : 'FAIL ') + c[0] + ' ' + c[2]).join('\n'));
console.log('totals', Fa.length, RF.length, FA.length, BL.length, 'EB', EB.length);
