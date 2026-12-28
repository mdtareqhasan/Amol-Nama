"""Drive the built web app through Chrome DevTools to check the release build.

Used as a runtime smoke check after `flutter build web`: it opens the app in a
headless Chrome page, switches the language, completes onboarding and confirms
that the default amol are seeded and rendered.

Usage: python tool/cdp_smoke.py <cdp-page-websocket-url>
"""

import asyncio
import json
import sys

import websockets


class Cdp:
    def __init__(self, ws):
        self._ws = ws
        self._id = 0

    async def call(self, method, **params):
        self._id += 1
        await self._ws.send(json.dumps({"id": self._id, "method": method, "params": params}))
        while True:
            message = json.loads(await self._ws.recv())
            if message.get("id") == self._id:
                if "error" in message:
                    raise RuntimeError(f"{method}: {message['error']}")
                return message.get("result", {})

    async def eval(self, expression):
        result = await self.call(
            "Runtime.evaluate", expression=expression, returnByValue=True, awaitPromise=True
        )
        return result.get("result", {}).get("value")


ENABLE_SEMANTICS = """
(() => {
  const b = document.querySelector('flt-semantics-placeholder');
  if (b) { b.click(); return true; }
  return false;
})()
"""

LABELS = """
Array.from(document.querySelectorAll('flt-semantics'))
  .map(n => (n.getAttribute('aria-label') || n.textContent || '').trim())
  .filter(Boolean)
"""

# Finds the centre of the first semantics node whose label contains `text`, then
# reports it so the caller can click the real pointer position.
FIND_AND_CLICK = """
((text) => {
  const nodes = Array.from(document.querySelectorAll('flt-semantics'));
  const hit = nodes.find(n => (n.getAttribute('aria-label') || n.textContent || '').includes(text));
  if (!hit) return null;
  const r = hit.getBoundingClientRect();
  return {x: r.left + r.width / 2, y: r.top + r.height / 2};
})
"""


async def click_text(cdp, text):
    box = await cdp.eval(f"({FIND_AND_CLICK})({json.dumps(text, ensure_ascii=False)})")
    if not box:
        return False
    for kind in ("mouseMoved", "mousePressed", "mouseReleased"):
        await cdp.call(
            "Input.dispatchMouseEvent",
            type=kind,
            x=box["x"],
            y=box["y"],
            button="left" if kind != "mouseMoved" else "none",
            clickCount=1 if kind != "mouseMoved" else 0,
        )
    return True


async def main(url):
    async with websockets.connect(url, max_size=8 * 1024 * 1024) as ws:
        cdp = Cdp(ws)
        await cdp.call("Runtime.enable")
        await asyncio.sleep(2)
        await cdp.eval(ENABLE_SEMANTICS)
        await asyncio.sleep(1)

        print("step: switch to English")
        ok = await click_text(cdp, "English")
        print("  clicked English:", ok)
        await asyncio.sleep(2)
        labels = await cdp.eval(LABELS)
        print("  shows English intro:", any("Write down your daily good deeds" in x for x in labels))
        print("  shows English start button:", any("Start now" in x for x in labels))

        print("step: start offline")
        ok = await click_text(cdp, "Start now")
        print("  clicked Start now:", ok)
        await asyncio.sleep(6)

        labels = await cdp.eval(LABELS)
        joined = "\n".join(labels)
        print("  route:", await cdp.eval("location.hash"))
        print("  nav Today present:", "Today" in joined)
        print("  nav Settings present:", "Settings" in joined)
        print("  fajr amol present:", "Fajr salah at its earliest time" in joined)
        print("  seeded row count:", sum(1 for x in labels if "Avoid" in x or "1 page" in x or "100 times" in x))
        print("  add-amol button present:", any("Add amol" in x for x in labels))

        print("step: open Settings and confirm the language switch")
        await click_text(cdp, "Settings")
        await asyncio.sleep(3)
        labels = await cdp.eval(LABELS)
        joined = "\n".join(labels)
        print("  language section:", any("Language" in x for x in labels))
        print("  shows Bengali option:", "বাংলা" in joined)
        print("  shows English option:", "English" in joined)


if __name__ == "__main__":
    asyncio.run(main(sys.argv[1]))
