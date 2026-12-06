#!/usr/bin/env python3
"""Update Casks/oxidenes.rb from deaddeadbeef/OxideNES GitHub Releases."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
import urllib.request
from pathlib import Path
from typing import Any

REPO = "deaddeadbeef/OxideNES"
MACOS_ASSET = "OxideNES-macos-arm64.dmg"
LINUX_ASSET = "oxidenes-linux-x64"
CASK_PATH = Path(__file__).resolve().parent.parent / "Casks" / "oxidenes.rb"


def http_get_json(url: str) -> dict[str, Any]:
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "oxidenes-homebrew-tap-updater",
    }
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    if not isinstance(data, dict):
        raise RuntimeError(f"Expected JSON object from {url}")
    return data


def compute_sha256_from_url(url: str) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": "oxidenes-homebrew-tap-updater"})
    hasher = hashlib.sha256()
    with urllib.request.urlopen(req, timeout=120) as resp:
        while chunk := resp.read(1024 * 64):
            hasher.update(chunk)
    return hasher.hexdigest()


def resolve_asset_sha256(assets: list[dict[str, Any]], asset_name: str) -> str:
    for asset in assets:
        if asset.get("name") == asset_name:
            digest = str(asset.get("digest") or "")
            if digest.startswith("sha256:") and len(digest) == 7 + 64:
                return digest.removeprefix("sha256:")
            download_url = str(asset.get("browser_download_url") or "")
            if not download_url:
                raise RuntimeError(f"Asset {asset_name} has no browser_download_url")
            return compute_sha256_from_url(download_url)
    raise RuntimeError(f"Required release asset {asset_name!r} not found")


def render_cask(version: str, macos_sha256: str, linux_sha256: str) -> str:
    return f'''cask "oxidenes" do
  version "{version}"
  sha256 arm:          "{macos_sha256}",
         x86_64_linux: "{linux_sha256}"

  on_macos do
    url "https://github.com/{REPO}/releases/download/v#{{version}}/{MACOS_ASSET}"

    depends_on arch: :arm64

    app "OxideNES.app"
    binary "#{{appdir}}/OxideNES.app/Contents/MacOS/oxidenes"

    postflight_steps do
      run "/usr/bin/xattr",
          args:         ["-dr", "com.apple.quarantine", "{{{{appdir}}}}/OxideNES.app"],
          must_succeed: false
    end
  end
  on_linux do
    url "https://github.com/{REPO}/releases/download/v#{{version}}/{LINUX_ASSET}"

    depends_on arch: :x86_64
    container type: :naked

    binary "{LINUX_ASSET}", target: "oxidenes"
  end

  name "OxideNES"
  desc "Cycle-accurate NES emulator with 1990s CRT simulation"
  homepage "https://github.com/{REPO}"

  zap trash: "~/.nes-emulator"
end
'''


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", help="Release tag to sync (defaults to latest release)")
    parser.add_argument("--cask", type=Path, default=CASK_PATH)
    args = parser.parse_args()

    api_url = (
        f"https://api.github.com/repos/{REPO}/releases/tags/{args.tag}"
        if args.tag
        else f"https://api.github.com/repos/{REPO}/releases/latest"
    )
    release = http_get_json(api_url)
    if release.get("draft") or release.get("prerelease"):
        print(f"Skipping non-stable release {release.get('tag_name')}", file=sys.stderr)
        return 0

    tag_name = str(release.get("tag_name") or "").strip()
    if not tag_name:
        raise RuntimeError("Missing tag_name in release payload")
    version = tag_name.removeprefix("v")

    assets = release.get("assets")
    if not isinstance(assets, list):
        raise RuntimeError("Missing assets array in release payload")

    macos_sha256 = resolve_asset_sha256(assets, MACOS_ASSET)
    linux_sha256 = resolve_asset_sha256(assets, LINUX_ASSET)
    rendered = render_cask(version, macos_sha256, linux_sha256)

    args.cask.parent.mkdir(parents=True, exist_ok=True)
    current = args.cask.read_text(encoding="utf-8") if args.cask.is_file() else ""
    if current == rendered:
        print(f"Casks/oxidenes.rb is already up to date at {version}")
        return 0

    args.cask.write_text(rendered, encoding="utf-8")
    print(f"Updated Casks/oxidenes.rb to {version}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
