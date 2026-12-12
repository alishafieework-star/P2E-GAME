# Backend auth connection — implementation reports

Program: connect Login and Registration (Start to Home) to the real Persons/Users backend, frontend only, for Android,
iOS and PWA. Decisions D-461 to D-465 in `docs/agents/registers/decisions.md`. Contract: `docs/api/auth/README.md`.
Audit evidence: `docs/reports/Backend/auth/01` to `09` and `security/10-11`.

Each phase starts by reading the previous phase report (its "Open items and hand-over"), and ends with a report here.
Gates per phase: `dart format --set-exit-if-changed lib test tool`, `flutter analyze lib test`,
`flutter test --concurrency=2`, `dart run tool/check_architecture.dart`, `dart run tool/registry/check.dart`,
`dart run tool/agents/sync_agent_files.dart --check` (from P8 also `flutter build web`).

| Phase | Scope | Status | Report |
|---|---|---|---|
| P0 | Baseline, decisions, contract doc, contract-faithful fake, live backend | done offline; live backend blocked (owner) | [phase-00-baseline.md](phase-00-baseline.md) |
| P1 | Safe build configuration | done | [phase-01-safe-build-config.md](phase-01-safe-build-config.md) |
| P2 | Token layer hardening (native) | done | [phase-02-token-layer.md](phase-02-token-layer.md) |
| P3 | Contract alignment (rules, OTP shape, errors) | done | [phase-03-contract-alignment.md](phase-03-contract-alignment.md) |
| P4 | Phone sign-in, OTP sign-in, phone forgot password | done | [phase-04-phone-signin-and-reset.md](phase-04-phone-signin-and-reset.md) |
| P5 | Phone registration | done (avatar model open: Q-25) | [phase-05-phone-registration.md](phase-05-phone-registration.md) |
| P6 | Email sign-in, registration, forgot password | done | [phase-06-email.md](phase-06-email.md) |
| P7 | Session lifecycle and isolation | partly done | [phase-07-lifecycle.md](phase-07-lifecycle.md) |
| P8 | PWA (web target) | done | [phase-08-pwa.md](phase-08-pwa.md) |
| P9 | Release hardening, end-to-end, security re-audit | done (see open items) | [phase-09-release-and-audit.md](phase-09-release-and-audit.md) |
