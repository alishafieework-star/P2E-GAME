---
trigger: glob
description: "Server-driven modular product composition, presentation variants, authenticated requests, account-scoped cache and development fixtures. Apply when changing product pages or their data contracts."
globs: "lib/**, packages/design_system/lib/**, tool/fake_backend/**, tool/fake_media/**, test/**, integration_test/**"
---
<!-- GENERATED from docs/agents/rules/server-driven-product.md by tool/agents/sync_agent_files.dart. Do not edit; edit the source. -->

# Server-driven modular product

Owner-approved rules: D-184 / D-185. These are implementation requirements, not a certification of current code.
The stage metaphor describes the client's responsibility; it does not mean the APP_ENV staging environment.

## Composition and data

- Home, Shop, Games and other configurable product pages render the module composition supplied by the backend.
  Module presence, order, number and data must not be fixed in presentation widgets.
- The backend supplies games, products, amounts, prices, balances, badges, progress and other dynamic product content.
  Design/sample values are inputs, never product constants or locally fabricated business data.
- Slider images, text, order and actions come from the backend. Slide count and pagination follow the actual payload;
  do not assume three slides or any other fixed count. Existing interaction contracts still govern how a slider moves.
- A module can have multiple implemented presentation variants. The backend selects the supported variant for each
  instance independently, including differently presented instances of the same module on one page.
- The client owns a supported module/variant registry and renders configuration using those implementations.
  This contract supplies data and configuration, not executable application code. New module types or variants require
  client implementation. Do not silently substitute an unrelated module, variant or destination for an unsupported one.
- The backend supplies action intent and parameters under the API contract; client routing and interaction code executes
  supported actions. Presentation widgets receive callbacks rather than interpreting server requests themselves.

## Business authority and authentication

- The server owns authentication, authorization, eligibility, balances, final prices, purchases, reward claims and operation
  outcomes. Local input validation or immediate feedback does not replace server validation or confirmation.
- Every user-authenticated request to the server carries the current user's authentication token in the form required by
  that API. Centralize token attachment in the shared API/transport layer rather than hand-building it inside widgets.
- Pre-authentication operations, including requesting/verifying OTP and obtaining a token, follow their own endpoint
  contracts. Do not require a token that cannot yet exist or infer that public media endpoints require a user token.
- Follow the actual API contract for token expiry, renewal, session rejection and errors; do not invent a refresh protocol.
  Possessing a token or having a cached session is not proof that a server operation is authorized or succeeded.

## Cache and development fixtures

- Cache received data to improve startup, responsiveness and supported offline reading. Cache is a delivery optimization,
  not an independent source of authentication, purchase eligibility or financial outcomes.
- User-specific memory and persisted cache must be account-scoped. Logout/account switching must never reveal the
  previous user's data; follow architecture session teardown and cache invalidation rules.
- Pending server-side payment/claim references remain separate from disposable cache under architecture section 10.4;
  do not erase them merely as cache cleanup or interpret an offline cache as a reason to repeat a payment.
- Development backend/media services supply sample content and configurable page composition through the product's
  data contracts. Do not hard-code sample product content or module order in widgets to make a screen look populated.
- Test fixtures, Gallery examples and isolated diagnostic hosts may use explicit sample inputs. Keep their purpose clear;
  they must not become runtime fallbacks. Development tools and fake integrations must not reach production builds.

## Client presentation and verification

- Pages compose existing Design System components and feature/shared presentation modules. Presentational widgets take
  display-ready inputs, typed variants and callbacks; API access, localization orchestration, routing and business decisions
  belong outside those widgets. The Design System depends on neither the product app nor its backend.
- Use existing visual and motion tokens and typed component contracts. Register raw-value overrides as required by the
  existing rules. A few specifically approved backend-supplied color fields do not authorize arbitrary styling everywhere;
  keep each such exception scoped to its own contract.
- Fixed interface copy belongs in ARB localization. Dynamic titles, descriptions and other product content come from the
  backend under its language contract. The client applies appropriate number/date formatting and bidi-safe display.
  Keep bundled fonts and the existing original SVG icon pipeline; do not infer that interface fonts/icons are remote data.
- Active controls provide press feedback. Page entrance/return and modal opening/closing have the approved transitions;
  hit areas follow the control's contract. Respect Reduced Motion and shared iOS/Android behavior, with only registered
  platform exceptions. Do not introduce arbitrary simulated request delays to make feedback visible.
- Handle loading, empty, error, offline and success states. Retain Light/Dark, RTL, adaptive layout and 2x text support
  under existing policies, including named chrome caps and explicitly deferred design variants.
- Verify variable module order/count, supported variants, server actions, authenticated requests, account/cache isolation
  and transitions as relevant to the change. Tests must not rely only on one fixed sample payload.
- Record decisions and exceptions in the registers. Edit canonical rules and regenerate tool-specific copies; never hand-edit
  generated files. Run the checks required by AGENTS.md for the actual change.

This rule adds no general Figma or HTML source-of-truth policy. Existing source-access restrictions and separately approved
component/motion contracts are unchanged. No new backend endpoint, payload schema or broad runtime migration is approved
by this documentation update alone.
