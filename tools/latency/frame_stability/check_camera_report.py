from pathlib import Path
import argparse
import json

EXPECTED = (
    "intro", "after_accept", "after_turn", "after_stow", "desk_hidden", "restored",
    "book_visible", "lab_visible", "back_to_book",
)


def verify(log_path):
    log = Path(log_path).read_text(encoding="utf-8-sig", errors="replace")
    matches = [line.partition("WARM_CAMERA_QA ")[2] for line in log.splitlines() if "WARM_CAMERA_QA " in line]
    if len(matches) != 1:
        return ["Expected one WARM_CAMERA_QA record"]
    checks = json.loads(matches[0])
    errors = [line for line in log.splitlines() if "SCRIPT ERROR:" in line or "ERROR:" in line]
    errors.extend(f"Failed {name}" for name in EXPECTED if checks.get(name) is not True)
    if abs(float(checks.get("turn_delta_rad", 0.0)) - 0.7) > 0.02:
        errors.append("The player did not turn through the expected angle")
    if len({checks.get(k) for k in ("intro_camera", "accept_camera", "after_stow_camera")}) != 1:
        errors.append("The camera node changed")
    return errors


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Check a rendered hospital launch and laboratory round trip.")
    parser.add_argument("log", type=Path)
    failures = verify(parser.parse_args().log)
    if failures:
        raise SystemExit("\n".join(failures))
    print("PASS: player camera, journal, laboratory and return to the book")
