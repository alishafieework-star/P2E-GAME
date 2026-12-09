// Emits adr/ADR-DS-xx.md and 03-adr-drafts.md (index). Drafts only: none is in force until the owner approves
// and the decision is registered as a D-### entry in docs/agents/registers/decisions.md.
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const T = (cols, rows) => `| ${cols.join(' | ')} |\n|${cols.map(() => '---').join('|')}|\n` + rows.map((r) => `| ${r.join(' | ')} |`).join('\n');
const ADR = [
  {
    id: 'ADR-DS-01', title: 'مرجعیت منبع و مدل Provenance', supersedes: 'تکمیل D-001، D-008، D-016؛ بازبینی D-164 و D-193 (بخش منبع)', findings: 'F-001, F-004, F-005, F-036, F-039, RF-001, RF-030, RC-1',
    context: 'کد به ۵ فایل Figma و HTML و JSON مهندسی ارجاع می‌دهد. Snapshotها در دو مسیر هستند و هیچ‌کدام از فایل مرجع نیستند.',
    options: [
      ['A. فقط تغییر fileKey به مرجع', 'سریع', 'nodeIdها در فایل مرجع متفاوت‌اند؛ Identity شکسته می‌شود', 'کم', 'بالا'],
      ['B. Provenance سه‌منبعی رسمی + Snapshot مرجع + node-map (انتخاب)', 'هر مقدار منبع مشخص دارد؛ ادغام پایدار می‌شود', 'نیاز به Snapshot کامل Foundations و نگاشت node', 'متوسط', 'کم'],
      ['C. ادامه چندمنبعی با یادداشت در Contract', 'بدون هزینه', 'RC-1 باقی می‌ماند', 'صفر', 'بالا'],
    ],
    decision: `B. سه منبع با دامنه مشخص:
- **Figma master \`7P9rKyX2Qketzjwwah4peT\`** = ظاهر (رنگ، Typography، اندازه، Variant، State).
- **\`design/engineering/*.json\`** = Motion، Hit area و رفتارهایی که Figma ندارد.
- **HTML prototype** = فقط جریان و رفتار (D-135)، هرگز مقدار بصری.

فایل‌های \`7PGTHT5\`، \`fIJ70\`، \`6j6P4\`، \`7BurK\` و \`zfeAaux\` «تاریخی» هستند. فقط برای بازیابی نگاشت استفاده می‌شوند و منبع مقدار نیستند.

همه Snapshotهای جدید در \`design/figma/<date>_<scope>/\` با manifest شامل fileKey، versionId، تاریخ و scope ذخیره می‌شوند. \`docs/snapshots\` فقط‌خواندنی و آرشیو است.

واگرایی‌های مصوب (D-164 Shop، D-193 Mission) هنگام چرخه هر خانواده با فایل مرجع دوباره سنجیده می‌شوند:
- اگر Master همان کنترل DS را نشان دهد، استثنا منسوخ می‌شود.
- در غیر این صورت به‌صورت Variant ثبت می‌شود.`,
    consequences: 'Phase 1 باید Snapshot کامل Foundations و Component Setهای مرجع را بگیرد. تغییر ظاهری ناشی از Master در Shop و Mission تصمیم مالک لازم دارد (OD-03).',
  },
  {
    id: 'ADR-DS-02', title: 'سطوح کامپوننت L1 / L2 / Local و قانون ارتقا', supersedes: 'ثبت F-006؛ جایگزینی بخشی از D-017 («game card در API فیچر games») و D-101 (کارت‌ها)', findings: 'F-006, F-022, F-038, F-040, RF-028, RC-6',
    context: 'مالک چارچوب L1/L2/Local را تأیید کرد. D-017 و D-101 کارت‌های بازی را در API عمومی فیچر نگه داشته‌اند و Home از طریق featureEdges آن‌ها را مصرف می‌کند.',
    options: [
      ['A. کارت‌ها در API فیچر بمانند (وضع موجود)', 'هزینه صفر؛ Checker پاس', 'Home و Onboarding و Settings به فیچر games وابسته‌اند؛ مالکیت کارت مشترک نامشخص است', '0', 'متوسط'],
      ['B. همه چیزِ چندمصرفی به L2 (انتخاب، فقط Presentational)', 'مالکیت روشن؛ Edgeهای فیچری فقط برای Section با State', 'جابه‌جایی فایل و import', 'متوسط (در چرخه همان خانواده)', 'کم'],
      ['C. پکیج جداگانه برای L2', 'مرز سخت', 'پیچیدگی Workspace بی‌دلیل', 'بالا', 'متوسط'],
    ],
    decision: `B. تعریف دقیق لایه‌ها در 02-target-architecture.md §1.
- **قانون ارتقا به L2:** ویجت Presentational که در ≥۲ فیچر استفاده شود، یا در Figma زیر یک Set در ≥۲ بخش اپ بیاید.
- **قانون ارتقا به L1:** ویجت بدون معنای دامنه که در Figma در صفحات سیستم پایه (Button/Badge/Field/Selection/Progress/Tab/Toast/Common/Media/Tour/App Bar/Navigator) تعریف شده باشد **و** مسئولیتش بدون داده محصول قابل بیان باشد.
- Section و Moduleهای دارای State در فیچر می‌مانند و از \`featureEdges\` استفاده می‌کنند.
- جابه‌جایی فقط داخل چرخه همان خانواده انجام می‌شود، نه یکجا.`,
    consequences: 'GameCompactCard، GameExpandCard، Mission Card (QuestCard)، Leaderboard row، Price Tag، Settings row family و Signed-in Account به L2 منتقل می‌شوند. ۱۲ ویجت تک‌مصرفی `lib/shared/widgets/settings_*` بازبینی می‌شوند: اگر تک‌مالک‌اند به فیچر برمی‌گردند.',
  },
  {
    id: 'ADR-DS-03', title: 'معماری Token، Theme، Typography و Generator', supersedes: 'تکمیل D-008؛ اجرای F-002؛ جایگزینی ساختار خروجی Generatorهای فیچری', findings: 'F-002, F-003, F-017, F-025, F-026, F-027, F-028, F-029, F-043, F-046, RC-2',
    context: '۱۷ فایل Token فیچری در DS export می‌شوند. ۱۸ import از L1 به آن‌ها هست. Theme collection با Mode در Pipeline نیست.',
    options: [
      ['A. همه Tokenها در DS، فقط با namespace فیچری', 'جابه‌جایی کم', 'L1 همچنان دامنه‌دار است؛ RC-2 حل نمی‌شود', 'کم', 'بالا'],
      ['B. سه سطح Token + خروجی هر لایه در همان لایه (انتخاب)', 'L1 واقعاً مستقل؛ مالکیت روشن', 'تغییر مسیر خروجی ۱۷ Generator و import در ~۶۰۰ ارجاع فایل (مکانیکی)', 'متوسط', 'متوسط (با Expand-Contract کنترل می‌شود)'],
      ['C. پکیج جدید p2e_product_tokens', 'مرز سخت', 'پکیج سوم بدون نیاز؛ L2 و Feature هنوز باید جدا شوند', 'بالا', 'متوسط'],
    ],
    decision: `B.
- \`tokens/core\`: Primitive از Figma variables.
- \`tokens/semantic\`: نقش × Brightness × Skin، از Theme collection با Dark/Light modes.
- \`tokens/components/<family>.g.dart\`: از Component Setهای Master.
- خروجی Tokenهای L2 به \`lib/shared/tokens/generated\` و Tokenهای Feature به \`lib/features/<f>/src/presentation/tokens/generated\` می‌رود.

مهاجرت به روش **Expand-Contract** انجام می‌شود:
1. ساخت فایل در مقصد جدید.
2. re-export موقت از مسیر قدیم با علامت \`@Deprecated\`.
3. مهاجرت import.
4. حذف re-export.

Generatorها بازنویسی نمی‌شوند. یک \`tool/tokens/lib/emit.cjs\` مشترک ساخته می‌شود (Header، manifest، check) و Generatorها به‌تدریج از آن استفاده می‌کنند.

Typography با نام کامل Figma ادامه می‌یابد. Persian منتظر R-003 است و Kalameh در برابر Vazirmatn تصمیم مالک لازم دارد (OD-06).

Spacing، Radius و Effect که در Figma متغیر ندارند (F-029)، Token مهندسی با Provenance «figma-measured» می‌گیرند.`,
    consequences: 'Phase 2 باید ۱۸ وابستگی L1 را به Tokenهای Component منتقل کند. شش فایل Token با ds=0 بدون شکستن L1 جابه‌جا می‌شوند: account_menu، home، mission_tours، player_profile، settings_* و games_tour_motion.',
  },
  {
    id: 'ADR-DS-04', title: 'Identity متمرکز و نگاشت Node', supersedes: 'تکمیل D-032/D-033 (قرارداد v1.1 بدون تغییر)', findings: 'F-005, F-024, F-035, F-036, RF-022, RF-030, BL-001, RC-3',
    context: '۴۳۷ Literal fileKey در کد هست و هیچ‌کدام به فایل مرجع نیست. ۱۲۹ پیاده‌سازی Identity ندارند. رجیستری componentId↔Set وجود ندارد.',
    options: [
      ['A. جست‌وجو و جایگزینی fileKey', 'سریع', 'nodeIdها اشتباه می‌مانند', 'کم', 'بالا'],
      ['B. رجیستری تولیدی + ثابت DesignSource + node-map + Ratchet (انتخاب)', 'یک منبع؛ تغییر بعدی فایل Figma فقط رجیستری را عوض می‌کند', 'ابزار تولید رجیستری و یک بار نگاشت node', 'متوسط', 'کم'],
    ],
    decision: `B.
- \`design/registry/components.json\` (تولیدی از Contract header + Snapshot Master) و \`design/registry/node-map.json\` (قدیم→Master با وضعیت).
- Generator یک کلاس Dart به نام \`DesignSource\` و جدول \`ComponentSource\` (componentId→setId/variantIds) در \`identity/generated\` می‌سازد.
- ElementIdentity، fileKey و nodeId را از این جدول Resolve می‌کند و فقط componentId و variant key را از ویجت می‌گیرد.
- **Literal ممنوع است.** Checker از شمارش امروز با Ratchet کاهشی اجرا می‌شود.
- Identity برای هر کلاس عمومی L1 و L2 اجباری است. وضعیت \`provisional\` فقط برای کامپوننت بدون Set در Master.`,
    consequences: 'Phase 1: نگاشت nodeها با خواندن فقط‌خواندنی Figma. Phase 3: مهاجرت Literalها خانواده به خانواده. Inspector و Viewer باید با Resolver جدید هم‌خوان شوند.',
  },
  {
    id: 'ADR-DS-05', title: 'استاندارد Component Contract و Registry', supersedes: 'تکمیل skill p2e-component-contract', findings: 'F-040, F-016, RF-020, RC-5',
    context: '۷۸ Contract متنی بدون قالب. فقط ۲ فایل بخش Variant و ۷ فایل بخش Identity دارند. رجیستری ماشین‌خوان وجود ندارد.',
    options: [
      ['A. فقط قالب Markdown', 'ساده', 'Checker نمی‌تواند بخواند', 'کم', 'متوسط'],
      ['B. Front matter YAML در همان Contract + رجیستری تولیدی (انتخاب)', 'یک فایل برای انسان و ماشین؛ بدون سیستم موازی', 'نوشتن Header برای ۳۲ خانواده', 'کم-متوسط', 'کم'],
      ['C. Storybook/Code Connect', 'ابزار آماده', 'Figma فقط‌خواندنی است (Code Connect نوشتن دارد)؛ Viewer موجود تکراری می‌شود', 'بالا', 'متوسط'],
    ],
    decision: 'B. Header هر Contract شامل فیلدهای زیر است. Contract متنی فعلی حفظ می‌شود و Header به آن اضافه می‌شود. رجیستری از Contractها، Snapshot و اسکن AST تولید می‌شود. اسکریپت‌های ممیزی نهایی به `tool/registry/` تبدیل می‌شوند.\n- family\n- figIds\n- masterSetIds\n- componentId\n- level\n- dartClass\n- canonical\n- axes (Figma→enum)\n- extensions\n- states\n- tokens\n- allowedWrappers\n- goldens\n- status\n- provenance',
    consequences: 'هر خانواده در چرخه خودش Header می‌گیرد. CI فرمان `dart run tool/registry/check.dart` را اجرا می‌کند.',
  },
  {
    id: 'ADR-DS-06', title: 'مدیریت Variant و State', supersedes: 'تکمیل D-009؛ رفع F-009، F-010', findings: 'F-008, F-009, F-010, F-011, F-020, F-021, F-030, F-041, F-042, F-043, RF-011, RF-013..016, RF-027, RC-7',
    context: 'Variantهای کد بر اساس نیاز فیچر رشد کرده‌اند (shop-discount در TextField، bookmark در AppBar، رنگ آزاد در AppButton). محور Language معادل ندارد.',
    options: [
      ['A. پارامتر آزاد برای هر نیاز', 'انعطاف', 'RC-7 ادامه می‌یابد', '0', 'بالا'],
      ['B. Enum برابر محورهای Figma + Extension ثبت‌شده (انتخاب)', 'قابل ردیابی؛ Checker پذیر', 'حذف پارامترهای رنگ آزاد و مهاجرت ۳۰٪ فراخوانی‌های AppButton', 'متوسط', 'متوسط'],
    ],
    decision: `B.
- هر محور Figma یک Enum است و نام خام در Contract ثبت می‌شود.
- محور Language با Directionality و Locale پوشش داده می‌شود، محور Theme با Brightness، و Size بین Setهای جدا با یک Enum در همان کلاس.
- State تعاملی (pressed، hover، focus، disabled، loading) از WidgetState است و پارامتر جدا نیست.
- Variant فقط‌کدی فقط به‌صورت \`extension\` با دلیل در Contract.
- پارامتر Color، TextStyle یا EdgeInsets عمومی در L1 حذف می‌شود و جای آن را Enum tone/appearance می‌گیرد.
- Variant مخصوص یک فیچر (shop-discount، bookmarkBadge) از L1 خارج می‌شود و به Slot یا Composite در L2/Local منتقل می‌شود.`,
    consequences: 'AppButton (F-010/F-030)، AppTextField، AppBarContent و AppBadge (icon mode) در Phase 4 اصلاح می‌شوند.',
  },
  {
    id: 'ADR-DS-07', title: 'معماری Compositeها و قانون استخراج', supersedes: 'جدید', findings: 'Final audit §03 (۱۵٪ Canonical)، F-019, F-045, RF-018',
    context: 'فقط ۳۳ از ۲۱۵ رابطه والد×جزء از فرزند Canonical استفاده می‌کنند. ۷۵ مورد بازسازی شده‌اند.',
    options: [
      ['A. استخراج همه اجزای داخلی', 'یکنواخت', 'انفجار کامپوننت؛ مغایر خواسته مالک', 'بالا', 'متوسط'],
      ['B. فهرست بسته اجزای «ممنوع‌الساخت» + قانون استخراج دوشرطی (انتخاب)', 'تمرکز روی ۹ جزء پرتکرار', 'نیاز به قاعده Checker مبتنی بر AST', 'متوسط', 'کم'],
    ],
    decision: 'B. Button، IconButton، Badge، Progress Bar، Price Tag، Thumbnail، Timer، Divider و Radio/Switch هرگز درون Composite بازسازی نمی‌شوند. یک جزء داخلی دیگر فقط وقتی استخراج می‌شود که (۱) در Master یک Component Set باشد یا (۲) در ≥۲ Composite در فایل‌های جدا تکرار شود. Composite محتوای متغیر را با Slot (Widget یا Builder) می‌گیرد و چیدمان ثابت را خودش دارد.',
    consequences: 'Thumbnail (FIG-062) و Timer/Countdown (FIG-063) استخراج می‌شوند؛ Mission Item به‌عنوان کلاس مستقل استخراج نمی‌شود مگر شرط (۲) برقرار شود. Checker: R-CMP-01 (AST: ساخت Primitive ممنوع درون کلاس Composite نگاشت‌شده).',
  },
  {
    id: 'ADR-DS-08', title: 'سیاست تعیین تکلیف پیاده‌سازی‌های موازی', supersedes: 'جدید', findings: 'F-013, F-015, F-016, RF-005, RF-026, Final audit §05',
    context: '۱۲۱ نقش parallel. بعضی‌ها Wrapper معتبرند و بعضی با تصمیم مصوب‌اند.',
    options: [['A. ادغام همه', 'یکنواخت', 'شکستن Wrapperهای معتبر و رفتارهای مصوب', 'بالا', 'بالا'], ['B. طبقه‌بندی چهارحالته (انتخاب)', 'متناسب', 'نیاز به بازبینی موردی', 'متوسط', 'کم']],
    decision: `B. هر موازی در یکی از چهار دسته قرار می‌گیرد:
- **DUPLICATE:** همان مسئولیت و ظاهر. ابتدا قابلیت لازم به Canonical اضافه می‌شود، بعد call siteها مهاجرت می‌کنند و در آخر نسخه قدیمی حذف می‌شود.
- **WRAPPER:** نگاشت داده دامنه به Canonical. می‌ماند، ولی باید فقط Canonical را بسازد (بدون بازسازی ظاهر).
- **SANCTIONED:** با یک D-### مصوب. با Master دوباره سنجیده و نتیجه در ADR خانواده ثبت می‌شود.
- **DIFFERENT:** مسئولیت متفاوت. نگاشت FIG برداشته و نام اصلاح می‌شود.

طبقه‌بندی در Header Contract (\`allowedWrappers\`) ثبت می‌شود.`,
    consequences: 'هر چرخه خانواده اول طبقه‌بندی می‌کند و بعد مهاجرت. عدد هدف «صفر DUPLICATE» است، نه «صفر موازی».',
  },
  {
    id: 'ADR-DS-09', title: 'استراتژی مهاجرت: چرخه خانواده‌به‌خانواده با Expand-Contract', supersedes: 'جایگزینی بند Build order در AGENTS.md برای کار استانداردسازی', findings: 'Final audit §10, BL-*',
    context: '۳۰۷ call site یکتا در ۹ فیچر. خطر Regression در Transition و Motion و Server-driven.',
    options: [
      ['A. Big-bang لایه‌به‌لایه', 'کوتاه روی کاغذ', 'بدون نقطه کنترل؛ Rollback سخت', '—', 'بسیار بالا'],
      ['B. Foundation یکجا، سپس چرخه عمودی هر خانواده (انتخاب)', 'هر PR کوچک و قابل Revert؛ اعتبارسنجی بصری هم‌زمان', 'زمان کل بیشتر', 'متوسط', 'کم'],
      ['C. فیچر به فیچر', 'مالکیت تیمی', 'یک کامپوننت چند بار بازنویسی می‌شود', 'بالا', 'متوسط'],
    ],
    decision: 'B. فازهای 0 تا 3 زیرساخت هستند. از فاز 4 هر خانواده یک چرخه دارد: Contract header → طبقه‌بندی موازی‌ها → اصلاح یا توسعه Canonical → اعتبارسنجی بصری مقابل Master → مهاجرت call siteها، هر PR در یک فیچر → حذف نسخه قدیمی → Ratchet. هر PR یک خانواده و یک فیچر را پوشش می‌دهد و با `git revert` برمی‌گردد.',
    consequences: 'جزئیات در 09-master-plan-phases.md.',
  },
  {
    id: 'ADR-DS-10', title: 'اعتبارسنجی سه‌دروازه‌ای', supersedes: 'تکمیل D-047 (Baselineها فقط Regression)', findings: 'F-048, RF-029, Final audit §06, RC-4',
    context: 'Goldenها Figma را اثبات نمی‌کنند. فقط ۱ از ۱۵۷ کامپوننت با Figma مقایسه شده است.',
    options: [
      ['A. فقط بازبینی چشمی', 'ارزان', 'غیرقابل اندازه‌گیری', 'کم', 'بالا'],
      ['B. Harness مرجع: رندر Variant با داده Figma و Diff پیکسلی مقابل Export Master (انتخاب)', 'اندازه‌پذیر', 'ساخت Harness و ذخیره رندرهای Figma', 'متوسط', 'کم'],
    ],
    decision: `B. سه دروازه:
- **(G-ARCH)** Checker و Registry check.
- **(G-VIS)** Harness در \`apps/design_system_viewer/test/figma_parity/\`. Variant با متن نمونه و اندازه Figma، DPR 1، فونت باندل و Dark/Light رندر می‌شود. مقایسه با PNG فقط‌خواندنی Master در Snapshot انجام می‌شود (\`renders/<variantId>.png\`). معیارها:
  - اندازه دقیق (±0px)
  - ΔE رنگ ≤ 2 در نواحی ثابت
  - Mismatch پیکسلی ≤ 1٪ با mask متن (Anti-aliasing)
  - تفاوت متن با مقایسه Metrics
- **(G-BEH)** تست‌های موجود ویجت، integration و Golden به‌عنوان Regression.`,
    consequences: 'Phase 3 Harness را می‌سازد. آستانه‌ها تصمیم مالک لازم دارند (OD-05).',
  },
  {
    id: 'ADR-DS-11', title: 'Governance: ثبت تصمیم، قوانین Agent و پیشگیری', supersedes: 'تکمیل D-018', findings: 'F-007, F-039, RC-5, RC-6',
    context: 'قوانین Agent کهنه‌اند (lib/ui) و Checker قوانین DS را پوشش نمی‌دهد.',
    options: [['A. سند جدید سیاست', '—', 'سیستم موازی با رجیستر', '—', 'متوسط'], ['B. همان رجیسترها و Ruleها + ADR در docs/architecture/adr (انتخاب)', 'بدون سیستم جدید', '—', 'کم', 'کم']],
    decision: `B.
- هر ADR مصوب یک ردیف D-### در \`decisions.md\` دارد که به \`docs/architecture/adr/ADR-DS-xx.md\` لینک می‌دهد.
- قوانین Agent فقط در فایل‌های Canonical (\`AGENTS.md\`، \`docs/agents/rules\`، \`.agents/skills\`) به‌روز می‌شوند و بعد Sync اجرا می‌شود.
- قوانین جدید Checker ابتدا در حالت Ratchet (شمارش امروز، اجازه افزایش ندارد) و بعد در حالت Error اجرا می‌شوند.
- فرایند ساخت کامپوننت جدید در 04 آمده است.`,
    consequences: 'Phase 0 فقط ثبت می‌کند. تغییر اجرایی Ruleها پس از تأیید Master Plan.',
  },
  {
    id: 'ADR-DS-12', title: 'جایگاه بخش‌های توسعه‌نیافته (Wallet، Support، Social)', supersedes: 'جدید (تصمیم محصول جدا: OD-04)', findings: 'RF-023, RF-024, RF-025, F-012, F-044',
    context: '۱۷ NF در Wallet (فیچر وجود ندارد)، ۱۳ NIY در Support (D-232/D-235)، ۷ NIY در Social (TabPlaceholder).',
    options: [['A. ساختن کامپوننت‌ها از الان', 'آماده', 'ترکیب توسعه فیچر با اصلاح معماری؛ کامپوننت بی‌مصرف', 'بالا', 'متوسط'], ['B. فقط Contract و سطح هدف، ساخت هم‌زمان با فیچر (انتخاب)', 'بدون کار هدر', '—', 'کم', 'کم']],
    decision: 'B. این خانواده‌ها از فازهای اجرایی بیرون‌اند. فقط اجزای مشترکشان (Large Badge Base، Price Tag، Radio، Step Wizard، Logo Tile) در خانواده‌های L1/L2 خودشان استاندارد می‌شوند. هر وقت مالک یکی از این فیچرها را شروع کند، باید با Contractها و قوانین همین Plan ساخته شود. FIG-067 خارج از محدوده است (D-223).',
    consequences: 'تصمیم محدوده محصول با مالک است (OD-04). تکمیل Plan به آن وابسته نیست.',
  },
];
fs.mkdirSync(path.join(M, 'adr'), { recursive: true });
for (const a of ADR) {
  fs.writeFileSync(path.join(M, 'adr', a.id + '.md'), `# ${a.id} — ${a.title}

وضعیت: **پیش‌نویس، منتظر تأیید مالک**. پس از تأیید، به‌صورت D-### در \`docs/agents/registers/decisions.md\` ثبت می‌شود و فایل به \`docs/architecture/adr/\` منتقل می‌شود.
رابطه با تصمیم‌های فعلی: ${a.supersedes}
یافته‌های پوشش‌داده‌شده: ${a.findings}

## زمینه
${a.context}

## گزینه‌ها
${T(['گزینه', 'مزایا', 'معایب', 'هزینه مهاجرت', 'ریسک'], a.options)}

## تصمیم پیشنهادی
${a.decision}

## پیامدها
${a.consequences}
`);
}
fs.writeFileSync(path.join(M, '03-adr-drafts.md'), `# 03 — تصمیمات معماری (پیش‌نویس ADR)

هیچ‌کدام فعال نیستند. پس از تأیید مالک، هر ADR یک D-### در رجیستر می‌گیرد (ADR-DS-11).

${T(['ADR', 'موضوع', 'انتخاب (خلاصه)', 'جایگزین/تکمیل', 'یافته‌ها'], ADR.map((a) => [`[${a.id}](adr/${a.id}.md)`, a.title, a.decision.split('\n')[0].replace(/\|/g, '/').slice(0, 160), a.supersedes, a.findings]))}
`);
console.log('ADRs', ADR.length);
