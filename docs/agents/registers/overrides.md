# Overrides

Raw values that bypass tokens. Choosing another existing token is not an override.
Every entry matches a code annotation `// OVERRIDE(O-###): reason`. CI lists annotations without an entry and entries without code.

| Id | Date | File | Value | Reason | Remove when | Status |
|---|---|---|---|---|---|---|
| O-001 | 2026-10-28 | `lib/features/auth/src/presentation/password/widgets/password_strength.dart` | `Color(0xFFFE9A00)` (was FF9F0A; snapped to Master Amber/500 on 2026-12-07) | Password strength Fair level takes the HTML prototype `--amber`; no amber token exists in the skin or journey tokens (HTML `--rose/--primary/--green` already ship as journey tokens). | A designer-approved amber token is added to the skin or journey tokens. | provisional |
| O-002 | 2026-10-31 | `lib/shared/widgets/leaderboard_board.dart` | `HtmlJourneyTokens.obPuHover * 2.0` (12.0) | Increased podium avatar bobbing amplitude from 6px to 12px per user request for smooth visibility and fluidity. | Token `obPuHover` is updated in Figma/HTML tokens. | provisional |
| O-003 | 2026-10-31 | `packages/design_system/lib/src/components/fields/app_otp_field.dart` | `420ms, 45ms, -6.0dp, 1.04 scale` | OTP success cascading wave (okWave) reconstructed from HTML prototype CSS (--spring, 420ms, 45ms stagger, -6px, 1.04). | A designer-approved OTP motion token is added to field tokens. | provisional |
| O-004 | 2026-12-12 | `lib/features/notifications/src/presentation/notification_tokens.dart` | `Color(0xFFEEB0C6)`, `Color(0xFFC0F0FF)`, `Color(0xFFD3F7FF)`, `Color(0xFFA1F2DC)` | Notification row icon frames use Master variables Container/Pink, Cyan, Teal and Emerald (`20433:181634`). The product skin exposes no Container/* roles; the same values exist only as scattered generated constants. Values are the Master variable values. | The skin exposes Container/* roles (R-150). | provisional |
| O-005 | 2026-12-12 | `lib/features/help_center/src/presentation/help_tokens.dart` | `Color(0xFFD0C4E8)`, `Color(0xE6FFFFFF)`, `Color(0x59000000)`, `Color(0x0FFFFFFF)`, `Color(0x80000000)` | Help Home quick cards and Help Island use Master Container/Purple and the Overlay White 90/Black 35/White 6 variables (`20448:179061`). The product skin exposes none of them. | The skin gains Container/Purple and the Overlay roles. | provisional |
