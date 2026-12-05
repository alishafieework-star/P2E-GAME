# HTML5 host audio v1 — D-264 / D-265 / D-266 / D-267

Scope: overall Master for embedded game stages, including games without `MyGameAudio`. This supplements the Phase04 PRD and navigation audit P-04/OPEN-13. It does not add a Figma frame/route or imply Phase04 acceptance.

## Ownership

The host owns Master and applies it once outside game channel code. The optional `MyGameAudio.apply({version:1, levels})` contract still owns supported Music, Effects and Voice channels. When a host guard is active, its SDK request uses Master100; the actual host applies the stored Master level. Menu feedback independently uses Master × Menu under D-263. No phone-wide volume is changed.

## Installation and lifetime

Product bootstrap checks reliable document-start support before constructing the game WebView (PE-013). The same guard is installed at document start in every game frame. Current confirmed preferences seed the main frame; unrestored volume or processing preferences seed zero. Child frames start at zero and request the parent's current values, including frames created after a later preference change. Parent/child messages carry Master and Mono state. This is compatibility instrumentation for ordinary game code, not a security boundary against a hostile page deliberately replacing browser APIs.

Unsupported/missing installation uses the existing game error/Retry composition; the underlying WebView is removed, not left playing behind the overlay. Retry checks support again and remains loading while the fresh check is pending. Ended/account-closed game sessions ignore later replies. The guard is limited to game stages; no Authentication, Linked Account or other embedded browser is instrumented.

## Browser audio paths

- HTML audio/video and out-of-DOM Audio objects retain their game-requested volume and mute intent. Master scales the native element volume; zero additionally sets native mute. New elements, play, native volume changes and shadow roots use the same tracking. Detached completed/paused objects leave the active set.
- Realtime Web Audio connections to the destination pass through one host GainNode. Normal connect return values and explicit destination disconnection are retained. Context close removes tracking. OfflineAudioContext asset rendering is left unchanged to avoid encoding Master into generated assets and scaling them twice on playback.
- A media element already routed into a realtime AudioContext retains its requested element volume, with Master applied only at the context destination. No cross-origin media is silently rerouted through a new CORS-sensitive MediaElementSource.
- The host acknowledgement records current Master and tracked element/context counts. Diagnostic inspection reads actual native element volume/mute and GainNode values. A browser that refuses element attenuation reports `limitedMedia`; debug output says partial, rather than claiming complete application.

Music/Effects/Voice cannot be separated reliably for an arbitrary game that supplies no corresponding channel API. The required overall control is independent of that API.

## Mono and Spatial — D-266

The existing Sound switches now persist confirmed device preferences. Source defaults are Mono Off and Spatial On. Enabling either disables the other in the same serialized write; disabling one leaves the other unchanged. Failed writes retain the last confirmed values and use the existing error/Retry treatment. Reset restores both source defaults. Processing read failures prevent unmanaged startup and use the existing stage Error/Retry.

Host Mono sets each realtime output GainNode to channelCount1, channelCountMode explicit and channelInterpretation speakers. Disabling it restores channelCount2/max. Existing contexts and different-origin/late children receive the same choice. Receipts require an exact Mono acknowledgement; diagnostics inspect actual node properties. Plain HTML media that is not already routed through Web Audio reports limitedMonoMedia and partial application. No CORS-sensitive media rerouting is attempted to manufacture a complete downmix claim.

Spatial is optional game-owned processing through MyGameAudio.configureProcessing({version:1,spatial:boolean}). Only an exact version/boolean acknowledgement is accepted. The development game routes positioned effects through a real PannerNode with panningModel HRTF, using the player's game position; Off disconnects that path. No spatial position is invented for an arbitrary final mix. Unsupported/failed processing does not prevent host Master or the ordinary SDK channel request.

## Evidence and platform boundary

D-267 adds persisted Background Off / Mute when silent On. The stage waits for a native policy acknowledgement before creating a game view. Android ringer silent/vibrate events gate only host Master, without changing saved levels or the phone's volume. Background Off gates output through both app lifecycle and document visibility; returning restores the requested level. Background On uses the pinned Android WebView setting, without a foreground service or process keepalive. iOS chooses Ambient/Playback through scoped native stage leases; its background control stays inactive because the pinned plugin supplies no supported WK equivalent. Native policy failure removes the view and uses the existing Error/Retry composition. iOS menu feedback is suppressed while game leases exist to avoid conflicting category changes. PE-014 records this boundary.

The actual Android16 native-policy test passed after an external ADB helper changed the emulator to Vibrate/Normal and used real Home/foreground actions. It checked native media mute and host gain at0/80, disabled/re-enabled Silent policy while Vibrate remained set, hidden zero-output with Background Off, and running AudioContext time advancing with gain0.8 during paused/hidden app lifecycle when Background On. The helper retained Android activity/audio-flinger diagnostics and restored Normal mode. This is real background graph execution evidence, not physical audibility or indefinite OS survival. See phase04-playback-native.log and phase04-playback-native-driver.log in evidence/phase-04.

Android 16 real-WebView integration verifies an SDK-free page with HTMLMediaElement and Web Audio, a different-origin child and a second child created after Master becomes zero. It checks native values at80,0,25 and restored80, including the game's own volume changes. It also checks actual channelCount1/explicit in root and both children when Mono is enabled, then channelCount2/max after switching to Spatial. The standalone media element correctly reports limitedMonoMedia. A separate source sample integration keeps SDK channel requests at Master100, verifies independent host Master50 during processing changes, native Mono configuration and the game's actual HRTF acknowledgement. These are browser-native graph/configuration checks, not physical headphone or binaural-quality certification. The Node hook harness verifies additional call semantics and a simulated volume-limited browser; it is not native playback evidence. See phase04-processing-native-final.log and phase04-processing-hooks.log in evidence/phase-04.

iOS native execution remains pending. Apple's archived [Safari volume guidance](https://developer.apple.com/library/archive/documentation/AudioVideo/Conceptual/Using_HTML5_Audio_Video/Device-SpecificConsiderations/Device-SpecificConsiderations.html) documents HTMLMediaElement volume restrictions; this is a compatibility risk to verify on the supported WKWebView, not proof that the current iOS implementation has complete attenuation. Overall mute, Web Audio gain and plain-media intermediate volume require separate native evidence. Do not claim universal full-volume control or Phase04 PASS from Android results alone. [Web Audio specification](https://www.w3.org/TR/webaudio-1.1/) defines the node/connection APIs; the pinned plugin's UserScript implementation and Android document-start feature check define installation support.

## Per-game multipliers — D-284

The device-local per-game map stores four0–100 factors for Master/Music/Effects/Voice, keyed only by server game ID. Missing factors use100; all100 removes the record. Confirmed effective values multiply current global levels and round once. Master/global mute always wins. Menu remains unchanged. Use global removes only the selected ID; Reset Sound clears every game override. Corrupt/oversized data is bounded and rejected; writes serialize and failures retain confirmed settings for Retry. A failed reset Retry preserves reset intent.

Game stage consumes the effective provider for initial document-start gain and every live update/lifecycle/processing callback. Pending restoration starts at zero; read failure disposes the uncontrolled WebView and Retry reloads failed stores. Host Master still applies once to ordinary media/Web Audio/frames; optional SDK Master stays100 and Music/Effects/Voice receive effective values. Unsupported SDK channels cannot be invented for mixed output. Overall mute remains independent of SDK support.

The root maps the current server catalog's supported instant-game IDs/names to the Settings picker; no product names/count are hard-coded. The source entry227896 retains its exact original row; count comes from persisted overrides. The editor has no supplied Figma frame and is explicitly provisional AppSheet/SettingsRow/volume-control reuse under delegated D-255/D-284. Save commits, Cancel/Back dismiss draft, Retry handles catalog/storage failure. Device-local preferences hold no account identity/token; account replacement retires the editor/catalog and active-stage teardown remains unchanged. No microphone/output/native-routing capability is implied.

Functional, native, diagnostic screenshots and remaining gates are recorded in the Phase04 report. New Light/iOS/native visual acceptance remain separate.
