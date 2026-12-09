# 11 — Backlog اجرایی اولویت‌دار

داده: [data/backlog.csv](data/backlog.csv) (54 قلم، تولید با `evidence/scripts/trace.js`). ترتیب اولویت همان ترتیب فاز و ترتیب چرخه در 05 است.
هر قلم به BL، F، RF یا FA ممیزی‌ها پیوند دارد. Backlog ممیزی نهایی (BL-001…079) بازنویسی نمی‌شود؛ نگاشت کامل آن در [data/findings-traceability.csv](data/findings-traceability.csv) است.
قلم‌های `owner` تصمیم مالک‌اند و بقیه قابل سپردن به Agent اجرا هستند.

## P0 (4)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-001 | تأیید Master Plan و پاسخ OD-01..OD-04 | 12-* | پاسخ مالک ثبت شده | owner |
| EB-002 | ثبت ADR-DS-01..12 به‌صورت D-### و انتقال به docs/architecture/adr | BL-001, BL-002, F-006, RF-028 | ۱۲ ردیف D-### | agent |
| EB-003 | به‌روزرسانی AGENTS.md، Ruleها، Skillها و figma-map + Sync | F-039, RC-6 | R-DOC-01 = 0؛ sync --check پاس | agent |
| EB-004 | فهرست فایل‌های قفل از کار هم‌زمان | 07 §۴ | فایل locks در docs/architecture | agent |

## P1 (6)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-010 | Snapshot کامل Master با manifest و LATEST | F-001, RF-001 | Variables+modes، ۶۳ style، Icons، ۱۵۷ Set | agent |
| EB-011 | رندر PNG هر Variant L1/L2 (فقط‌خواندنی) | F-048, RF-029 | renders/ برای ۴۰ FIG هدف L1 و ۳۳ L2 | agent |
| EB-012 | node-map.json قدیم → Master | BL-001, F-005, RF-030 | ≥۹۵٪ غیرمبهم | agent |
| EB-013 | tool/registry scan/build/check (Dart) | F-040, RC-5 | بازتولید ۱۵۷ FIG و ۲۵۳ پیاده‌سازی | agent |
| EB-014 | قوانین Checker جدید با Ratchet و architecture_baseline.json | F-007, 04 §5 | CI سبز؛ Baseline ثبت | agent |
| EB-015 | طبقه‌بندی اولیه ۱۴۰ Hidden و ۱۶۱ unmapped reused≥2 | FA-06, BL-066 | هر کلاس: خانواده یا Local معتبر | agent |

## P2 (5)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-020 | Semantic از Theme collection (Dark/Light modes) | BL-004, F-002, F-025, F-026, F-049 | Skin resolver بدون تغییر API | agent |
| EB-021 | emit مشترک Generator و Header استاندارد | F-003, R-TOK-01 | R-TOK-01 = 100٪ | agent |
| EB-022 | جابه‌جایی ۹ فایل Token گروه ۱ (Expand-Contract) | BL-003, F-017 | R-DS-02 -9 | agent |
| EB-023 | تقسیم ۹ فایل Token گروه ۲ و Tokenهای Component L1 | BL-003, FA-03 | R-DS-01 = 0؛ R-DS-02 = 0 | agent |
| EB-024 | Typography و Spacing/Radius/Effect با Provenance | F-028, F-029 | Header provenance | agent |

## P3 (4)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-030 | DesignSource/ComponentSource تولیدی و ElementIdentity.resolved | F-035, F-036, RF-022 | Resolver تست‌شده | agent |
| EB-031 | Inspector و Viewer specs روی Resolver | F-024 | nodeId Master در Inspector | agent |
| EB-032 | Parity harness و آستانه‌ها (OD-05) | BL-005, F-048, RF-029, FA-07 | Button پاس در CI | agent |
| EB-033 | مهاجرت ۲۱ Literal غیر 7PGTHT5 | FA-01, FA-13 | R-ID-01 ≤ ۴۱۶ | agent |

## P4 (16)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-040 | چرخه FAM-01 Buttons: KEEP_FIX + MERGE | BL-006..009, F-010, F-030, RF-011 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-041 | چرخه FAM-02 Icon Buttons: CREATE(facade) + MERGE | BL-023, BL-032, F-013 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-042 | چرخه FAM-03 Badges: KEEP_FIX + EXTEND + MERGE | BL-010..012, F-008, F-009 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-043 | چرخه FAM-12 Progress Bar: KEEP_FIX + MERGE | BL-022 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-044 | چرخه FAM-17 Divider (FIG-052, sub-family of FAM-17): CREATE + MERGE | BL-035, D-067 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-045 | چرخه FAM-08 Media Thumbnail: CREATE + WRAP + MERGE | BL-016, BL-031 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-046 | چرخه FAM-09 Toast and Notification: MOVE_LEVEL + MERGE | BL-017 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-047 | چرخه FAM-07 Chips: KEEP_FIX + MERGE | BL-020, D-164 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-048 | چرخه FAM-06 Switch and Toggle rows: KEEP_FIX + MERGE | BL-067 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 1) | agent |
| EB-049 | چرخه FAM-05 Radio, Choice and Theme selection: KEEP_FIX + PROMOTE_L2 + MERGE | BL-021, BL-036, BL-058 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 4) | agent |
| EB-050 | چرخه FAM-04 Text Fields: KEEP_FIX + MERGE | BL-013..015, F-020 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-051 | چرخه FAM-10 Tabs and Segmented Control: KEEP_FIX + EXTEND + MERGE | BL-018, BL-019 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-052 | چرخه FAM-13 Steps, Tour and Pager: PROMOTE_L1 + MERGE | BL-024, BL-025, BL-030, BL-033, BL-034, BL-039 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 1) | agent |
| EB-053 | چرخه FAM-14 App Bar: KEEP_FIX + MERGE | BL-026, F-021 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 3) | agent |
| EB-054 | چرخه FAM-15 Navigator Bar: KEEP_FIX | — | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 1) | agent |
| EB-055 | چرخه FAM-16 Page and Section Headers: CREATE + MERGE | BL-027, BL-028 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |

## P5 (9)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-056 | چرخه FAM-11 Price Tag (Points / Icon): KEEP_FIX + MERGE | BL-037, BL-038 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 3) | agent |
| EB-057 | چرخه FAM-17 List, Settings and Menu rows: PROMOTE_L2 + MERGE | BL-029, BL-040, BL-056, BL-075 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 12) | agent |
| EB-058 | چرخه FAM-18 Details, Receipt and Bottom CTA: PROMOTE_L2 + MERGE | BL-041, BL-042, BL-054 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 4) | agent |
| EB-059 | چرخه FAM-21 Mission Card and Quest: PROMOTE_L2 + MERGE | BL-044..047, D-193 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 14) | agent |
| EB-060 | چرخه FAM-22 Game cards: PROMOTE_L2 + MERGE | BL-048, BL-049, BL-052, BL-069 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 4) | agent |
| EB-061 | چرخه FAM-23 Game rows: PROMOTE_L2 + MERGE | BL-050, BL-051, BL-070, BL-074 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 3) | agent |
| EB-062 | چرخه FAM-27 Leaderboard: KEEP_FIX + MERGE | BL-053 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 2) | agent |
| EB-063 | چرخه FAM-30 Profile, Stats and Identity verification: PROMOTE_L2 + MERGE | BL-057, BL-073, BL-076 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 4) | agent |
| EB-064 | چرخه FAM-32 Signed-in Account: PROMOTE_L2 + MERGE | BL-059 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |

## P6 (7)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-065 | چرخه FAM-19 Map and Address: KEEP_FIX | BL-068 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 1) | agent |
| EB-066 | چرخه FAM-20 Home modules: PROMOTE_L2(1) + KEEP | BL-043 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 8) | agent |
| EB-067 | چرخه FAM-24 Ratings and Reviews: KEEP_FIX | — | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-068 | چرخه FAM-25 Campaign cards: KEEP_FIX | — | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 0) | agent |
| EB-069 | چرخه FAM-28 Shop cards and transactions: KEEP_FIX + INNER | BL-071, BL-072 | ۰ DUPLICATE؛ Contract header؛ Identity؛ Parity؛ Inner unverified=0 (امروز 4) | agent |
| EB-070 | مهاجرت call siteهای باقی‌مانده فیچر به فیچر (۳۰۷ یکتا) | FA-09, MIG-* | call site مهاجرت‌نشده = 0 | agent |
| EB-071 | R-RAW-01..03 به صفر | F-031..F-034 | Baseline = 0 | agent |

## P7 (2)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-072 | حذف Legacy و Deprecated | F-016, RF-019 | مصرف 0 و حذف | agent |
| EB-073 | همه قوانین Error و بستن D-047 | FA-07 | Baseline فقط صفر | agent |

## OUT (1)
| id | قلم | پیوند | پذیرش | مسئول |
|---|---|---|---|---|
| EB-074 | تصمیم محدوده Wallet/Support/Social | BL-078, BL-079, RF-023..025 | OD-04 | owner |
