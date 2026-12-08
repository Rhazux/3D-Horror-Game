"""Check the project pages, media, evidence and optionally the published Windows ZIP."""
import argparse
import hashlib
import json
import re
import subprocess
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--remote", action="store_true", help="Download and verify the release asset.")
    parser.add_argument("--changed-from", help="Require a vault entry for gameplay changes since this commit.")
    args = parser.parse_args()
    if args.changed_from and args.changed_from.strip("0"):
        paths = subprocess.check_output(
            ["git", "diff", "--name-only", "-z", args.changed_from, "HEAD"], cwd=ROOT
        ).decode("utf-8").split("\0")
        production = [path for path in paths if path.startswith("src/") and not path.startswith("src/tests/")]
        if production:
            require("wiki/vyvoj/denik-vyvoje.md" in paths, "Record the gameplay change in the Obsidian development log")
        visuals = (".glb", ".gltf", ".gdshader", ".blend", ".png", ".jpg", ".svg")
        if any(path.lower().endswith(visuals) for path in production):
            require(any(path.startswith("wiki/grafika-a-zvuk/") and
                        path.lower().endswith((".jpg", ".png", ".mp4", ".webp")) for path in paths),
                    "Refresh gallery evidence for the changed visual asset")
    manifest = json.loads((ROOT / "wiki/vyvoj/aktualni-vydani.json").read_text(encoding="utf-8"))
    gallery = ROOT / manifest["gallery"]
    report = ROOT / manifest["report"]
    performance = ROOT / manifest["performance"]
    url = manifest["download_url"]
    for file in (ROOT / "README.md", ROOT / "wiki/README.md", report):
        body = file.read_text(encoding="utf-8")
        require(url in body and manifest["version"] in body, f"Update release links in {file}")
    require(re.fullmatch(r"[a-f0-9]{40}", manifest["source_revision"]), "Invalid build revision")
    require(manifest["sha256"] in report.read_text(encoding="utf-8"), "Update ZIP checksum in the report")
    require(performance.is_file(), "Missing performance report")
    for page in [gallery / "README.md", report, performance]:
        for link in re.findall(r"!?\[[^\]]*\]\(([^)]+)\)", page.read_text(encoding="utf-8")):
            if "://" not in link and not link.startswith("#"):
                require((page.parent / link.split("#")[0]).is_file(), f"Broken link in {page}: {link}")
    for site in manifest["sites"]:
        for suffix in ("entry.jpg", "station.jpg", "action.mp4"):
            file = gallery / f"{site}-{suffix}"
            with file.open("rb") as stream:
                header = stream.read(12)
            require(header.startswith(b"\xff\xd8") if suffix.endswith("jpg") else header[4:8] == b"ftyp",
                    f"Invalid media: {file}")
    with zipfile.ZipFile(ROOT / manifest["test_data"]) as evidence:
        rows = json.loads(evidence.read("prujezdy.json"))
    routes = {(r["site"], r["level"], r["mode"]) for r in rows}
    require(len(routes) == len(rows) == manifest["matrix_runs"], "Incomplete or repeated acceptance route")
    require(all(r["score"] == 4 and r["exit"] == 0 for r in rows), "A published route did not finish")
    if args.remote:
        digest = hashlib.sha256()
        length = 0
        with urllib.request.urlopen(url, timeout=90) as response:
            while chunk := response.read(1024 * 1024):
                digest.update(chunk)
                length += len(chunk)
        require(length == manifest["bytes"] and digest.hexdigest() == manifest["sha256"],
                "The downloaded package differs from the accepted package")
    print(f"Shelved Files {manifest['version']}: pages, media and {len(rows)} routes verified.")


if __name__ == "__main__":
    main()
