# Development Windows motion profile

Status: **target not achieved**. Measured 2026-11-16 in Flutter Profile mode, Inspector absent, temporary backend absent. No phone was connected.

Display: 144 Hz, budget 6.944 ms per thread, device pixel ratio 1.25. UI and Raster times are evaluated separately; they are never added to estimate FPS.

The wide host had a 1582×853 physical client area. The narrow requested viewport was 402×874 logical; Windows actually supplied 503×1055 physical (402.4×844 logical). All numbers use the measured viewport. The vertical client size did not reach the requested reference height, so this is not proof of performance at every target viewport.

## Warm rendered-frame samples

| Run | Workload | Frames | UI P95 ms | Raster P95 ms | Either thread over budget |
|---|---|---:|---:|---:|---:|
| Wide baseline | receipt-warm | 2288 | 1.196 | 7.264 | 5.77% |
| Wide baseline | mission-warm | 856 | 1.633 | 6.321 | 2.92% |
| Wide with paint isolation | receipt-warm | 2211 | 1.259 | 8.176 | 9.09% |
| Wide with paint isolation | mission-warm | 846 | 1.461 | 8.443 | 11.94% |
| Narrow with paint isolation | receipt-warm | 2307 | 0.705 | 5.346 | 1.39% |
| Narrow with paint isolation | mission-warm | 869 | 1.077 | 4.659 | 1.84% |
| Narrow without extra isolation | receipt-warm | 2250 | 0.844 | 6.052 | 3.11% |
| Narrow without extra isolation | mission-warm | 855 | 1.544 | 7.343 | 6.20% |

The goal requires UI and Raster P95 below budget and fewer than 1% slow frames. No warm workload above satisfies all three conditions. Narrow paint isolation outperformed the corresponding narrow run without it, but the wide runs show variability. These samples do not establish a repeatable performance pass or an optimal cache configuration.

## Workload and limits

Each run uses four six-second receipt rounds with deterministic 160-particle confetti, the actual paper renderer/feed and source noise/cut. The first receipt round is cold. Two six-second Mission rounds exercise the actual progress stripes/markers and a leaf-updated split-flap countdown; the first Mission round is cold. Cold groups are included in each summary JSON and remain separate from the warm groups. They do not measure OS process-launch cold start.

FrameTiming callbacks arrive in batches. Workload labels are assigned at delivery, with raw vsync timestamps preserved for a later phase-boundary audit. Counts concern rendered frames; idle gaps are not an FPS estimate. Background desktop/driver scheduling and the Windows Impeller OpenGLES backend may affect tail latency; their contribution has not been isolated.

The implementation retains paint isolation for the paper window, progress segments and changing digits based on the narrow comparison. This preserves artwork, particle count, source curves and timing. Regression tests must continue to verify identical geometry/export.

## Reproduction

Entrypoint: `dev_tools/inspector/hosts/product_host/lib/shop_motion_profile.dart`. Run from that host:

```powershell
$env:P2E_MOTION_PROFILE_VIEWPORT = '402x874'
flutter run -d windows --profile -t lib/shop_motion_profile.dart --dart-define=PROFILE_OUTPUT=C:/absolute/path/run.json
python summarize_shop_profile.py C:/absolute/path/run.json C:/absolute/path/summary.json
```

The optional environment variable changes only the development Windows host's client size. Ordinary Inspector launches keep their default geometry. Raw captures and summaries are stored beside this report. More phase-level profiling, repeated warm runs and tail-latency work remain required; do not mark the overall goal complete from these measurements.
