"""Metamorphic controls for the N9 reader. Reads only player papers, never a game or key."""
from collections import Counter
import json
from pathlib import Path
import random
import runpy
import sys

reader = runpy.run_path(str(Path(__file__).with_name("paper_reader.py")))
solve, Incomplete = reader["solve"], reader["Incomplete"]


def decision(packet):
    try:
        return {key: value["choice"] for key, value in solve(packet).items()}
    except Incomplete:
        return None


def check(packet, totals, rng):
    solved = solve(packet)
    base = {key: value["choice"] for key, value in solved.items()}
    for group in [packet["pages"], *packet["questions"].values()]:
        rng.shuffle(group)
    if decision(packet) != base:
        raise ValueError("Answer depended on order")
    totals["permutations"] += 1
    if decision(dict(packet, hidden="forbidden")) is not None:
        raise ValueError("Non-public data accepted")
    totals["foreign_field_rejected"] += 1
    pages = packet["pages"]
    # A homonym and a duplicated source would collapse two distinct options.
    form = packet["questions"]
    if decision(dict(packet, questions=dict(form, who=form["who"] + [form["who"][0]]))) is not None:
        raise ValueError("Indistinguishable suspects")
    totals["homonym_rejected"] += 1
    if decision(dict(packet, pages=pages + [pages[0]])) is not None:
        raise ValueError("Indistinguishable sources")
    totals["duplicate_source_rejected"] += 1
    # A second label for the same recording cannot count as independent testimony.
    for title, front, back, cues, lab in pages:
        if cues:
            copy = ["Second transcript", front, back, cues, lab]
            if decision(dict(packet, pages=pages + [copy])) is not None:
                raise ValueError("Ambiguous quoted source")
            totals["duplicate_transcript_rejected"] += 1
            break
    else:
        raise ValueError("No quotes in a complete N9 packet")
    # Remove all four player-facing records one by one. Do not retain another
    # transcript, rear side, note or laboratory result for the removed sheet.
    for source in solved["record"]["sources"]:
        without = [row for row in pages if row[0] != source]
        if len(without) != len(pages) - 1 or decision(dict(packet, pages=without)) is not None:
            raise ValueError("Recording task missing its support")
        totals["missing_record_support"] += 1
    totals["packets"] += 1
    totals["choices"] += len(base)


if __name__ == "__main__":
    counts = Counter()
    randomizer = random.Random(1907)
    for line in sys.stdin:
        check(json.loads(line), counts, randomizer)
    if not counts["packets"]:
        raise SystemExit("Empty packet stream")
    print(json.dumps(counts, sort_keys=True))
