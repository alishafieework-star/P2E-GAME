# 12 — نقشه راه استانداردسازی

[پیشنهاد] ترتیب وابستگی: زیرساخت → پایه → Composite → صفحه. هر مرحله فقط پس از تأیید مالک.

## مرحله ۰ — تصمیم‌ها (بدون کد)
1. fileKey مرجع Identity و نقشه node (BL-001).
2. ثبت L1/L2/Local در decisions.md (BL-002).
3. محدوده Wallet و NFهای واقعی (01).

## مرحله ۱ — زیرساخت
- Theme collection با Mode (F-002)، Generator تک‌منبع از snapshot مرجع.
- جداسازی Token فیچری از L1 (18 import). معیار: `packages/design_system/lib/src/components` فقط Token هسته/معنایی.
- Identity: تولید ElementIdentity از Spec مرجع؛ 129 IMP بدون Identity.
- Harness بصری ایزوله و بازبینی ۷۰ Baseline.

## مرحله ۲ — پایه (L1، 38 کامپوننت)
خانواده‌ها به ترتیب تعداد call site و وابستگی: Buttons/Icon Buttons → Badges → Text Fields → Radio/Switch/Chip → Progress → Tabs → Headers/Divider → App Bar/Navigator → Media Thumbnail/Toast/Steps.

## مرحله ۳ — Composite (L2، 33 کامپوننت)
Price Tag → List/Settings/Menu rows → Details/Receipt/Bottom CTA → Mission Card + Timer + Thumbnail → Game cards/rows → Leaderboard → Signed-in Account، Stat Tile، Choice Row.

## مرحله ۴ — صفحه‌ها و Local (86 کامپوننت)
ادغام موازی‌های محلی، حذف importهای بین‌فیچری، Shop/Home/Map/Profile.

## معیار پایان هر مرحله
Identity به فایل مرجع، بدون Raw جدید (یا O-### ثبت‌شده)، Golden بازبینی‌شده، تست‌ها و `check_architecture` سبز، Directional، EN/FA و Light/Dark.
