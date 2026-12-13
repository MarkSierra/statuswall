"""Turns a page from firmware/web/ into a single self-contained HTML file.

- <script src="vendor/NAME"></script> is replaced by the script itself
- the placeholder @FONT_B64@ is replaced by the base64-encoded label font

Used when building the firmware (embed_web.py) and the website (build_site.py).
"""
import base64
import os
import re

WEB_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "web")


def inline(html: str, web_dir: str = WEB_DIR) -> str:
    def script(m):
        with open(os.path.join(web_dir, "vendor", m.group(1)), encoding="utf-8") as f:
            code = f.read()
        return "<script>" + code.replace("</script", "<\\/script") + "</script>"

    html = re.sub(r'<script src="vendor/([\w.\-]+)"></script>', script, html)
    if "@FONT_B64@" in html:
        with open(os.path.join(web_dir, "vendor", "inter-bold.woff"), "rb") as f:
            html = html.replace("@FONT_B64@", base64.b64encode(f.read()).decode("ascii"))
    return html


def inline_file(name: str, web_dir: str = WEB_DIR) -> str:
    with open(os.path.join(web_dir, name), encoding="utf-8") as f:
        return inline(f.read(), web_dir)
