"""Encode an actual Flutter offline capture, retaining timing and provenance."""
import argparse
import hashlib
import json
import shutil
import subprocess
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("frames", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    timeline = json.loads((args.frames / "flutter-timeline.json").read_text())
    count = len(timeline["frames"])
    for frame in range(count):
        if not (args.frames / f"flutter-{frame:04d}.png").is_file():
            raise RuntimeError(f"Missing frame {frame}")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    command = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-framerate", "60", "-start_number", "0",
               "-i", str(args.frames / "flutter-%04d.png"), "-frames:v", str(count), "-c:v", "libx264", "-crf", "16",
               "-pix_fmt", "yuv420p", "-movflags", "+faststart", str(args.output)]
    subprocess.run(command, check=True, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    probe = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=width,height,nb_frames,r_frame_rate:format=duration", "-of", "json", str(args.output)], capture_output=True, text=True, check=True, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    verification = json.loads(probe.stdout)
    if int(verification["streams"][0]["nb_frames"]) != count:
        raise RuntimeError("Encoded frame count differs from captured frame count")
    shutil.copy2(args.frames / "flutter-timeline.json", args.output.with_suffix(".timeline.json"))
    args.output.with_suffix(".manifest.json").write_text(json.dumps({
        "description": "Offline Flutter checkpoint at 60 samples/s; not a real-time FPS benchmark or HTML-parity certificate.",
        "sha256": hashlib.sha256(args.output.read_bytes()).hexdigest(), "ffprobe": verification,
        "inputFramesSha256": {f"flutter-{i:04d}.png":hashlib.sha256((args.frames / f"flutter-{i:04d}.png").read_bytes()).hexdigest() for i in range(count)},
    }, indent=2), encoding="utf-8")
    print(probe.stdout)


if __name__ == "__main__":
    main()
