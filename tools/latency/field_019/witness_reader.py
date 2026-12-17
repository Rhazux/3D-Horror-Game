"""Independent Field 09 reading, restricted to the same two public document faces.
Missing and contradictory information must fail closed instead of guessing.
"""
import re


def only(values):
    if len(values) != 1:
        raise ValueError("Missing or ambiguous information")
    return values[0]


def take(text, *options):
    return only([choice for choice in options if choice in text])


def infer(packet):
    pages = packet["pages"]
    note = only([row[2] for row in pages if "Duty check •" in row[2]])
    trace = only([row[2] for row in pages if "Issue list •" in row[2]])
    clock = only(re.findall(r"Duty check • ([^ \n]+)", note))
    if clock + "   /   " not in trace:
        raise ValueError("Unrelated trace")
    faces = take(note, "facing the opening", "back was to the opening")
    known = take(note, "They had worked together.", "They had never met.")
    light = take(trace, "weak backlight", "full light")
    gap = only(re.findall(r"\b([24])(?:\.0+)? m to the post", trace))
    barrier = take(trace.lower(), "open passage,", "clear pane,", "frosted pane,",
                   "closed solid panel,", "covered opening,")
    noise = take(trace, " running.", " off.")
    call = take(trace, "a quiet request", "a raised call")
    sight = 1
    if faces.startswith("back") or barrier.startswith(("closed", "covered")):
        sight = 0
    elif (light == "full light" and gap == "2" and
          known.startswith("They had worked") and not barrier.startswith("frosted")):
        sight = 2
    hearing = 0
    if noise == " off." and not barrier.startswith("closed"):
        hearing = int(call == "a raised call") + int("pane" not in barrier)
    return {"see": sight, "hear": hearing}
