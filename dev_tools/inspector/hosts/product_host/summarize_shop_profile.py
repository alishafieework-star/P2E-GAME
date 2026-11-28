"""Summarize the raw development-host FrameTiming capture, without FPS sums."""
import json
import math
import sys
from pathlib import Path


def percentile(values, fraction):
    ordered = sorted(values)
    return ordered[max(0, math.ceil(len(ordered) * fraction) - 1)]


source = Path(sys.argv[1])
target = Path(sys.argv[2])
data = json.loads(source.read_text(encoding="utf-8"))
hz = data["refreshHz"]
if hz <= 0:
    raise ValueError("No valid display refresh rate was recorded")
budget = 1000 / hz
summary = {
    "source": str(source),
    "platform": data["platform"],
    "mode": data["mode"],
    "inspector": data["inspector"],
    "refreshHz": hz,
    "budgetMs": budget,
    "viewportPhysical": [data["physicalWidth"], data["physicalHeight"]],
    "devicePixelRatio": data["devicePixelRatio"],
    "classification": data["classification"],
    "groups": {},
    "limits": [
        "Development Windows host only; no physical phone was measured.",
        "Rendered frames only; sparse idle intervals are not an FPS estimate.",
        "Workloads are assigned when FrameTiming batches arrive; raw vsync timestamps are retained.",
        "Cold workload groups are not a process-launch/startup measurement.",
    ],
}
for workload in ("receipt", "mission"):
    for warm in (False, True):
        rows = [r for r in data["frames"] if r["workload"] == workload and r["warm"] == warm]
        if not rows:
            raise ValueError(f"Missing {workload} warm={warm} frames")
        ui = [r["uiUs"] / 1000 for r in rows]
        raster = [r["rasterUs"] / 1000 for r in rows]
        slow = sum(a > budget or b > budget for a, b in zip(ui, raster))
        values = {
            "renderedFrames": len(rows),
            "uiP95Ms": percentile(ui, .95),
            "rasterP95Ms": percentile(raster, .95),
            "uiMaxMs": max(ui),
            "rasterMaxMs": max(raster),
            "uiSlowFrames": sum(v > budget for v in ui),
            "rasterSlowFrames": sum(v > budget for v in raster),
            "eitherThreadSlowPercent": slow / len(rows) * 100,
        }
        values["targetMet"] = values["uiP95Ms"] < budget and values["rasterP95Ms"] < budget and values["eitherThreadSlowPercent"] < 1
        summary["groups"][f"{workload}-{'warm' if warm else 'cold'}"] = values
target.write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
print(json.dumps(summary, indent=2))
