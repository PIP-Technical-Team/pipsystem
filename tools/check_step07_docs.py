"""Check the M2 index and Step 07 notebook without running code cells."""

from functools import cache
from html.parser import HTMLParser
from pathlib import Path
import shutil
import subprocess
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parents[1]
DOCUMENTS = (
    "experiments/m2/index.qmd",
    "experiments/m2/phase-03/step-07-deflate-one-survey.qmd",
)


class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.ids = set()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if attrs.get("id"):
            self.ids.add(attrs["id"])
        if tag == "a" and attrs.get("href"):
            self.links.append(attrs["href"])


@cache
def render(path):
    pandoc = ["pandoc"] if shutil.which("pandoc") else ["quarto", "pandoc"]
    mode = "gfm" if path.suffix == ".md" else "markdown"
    html = subprocess.check_output(
        [*pandoc, "--sandbox", "-f", mode, "-t", "html"],
        input=path.read_bytes(),
    )
    document = Document()
    document.feed(html.decode("utf-8"))
    document.close()
    return document


def check_link(source, link):
    url = urlsplit(link)
    if url.scheme or url.netloc:
        return False
    path = (source.parent / unquote(url.path)).resolve() if url.path else source
    if not path.is_relative_to(ROOT) or not path.is_file():
        raise ValueError(f"{source.relative_to(ROOT)}: missing local file for {link}")
    if url.fragment and unquote(url.fragment) not in render(path).ids:
        raise ValueError(f"{source.relative_to(ROOT)}: missing heading for {link}")
    return True


def main():
    for name in DOCUMENTS:
        path = ROOT / name
        count = sum(check_link(path, link) for link in render(path).links)
        print(f"{name}: {count} local links verified")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        raise SystemExit(str(exc)) from exc
