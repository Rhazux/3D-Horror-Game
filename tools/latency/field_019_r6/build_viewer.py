"""Rebuild the offline interactive comparison from the verified compressed runs."""
import csv
import gzip
import json

from analyse import AREAS, DATA, HERE, RANGES, calculate


def build():
    meta = json.loads((DATA / "runs.json").read_text(encoding="utf-8"))
    sections = {name: args[:3] for name, args in RANGES.items()}
    for area in AREAS:
        ticks = next(info["ticks"] for info in meta if info["area"] == area)
        sections[area] = [area, 1, ticks - 1]
    result = dict(metrics=calculate(), sections=sections, frames={})
    result["images"] = json.loads((DATA / "pictures.json").read_text(encoding="utf-8"))
    for info in meta:
        key = info["name"]
        values = []
        with gzip.open(DATA / (key + ".csv.gz"), "rt", encoding="utf-8") as file:
            rows = csv.DictReader(file)
            next(rows)
            for row in rows:
                values.extend([int(row["tick"]), round(1000 * float(row["wall_ms"]))])
        result["frames"][key] = dict(temp=info["temp"], mhz=info["mhz"], watts=info["watts"], a=values)
    template = (HERE / "viewer.html").read_text(encoding="utf-8")
    payload = json.dumps(result, separators=(",", ":"), allow_nan=False).replace("<", "\\u003c")
    html = template.replace("__DATA__", payload)
    (DATA / "index.html").write_text(html, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    build()
