"""Rebuild the offline interactive comparison from the verified compressed runs."""
import csv
import gzip
import json

from analyse import AREAS, DATA, HERE, RANGES, calculate


def build(data_dir=DATA, calculate_metrics=calculate, template_path=HERE / "viewer.html", *, include_gpu=False):
    meta = json.loads((data_dir / "runs.json").read_text(encoding="utf-8"))
    sections = {name: args[:3] for name, args in RANGES.items()}
    for area in AREAS:
        ticks = next(info["ticks"] for info in meta if info["area"] == area)
        sections[area] = [area, 1, ticks - 1]
    result = dict(metrics=calculate_metrics(), sections=sections, frames={})
    result["images"] = json.loads((data_dir / "pictures.json").read_text(encoding="utf-8"))
    for info in meta:
        key = info["name"]
        values = []
        gpu = []
        with gzip.open(data_dir / (key + ".csv.gz"), "rt", encoding="utf-8") as file:
            rows = csv.DictReader(file)
            next(rows)
            for row in rows:
                values.extend([int(row["tick"]), round(1000 * float(row["wall_ms"]))])
                if include_gpu:
                    gpu.append(round(1000 * float(row["root_gpu_ms"])))
        result["frames"][key] = dict(temp=info["temp"], mhz=info["mhz"], watts=info["watts"], a=values)
        if include_gpu:
            result["frames"][key]["gpu"] = gpu
    template = template_path.read_text(encoding="utf-8")
    payload = json.dumps(result, separators=(",", ":"), allow_nan=False).replace("<", "\\u003c")
    html = template.replace("__DATA__", payload)
    (data_dir / "index.html").write_text(html, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    build()
