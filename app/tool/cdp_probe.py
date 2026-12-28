"""Save a screenshot and print semantics geometry for the running web app."""

import asyncio
import base64
import json
import sys

import websockets

GEOMETRY = """
JSON.stringify(Array.from(document.querySelectorAll('flt-semantics'))
  .map(n => {
    const r = n.getBoundingClientRect();
    return {
      label: (n.textContent || n.getAttribute('aria-label') || '').trim().slice(0, 40),
      role: n.getAttribute('role'),
      x: Math.round(r.left), y: Math.round(r.top),
      w: Math.round(r.width), h: Math.round(r.height),
      pe: getComputedStyle(n).pointerEvents,
    };
  })
  .filter(o => o.label)
  .concat([{vpW: innerWidth, vpH: innerHeight}]))
"""


async def main(url, out_path):
    async with websockets.connect(url, max_size=16 * 1024 * 1024) as ws:
        counter = 0

        async def call(method, **params):
            nonlocal counter
            counter += 1
            await ws.send(json.dumps({"id": counter, "method": method, "params": params}))
            while True:
                message = json.loads(await ws.recv())
                if message.get("id") == counter:
                    if "error" in message:
                        raise RuntimeError(message["error"])
                    return message.get("result", {})

        result = await call("Runtime.evaluate", expression=GEOMETRY, returnByValue=True)
        value = result.get("result", {}).get("value")
        print(value if value else json.dumps(result))

        await call("Page.enable")
        shot = await call("Page.captureScreenshot", format="png")
        with open(out_path, "wb") as handle:
            handle.write(base64.b64decode(shot["data"]))
        print("saved", out_path)


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1], sys.argv[2]))
