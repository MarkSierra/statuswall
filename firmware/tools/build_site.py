"""Builds the website (GitHub Pages) into _site/:

  index.html    project page with the browser installer   (website/index.html)
  demo.html     the real web interface + a simulated StatusWall (firmware/web/index.html + website/demo.js)
  labels.html   label generator                          (firmware/web/labels.html)
  firmware/     firmware files, if firmware/dist exists   (tools/build_release.sh)

Usage:  python firmware/tools/build_site.py
"""
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "firmware", "tools"))
from inline_html import inline_file  # noqa: E402

OUT = os.path.join(ROOT, "_site")


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    shutil.copy(os.path.join(ROOT, "website", "index.html"), os.path.join(OUT, "index.html"))

    with open(os.path.join(OUT, "labels.html"), "w", encoding="utf-8") as f:
        f.write(inline_file("labels.html"))

    app = inline_file("index.html")
    with open(os.path.join(ROOT, "website", "demo.js"), encoding="utf-8") as f:
        demo = f.read()
    pos = app.rindex("<script>")  # the main script of the web interface
    app = app[:pos] + "<script>\n" + demo + "\n</script>\n" + app[pos:]
    app = app.replace("<title>StatusWall</title>", "<title>StatusWall – Demo</title>")
    with open(os.path.join(OUT, "demo.html"), "w", encoding="utf-8") as f:
        f.write(app)

    logo = os.path.join(ROOT, "docs", "images", "logo")
    shutil.copy(os.path.join(logo, "statuswall-social.png"), os.path.join(OUT, "social.png"))

    dist = os.path.join(ROOT, "firmware", "dist")
    if os.path.isdir(dist):
        shutil.copytree(dist, os.path.join(OUT, "firmware"))
    print("Website built in", OUT)


main()
