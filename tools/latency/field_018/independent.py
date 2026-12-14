"""Independent finite set solver. Input contains no answer, seed, order key or suspect roles."""
import json, sys, collections, hashlib
from pathlib import Path

def when(t):
    hour,minute,*sec=map(int,t.split("."))
    return (hour-21)*3600+60*minute+sum(sec)

def item_proof(g):
    if g['item']:return {x['item'] for x in g['item']}
    if g['recovered_tag']:
        return {r['entries'][t['tag']] for r in g['return_index'] for t in g['recovered_tag'] if t['tag'] in r['entries']}
    if len(g['file_anchor'])!=1:return set()
    a=g['file_anchor'][0]
    def own(k):return [e for e in g[k] if e.get('ref')==a['ref'] and e.get('family')==a['family']]
    if a['family']=='order':
        return {x['id'] for z in own('intervals') for x in z['rows'] for u in own('earlier') for v in own('later')
            if a['event']==u['event']==v['event'] and (x['start'],x['finish'])==(u['bound'],v['bound'])}
    if a['family']=='revision':
        return {(b if ack['serial']<a['serial'] else first)['id'] for ack in own('receipt') for b in own('change') for first in own('initial')
            if ack['serial']!=a['serial'] and b['edition']==ack['edition'] and b['prior']==first['edition']}
    witnesses=[x for x in own('account') if x['original']]
    return set.intersection(*(set(x['options']) for x in witnesses)) if len({x['from'] for x in witnesses})>=2 else set()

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
    possible=item_proof(g)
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
