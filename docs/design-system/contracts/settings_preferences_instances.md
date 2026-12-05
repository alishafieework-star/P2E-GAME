# Settings preference instance artwork

Source: read-only EN/Dark `23168:227674/229424/229452`. Refreshed high-fidelity contexts are retained under `docs/reports/setting/evidence/phase-04/source/`. This supplements the existing layer 2 Settings groups, rows, theme picker and their source metrics; no new Design System widget or invented variant is introduced.

All leading slots are 24 px source SVGs with original paint and byte-preserving hashes. Settings hub maps its supported typed row kinds to the original notifications, sound, appearance, globe, inactivity, security, two-step, devices, privacy, links, storage, support, legal and information glyphs. The tour flag and devices artwork reuse already retained exact original exports. Language uses the same original globe artwork in all three source rows. Appearance uses separate text-size, motion and balance glyphs.

Original source IDs and dimensions are in `design/figma/2026-12-02_settings-preferences-instances/artwork.json`. `AccountSourceArtwork` supplies the AppIcon contract and does not tint these exports. SettingsRow retains the owning row's identity and interaction. New Light is deferred under D-231; Persian release remains deferred under D-251. Text size, unsupported theme/language choices and the notification bell retain their previously approved inactive behavior.

Verification uses real-font router captures and existing persistence, account, motion and accessibility tests. These are implementation evidence, not accepted full-page goldens. Source raster and dynamic summary differences remain tracked in the phase report.
