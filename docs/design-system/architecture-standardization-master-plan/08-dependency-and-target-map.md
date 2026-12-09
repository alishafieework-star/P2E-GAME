# 08 — نقشه وابستگی و هدف

## ۱. وابستگی فازها
```mermaid
graph LR
  P0["P0 تصمیم‌ها و Baseline<br/>(docs + rules)"] --> P1["P1 ابزار: Snapshot Master،<br/>node-map، registry scanner، Ratchet"]
  P1 --> P2["P2 Token و Theme لایه‌ای"]
  P1 --> P3["P3 Identity مرکزی + Parity harness"]
  P2 --> P4["P4 Wave A — L1"]
  P3 --> P4
  P4 --> P5["P5 Wave B — L2"]
  P5 --> P6["P6 Wave C — Local و صفحه‌ها"]
  P6 --> P7["P7 Legacy cleanup و Error mode"]
  OD3{{"OD-03 بازسنجی D-164/D-193"}} -.-> P4
  OD3 -.-> P5
  OD2{{"OD-02 جایگزینی D-017/D-101"}} -.-> P5
  OD5{{"OD-05 آستانه بصری"}} -.-> P3
```
P2 و P3 می‌توانند موازی اجرا شوند، چون فایل‌های مشترک ندارند (Token در برابر identity و viewer test).

## ۲. وابستگی خانواده‌ها (فرزند استاندارد → Composite)
```mermaid
graph TB
  subgraph A["Wave A (L1)"]
    BTN[FAM-01 Button] --> IBTN[FAM-02 IconButton facade]
    BDG[FAM-03 Badge]
    PRG[FAM-12 Progress]
    DIV[Divider]
    THM[FAM-08 Thumbnail]
    TST[FAM-09 Toast]
    CHP[FAM-07 Chip]
    SWT[FAM-06 Switch]
    RAD[FAM-05 Radio]
    TXT[FAM-04 TextField]
    TAB[FAM-10 Tabs]
    STP[FAM-13 Pager/Tour]
    BAR[FAM-14 AppBar]
    NAV[FAM-15 Navigator]
    HDR[FAM-16 Page/Section header]
  end
  subgraph B["Wave B (L2)"]
    PT[FAM-11 Price Tag]
    ROW[FAM-17 ListRow]
    DET[FAM-18 Details/Receipt/CTA]
    MC[FAM-21 Mission card]
    GC[FAM-22 Game cards]
    GR[FAM-23 Game rows]
    LB[FAM-27 Leaderboard]
    ST[FAM-30 Stat/Verify]
    ACC[FAM-32 Signed-in account]
  end
  IBTN --> BAR
  BDG --> PT
  BTN --> MC
  PT --> MC
  PRG --> MC
  PT --> GC
  BDG --> GC
  THM --> GC
  THM --> GR
  BTN --> GR
  PT --> GR
  SWT --> ROW
  RAD --> ROW
  BDG --> ROW
  DIV --> DET
  PT --> DET
  BTN --> DET
  PT --> LB
  BDG --> ST
  ROW --> ACC
  C["Wave C (Local): Map, Home modules, Reviews, Campaign, Shop cards"]
  GC --> C
  PT --> C
  ROW --> C
```
ترتیب داخل هر Wave این است که فرزند همیشه قبل از والد استاندارد شود. به همین دلیل Price Tag اولین خانواده L2 است و Button و IconButton اولین خانواده‌های L1.

## ۳. نقشه هدف کلاس‌ها (خلاصه؛ جزئیات در `data/family-strategy.csv`)

| سطح | کلاس‌های هدف |
|---|---|
| L1 موجود (اصلاح) | AppButton، AppBadge، AppTextField، AppPasswordField، AppOtpField، AppRadio، AppRadioPresentation، AppSwitch، AppFilterChip، AppProgressBar، AppSegmentedTabs، AppPageIndicator، AppBarContent، AppNavigationBar، AppNavigationItem، AppSectionHeader، AppKeyValueRow، AppStickyActionBar، AppSheet، AppDialog، AppSearchField، AppFilterSheet، AppCheckbox |
| L1 جدید یا ارتقایافته | AppIconButton (Facade)، AppDivider، AppThumbnail، AppPageHeader، AppToast (از ConfirmationToast)، AppTourSpotlight (از TourSpotlight) |
| L2 موجود | RewardPill/HtmlCoinMark → خانواده PriceTag، GameInfoRow، LeaderboardRankRow، AddressSavedCard، EventOfferCard، PlayerAvatar |
| L2 ارتقایافته | ListRow (SettingsRow)، ChoiceOption، StepWizard (AddressSteps)، DetailsCard، ReceiptCard (ShopReceipt)، MissionCard (QuestCard)، QuestProgress، Countdown، GameCompactCard، GameExpandCard، SponsoredGameCard، GameListRow (DownloadGameRow)، StatTile (AccountMenuStat)، SignedInAccountCard (PasswordAccountCard)، ReelTile |
| L2 → بازگشت به فیچر | ویجت‌های `lib/shared/widgets/settings_*` با تنها یک فیچر مصرف‌کننده (بازبینی در Wave B) |

## ۴. نقشه فایل‌ها برای Agentهای اجرا
| فاز | فایل یا ماژول‌هایی که حق تغییر دارد |
|---|---|
| P0 | `docs/agents/registers/decisions.md`، `docs/architecture/adr/`، `AGENTS.md`، `docs/agents/rules/*`، `.agents/skills/*`، `docs/agents/figma-map.md` و فایل‌های تولیدی Sync |
| P1 | `design/figma/<master>/`، `design/registry/`، `tool/registry/`، `tool/check_architecture.dart`، `tool/architecture_baseline.json`، CI |
| P2 | `tool/tokens/**`، `packages/design_system/lib/src/tokens/**`، `lib/shared/tokens/**`، `lib/features/*/src/presentation/tokens/**`، `packages/design_system/lib/design_system.dart` و importها (codemod) |
| P3 | `packages/design_system/lib/src/identity/**`، `apps/design_system_viewer/**` (Inspector، specs، `test/figma_parity`) |
| P4 | `packages/design_system/lib/src/components/<family>/**`، Contractها، Gallery و call siteهای همان خانواده |
| P5 | `lib/shared/widgets/<family>/**`، `lib/shared/tokens/**`، call siteها |
| P6 | `lib/features/<f>/src/presentation/**` |
| P7 | حذف فایل‌های Deprecated و Baseline=0 |
