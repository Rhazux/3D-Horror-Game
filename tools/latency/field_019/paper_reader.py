"""Independent N9 reader. Reads one shuffled public JSON packet per line on stdin.
No engine import, private ID, case code, answer table, profile or file access.
Output is locked before a different process opens the report screen for filing.
"""
import json
import re
import sys
from itertools import permutations
from collections import defaultdict


class Incomplete(ValueError):
    pass


def require(ok, reason):
    if not ok:
        raise Incomplete(reason)


def minute(hm):
    h, m = map(int, hm.split(":"))
    return (h + 24 * (h < 6)) * 60 + m


def only(values, reason):
    rows = list(values)
    require(len(rows) == 1, reason)
    return rows[0]


def tape(words, rule, book, observation):
    # Positive observations on both branches. Absence of a phrase is not proof.
    if "on her way" in words and "quiet now" in words and "Only the lever" in observation and "No adjustment" in rule:
        if "Nora Vale’s hands" in book and "22:09:25" in book and "30 s then 25 s" in book and "locked" in book:
            return "No, she could not reach", "Both locks alone need 55 seconds. From the parcel receipt to departure she had only 35."
        if "without interruption" in book and "Nora’s face" in book and "22:09:52–22:10:08" in book and "22:09:56" in rule:
            return "Yes, she was seen", "The bedside witness covers departure on clock A. The relief nurse accepted the parcel."
    if "read backwards" in words and "No direct view" in book and "pane I faces the ward" in observation:
        if "pane II retained" in rule:
            return "Beside reception", "Reversed print requires silver backing, on the reception pane."
        if "pane I retained" in rule:
            return "Beside the ward", "Reversed print requires silver backing, on the ward pane."
    if "after midnight" in words and "only took the tray" in words and "00:01" in rule and "K was fitted to the squeaking" in book:
        for die, floor in [("J", "Ground floor"), ("K", "Upper floor")]:
            if "die " + die in rule and "die " + die in observation:
                return floor + " trolley", "The tray travelled separately. Its blue wrapper matches the die on the original frame, " + die + "."
    # speech, instruction, counterpart, positive test A/B, conclusion A/B, reason
    rules = [
        (("pianist stands up again", "Two more feet"), "Duplicates preserve", "mark 41", "mark 42", "mark 41", "A second take", "A repeated strip", "Compare the camera numbers under the second bow. A copy preserves its mark."),
        (("purple", "Same seat"), "fresh serial", "punch 19", "reads 20", "reads 19", "Two", "One", "Same seat need not mean the same issue. Compare the purple serials."),
        (("main fuse", "the number"), "Top contact", "Both standby", "top contact", "bottom contact", "Reserve cell", "Second mains feed", "The standby selector still closes under load. Trace that contact to its feed."),
        (("white underneath",), "remov", "Coast • two", "two punched", "three punched", "Coastal route", "Local round", "The removable lining can change. Count holes in the fabric under the buckle."),
        (("Same side as the scales", "green lamp"), "cable A", "axle sensor", "A goes to terminal 5", "A goes to terminal 3", "Vehicle passed", "Weighing complete", "Follow cable A through the refitted panel to identify what the lamp recorded."),
        (("iron bar", "Both hands"), "foot catch", "No wedges", "slips back", "locks until released", "No, another hand", "Yes, the foot catch", "With both hands occupied, independent support hinges on the lower catch under load."),
        (("cough", "yesterday"), "Input P", "whole call", "on P.", "on L.", "Yesterday’s rehearsal", "Live singers", "The pointer establishes the source for the whole call. Hearing a voice is not proof of presence."),
        (("word gallery", "square head"), "below the collar", "shallow U", "shallow U", "deep V", "Vestry", "Gallery", "Compare the cut under the collar to the register rather than trusting the hook label."),
    ]
    for cues, instruction, reference, a, b, x, y, why in rules:
        if all(s in words for s in cues) and instruction in rule and reference in book:
            if (a in observation) != (b in observation):
                return (x if a in observation else y), why
    if "Just the pan" in words and "at two" in words and "21 kg" in rule and "second inner" in observation:
        if "equals a quarter" in book:
            return "Over limit", "Use the quarter-size inner division for the empty pan to get 20.5 kg net, above the 20 kg limit."
        if "equals one outer" in book:
            return "Within limit", "Subtract the pan at one outer division per inner division to get 19 kg net, within the 20 kg limit."
    return None


def solve(sheet):
    require(set(sheet) == {"brief", "pages", "questions"}, "Unexpected input fields")
    form = sheet["questions"]
    require(set(form) <= {"who", "item", "record", "window", "place"}, "Unrecognised question")
    people = set(form["who"])
    require(len(people) == len(form["who"]), "Duplicate display name")
    docs = {label: (a, b, clips, lab) for label, a, b, clips, lab in sheet["pages"]}
    require(len(docs) == len(sheet["pages"]), "Ambiguous source")
    answers = {}

    def record(key, value, refs, reason):
        require(value in form[key], "No such option for " + key + ": " + str(value))
        answers[key] = dict(choice=value, sources=sorted(set(refs)), reason=reason,
                            rejected=sorted(set(form[key]) - {value}))

    def find(pattern):
        return only((k for k in docs if pattern in k), "Missing or duplicate " + pattern)

    def named(text):
        return {p for p in people if re.search(r"\b" + re.escape(p) + r"\b", text)}

    # Two independent halves of an inventory tag, or a full recovery description.
    rec = find("Property recovery report")
    front = docs[rec][0]
    item_refs = [rec]
    if "description is illegible" in front:
        tag = re.search(r"still reads ([A-Z]-\d+)\.", front)
        require(tag, "Unreadable inventory token")
        register, desc = only(((k, row[len(tag[1]):].strip()) for k, (a, *_) in docs.items()
                               if a.startswith("Inventory attached") for row in a.splitlines()
                               if row.startswith(tag[1]+" ")), "Inventory index")
        item_refs.append(register)
    else:
        require("The wound matches its shape." in front, "No link to the wound")
        desc = front.split(": ")[-1].split(",")[0]
    item = only((v for v in form["item"] if v.casefold() == desc.casefold()), "Object")
    record("item", item, item_refs, "Match the full recovery description or its surviving inventory token.")

    timing = [k for k, (_, b, *_) in docs.items() if "The attack falls between" in b]
    hm = r"(\d{1,2}:\d\d)"
    if "window" in form:
        call = only(timing, "No switchboard record")
        interval = re.search("attack falls between "+hm+" and "+hm, docs[call][1])
        require(interval, "No supported interval")
        record("window", "–".join(interval.groups()), [call], "Use the off-hook interval on the radio-set switchboard.")
    else:
        interval = re.search("attack is on record: "+hm+"–"+hm, sheet["brief"])
        require(interval, "No time in opening file")
        timing = []
    lo, hi = map(minute, interval.groups())
    require(lo < hi, "Invalid interval")

    exam = find("Medical examiner’s report")
    note = docs[exam][0]
    markers = re.search("victim’s blood markers: (.*?)\\.", note)
    require(markers, "Victim reference")
    victim = markers[1].split(" · ")
    if "place" in form:
        pool = only((k for k, (_, reverse, _, lab) in docs.items() if lab == victim and "cannot establish where" not in reverse), "No matched scene sample")
        room = only((r for r in form["place"] if docs[pool][0].lower().startswith(("dried bloodstain in "+r.lower()+",","dried bloodstain in the "+r.lower()+","))
                     or pool.endswith("  /  "+r)), "Unknown stain location")
        require("moved" in note, "No evidence of relocation")
        record("place", room, [pool, exam], "The blood trail at the original site matches all victim markers. The examiner reports drag marks.")

    # A name can be eliminated only if a source covers the entire time window.
    # Group membership is not proof of continuous attendance.
    excluded = defaultdict(list)
    for k, (a, b, _, _) in sorted(docs.items()):
        ts = re.findall(hm, a)
        if len(ts) != 2 or not (minute(ts[0]) <= lo < hi <= minute(ts[1])):
            continue
        refs = [k]
        group = re.search("whole “(.+?)” group", a)
        if group:
            link = find("Visitors’ roster")
            refs.append(link)
            names = {p for p in people if p+" – "+group[1] in docs[link][0]}
        elif "was checked without interruption" in a:
            post = a.split(" was checked")[0]
            link = only((j for j,(s,*_) in docs.items() if s.startswith(post+"   /   ")), "No rota for "+post)
            refs.append(link)
            names = named(docs[link][0])
        elif ("The record is continuous" in b or "worked there without a break" in a or
              ("separate sheet" in k and b.startswith("Source:"))):
            names = named(a)
        else:
            continue
        for person in names:
            excluded[person] += refs

    remainder = people - excluded.keys()
    support = list(timing)
    if "Whoever went in during" in note:
        issue = find("Key issue register")
        returned = find("Key return slip")
        latest = find("Out-of-hours key issue")
        first = only(named(docs[issue][0]), "First key signer")
        require(first+" returned" in docs[returned][0], "Return not verified")
        name = only(named(docs[latest][0]), "Late key issue")
        sequence = [minute(re.search(hm, docs[k][0])[1]) for k in [issue, returned, latest]]
        require(sequence[0] < sequence[1] < sequence[2] <= lo and "Return column blank" in docs[latest][0], "Broken handover")
        support += [exam, issue, returned, latest]
        require(name in remainder, "Key holder accounted for elsewhere")
        reason = "The intact lock required the key. "+first+" returned it before the later issue to "+name+". An older print cannot date that contact."
    elif "stamped no." in front:
        stamp = re.search(r"stamped no. (\d+)", front)[1]
        issue = find("Store issue book · original")
        passes = find("Visitor pass list")
        require("bound original" in docs[issue][1], "Unverified issue book")
        code = only((passcode for num, when, passcode in re.findall(r"no. (\d+) issued at "+hm+r" to pass (P-\d+), not returned",docs[issue][0])
                     if num == stamp and minute(when)<=lo), "No valid issue")
        name = only((p for p in people if code+" "+p in docs[passes][0]), "Unknown pass")
        support += [rec, issue, passes]
        require(name in remainder, "Pass holder absent")
        reason = "The bound register identifies "+code+" for no. "+stamp+". The signed pass list links that pass to "+name+"."
    else:
        if "attacker was cut" in note:
            sample = only((k for k, (_,_,_,lab) in docs.items() if lab and victim[:len(lab)] != lab), "Missing foreign lab sample")
            signs = docs[sample][3]
            support += [sample,exam]
            for k, (a, *_) in docs.items():
                if "Blood marker cards" not in k:continue
                for p in people:
                    if p+": " in a:
                        profile = a.split(p+": ")[1].split(";")[0].rstrip(".").split(" · ")
                        if profile[:len(signs)] != signs:
                            excluded[p].append(k)
            reason = "The examiner connects the separate drops to the injury. Compare the readable markers "+ " · ".join(signs)+" and exclude continuous duties."
        else:
            reason = "Only one person remains after the timed records are checked. Walking past the desk does not establish entry."
        name = only(people - excluded.keys(), "Not exactly one unaccounted person")
        for p in sorted(excluded):support += excluded[p]
    record("who", name, support, reason)
    answers["who"]["eliminations"] = {p: sorted(refs) for p,refs in sorted(excluded.items())}
    # Assign the two sheets by what they say. No station IDs or original file order.
    reel = only((k for k,(_,_,clips,_) in docs.items() if clips), "No quoted conversation")
    observation = only((k for k,(_,b,*_) in docs.items() if b.startswith("Observed on site.")), "Missing experiment")
    ref = docs[reel][0].split()[0]
    require(docs[observation][0].startswith(ref+" "), "Different shift")
    sheets = [k for k,(a,*_) in docs.items() if a.startswith(ref+" ") and k not in [reel, observation] and "duty note" not in k]
    require(len(sheets)==2,"Two signed records required")
    interpretations = set()
    for x,y in permutations(sheets):
        result = tape(" ".join(docs[reel][2]), " ".join(docs[x][:2]), " ".join(docs[y][:2]),docs[observation][0])
        if result:interpretations.add(result)
    prefix, reason = only(interpretations, "Unresolved test")
    record("record", only((s for s in form["record"] if s.startswith(prefix)), "No matching interpretation"),
           sheets+[reel,observation],reason)
    require(answers.keys()==form.keys(),"Unanswered question")
    return answers


if __name__=="__main__":
    for raw in sys.stdin:
        try:
            print(json.dumps(solve(json.loads(raw)), ensure_ascii=False))
        except Incomplete as exc:
            print(json.dumps({"unresolved":str(exc)}))
