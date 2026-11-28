"""Experimental HTML capture. Reject CSS/JS clock drift before publishing evidence."""
import argparse
import base64
import hashlib
import json
import time
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    parser.add_argument("--frames", type=int, default=0)
    parser.add_argument("--tape", type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    source = ROOT / "docs/Sample/Payment Machine.html"
    fonts = ROOT / "packages/design_system/assets/fonts"
    css = []
    for family, directory, weights in [
        ("Outfit", "outfit", [400, 500, 600, 700]),
        ("JetBrains Mono", "jetbrains_mono", [500, 700]),
    ]:
        for weight in weights:
            filename = f"{family.replace(' ', '')}-{weight}.ttf"
            data = base64.b64encode((fonts / directory / filename).read_bytes()).decode()
            css.append(f"@font-face{{font-family:'{family}';font-style:normal;font-weight:{weight};src:url(data:font/ttf;base64,{data})}}")
    with sync_playwright() as p:
        browser = p.chromium.launch(channel="chrome", headless=True, args=["--disable-threaded-animation", "--run-all-compositor-stages-before-draw"])
        page = browser.new_page(viewport={"width": 450, "height": 1000}, device_scale_factor=1)
        page.route("https://**/*", lambda route: route.abort())
        page.goto(source.as_uri())
        page.add_style_tag(content="\n".join(css))
        page.evaluate("document.fonts.ready")
        tape = json.loads(args.tape.read_text())["values"]
        page.evaluate("tape => {let i=0;Math.random=()=>{if(i>=tape.length)throw Error('Tape exhausted');return tape[i++]};}", tape)
        initial = page.evaluate("""() => {
          const paper=cur().querySelector('.paper'),top=paper.getBoundingClientRect().top;
          return {frame:document.querySelector('.frame').getBoundingClientRect().toJSON(),
            paperHeight:cur().querySelector('.pw').offsetHeight, paperRect:cur().querySelector('.pw').getBoundingClientRect().toJSON(),text:cur().innerText,
            paperParts:Array.from(paper.children).map(e=>({class:e.className,y:e.getBoundingClientRect().top-top,height:e.getBoundingClientRect().height,gap:getComputedStyle(e).rowGap}))};
        }""")
        page.locator(".frame").screenshot(path=str(args.output / "html-final.png"))
        cdp = page.context.new_cdp_session(page)
        cdp.send("Emulation.setVirtualTimePolicy", {"policy": "pause"})
        budget_done = False

        def expired(_):
            nonlocal budget_done
            budget_done = True

        cdp.on("Emulation.virtualTimeBudgetExpired", expired)
        def advance(milliseconds):
            nonlocal budget_done
            budget_done = False
            cdp.send("Emulation.setVirtualTimePolicy", {"policy": "advance", "budget": milliseconds, "maxVirtualTimeTaskStarvationCount": 10000})
            deadline = time.monotonic() + 5
            while not budget_done:
                if time.monotonic() > deadline:
                    raise RuntimeError("Browser virtual-time budget did not complete")
                page.evaluate("0")

        page.evaluate("() => {play();}")
        origin = page.evaluate("performance.now()")
        records = []
        for frame in range(args.frames):
            if frame:
                advance(1000 / 60)
            page.screenshot(path=str(args.output / f"html-{frame:04d}.png"), clip={key: initial["frame"][key] for key in ["x", "y", "width", "height"]})
            record = page.evaluate("""() => {
              const sc=cur(),paper=sc.querySelector('.pw'),header=sc.querySelector('.h'),seal=sc.querySelector('.seal');
              const transform=getComputedStyle(paper).transform, animation=paper.getAnimations()[0];
              return {performanceMs:performance.now(),cssTimelineMs:document.timeline.currentTime,paperHeight:paper.offsetHeight,offsetY:transform==='none'?0:new DOMMatrixReadOnly(transform).m42,
                printTime:animation?animation.currentTime:null,headerOpacity:+getComputedStyle(header).opacity,
                sealOpacity:+getComputedStyle(seal).opacity,sealTransform:getComputedStyle(seal).transform,
                saveOpacity:+getComputedStyle(sc.querySelector('.save')).opacity,status:sc.querySelector('.st').innerText,
                particles:document.querySelector('.cf').children.length};
            }""")
            records.append({"frame": frame, "requestedMs": frame * 1000 / 60, **record})
            expected_print = frame * 1000 / 60 - 1100
            if record["printTime"] is not None and 0 <= expected_print < 1750 and abs(record["printTime"] - expected_print) > 34:
                (args.output / "INVALID-clock-drift.json").write_text(json.dumps(records, indent=2), encoding="utf-8")
                raise RuntimeError("CSS animation clock differs from JS by more than two samples; this capture is NOT valid evidence")
            if abs(record["performanceMs"] - origin - frame * 1000 / 60) > 2:
                raise RuntimeError("Virtual JavaScript clock drifted from the requested timeline")
            if frame % 60 == 0:
                print(f"Captured HTML frame {frame}", flush=True)
        manifest = {"source": str(source.relative_to(ROOT)), "sourceSha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                    "description": "Original HTML and JavaScript. Network blocked; bundled fonts substituted. Chrome CDP virtual time controls renderer and JS; 60 requested samples/s. Actual CSS and JS times retained. No performance/FPS claim.",
                    "seed": 635306, "initial": initial, "frames": records}
        (args.output / "html-timeline.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
        print(json.dumps({"bounds": initial["frame"], "paperHeight": initial["paperHeight"], "text": initial["text"], "frames": len(records)}))
        browser.close()


if __name__ == "__main__":
    main()
