"""Replay a measured Field 02 renderer variant using the unchanged route driver."""
import sys

import probes
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "field_019"))
from replay import run

if __name__ == "__main__":
    run(renderer_trial=True, trial_folder="opaque", probes=probes)
