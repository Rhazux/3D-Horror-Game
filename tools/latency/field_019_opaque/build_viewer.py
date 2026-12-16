"""Recreate the H interactive chart with the shared Field 02 generator."""
import runpy
from pathlib import Path

here = Path(__file__).resolve().parent
config = runpy.run_path(str(here / "analyse.py"))
viewer = runpy.run_path(str(config["SHARED"] / "build_viewer.py"))
viewer["build"](config["DATA"], config["calculate"], here / "viewer.html", include_gpu=True)
