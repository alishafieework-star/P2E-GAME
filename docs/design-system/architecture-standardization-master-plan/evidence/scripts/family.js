// Builds data/family-strategy.csv and 05-component-standardization-strategy.md.
// Inputs (read-only): final-audit registry + this plan's migration-dedup.json. Hand decisions are in S below.
const fs = require('fs');
const path = require('path');
const M = path.resolve(__dirname, '../..');
const FA = path.resolve(M, '../component-reconciliation-final-audit/data');
const reg = require(path.join(FA, 'component-master-registry.json'));
const dedup = require(path.join(M, 'data/migration-dedup.json'));
const fam = Object.fromEntries(reg.families.map((f) => [f.familyId, f]));
const fig2fam = Object.fromEntries(reg.components.map((c) => [c.figId, c.family]));

// Stats per family
const st = {};
for (const f of reg.families) st[f.familyId] = { sites: new Set(), from: new Set(), unverified: 0, rebuilt: 0, canonInner: 0, innerTotal: 0, noId: 0, impls: new Set(), actions: {} };
for (const s of dedup.sites) for (const fid of s.figIds) { const F = fig2fam[fid]; if (!F) continue; st[F].sites.add(s.site); s.from.forEach((x) => st[F].from.add(x)); }
for (const c of reg.components) {
  const S = st[c.family];
  for (const i of c.implementations) {
    if (S.impls.has(i.implId)) continue;
    S.impls.add(i.implId);
    S.actions[i.action] = (S.actions[i.action] || 0) + 1;
    if (i.identityStatus === 'NONE') S.noId++;
  }
  for (const p of c.innerParts) {
    S.innerTotal++;
    if (/NOT_FOUND_IN_SUBTREE|NOT_IN_SUBTREE_SLOT_POSSIBLE/.test(p.status)) S.unverified++;
    if (/REBUILT/.test(p.status)) S.rebuilt++;
    if (p.status === 'USES_CANONICAL_CHILD') S.canonInner++;
  }
}

// Hand strategy. wave: P4=Wave A (L1), P5=Wave B (L2), P6=Wave C (Local), OUT=ADR-DS-12.
// canon = validated canonical (CR-## = canonical review correction, see §3).
const S = {
  'FAM-01': ['P4', 1, 'L1', 'AppButton (L1) — keep', 'KEEP_FIX + MERGE', 'حذف پارامترهای رنگ آزاد به‌نفع Enum tone (F-010/F-030)؛ Press از engineering JSON؛ Token دکمه به tokens/components/button؛ ShopGradientButton → AppButton tone=gradient فقط اگر Master دارد وگرنه Variant extension ثبت‌شده (D-164 بازسنجی)', 'BL-006..009, F-010, F-030, RF-011'],
  'FAM-02': ['P4', 2, 'L1', 'CR-01: AppIconButton جدید = Facade نازک روی AppButton icon-only (به‌جای AddressMapIconAction محلی)', 'CREATE(facade) + MERGE', '۵ پیاده‌سازی محلی (AccountMenuClose، _QuietIcon، _CircleIconButton، GamesSearchIcon، GamesItemAction) و AddressMapIconAction به Facade مهاجرت؛ Facade ظاهر نمی‌سازد', 'BL-023, BL-032, F-013'],
  'FAM-03': ['P4', 3, 'L1', 'AppBadge (L1) — keep; AppStatusChip ادغام', 'KEEP_FIX + EXTEND + MERGE', 'محور Icon mode (none/outline) با Master تطبیق؛ AppStatusChip به Variant یا Wrapper نازک؛ ۵ Badge محلی (Mission/Shop/AccountMenu/MissionSource/Username) مهاجرت', 'BL-010..012, F-008, F-009'],
  'FAM-12': ['P4', 4, 'L1', 'AppProgressBar (L1) — keep', 'KEEP_FIX + MERGE', 'جداکردن reelProgress (games token) به Variant یا Slot؛ ۵ Track محلی مهاجرت', 'BL-022'],
  'FAM-17D': ['P4', 5, 'L1', 'CR-02: AppDivider جدید در L1 (LabeledDivider در Auth می‌ماند به‌عنوان Wrapper، D-067)', 'CREATE + MERGE', 'Divider ساده و Labeled از Master؛ ۷ Divider محلی Shop/Summary/Coin مهاجرت', 'BL-035, D-067'],
  'FAM-08': ['P4', 6, 'L1', 'CR-03: AppThumbnail جدید در L1 (GameMediaTile → Wrapper دامنه)', 'CREATE + WRAP + MERGE', 'FIG-062 Thumbnail و FIG-019 Media Thumbnail؛ ShopPhysicalMedia و ShopPrizeMediaSlider به Thumbnail', 'BL-016, BL-031'],
  'FAM-09': ['P4', 7, 'L1', 'CR-04: AppToast در L1 (ConfirmationToast L2 → ادغام در L1؛ AppToast محلی همنام حذف)', 'MOVE_LEVEL + MERGE', 'Notification (FIG-021) Variant همان Toast؛ ShopPhysicalNotice بازبینی', 'BL-017'],
  'FAM-07': ['P4', 8, 'L1', 'AppFilterChip (L1) — keep', 'KEEP_FIX + MERGE', 'جداکردن Chart-chip از games token؛ ShopFilterChip (D-164) بازسنجی با Master؛ _IdeaPill مهاجرت', 'BL-020, D-164'],
  'FAM-06': ['P4', 9, 'L1 + Local', 'AppSwitch (L1) — keep؛ AccountToggleRow محلی', 'KEEP_FIX + MERGE', 'AppSwitch از GamesComponentMetrics جدا؛ ردیف Toggle در FAM-17 حل می‌شود', 'BL-067'],
  'FAM-05': ['P4', 10, 'L1 + L2 + Local', 'AppRadio/AppRadioPresentation (L1)؛ Radio Box و Choice Row → L2 ChoiceOption', 'KEEP_FIX + PROMOTE_L2 + MERGE', 'SettingsChoiceMark و ShopSelectionMark به AppRadioPresentation؛ SettingsRecoveryOption/AccountLimitOption/LinkedServiceChoice/IdentityDocumentChoices یک L2 ChoiceOption؛ Theme Picker محلی', 'BL-021, BL-036, BL-058'],
  'FAM-04': ['P4', 11, 'L1', 'AppTextField / AppPasswordField / AppOtpField (L1) — keep', 'KEEP_FIX + MERGE', 'shop-discount و AuthEntry token از L1 خارج (Slot)؛ IdentityFormField/AddressInputField/ProfileDisplayNameField/SettingsPassword* مهاجرت؛ Chat Composer NF → ADR-DS-12', 'BL-013..015, F-020'],
  'FAM-10': ['P4', 12, 'L1', 'AppSegmentedTabs (L1) — keep؛ Segmented Control از Master Set جدا', 'KEEP_FIX + EXTEND + MERGE', '۴ Tabs محلی (MissionGames/ShopInventory/SourceLegal/_Tabs) مهاجرت', 'BL-018, BL-019'],
  'FAM-13': ['P4', 13, 'L1 + L2', 'CR-05: AppPageIndicator (L1) برای Dots و Tour Step Dot؛ CR-06: AppTourSpotlight در L1 (TourSpotlight فعلی ارتقا)؛ Step Wizard → L2', 'PROMOTE_L1 + MERGE', 'GamesTourSpotlight و _Progress مهاجرت؛ AddressSteps → L2 StepWizard؛ IdentityFlowForm بازبینی', 'BL-024, BL-025, BL-030, BL-033, BL-034, BL-039'],
  'FAM-14': ['P4', 14, 'L1', 'AppBarContent (L1) — keep', 'KEEP_FIX + MERGE', 'bookmarkBadge (games) به Slot؛ ۸ AppBar محلی مهاجرت؛ Chrome cap 1.3 حفظ', 'BL-026, F-021'],
  'FAM-15': ['P4', 15, 'L1', 'AppNavigationBar / AppNavigationItem (L1) — keep', 'KEEP_FIX', 'فقط Identity و Token مرجع؛ ریسک کم', '—'],
  'FAM-16': ['P4', 16, 'L1', 'CR-07: AppPageHeader جدید در L1 (ProfilePageHeading → حذف پس از مهاجرت)؛ AppSectionHeader (L1) keep', 'CREATE + MERGE', 'GamesPageIntro/MissionHeading/JourneyHeader/AuthIntro/IdentityIntroTitle مهاجرت؛ Ad Section Header Variant یا Slot', 'BL-027, BL-028'],
  'FAM-11': ['P5', 1, 'L2', 'RewardPill (L2) برای Points و HtmlCoinMark (L2) برای Icon — keep؛ یکی‌سازی در یک خانواده PriceTag', 'KEEP_FIX + MERGE', 'اولین L2 چون فرزند ۵ خانواده است؛ RewardBadge، LeaderboardPointsTag، MissionRewardRow، _RewardPill، ShopPriceLine، _CoinTag، ShopMoneyIcon مهاجرت؛ Token به lib/shared/tokens', 'BL-037, BL-038'],
  'FAM-17': ['P5', 2, 'L2 + Local', 'SettingsRow → L2 ListRow (با Slotهای Leading/Trailing: Switch، Radio، Chevron، Badge)؛ AccountMenuItem → Variant', 'PROMOTE_L2 + MERGE', 'List Item NONSTANDARD → همان ListRow؛ Device و Linked Account محلی می‌مانند ولی روی ListRow', 'BL-029, BL-040, BL-056, BL-075'],
  'FAM-18': ['P5', 3, 'L2', 'CR-08: AppKeyValueRow (L1) پایه Details؛ DetailsCard L2 روی آن (_SummaryValue خصوصی کنار گذاشته)؛ AppStickyActionBar (L1) برای Bottom CTA', 'PROMOTE_L2 + MERGE', 'Receipt (ShopReceipt) → L2 ReceiptCard با Paper؛ MissionReceipt مهاجرت؛ SettingsActions/IdentityActionFooter → AppStickyActionBar', 'BL-041, BL-042, BL-054'],
  'FAM-21': ['P5', 4, 'L2 + Local', 'QuestCard → L2 MissionCard؛ QuestProgress و Countdown → L2', 'PROMOTE_L2 + MERGE', 'MissionTaskCard/ReadyQuest/Panel/Story ادغام؛ Mission Item استخراج نمی‌شود مگر شرط ADR-DS-07؛ NF Requirements → فقط وقتی فیچر بخواهد؛ FIG-067 OOS؛ D-193 بازسنجی', 'BL-044..047, D-193'],
  'FAM-22': ['P5', 5, 'L2 + Local', 'GameCompactCard، GameExpandCard، SponsoredGameCard → L2 (جایگزینی بخشی D-017/D-101)؛ بقیه Local', 'PROMOTE_L2 + MERGE', 'Home و Onboarding و Settings مصرف‌کننده؛ HomeSponsoredCard و _GameCard مهاجرت؛ Hero/Level/Studio محلی', 'BL-048, BL-049, BL-052, BL-069'],
  'FAM-23': ['P5', 6, 'L2 + Local', 'GameInfoRow (L2) keep؛ DownloadGameRow → L2 GameListRow', 'PROMOTE_L2 + MERGE', 'ProfileGameRow/PlayerHubInstalledGame/_AppRow/MissionGameRow مهاجرت؛ Chart/Bookmark روی GameActionRow محلی', 'BL-050, BL-051, BL-070, BL-074'],
  'FAM-27': ['P5', 7, 'L2', 'LeaderboardRankRow (L2) — keep', 'KEEP_FIX + MERGE', '_RankingRows و _RaisedRank مهاجرت', 'BL-053'],
  'FAM-30': ['P5', 8, 'L2 + Local', 'AccountMenuStat → L2 StatTile؛ Verify Status → AppBadge/AppStatusChip Variant', 'PROMOTE_L2 + MERGE', '۵ Stat محلی مهاجرت؛ Camera و ID Card محلی؛ کار هم‌زمان Settings phase-08 (D-376) باید اول Merge شود', 'BL-057, BL-073, BL-076'],
  'FAM-32': ['P5', 9, 'L2', 'PasswordAccountCard → L2 SignedInAccountCard', 'PROMOTE_L2 + MERGE', 'ContinueAsCard (Auth) و AccountSwitcherRow (Settings) مهاجرت', 'BL-059'],
  'FAM-19': ['P6', 1, 'Local + L2', 'AddressSavedCard (L2) keep؛ Map/Marker/Control محلی', 'KEEP_FIX', 'AddressMapIconAction به AppIconButton (FAM-02)؛ Callout NF', 'BL-068'],
  'FAM-20': ['P6', 2, 'Local + L2', 'HomeReelTile → L2 ReelTile (Home + Games)؛ بقیه Local', 'PROMOTE_L2(1) + KEEP', 'ReelTile محلی مهاجرت؛ Progress درونی به AppProgressBar', 'BL-043'],
  'FAM-24': ['P6', 3, 'Local', 'همه Local — keep', 'KEEP_FIX', 'فقط اجزای درونی (Stars، Progress) و Identity', '—'],
  'FAM-25': ['P6', 4, 'Local + L2', 'EventOfferCard (L2) keep؛ MissionCampaignBanner Local', 'KEEP_FIX', 'Campaign List Card NF', '—'],
  'FAM-28': ['P6', 5, 'Local', 'Shop cards همه Local — keep', 'KEEP_FIX + INNER', 'اجزای درونی: Price Tag، Badge، Radio، Divider از canonical؛ Wallet Transaction NONSTANDARD → ADR-DS-12', 'BL-071, BL-072'],
  'FAM-26': ['OUT', 0, 'Local + L2', '— (NIY؛ PlayerAvatar L2 موجود)', 'DEFER', 'ADR-DS-12: ساخت هم‌زمان با فیچر Social', 'BL-079'],
  'FAM-29': ['OUT', 0, 'Local + L2', '— (NIY؛ D-232/D-235)', 'DEFER', 'ADR-DS-12؛ Chat bubble موجود در Shop محلی می‌ماند', 'BL-055'],
  'FAM-31': ['OUT', 0, 'Local', '— (۱۷ NF؛ فیچر Wallet ندارد)', 'DEFER', 'ADR-DS-12؛ AccountWalletBody Legacy تا تصمیم مالک (OD-04)', 'BL-078'],
};
const famOf = (k) => k.replace(/D$/, '');
const rows = [];
for (const k of Object.keys(S)) {
  const f = fam[famOf(k)];
  const s = st[famOf(k)];
  const [wave, order, level, canon, actions, notes, links] = S[k];
  const isDivider = k === 'FAM-17D';
  rows.push({
    key: k, familyId: famOf(k), family: isDivider ? 'Divider (FIG-052, sub-family of FAM-17)' : f.family, wave, order, targetLevel: level, canonical: canon, actions, notes, links,
    components: isDivider ? 1 : f.components, parallels: isDivider ? 7 : f.parallelImplementations,
    uniqueCallSites: isDivider ? '(in FAM-17)' : s.sites.size, distinctParallelFrom: isDivider ? '' : s.from.size,
    innerRows: isDivider ? '' : s.innerTotal, innerCanonical: isDivider ? '' : s.canonInner, innerRebuilt: isDivider ? '' : s.rebuilt, innerUnverified: isDivider ? '' : s.unverified,
    implsNoIdentity: isDivider ? '' : s.noId, risk: f.risk,
  });
}
const cols = Object.keys(rows[0]);
const esc = (v) => { v = String(v ?? ''); return /[",\n]/.test(v) ? `"${v.replace(/"/g, '""')}"` : v; };
fs.writeFileSync(path.join(M, 'data/family-strategy.csv'), [cols.join(','), ...rows.map((r) => cols.map((c) => esc(r[c])).join(','))].join('\n') + '\n');

const tot = (w) => rows.filter((r) => r.wave === w);
const sum = (rs, k) => rs.reduce((a, r) => a + (typeof r[k] === 'number' ? r[k] : 0), 0);
const T = (h, rs) => `| ${h.join(' | ')} |\n|${h.map(() => '---').join('|')}|\n` + rs.map((r) => `| ${r.join(' | ')} |`).join('\n');
const waveName = { P4: 'Wave A — L1 (فاز 4)', P5: 'Wave B — L2 (فاز 5)', P6: 'Wave C — Local (فاز 6)', OUT: 'خارج از فازهای اجرایی (ADR-DS-12)' };
let md = `# 05 — استراتژی استانداردسازی کامپوننت‌ها (خانواده به خانواده)

داده کامل: [data/family-strategy.csv](data/family-strategy.csv). این جدول را \`evidence/scripts/family.js\` از رجیستری ممیزی نهایی و dedupe همین Plan می‌سازد.
شماره call siteها **یکتا** هستند (۳۰۷ کل، [migration-dedup.json](data/migration-dedup.json)). یک call site ممکن است در چند خانواده شمرده شود، اگر چند FIG را پوشش دهد.

## ۱. قاعده تصمیم برای هر خانواده
انتخاب‌های مجاز (به ترتیب ترجیح):
1. **KEEP:** درست است.
2. **KEEP_FIX:** Canonical درست است ولی Token، Identity یا Variant اصلاح لازم دارد.
3. **EXTEND:** Variant یا State جاافتاده به Canonical اضافه می‌شود.
4. **MERGE:** موازی DUPLICATE به Canonical می‌رود (ADR-DS-08).
5. **WRAP:** Wrapper دامنه روی Canonical می‌ماند و فقط Canonical را می‌سازد.
6. **MOVE_LEVEL / PROMOTE:** تغییر سطح طبق ADR-DS-02.
7. **CREATE:** فقط وقتی هیچ پیاده‌سازی قابل ارتقا وجود ندارد یا Canonical فعلی دامنه‌دار است و نمی‌توان آن را عمومی کرد.
8. **DELETE_LEGACY:** فقط بعد از مهاجرت کامل، صفر مصرف و پاس شدن Gateها.
9. **DEFER:** محدوده محصول.

## ۲. جدول خانواده‌ها
`;
for (const w of ['P4', 'P5', 'P6', 'OUT']) {
  const rs = tot(w).sort((a, b) => a.order - b.order);
  md += `\n### ${waveName[w]}\n` + (w !== 'OUT' ? `مجموع: ${rs.length} خانواده، ${sum(rs, 'parallels')} موازی، ${sum(rs, 'uniqueCallSites')} call site (با هم‌پوشانی بین خانواده‌ها)، ${sum(rs, 'innerUnverified')} جزء درونی تأییدنشده.\n\n` : '\n');
  md += T(['#', 'خانواده', 'سطح هدف', 'Canonical تأییدشده', 'عملیات', 'موازی / call site', 'درونی (canon/rebuilt/unverified)', 'یادداشت', 'پیوند'], rs.map((r) => [r.order || '—', `${r.familyId} ${r.family}`, r.targetLevel, r.canonical, r.actions, `${r.parallels} / ${r.uniqueCallSites}`, r.innerRows === '' ? '—' : `${r.innerCanonical}/${r.innerRebuilt}/${r.innerUnverified} از ${r.innerRows}`, r.notes, r.links])) + '\n';
}
md += `
## ۳. اصلاح Canonicalهای ممیزی نهایی (CR)
ممیزی نهایی Canonical را با امتیاز خودکار انتخاب کرد. در نه مورد، این انتخاب با قانون سطح سازگار نیست. Plan انتخاب را این‌طور اصلاح می‌کند (هر مورد در چرخه خانواده با Master دوباره سنجیده می‌شود):

${T(['CR', 'FIG', 'Canonical ممیزی', 'مشکل', 'Canonical هدف'], [
  ['CR-01', 'FIG-032 Icon Button', 'AddressMapIconAction (Local)', 'L1 نمی‌تواند به Local وابسته باشد', 'AppIconButton (Facade روی AppButton icon-only؛ FIG-007..009 هم همین را دارند)'],
  ['CR-02', 'FIG-052 Divider', 'LabeledDivider (Auth، D-067)', 'تک‌مالک Auth است ولی ۷ Divider دیگر دارد', 'AppDivider در L1؛ LabeledDivider Wrapper در Auth'],
  ['CR-03', 'FIG-019 Media Thumbnail', 'GameMediaTile (Local)', 'دامنه‌دار (game)', 'AppThumbnail در L1؛ GameMediaTile Wrapper'],
  ['CR-04', 'FIG-020 Toast', 'ConfirmationToast (L2)', 'سطح هدف L1 است', 'AppToast در L1 (منتقل‌شده از ConfirmationToast)'],
  ['CR-05', 'FIG-033 Tour Step Dot', '_Progress (خصوصی)', 'کلاس خصوصی نمی‌تواند Canonical باشد', 'AppPageIndicator (L1، موجود)'],
  ['CR-06', 'FIG-034 Tour Focus Ring', 'TourSpotlight (Local)', 'سطح هدف L1 است', 'AppTourSpotlight (ارتقای TourSpotlight؛ Painterها همراهش)'],
  ['CR-07', 'FIG-038 Page Header', 'ProfilePageHeading (L2)', 'سطح هدف L1؛ نام دامنه‌دار', 'AppPageHeader در L1'],
  ['CR-08', 'FIG-045 Details Card', '_SummaryValue (خصوصی)', 'خصوصی؛ AppKeyValueRow در L1 موجود است', 'L2 DetailsCard روی AppKeyValueRow'],
  ['CR-09', 'FIG-046 Bottom CTA', 'SettingsActions (Local)', 'AppStickyActionBar در L1 موجود است', 'AppStickyActionBar'],
])}

با این اصلاح، **CREATE واقعی فقط ۴ مورد** است: AppIconButton (Facade)، AppDivider، AppThumbnail و AppPageHeader. بقیه موارد Promote یا Move هستند.

## ۴. چرخه هر خانواده (همان ترتیب برای همه)
1. **Re-scan:** اسکنر رجیستری روی HEAD اجرا می‌شود و call siteها، موازی‌ها و Inner partها به‌روز می‌شوند (حل محدودیت «Call siteها تا HEAD»).
2. **Contract header:** شامل محورها، Stateها، Tokenها، سطح، allowedWrappers و masterSetIds (ADR-DS-05).
3. **طبقه‌بندی موازی‌ها:** هر موازی DUPLICATE، WRAPPER، SANCTIONED یا DIFFERENT می‌شود (ADR-DS-08). Inner partهای \`NOT_FOUND\` و \`SLOT_POSSIBLE\` با رندر بررسی می‌شوند.
4. **اصلاح یا توسعه Canonical** با Token و Identity مرجع. G-VIS باید مقابل Master پاس شود.
5. **مهاجرت:** هر PR یک فیچر را پوشش می‌دهد. G-ARCH، G-VIS و G-BEH باید پاس شوند.
6. **حذف Legacy:** بعد از صفر شدن مصرف.
7. **Ratchet:** شمارش‌های Checker برای آن خانواده قفل می‌شوند.
`;
md += fs.readFileSync(path.join(__dirname, 'issue-paths.md'), 'utf8');
fs.writeFileSync(path.join(M, '05-component-standardization-strategy.md'), md);
console.log(rows.length, 'rows', ['P4', 'P5', 'P6', 'OUT'].map((w) => w + ':' + tot(w).length).join(' '));
