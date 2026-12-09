
## ۵. مسیر اصلاح برای هر نوع مشکل (بخش ۶ درخواست)
| نوع مشکل | شاهد ممیزی | مسیر اصلاح | Gate | فاز |
|---|---|---|---|---|
| نقض لایه | ۱۸ L1→Token فیچری؛ ۶ Local→فیچر (مصوب با featureEdges) | جابه‌جایی Token (ADR-DS-03)؛ کارت‌های Presentational به L2 (ADR-DS-02) | R-DS-01..04 | P2، P5 |
| Token، Theme و Typography | F-002، F-003، F-025..F-029 | سه سطح Token؛ Theme collection؛ Provenance | R-TOK-01، `--check` | P2 |
| fileKey قدیمی و Identity | ۴۳۷ Literal؛ ۰ Master؛ ۱۲۹ بدون Identity | node-map؛ DesignSource؛ ElementIdentity.resolved | R-ID-01، R-REG-01 | P1، P3، چرخه‌ها |
| پیاده‌سازی موازی | ۱۰۹ موازی با ۳۰۷ call site | طبقه‌بندی چهارحالته؛ MERGE یا WRAP | رجیستری: ۰ DUPLICATE | P4–P6 |
| پیاده‌سازی inline و embedded | REBUILT_INLINE ۴۷ | جایگزینی با Canonical در چرخه والد | R-CMP-01 | P5، P6 |
| بازسازی اجزای داخلی | REBUILT_AS_OTHER_CLASS ۲۸؛ ۷۵ زیردرخت تکراری | ۹ جزء ممنوع‌الساخت؛ Slot | R-CMP-01 | P5 |
| کامپوننت غیراستاندارد و الگوی پنهان | ۴ NONSTANDARD؛ ۱۴۰ Hidden؛ ۴۵۵ unmapped | طبقه‌بندی در P1؛ نگاشت به خانواده یا «Local معتبر» | رجیستری | P1، چرخه‌ها |
| Variant و State ناقص | F-008، F-011، RF-013..016، RF-027 | EXTEND در Canonical؛ extension ثبت‌شده؛ R-### طراح | Registry axes | P4–P6 |
| اختلاف بصری | VD-* ممیزی فاز ۱؛ F-014، F-018 | Parity و اصلاح Token یا Layout | G-VIS | P3–P6 |
| سطح اشتباه | ۹ Canonical (CR-01..09)؛ F-022، F-038 | Promote یا Move با Expand-Contract | رجیستری level | P4، P5 |
| استفاده نادرست از کامپوننت استاندارد | F-030 (۳۰٪ AppButton با رنگ آزاد)؛ F-033 (TextButton.styleFrom) | Enum tone؛ codemod؛ حذف پارامتر | R-RAW-02؛ deprecation در analyzer | P4، P6 |
| Override | O-### موجود؛ RF-021 مقادیر خام بدون برچسب در DS | Token یا O-### ثبت‌شده؛ F-050 حذف O-001 | Checker OVERRIDE (موجود) | چرخه‌ها |
| کامپوننت بلااستفاده و Legacy | F-016، RF-019، RF-020 | Deprecated و حذف بعد از صفر مصرف؛ کامپوننت DS که فقط در Viewer مصرف می‌شود یا Canonical می‌شود (AppKeyValueRow) یا حذف | اسکنر مصرف | P7 |

**حفظ موارد معتبر:** Wrapperهای دامنه که فقط Canonical را می‌سازند، Compositeهای واقعی، و Variantهای ثبت‌شده با D-### حفظ می‌شوند (ADR-DS-08).
