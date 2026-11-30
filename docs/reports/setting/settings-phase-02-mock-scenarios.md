# Settings Phase02 — required mock scenarios

Date: 2026-11-29  
Status: harness/fixture requirements; not a production API schema or Phase02 acceptance

Use the current development server/common handlers and authenticated transport. Dynamic content must be supplied by that server, never by a page fallback. `tool/settings/check_account_menu_http.dart` exercises the current gateway/common-handler boundary over loopback and records which subset exists today.

## Existing executable coverage

- No session: account-menu GET is401.
- Unknown session cookie: account-menu GET is401.
- Two independently authenticated clients: a confirmed name/discoverability change on A leaves B unchanged.
- Revoked A: read is401 while B continues to read200.
- Data decoder: missing values stay unknown; supplied zero/false stay known; malformed known fields reject without logging values. These are scalar-boundary cases, not real multi-account provider-state coverage.

## Scenarios still required before Phase02 acceptance

- Source appearance sample with server-supplied identity/stat values/row badges. This must use coherent profile/balance/account read models; do not invent a second balance authority merely for the Settings fixture.
- Alternative content with long name/contact, absent values and changed badge/count data, including zero. Preserve documented fixed UI through ARB and dynamic data through the server contract.
- Remembered-account rosters of zero, one and multiple supported entries. Do not show only the currently signed-in identity and claim a working account selector.
- Selected-account server validity: valid→Home, invalid→Authentication; network failure is a separate result. Account additions preserve the active account until new authentication succeeds (D-232).
- D-235 network failure keeps the active account and the Sheet open with Retry. A retry is a new server attempt, never a local token-validity guess.
- Slow response followed by account switch/logout: previous account data cannot populate the new account page or cache. Verify the actual provider/transport lifecycle, not just independent decoder objects.
- Confirmed logout success, server/transport failure and repeated taps, on Account Menu and Settings hosts, with SessionTeardown and Authentication return under D-232.
- D-237: ordinary logout-request failure keeps the current account and confirmation open with error/Retry. No teardown or fake logout success follows that failure. Test authoritative session expiry separately from a retryable logout failure.
- Correct approved action mapping for Manage/Plus/Inventory (D-233), and My Games/Terms/Privacy family/tabs (D-235). Help & FAQ stays disabled for now under D-235; do not build a Help Center dependency, substitute Support Chat or count the planned238243 path complete. Its eventual direct Help Center destination remains D-232.
- The Help & Support modal trigger remains open by explicit owner direction. Do not manufacture a product trigger to exercise its source frame; isolated visual verification is separate from product entry activation.

Any added development payload/endpoint must be documented with its auth and account ownership, wired only in development, and tested against the actual client contract. Existing generic account-action success must not be reused as proof of the later v2 delete-account journey.

## Implemented Phase02 read extension — 2026-11-30

Existing GET `/v1/missions/account-menu`, no new production endpoint. The shared development handler adds optional nullable display fields: savedAddressCount (nonnegative integer), activeInventoryCount (nonnegative integer), verificationNeeded (boolean). Its source fixture supplies2/3/true; missing values remain unknown, supplied0/false remain known. The strict v2 codec rejects malformed/negative counts without echoing their values. Main prepares localized labels only after decoding. The existing authenticated transport and host validation still own the current AuthToken/account partition. Profile/balance remain their existing shared server read models; no points/coins authority is duplicated here.

These fields are server-owned and absent from the existing profile-save whitelist. A client POST cannot grant inventory, change address counts or mark verification successful. Tests exercise the actual common handler through HttpAccountMenuGateway and strict decoder, including rejected writes and account-separated profile changes. Those in-process boundary tests are not claims of real HTTP socket or authentication-cookie verification; existing HTTP/account-authorization checks remain separately required.

D-238 preserves the actual new Main/current scroll beneath all Sheets. D-239 keeps Addresses and Identity verification disabled in Phase02, with activation due in Phases07/08; do not count those two routes complete. Zero/one/multiple prepared roster UI cases now exist, but remembered-account storage/server validity/switch integration is still required, so they are not a completed multi-account implementation.

## Session increment

See [session contract](settings-phase-02-session-contract.md) for the new development-only GET `/auth/session` and POST `/auth/session/logout`, stable server account partitioning, isolated candidate validation, immutable remembered-session cache, transactional cookie writes, SessionScope and ordered teardown lease. The development logout binding now confirms revocation with the server before its existing local cleanup. New session and account-data tests exercise the real shared handlers and IoJsonTransport via an injected HttpClient seam. Runtime roster binding, full Add Account auth handoff, actual device/cache/pending-operation teardown hooks and real HTTP verification remain required. Do not interpret the memory roster adapter or callback transaction tests as completed product switching.
