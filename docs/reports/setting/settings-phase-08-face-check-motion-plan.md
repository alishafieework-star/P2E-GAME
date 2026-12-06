# Settings Phase08 — Server-driven Face Check motion plan

Date:2026-12-04
Status: implementation plan under the owner's explicit motion brief; final visual/native verification pending.
Authority: D-314 scheduling, D-315 motion brief, PRD Phase08, immutable navigation audit P-01 and seventeen KYC representations. Figma access is strictly read-only. Nodes227006 and227241 have no extractable keyframes; their original artwork/geometry remain the visual reference.

## Intended experience

The user first faces forward, then turns to their own left, then turns from left to their own right. The instruction, guide head and active step agree at every point. Left/right refer to the user's physical head direction, not the image's horizontal coordinate. Front-camera mirroring is applied once by the camera presentation adapter; it must not reverse protocol directions or instructions a second time. A bounded native test must check this on the actual preview.

The ring reports server assessment. A bad frame, wrong distance, absent/out-of-frame face or other invalid state produces red/orange feedback and fewer colored marks. Improving alignment produces blue and then green as reported by the server. There is no client face-quality heuristic or simulated successful scan. During a genuine backend integration, the UI renders the returned assessment; during development, the mock server drives explicit good/bad/delayed/reordered/error scenarios.

## Separate state axes

1. **Pose protocol:** centre → left → right. Only a server-accepted pose advances the protocol. The guide may demonstrate the requested motion, but completing its animation never accepts a pose.
2. **Quality:** invalid/red, adjusting/orange, tracking/blue, accepted/green. Server reason codes select localized explanations such as alignment/distance guidance. Unknown reason codes retain a generic provisional error until supported; they are not relabelled as success.
3. **Ring fill:** a bounded0..1 server fraction controls the number of colored source marks. Fill may decrease on worse assessment; it is not forced monotonic and does not imply identity verification.
4. **Capture/recording:** server-controlled recording and captureComplete states. UI cannot finish recording from a timer or a ring reaching100%. Completing this Face check only submits/finishes capture; the later Checking/Verified/In review/Rejected result still comes from the server.

Keep accepted-step markers separate from the live quality ring. A quality drop can reduce colored marks without silently discarding or granting a previously accepted protocol step. A server restart is a new attempt identity rather than an out-of-order message that clears the current attempt.

## Presentation and transition design

Preserve the original oval, tick arrangement, face guide, line/landmark artwork, guide slots, footer capture indicator and source type styles. Export complete original assets; do not redraw the reference face or use the Figma photo as a camera frame. Layer order: real preview → source guide/oval → source tick mask with server-selected color/fraction → source instructional controls. Any dynamic analysis landmarks require a documented server coordinate/preview crop transform and must not be invented from sample pixels.

For a newly requested pose, smoothly turn only the guide head from its current presentation to centre/left/right. The surrounding ring stays registered to the camera oval. The left-to-right demonstration passes through centre rather than jumping. Use an application-owned engineering motion definition with named tokens generated from its canonical source, reusing the current approved easing. Initial prototype timing is a bounded560ms transition per pose change; do not loop a successful movement or count elapsed time as user compliance. This is a delegated implementation choice for prototype review, not a Figma-authored keyframe. If the source artwork cannot support a readable head demonstration without distorting its anatomy, stop that visual subpart for review while keeping capture/protocol work independent.

Quality/fill retarget from the currently rendered state, not from zero on every server packet. Coalesce multiple messages within a rendered frame and target only the newest accepted sequence. Use existing shared transition timing for provisional feedback; final scan-specific timing is reviewed with the actual runtime captures. Do not interpolate through a green success state when changing red↔blue. Numeric progress and semantic instructions always reflect the newest authoritative packet, even while paint transitions.

Reduced Motion displays the current target pose/quality/fill immediately, with a static directional instruction. It retains all server checks and does not skip a required user action. Quality is communicated through copy/status as well as color. Text2x and compact screens retain a visible instruction and reachable Cancel; camera preview may resize, but overlay coordinates must be recomputed for the actual crop.

## Temporary feedback contract

A feedback packet contains sessionId, attemptId, sequence, requestedPose, quality, ringFraction, acceptedPoses, recording, captureComplete and optional reasonCode. Session/attempt ids are opaque and account-scoped; sequence is strictly increasing for that attempt. Accepted poses are an ordered prefix of centre/left/right. The requested pose matches the next unaccepted pose; captureComplete requires all three accepted poses and stopped recording. Reject malformed fractions, duplicate/out-of-order pose lists and unsupported enums rather than repairing them into success.

This is a frontend mock contract proposal/implementation boundary, not a claim that a production liveness API exists. Transport choice and image/video encoding/rate/capture metadata must be aligned with the backend before production binding. A session coordinator owns the authenticated connection, cancellation and account epoch; widgets never receive authentication tokens. The backend decides which sampled frames/clip data it needs, assessment and final outcomes. Do not upload camera frames to any unrelated service.

Drop stale sequence packets and packets from a different session/attempt. On disconnect, show reconnect/Retry or Cancel through the existing provisional state pattern; freeze capture progress and stop sending frames. A reconnect must obtain an authoritative snapshot before resuming. Backgrounding stops the camera/stream and retires outstanding requests; resume rechecks permission and asks the server whether to resume or restart. Session replacement discards drafts, captures and feedback from the old account.

## Implementation order

1. Capture all source states and original asset identities; define layer2 guide/ring/status contracts and tokens. The scoped Intro entrance is documented separately under D-333 and is independent of Face Check feedback.
2. Implement strict feedback decoding and sequence/attempt filtering, with no timer-driven acceptance.
3. Add mock-server session/start/frame-or-clip/status/cancel scenarios and an account-scoped controller. Verify bad→orange→blue→green, quality regression, pose order, stale/out-of-order packets, disconnection and retry.
4. Integrate real camera permission/preview/capture lifecycle through lib/app/platform and the shared port; use the original guide assets on top. Camera denial/revocation/background must never leave a working unauthorized preview.
5. Implement the source guide demonstration and ring retargeting from the server feedback model. Record motion at start/mid/end for centre→left→right and adverse assessment.
6. Run actual native preview/mirroring/cancel/lifecycle tests, then the complete KYC submission/results/caller-return path. Compare all seventeen representations and register remaining deviations. No phase PASS until the required native/visual/function evidence exists.

## Acceptance cases

- A valid centred face turns blue/green only after the corresponding server packet; invalid framing lowers the colored count and displays orange/red without advancing.
- Accepted centre requests physical left; accepted left requests physical right. The visual guide agrees with the mirrored real preview and the instruction.
- An animation finishing, capture button press, elapsed deadline or ring100% cannot produce accepted poses, captureComplete or Verified.
- Lost/reordered packets and account replacement cannot regress/pollute the active attempt. A new attempt explicitly resets it.
- Offline/background/permission loss stop capture and sending; user can Cancel. Retry does not invent a new successful outcome or reuse another account's capture.
- Reduced Motion, compact2x, native system Back, retake and source/Shop callers preserve the same protocol and cleanup semantics.

Evidence is recorded in settings-phase-08-report.md and evidence/phase-08/. This plan does not waive backend, camera, animation or final source acceptance gates.

## Implementation checkpoint — D-325,2026-12-05

The strict feedback/attempt protocol, authenticated development gateway and real camera-port/controller binding now exist. Face capture starts only from a server-requested recording state after native access. One sampled frame mutation is in flight at a time; excess samples are dropped rather than queued. Server captureComplete finishes the silent clip; native cleanup precedes faceClip upload, and only its ACK advances to Name. Lost final clip ACK replays the exact mutation. Interrupted partial media is discarded; after reconciling any uncertain operation, restartFace obtains a new server attempt with empty accepted poses while retaining the documents. A bounded server-supplied recording deadline only aborts. Current controller cases cover adverse feedback, lost frame/clip response, permission/missing-front, account races, wrong-facing data, backpressure and deadline cleanup; they use explicit envelope-only camera-port seams, not production liveness.

Face227240 is composed from original source SVGs over a supplied live preview.72 original stroke bounds form whole-tick masks; quality ink and ring retargeting are independent of accepted-pose markers. The head guide is an engineering projection prototype of the original frontal Face Map: centre→minus20-degree yaw→plus20-degree yaw, passing through centre with the existing560ms curve. Ring/camera stay registered. No source paths are altered and no new anatomy/portrait/tracking is invented. Reduced Motion snaps pose and fraction. Fresh recursive source227241 motion still returns nodes:[]; this prototype must not be described as Figma-authored or qualitatively/native approved.

The current source/adaptive widget suite verifies geometry, physical pose order/arrows, decreasing fill, retargeting, projection direction and Reduced Motion. Full route/lifecycle/back/error/result/caller integration, actual native front preview/recording, physical mirroring/readability review and final frame/flow acceptance remain mandatory. Existing emulators expose rear hardware only; the product adapter fails camera_unavailable for Face rather than substituting rear data. Intro illustration motion remains separate and unfinished.
