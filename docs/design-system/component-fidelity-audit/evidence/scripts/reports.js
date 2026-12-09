// Generates the table-heavy reports (02, 03, 04, 13) from ../../data. Run build.js first.
const fs = require('fs');
const path = require('path');
const AUDIT = path.resolve(__dirname, '..', '..');
const D = (f) => JSON.parse(fs.readFileSync(path.join(AUDIT, 'data', f), 'utf8'));
const figma = D('figma-component-inventory.json');
const flutter = D('flutter-component-inventory.json');
const map = D('component-mapping.json');
const findings = D('findings-registry.json');
const stats = D('statistics.json');
const esc = (s) => String(s ?? '').replace(/\|/g, '\\|').replace(/\n/g, ' ');
const table = (cols, rows) => ['| ' + cols.join(' | ') + ' |', '|' + cols.map(() => '---').join('|') + '|', ...rows.map((r) => '| ' + r.map(esc).join(' | ') + ' |')].join('\n');
const head = (n, t) => `<div dir="rtl">\n\n# ${n} — ${t}\n\nفایل Figma: \`7P9rKyX2Qketzjwwah4peT\` (دسترسی فقط‌خواندنی) · تاریخ ممیزی: 2026-12-06 · تولیدشده با \`evidence/scripts/reports.js\` از \`data/\`.\n\n`;
const tail = '\n\n</div>\n';
const pct = (a, b) => `${a} از ${b} (${((100 * a) / b).toFixed(1)}٪)`;

// ---------- 02 ----------
{
  const byPage = {};
  for (const s of figma) (byPage[s.pageName] = byPage[s.pageName] || []).push(s);
  let md = head('02', 'فهرست کامپوننت‌های Figma');
  md += `## خلاصه\n\n- صفحات در محدوده: **${stats.figma.pagesInScope}** صفحه (25 لینک یکتا از 26 لینک ارسالی؛ 16432-8907 دو بار آمده بود).\n- Main Component: **${stats.figma.mainComponentsTotal}** = ${stats.figma.componentSets} Component Set + ${stats.figma.standaloneComponents} Component مستقل.\n- مجموع Variant: **${stats.figma.variantsTotal}**.\n- روش: اسکریپت فقط‌خواندنی \`use_figma\` روی هر صفحه (findAllWithCriteria COMPONENT_SET/COMPONENT، variantGroupProperties، componentPropertyDefinitions روی Set، اندازه اولین Variant). صفحه‌های \`EN - Dark Version\` و \`Icons\` فقط برای بررسی Node IDها خوانده شدند و در این فهرست نیستند.\n- الگوهای تکراری که Component نیستند (Frame تکراری در صفحات) در این مرحله شمارش کامل نشدند؛ نمونه‌های شناخته‌شده در گزارش 12 آمده است.\n\n`;
  md += table(['صفحه', 'تعداد Set', 'Variant'], Object.entries(byPage).map(([p, a]) => [p, a.length, a.reduce((x, s) => x + s.variantCount, 0)])) + '\n\n';
  for (const [p, a] of Object.entries(byPage)) {
    md += `## ${p}\n\n` + table(['شناسه', 'نام', 'Node', 'Variant', 'محورهای Variant', 'Propertyهای غیر Variant', 'اندازه نمونه'], a.map((s) => [s.figmaComponentId, s.setName, `[${s.setId}](${s.link})`, s.variantCount, s.axes, s.nonVariantProps, s.firstVariantSize])) + '\n\n';
  }
  md += 'نسخه ماشینی: `data/figma-component-inventory.json` و `.csv`.' + tail;
  fs.writeFileSync(path.join(AUDIT, '02-figma-component-inventory.md'), md);
}

// ---------- 03 ----------
{
  const pub = flutter.filter((w) => !w.private && w.level !== 'Viewer (dev)');
  let md = head('03', 'فهرست کامپوننت‌های Flutter');
  md += `## خلاصه\n\n- فایل Dart اسکن‌شده: **${stats.flutter.dartFilesScanned}** (lib، packages/design_system/lib، apps/design_system_viewer/lib؛ فایل‌های \`.g.dart\` برای کلاس‌ها کنار گذاشته شدند).\n- کلاس Widget/Painter: **${stats.flutter.widgetClassesTotal}** (عمومی ${stats.flutter.publicWidgets}، خصوصی ${stats.flutter.privateWidgets}).\n- روش: \`evidence/scripts/scan.dart\` (Regex روی اعلان کلاس + شمارش فراخوانی سازنده). شمارش استفاده تقریبی است: tear-off، ارجاع نوع و استفاده در تست شمرده نمی‌شوند.\n- «سطح» بر اساس مسیر تعیین شده است (L1 = پکیج DS، L2 = lib/shared/widgets، Local = lib/features)؛ این نگاشت از Home PRD گرفته شده و تصمیم ثبت‌شده نیست (F-006).\n- Component ID های \`FLT-####\` پیشنهادی و فقط برای این ممیزی هستند؛ هیچ ID در کد اعمال نشده است.\n\n`;
  md += table(['سطح', 'Widget عمومی', 'بدون استفاده در محصول', 'فایل بدون Identity'], Object.entries(stats.flutter.publicByLevel).filter(([k]) => k !== 'Viewer (dev)').map(([k, v]) => [k, v, stats.flutter.publicUnusedInProduct[k] || 0, stats.flutter.publicWithoutIdentityInFile[k] || 0])) + '\n\n';
  md += '> یادداشت: AppIcon در شمارش «بدون استفاده» یک False positive است (از طریق `AssetAppIcon`/Slotها مصرف می‌شود).\n\n';
  const order = ['Global L1', 'Global L2', 'shared/other', 'Local (widget)', 'Local (screen/other)', 'app'];
  for (const lv of order) {
    const rows = pub.filter((w) => w.level === lv).sort((a, b) => a.file.localeCompare(b.file));
    md += `## ${lv} (${rows.length})\n\n` + table(['شناسه', 'کلاس', 'مسیر:خط', 'استفاده', 'مصرف‌کننده‌ها', 'Identity در فایل', 'Set Figma نگاشت‌شده'], rows.map((w) => [w.flutterComponentId, w.className, `${w.file}:${w.line}`, w.productUses, w.consumerLayers.join(', '), w.fileHasIdentity ? 'بله' : 'خیر', w.mappedFigmaSets.join(', ')])) + '\n\n';
  }
  md += `ویجت‌های خصوصی (${stats.flutter.privateWidgets}) و Viewer فقط در \`data/flutter-component-inventory.csv\` آمده‌اند.` + tail;
  fs.writeFileSync(path.join(AUDIT, '03-flutter-component-inventory.md'), md);
}

// ---------- 04 ----------
{
  let md = head('04', 'ماتریس نگاشت Figma ↔ Flutter ↔ مستندات');
  const ev = stats.mapping.byEvidence, N = stats.mapping.denominator;
  md += `## سطح شواهد (مخرج: ${N} Main Component)\n\n` + table(['شواهد', 'معنی', 'تعداد'], [
    ['NODE_ID_IN_CODE', 'Node ID همین Set (یا Variant آن) در کد یا Spec تولیدی آمده است', pct(ev.NODE_ID_IN_CODE || 0, N)],
    ['CONTRACT', 'Contract در docs به این مفهوم اشاره می‌کند اما Node فایل دیگری را ذکر کرده', pct(ev.CONTRACT || 0, N)],
    ['NAME_ONLY', 'نامزد فقط با شباهت نام/نقش انتخاب شده؛ تطابق تأیید **نشده** است', pct(ev.NAME_ONLY || 0, N)],
    ['NONE', 'هیچ نامزدی پیدا نشد', pct(ev.NONE || 0, N)],
  ]) + '\n\n';
  md += `## وضعیت اصلی (هر Set یک وضعیت اصلی؛ مخرج ${N})\n\n` + table(['وضعیت', 'تعداد'], Object.entries(stats.mapping.byPrimaryStatus).sort((a, b) => b[1] - a[1]).map(([k, v]) => [k, pct(v, N)])) + '\n\n';
  md += '**FULL_MATCH = 0.** هیچ Setی با شواهد کافی (Node ID + مقایسه همه Variantها و Stateها + رندر) به‌عنوان تطابق کامل تأیید نشد؛ بهترین حالت PARTIAL_MATCH است. UNVERIFIED به هر نگاشتی که Node ID ندارد افزوده شده است.\n\n';
  md += '## ماتریس کامل\n\n' + table(['Figma', 'Set', 'Var', 'نامزد Flutter', 'شواهد', 'سند', 'وضعیت‌ها', 'یافته‌ها'], map.map((m) => [m.pageName, `[${m.setName}](${m.link})`, m.variantCount, m.flutterCandidates.join(', '), m.evidence, m.doc, m.statuses.join(', '), m.findings.join(', ')])) + '\n\n';
  md += '## جهت معکوس: Flutter بدون معادل Figma\n\nکامپوننت‌های L1 و L2 که به هیچ Set فایل فعلی نگاشت نشدند (MISSING_IN_FIGMA یا مرجع در فایل دیگر):\n\n';
  const rev = flutter.filter((w) => !w.private && (w.level === 'Global L1' || w.level === 'Global L2') && w.mappedFigmaSets.length === 0);
  md += table(['کلاس', 'سطح', 'مسیر', 'استفاده'], rev.map((w) => [w.className, w.level, `${w.file}:${w.line}`, w.productUses])) + '\n\n';
  md += `${rev.length} کلاس. بخشی از این‌ها جزء داخلی یا Primitive هستند (PressAction، UiIdentityScope، AppIcon) و نیاز به Set ندارند؛ بقیه یا در فایل‌های دیگر Figma طراحی شده‌اند یا Provisional هستند. تفکیک قطعی بدون فایل‌های دیگر Figma ممکن نیست (UNVERIFIED).` + tail;
  fs.writeFileSync(path.join(AUDIT, '04-component-mapping-matrix.md'), md);
}

// ---------- 13 ----------
{
  let md = head('13', 'Backlog اصلاحات (Finding Registry)');
  md += `## خلاصه\n\n${findings.length} یافته. اولویت: ` + Object.entries(stats.findings.bySeverity).map(([k, v]) => `${k}=${v}`).join('، ') + '. اطمینان: ' + Object.entries(stats.findings.byConfidence).map(([k, v]) => `${k}=${v}`).join('، ') + '.\n\nتعریف اولویت: **P0** پیش‌شرط هر اصلاح دیگر (منبع حقیقت/Token/سطح)؛ **P1** انحراف قابل‌مشاهده یا پرمصرف در کامپوننت سراسری؛ **P2** انحراف محدود، Usage، Docs؛ **P3** بهداشتی/کم‌اثر.\n\nشماره‌های F-023 و F-037 در طول ممیزی ادغام شدند و عمداً خالی‌اند.\n\n';
  md += table(['ID', 'P', 'دامنه', 'عنوان', 'Component', 'وابستگی', 'ریسک', 'اطمینان'], findings.map((f) => [f.id, f.sev, f.scope, f.title, f.comp, f.deps, f.risk, f.conf])) + '\n\n## جزئیات\n\n';
  for (const f of findings) {
    md += `### ${f.id} · ${f.sev} · ${f.title}\n\n` + table(['فیلد', 'مقدار'], [
      ['Finding ID', f.id], ['Component', f.comp], ['Family', f.family], ['Level', f.level], ['Category', f.cat.join(', ')], ['Severity', f.sev],
      ['Figma Node', f.figma ? `[${f.figma}](${f.link})` : '-'], ['Flutter File', f.flutter], ['Flutter Class', f.cls], ['Doc Ref', f.doc],
      ['Expected', f.expected], ['Actual', f.actual], ['Exact Difference', f.diff], ['Affected Variants', f.variants], ['Affected States', f.states], ['Affected Pages', f.pages],
      ['Root Cause', f.root], ['Evidence', f.evidence], ['Verification Method', f.verify], ['Recommended Fix', f.fix], ['Dependencies', f.deps], ['Regression Risk', f.risk], ['Confidence', f.conf],
    ]) + '\n\n';
  }
  md += 'نسخه ماشینی: `data/findings-registry.json` و `.csv`.' + tail;
  fs.writeFileSync(path.join(AUDIT, '13-remediation-backlog.md'), md);
}
console.log('ok');
