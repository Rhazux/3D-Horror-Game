"""Independent finite set solver. Input contains no answer, seed, order key or suspect roles."""
import json, sys, collections, hashlib
from pathlib import Path

def when(t):
    hour,minute,*sec=map(int,t.split("."))
    return (hour-21)*3600+60*minute+sum(sec)

def match_issue(papers,names):
    # All five new forms are interpreted from their two visible sides.
    # No family, record ID, roles, solution, or station coordinates.
    import re
    def one(pattern, side=0):
        hits=[m for p in papers if (m:=re.search(pattern,p[side]))]
        if len(hits)!=1:raise ValueError((pattern,len(hits)))
        return hits[0]
    def minutes(stamp):
        h,m=stamp.split(':')
        return int(h)*60+int(m)
    dispatch=one(r'Block [A-Z]-\d+\s+/\s+Handover (D\d+)')[1]
    box=one(r'Handover %s\s+/\s+Container (K\d+)'%dispatch)[1]
    token=one(r'Container %s\s+/\s+Seal (B\d+)'%box)[1]
    marks=one(r'\b%s\. (?:Under side light the end|The exposed end) shows a (single|double) (?:notch|stud|stripe)'%token)
    idx=int(marks[1]=='double')
    original=one(r'Original\s+/\s+Single (?:notch|stud|stripe): (.*?)\. Double (?:notch|stud|stripe): (.*?)\.$')
    correction=one(r'Swap the two entries (.*?)\. The end mark',1)[1]
    if 'second calendar day' in correction:
        minute=minutes(one(r'Night register\s+/\s+([\d:]+)')[1])
        start=minutes(one(r'Night duty runs from ([\d:]+)')[1])
        changed=minute<start and minute>=minutes(correction.split()[1])
    elif 'certified' in correction:
        changed=one(r'Carbon copy\s+/\s+(\w+)')[1]==one(r'Carbon (\w+) was countersigned')[1]
    elif 'accepted job' in correction:
        n=int(one(r'Leaf\s+/\s+(\d+)')[1])
        ignored=int(one(r'Leaves 1 to (\d+) were spoilt')[1])
        changed=n>=ignored+int(correction.split()[-1])
    else:
        matches=one(r'Power dip ([\d:]+) / ([\d:]+)\. Test bell ([\d:]+) / ([\d:]+)')
        off=minutes(matches[1])-minutes(matches[2])
        assert minutes(matches[3])-minutes(matches[4])==off
        actual=minutes(one(r'Press P\s+/\s+([\d:]+)')[1])+off
        changed=actual>=minutes(correction.split()[1])
    return {i for i,n in names.items() if n==original[1+(idx^changed)]}

def solve(record):
    windows,places,items,people,papers=record
    g=collections.defaultdict(list)
    names={q['id']:q['text'] for q in items}
    for front,back,facts in papers:
        for fact in facts:
            t=fact['t']
            g[t].append(fact)
            if 'family' not in fact:continue
            if 'ref' in fact:assert fact['ref'] in front+back
            if t=='intervals':
                for line in fact['rows']:assert line['start']+' → '+line['finish']+'   /   '+names[line['id']] in front
            if t in ['earlier','later']:assert fact['bound'] in front
            if t in ['initial','change']:assert names[fact['id']] in front
            if t in ['receipt','file_anchor'] and 'serial' in fact:assert str(fact['serial']) in front+back
            if t=='account':
                assert all(names[x] in front for x in fact['options'])
                assert ('Original' in back)==fact['original']
    possible=match_issue(papers,names)
    assert len(possible)==1, possible
    def table(label,fields='map'):return {k:v for row in g[label] for k,v in row[fields].items()}
    item=next(iter(possible))
    where=set(places)
    for paper in g['place']:where.intersection_update([paper['place']])
    staff=set(people)
    for circle in g['circle']:staff.intersection_update(circle['persons'])
    specs=table('registry')
    marks={t for note in g['sig_link'] for t in note['traces']}
    for trace in g['sig_trace']:
        if trace['trace'] in marks and not trace.get('ambient'):
            staff={p for p in staff if trace['code'] in specs[p]}
    samples={k:v for page in g['profiles'] if page['kind']=='krev' for k,v in page['map'].items()}
    for trace in g['blood_trace']:
        signs=trace['marks']
        if 'victim' not in samples:continue
        if samples['victim'][:len(signs)]==signs:where.intersection_update([trace['room']])
        elif g['attacker_bled']:staff={p for p in staff if p not in samples or samples[p][:len(signs)]==signs}
    allowed=set(windows)
    for note in g['window']:allowed.intersection_update([note['window']])
    if g['sync']:
        assert len(g['sync'])==len(g['cam'])==1 and g['flicker_unique']
        desk=g['sync'][0];local=g['cam'][0]
        real=local['attack']-local['flicker']+desk['flicker']
        staff.difference_update(p for p,a,b in desk['spans'] if a<=real<=b)
        if g['clock_ref']:allowed={w for w in allowed if when(w.split()[0])<=real<=when(w.split()[-1])}
    roster=table('roster')
    keys=table('codes')
    answers=[]
    for w in allowed:
        lo,hi=map(when,w.split(" až "))
        free=staff.copy()
        for a in g['alibi']+g['group_alibi']:
            if a['from']<=lo and a['to']>=hi:free.difference_update(a.get('persons',roster.get(a.get('group'),[])))
        in_use={keys[row['code']] for page in g['issues'] for row in page['list'] for tag in g['item_no']
            if row['no']==tag['no'] and row['code'] in keys and row['from']<=lo and (row['to']<0 or row['to']>=hi)}
        if in_use:free.intersection_update(in_use)
        if g['needs_key']:
            issued=set()
            for receipt in g['key_hold']:
                start=receipt['from'];name=receipt['person']
                if start>hi:continue
                if any(start<x['at']<lo for x in g['key_board']):continue
                if any(start<=x['at']<lo and x['person']==name for x in g['key_return']):continue
                issued.add(name)
            if issued:free.intersection_update(issued)
        answers.extend((person,item,room,w) for person in free for room in where)
    assert len(answers)==1,answers
    return answers[0]

if __name__=="__main__":
    with Path(sys.argv[1]).open(encoding="utf-8") as observations, Path(sys.argv[2]).open(encoding="utf-8") as log:
        expected=(json.loads(s[4:]) for s in log if s.startswith('ROW '))
        count=0
        for line in observations:
            count+=1
            try:
                ans=solve(json.loads(line))
                row=next(expected)
                assert (ans[0],ans[1],ans[3])==(row["who"],row["object"],row["actual_time"])
                if not row['split']:assert ans[2]==row["room"].split("/")[-1]
                # Verify the moved scene too. The solution signature commits to
                # crime room separately from find room. The solver never sees it.
                fields = [row["premise"], ans[0], row["victim"], row["room"], ans[2],
                          ans[1], row["proof"], row["time"], row["scene"]]
                b = json.dumps(fields, ensure_ascii=False, separators=(",", ":")).encode()
                assert hashlib.sha256(b).hexdigest()[:24] == row["key"]
            except Exception:
                print("Failed at record",count)
                raise
        print("Unique responses",count)
