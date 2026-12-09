# 09 — Master Plan فازبندی‌شده

هشت فاز وجود دارد:
- چهار فاز زیرساختی افقی (P0 تا P3)
- سه Wave عمودی خانواده‌به‌خانواده (P4 تا P6)
- یک فاز سخت‌سازی (P7)

هر فاز را می‌توان به یک Agent اجرا سپرد. در P4 تا P6 هر خانواده یک «چرخه» است و می‌تواند به Agent جداگانه سپرده شود. چرخه‌های هم‌Wave فقط وقتی موازی اجرا می‌شوند که در نقشه 08 به هم وابسته نباشند و فایل مشترک نداشته باشند.

**Gate مشترک خروج هر PR:**
- `dart format --set-exit-if-changed .`
- `flutter analyze` و `flutter test` در هر سه پکیج
- `dart run tool/check_architecture.dart`
- `dart run tool/agents/sync_agent_files.dart --check`
- `--check` همه Generatorها
- از P1 به بعد: `dart run tool/registry/check.dart`
- از P3 به بعد: Parity

---

## P0 — ثبت تصمیم‌ها و Baseline
| بخش | محتوا |
|---|---|
| هدف | تبدیل این Plan به قوانین فعال پروژه بدون تغییر کد |
| محدوده | ADR-DS-01…12 → D-###، به‌روزرسانی AGENTS.md و Ruleها و Skillها و figma-map، ثبت فهرست فایل‌های قفل (کار هم‌زمان) |
| پیش‌نیاز | تأیید Master Plan توسط مالک؛ پاسخ OD-01، OD-02 و OD-04 (OD-03 و OD-05 تا شروع P3/P4 فرصت دارند) |
| تصمیم‌های مرتبط | ADR-DS-01، 02، 11، 12؛ F-006، F-007، F-039 |
| مشکل‌های حل‌شده | RC-6 (Ruleهای کهنه `lib/ui`)، F-006 (سطح ثبت‌نشده)، RC-1 (منبع) در سطح قانون |
| خانواده‌ها | هیچ |
| فایل‌ها | 08 §۴ ردیف P0 |
| عملیات | انتقال ADRها به `docs/architecture/adr/`؛ D-377+؛ ویرایش فایل‌های Canonical و Sync؛ علامت «Partially superseded» روی D-017، D-101، D-164 و D-193 |
| ریسک و کنترل | تعارض با کار Agent دیگر روی `decisions.md` → یک PR کوچک جدا و rebase |
| تست | `sync_agent_files --check`، R-DOC-01 (grep `lib/ui` = 0) |
| معیار پذیرش | ۱۲ ردیف D-### ثبت شده؛ ۰ ارجاع `lib/ui`؛ figma-map روی Master؛ Sync پاس |
| ورود به فاز بعد | P0 ادغام شده باشد |
| خروجی | ADRهای فعال، Ruleهای به‌روز |
| Rollback | Revert همان PR (فقط docs) |

## P1 — ابزار: Snapshot Master، node-map، رجیستری، Ratchet
| بخش | محتوا |
|---|---|
| هدف | ساختن ابزارهای اندازه‌گیری قبل از هر تغییر کد |
| محدوده | Snapshot کامل Master (Variables با modes، Text styles، Icons، ۱۵۷ Set، رندر PNG هر Variant L1/L2)؛ `node-map.json`؛ `tool/registry/{scan,build,check}.dart`؛ قوانین R-DS-01…04، R-ID-01، R-REG-01، R-CMP-01، R-TOK-01 در حالت Ratchet/Warn؛ `architecture_baseline.json`؛ طبقه‌بندی اولیه ۱۴۰ کلاس Hidden |
| پیش‌نیاز | P0 |
| تصمیم‌های مرتبط | ADR-DS-01، 04، 05، 11؛ BL-001، BL-002، BL-005؛ F-001، F-004، F-005، F-024 |
| مشکل‌های حل‌شده | نبودِ Snapshot مرجع، نبودِ node-map، نبودِ رجیستری ماشین‌خوان، Checker بی‌اطلاع از DS |
| فایل‌ها | 08 §۴ ردیف P1 |
| عملیات | فقط‌خواندنی روی Figma (`tool/figma/*.js`، `get_screenshot`، `get_metadata`)؛ تبدیل اسکریپت‌های ممیزی به Dart؛ افزودن قوانین به Checker |
| ریسک و کنترل | اختلاف Master با Snapshotهای قدیمی بیش از انتظار → `ambiguous` با تصمیم مالک، نه حدس. محدودیت نرخ MCP → دسته‌بندی صفحه‌به‌صفحه |
| تست | تست واحد برای scan/check با Fixture؛ اجرای Checker روی HEAD باید با Baseline برابر باشد (بدون شکست CI) |
| معیار پذیرش | Snapshot با manifest و `LATEST`؛ ≥۹۵٪ ردیف node-map غیرمبهم؛ رجیستری ۱۵۷ FIG و ۲۵۳ پیاده‌سازی را بازتولید می‌کند (اختلاف با ممیزی = ۰ یا توضیح‌داده‌شده)؛ CI سبز با Ratchet |
| ورود به فاز بعد | Baseline ثبت شده و Snapshot Master موجود |
| خروجی | `design/figma/<date>_master-*`، `design/registry/*`، `tool/registry/*`، Baseline |
| Rollback | حذف قوانین جدید از Checker (ابزارها افزودنی‌اند و کد محصول را تغییر نمی‌دهند) |

## P2 — Token و Theme لایه‌ای
| بخش | محتوا |
|---|---|
| هدف | L1 بدون Token دامنه‌ای؛ Theme از collection و modes Master |
| محدوده | Semantic از Theme collection؛ Core/Semantic/Component؛ تقسیم ۹ فایل گروه ۲؛ جابه‌جایی ۹ فایل گروه ۱؛ Header استاندارد؛ `emit` مشترک |
| پیش‌نیاز | P1 (Snapshot Master، R-DS-01/02 Baseline) |
| تصمیم‌های مرتبط | ADR-DS-03؛ BL-003، BL-004؛ F-002، F-003، F-017، F-025…F-029، F-043، F-046 |
| مشکل‌های حل‌شده | RC-2؛ ۱۸ import غیرمجاز L1؛ ۱۷ export |
| خانواده‌ها | همه L1 که Token فیچری دارند (Switch، Progress، TextField، Sheet، Button، AppBar، Chip، FilterSheet، Dialog، Checkbox، OTP، Search) |
| فایل‌ها | 08 §۴ ردیف P2 |
| عملیات | Expand-Contract برای هر فایل (06 §۲.۲)؛ codemod import؛ Regenerate |
| ریسک و کنترل | تغییر مقدار هنگام انتقال به Master → **در P2 مقدار تغییر نمی‌کند**؛ فقط مسیر و نام عوض می‌شود. تغییر مقدار در چرخه خانواده با Parity. کنترل: Goldenها باید بدون diff پاس شوند |
| تست | Goldenهای موجود ۷۰/۷۰ بدون تغییر؛ تست‌های root؛ `--check` |
| معیار پذیرش | R-DS-01 = 0؛ R-DS-02 = 0؛ R-TOK-01 = 100٪؛ Semantic از Theme collection با Dark و Light؛ ۰ diff Golden |
| ورود به فاز بعد | معیارها برقرار |
| خروجی | ساختار Token لایه‌ای |
| Rollback | هر فایل یک PR با re-export موقت؛ Revert |

## P3 — Identity مرکزی و Parity harness
| بخش | محتوا |
|---|---|
| هدف | Identity قابل ردیابی به Master و دروازه بصری اندازه‌پذیر |
| محدوده | `DesignSource` و `ComponentSource` تولیدی؛ `ElementIdentity.resolved`؛ Resolver در Inspector و Viewer؛ مهاجرت ۲۱ Literal غیر از `7PGTHT5`؛ Harness `figma_parity` با یک خانواده نمونه (Button) |
| پیش‌نیاز | P1 (node-map، رندرها)؛ OD-05 (آستانه) |
| تصمیم‌های مرتبط | ADR-DS-04، 10؛ BL-001، BL-005؛ F-005، F-035، F-036، F-048؛ RF-022، RF-029، RF-030 |
| مشکل‌های حل‌شده | RC-3، RC-4 |
| فایل‌ها | 08 §۴ ردیف P3 |
| ریسک و کنترل | تفاوت رندر فونت بین ویندوز و CI → Harness روی یک پلتفرم ثابت و فونت باندل؛ mask متن |
| تست | Parity Button در ۱۲ Variant × Dark/Light؛ تست Resolver |
| معیار پذیرش | Inspector برای Button nodeId Master را نشان می‌دهد؛ Parity Button پاس یا Override ثبت‌شده؛ R-ID-01 Baseline ۴۳۷ → ≤۴۱۶ |
| ورود به فاز بعد | Harness در CI |
| خروجی | Identity و Parity آماده برای چرخه‌ها |
| Rollback | Factory جدید افزودنی است؛ Literalهای قدیمی تا حذف کار می‌کنند |

## P4 — Wave A: خانواده‌های L1 (۱۶ چرخه)
| بخش | محتوا |
|---|---|
| هدف | هر کنترل پایه یک Canonical L1 مطابق Master، با Identity و Contract |
| محدوده | ترتیب: Button → IconButton → Badge → Progress → Divider → Thumbnail → Toast → Chip → Switch → Radio → TextField → Tabs → Pager/Tour → AppBar → Navigator → Page/Section Header (05 §۲) |
| پیش‌نیاز | P2 و P3؛ OD-03 برای Button/Chip (D-164) |
| تصمیم‌های مرتبط | ADR-DS-06، 07، 08؛ BL-006…BL-035؛ F-008…F-011، F-013، F-020، F-021، F-030؛ RF-011، RF-013…016 |
| مشکل‌های حل‌شده | RC-7، موازی‌های L1 (۶۸)، CR-01…CR-07 |
| عملیات | چرخه ۷ گامی (05 §۴). اگر بخش L2 یک خانواده فقط به L1 همان خانواده وابسته باشد، در همان چرخه انجام می‌شود (Radio Box و Choice Row در FAM-05، Step Wizard در FAM-13). CREATE فقط AppIconButton، AppDivider، AppThumbnail و AppPageHeader |
| ریسک و کنترل | AppButton با ۲۱۵ مصرف → مهاجرت پارامترهای رنگ با Deprecated و codemod؛ تغییر ظاهری مالک‌پسند → PR جدا با Before/After |
| تست | Parity همه Variantهای خانواده؛ Golden؛ integration فیچرهای مصرف‌کننده؛ RTL و متن ۲.۰× |
| معیار پذیرش برای هر خانواده | ۰ DUPLICATE؛ Contract header کامل؛ Identity از رجیستری؛ Parity پاس؛ Inner part تأییدنشده = ۰ |
| معیار پذیرش برای کل Wave | ۶۸ موازی → ۰ DUPLICATE؛ R-ID-01 در L1 = 0 |
| ورود به فاز بعد | همه چرخه‌های ۱ تا ۴ (Button، IconButton، Badge، Progress) تمام شده‌اند. Wave B می‌تواند با Price Tag شروع شود، چون فقط به Badge وابسته است |
| خروجی | L1 استاندارد |
| Rollback | هر PR Revert؛ Deprecated تا P7 باقی است |

## P5 — Wave B: خانواده‌های L2 (۹ چرخه)
| بخش | محتوا |
|---|---|
| هدف | ترکیب‌های محصولی مشترک در `lib/shared/widgets` با فرزندان Canonical |
| محدوده | Price Tag → ListRow → Details/Receipt/CTA → Mission card → Game cards → Game rows → Leaderboard → Stat/Verify → Signed-in account |
| پیش‌نیاز | فرزندان L1 مربوط (08 §۲)؛ OD-02 (D-017/D-101)؛ OD-03 برای Mission (D-193) |
| تصمیم‌های مرتبط | ADR-DS-02، 07، 08؛ BL-036…BL-066؛ F-016، F-019، F-022، F-038، F-040، F-045 |
| مشکل‌های حل‌شده | ۵۵ موازی L2؛ Inner partهای بازسازی‌شده (۷۵)؛ CR-08 و CR-09 |
| عملیات | Promote با Expand-Contract (re-export از API فیچر تا مهاجرت Home و Onboarding)؛ R-CMP-01 در خانواده‌های تمام‌شده Error |
| ریسک و کنترل | تغییر وابستگی‌های `featureEdges` → قانون اجازه می‌دهد؛ Edge تنها پس از صفر شدن مصرف حذف می‌شود. FAM-30 با کار هم‌زمان Settings → آخر |
| تست | Parity Composite در اندازه Figma؛ integration Home و Games و Missions و Shop و Settings؛ Server-driven fixtures |
| معیار پذیرش | Canonical inner part ≥۹۰٪ در خانواده‌های Wave B؛ ۰ DUPLICATE؛ R-DS-04 = 0 |
| ورود به فاز بعد | چرخه‌های Price Tag، ListRow و Game cards تمام شده‌اند |
| خروجی | L2 استاندارد |
| Rollback | Revert؛ re-export از API فیچر |

## P6 — Wave C: Local و مهاجرت صفحه‌ها
| بخش | محتوا |
|---|---|
| هدف | هر صفحه فقط از Canonicalها ساخته شود؛ Local widgetها فقط چیدمان |
| محدوده | FAM-19، 20، 24، 25، 28 و پاک‌سازی ۳۰۷ call site باقی‌مانده و Hidden patternها، فیچر به فیچر: player_profile (۱۱۷)، shop (۵۴)، missions (۵۰)، games (۴۸)، auth (۱۷)، legal، onboarding، home، tour |
| پیش‌نیاز | P5 |
| تصمیم‌های مرتبط | BL-067…BL-077؛ F-012، F-044 |
| مشکل‌های حل‌شده | Overrideها و Raw visualهای باقی‌مانده؛ Identity Literal `7PGTHT5` |
| ریسک و کنترل | صفحه‌های Settings در حال توسعه → فهرست قفل P0 |
| تست | integration همه فیچرها؛ اسکرین‌شات صفحه در برابر Figma frame (کیفی برای صفحه، کمی برای کامپوننت) |
| معیار پذیرش | R-ID-01 = 0؛ unmapped reused≥2 طبقه‌بندی‌نشده = 0؛ call site مهاجرت‌نشده = 0 |
| خروجی | صفحه‌های مهاجرت‌شده |
| Rollback | Revert هر PR |

## P7 — پاک‌سازی Legacy و سخت‌سازی
| بخش | محتوا |
|---|---|
| هدف | حذف کد Deprecated و تبدیل همه قوانین به Error |
| محدوده | حذف کلاس‌های DUPLICATE و re-exportهای موقت؛ Baseline = 0؛ همه قوانین Error؛ بستن pending-review Goldenها (D-047)؛ آرشیو `docs/snapshots` |
| پیش‌نیاز | P6 |
| معیار پذیرش | همه معیارهای 10 برقرار؛ `architecture_baseline.json` فقط صفر دارد |
| Rollback | Revert حذف‌ها |

## خلاصه ترتیب و دلیل
1. **P0 اول:** بدون ثبت تصمیم، هر Agent دوباره از Ruleهای کهنه (`lib/ui`، `7PGTHT5`) پیروی می‌کند.
2. **P1 قبل از هر تغییر کد:** بدون Snapshot Master، node-map و رجیستری، «مطابق Figma» قابل اندازه‌گیری نیست.
3. **P2 و P3 قبل از کامپوننت‌ها:** هر کامپوننت به Token لایه‌ای و Identity جدید نیاز دارد. انجام آن‌ها در هر خانواده یعنی تکرار ۳۲ باره.
4. **L1 → L2 → Local:** فرزند قبل از والد استاندارد می‌شود. در غیر این صورت Composite دو بار مهاجرت می‌کند.
5. **P7 آخر:** حذف فقط وقتی امن است که مصرف صفر و Gateها سبز باشند.
