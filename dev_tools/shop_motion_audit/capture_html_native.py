"""Record original HTML on the browser's native CSS/JS clock, with frame times."""
import argparse
import asyncio
import base64
import hashlib
import json
from pathlib import Path

from playwright.async_api import async_playwright

ROOT = Path(__file__).resolve().parents[2]


def font_css():
    result = []
    for family, directory, weights in [("Outfit", "outfit", [400, 500, 600, 700]), ("JetBrains Mono", "jetbrains_mono", [500, 700])]:
        for weight in weights:
            font = ROOT / f"packages/design_system/assets/fonts/{directory}/{family.replace(' ', '')}-{weight}.ttf"
            data = base64.b64encode(font.read_bytes()).decode()
            result.append(f"@font-face{{font-family:'{family}';font-style:normal;font-weight:{weight};src:url(data:font/ttf;base64,{data})}}")
    return "\n".join(result)


async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("output", type=Path)
    parser.add_argument("--tape", required=True, type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    source = ROOT / "docs/Sample/Payment Machine.html"
    async with async_playwright() as p:
        browser = await p.chromium.launch(channel="chrome", headless=True)
        page = await browser.new_page(viewport={"width": 402, "height": 788}, device_scale_factor=1)
        await page.route("https://**/*", lambda route: route.abort())
        await page.goto(source.as_uri())
        await page.add_style_tag(content=font_css() + "\n.ctl{display:none!important}body{padding:0!important;gap:0!important}")
        await page.evaluate("document.fonts.ready")
        tape = json.loads(args.tape.read_text())["values"]
        await page.evaluate("""tape => {
          let i=0;Math.random=()=>{if(i>=tape.length)throw Error('Tape exhausted');return tape[i++]};
          const sc=cur(),header=sc.querySelector('.h'),save=sc.querySelector('.save'),paper=sc.querySelector('.pw');
          // D-174 product initial state: reserved result space starts invisible.
          header.style.transition='none';save.style.transition='none';header.classList.add('pending');save.classList.add('wait');
          paper.style.transform=`translateY(${-paper.offsetHeight}px)`;getComputedStyle(header).opacity;getComputedStyle(save).opacity;
          header.style.transition='';save.style.transition='';
        }""", tape)
        cdp = await page.context.new_cdp_session(page)
        frames = []
        async def on_frame(event):
            frames.append((event["metadata"], event["data"]))
            await cdp.send("Page.screencastFrameAck", {"sessionId": event["sessionId"]})
        cdp.on("Page.screencastFrame", on_frame)
        await cdp.send("Page.startScreencast", {"format": "png", "maxWidth": 402, "maxHeight": 788, "everyNthFrame": 1})
        start = await page.evaluate("""() => {
          window.__motionStart=performance.timeOrigin+performance.now();window.__motionTrace=[];
          const trace=t=>{const sc=cur(),pw=sc.querySelector('.pw'),h=sc.querySelector('.h'),a=pw.getAnimations()[0],matrix=getComputedStyle(pw).transform;
            __motionTrace.push({elapsedMs:performance.timeOrigin+t-__motionStart,printTime:a?a.currentTime:null,
              paperHeight:pw.getBoundingClientRect().height,offsetY:matrix==='none'?0:new DOMMatrixReadOnly(matrix).m42,
              headerOpacity:+getComputedStyle(h).opacity,particles:document.querySelector('.cf').children.length,
              phase:!h.classList.contains('pending')?'done':a?'printing':'processing'});
            window.__traceRaf=requestAnimationFrame(trace);};
          play();window.__traceRaf=requestAnimationFrame(trace);return __motionStart;
        }""")
        await page.wait_for_timeout(7300)
        await cdp.send("Page.stopScreencast")
        trace = await page.evaluate("() => {cancelAnimationFrame(__traceRaf);return __motionTrace;}")
        kept = [(meta, data) for meta, data in frames if meta["timestamp"] * 1000 >= start]
        if not kept:
            raise RuntimeError(f"No post-start frames. start={start}, first metadata={frames[0][0] if frames else None}")
        records = []
        for i, (meta, data) in enumerate(kept):
            filename = f"native-{i:04d}.png"
            (args.output / filename).write_bytes(base64.b64decode(data))
            records.append({"file": filename, "elapsedMs": meta["timestamp"] * 1000 - start, "metadata": meta})
        result = {"source": str(source.relative_to(ROOT)), "sourceSha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                  "description": "Original HTML and JS on native browser clocks. Network blocked; bundled fonts. Prototype controls omitted; D-174 initial hidden result space. Native screencast sample times retained; no synthesized frames or FPS pass claim.",
                  "seed": 635306, "durationMs": 7300, "startEpochMs": start, "frames": records, "rafTrace": trace}
        (args.output / "native-timeline.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
        print(json.dumps({"frames": len(records), "rafSamples":len(trace), "firstMs":records[0]["elapsedMs"], "lastMs":records[-1]["elapsedMs"]}))
        await browser.close()


if __name__ == "__main__":
    asyncio.run(main())
