"""Prepare CC0 dry object impacts. Inputs are described in SOUND-SOURCES.md."""
import array, math, subprocess, sys, wave, zipfile
from pathlib import Path
def render(folder, dest, ff):
    dest.mkdir(exist_ok=True, parents=True)
    pack = zipfile.ZipFile(folder / 'rubberduck.zip')
    house = zipfile.ZipFile(folder / 'sounds_8.zip')
    cuts = {}
    for surface, file, starts, duration in [
        ('carpet','271929.mp3',[.566,1.18,1.845,2.445],.465),
        ('wood','steps%20in%20wood%20floor.wav',[.12,.62,1.12,2.16],.41),
        ('shoe','272260.mp3',[.53,1.17,1.76,2.35],.43),
        ('boot','272253.mp3',[.055,.915,2.43,3.185],.48),
        ('voice','377743.mp3',[.075,2.41,5.17,7.89],2.26)
    ]:
        for n,start in enumerate(starts,1):
            cuts[surface+str(n)] = (file,start,duration)
    def source(name, pitch=1):
        if name in cuts: payload = (folder / cuts[name][0]).read_bytes()
        elif name=='steel': payload = (folder / 'steel.mp3').read_bytes()
        elif name+'.wav' in house.namelist(): payload = house.read(name+'.wav')
        else: payload = pack.read(name + '.ogg')
        raw = subprocess.run([ff, '-loglevel','error','-i','pipe:0','-ac','1','-ar',str(round(44100/pitch)), '-f','s16le','pipe:1'],input=payload,stdout=subprocess.PIPE,check=True).stdout
        pcm = array.array('h',raw)
        if sys.byteorder != 'little': pcm.byteswap()
        if name in cuts:
            _,start,duration = cuts[name]
            rate = round(44100/pitch)
            pcm = pcm[round(start*rate):round((start+duration)*rate)]
        if name=='door_creak_open': pcm = pcm[:round(.87*44100/pitch)]
        peak = max(map(abs,pcm))
        begin = next(i for i,v in enumerate(pcm) if abs(v) > .035 * peak)
        return [v / peak for v in pcm[max(0,begin-270):]]
    # Real attacks and natural bounces. No synthetic echo baked into the clips.
    layers = {
        'tray': [('metal_falling_01',0,1,.97),('metal_sheet_02',65,.38,.89),('metal_hit_02',385,.17,1.09)],
        'trolley': [('metal_falling_02',0,.93,.92),('metal_sheet_03',95,.38,.81),('steel',235,.51,.96)],
        'steel': [('steel',0,.95,1),('metal_falling_02',128,.44,1.06)],
        'box': [('wood_falling_01',0,1,.86),('wood_falling_05',147,.64,.93),('wood_hit_05',338,.34,1.03)],
        'boards': [('wood_falling_04',0,.89,.86),('wood_falling_02',77,.66,.96),('wood_falling_06',296,.33,1.03)],
        'panel': [('wood_falling_03',0,1,.82),('wood_falling_05',136,.72,1.04),('wood_falling_04',370,.27,.94)],
        'case': [('wood_falling_01',0,.89,.97),('metal_falling_01',80,.53,1.08),('metal_sheet_05',262,.17,.97)],
        'rattle': [('metal_sheet_03',0,.89,.78),('metal_sheet_06',104,.62,.86),('steel',267,.33,.93)],
        'tin_a': [('metal_sheet_01',0,1,1.08)],
        'tin_b': [('metal_sheet_05',0,.95,1.12)],
        'rod_a': [('steel',0,1,1.04)],
        'rod_b': [('metal_hit_02',0,1,.91)]
    }
    layers.update({
        'swing_a':[('door_creak_open',0,.9,.88),('wood_squeak_02',295,.09,.78)],
        'swing_b':[('door_creak_close',0,1,.98)],
        'swing_c':[('door_creak_open',0,.68,.74),('door_open_01',68,.32,.84)],
        'frame_a':[('floor_creak1',0,1,.95)],
        'frame_b':[('floor_creak2',0,1,.86)],
        'frame_c':[('floor_creak3',0,1,1.04)],
        'clang_a':[('clang_metal',0,.93,.78),('metal_hit_04',135,.12,.7)],
        'clang_b':[('metal_slam_01',0,.9,.79),('steel',95,.42,.89)],
        'clang_c':[('metal_sheet_03',0,.85,.96),('clang_metal',240,.72,.93)],
        'pipe_a':[('metal_hit_03',0,1,.68),('metal_hit_03',252,.56,.66),('metal_hit_04',897,.45,.69)],
        'pipe_c':[('metal_hit_04',0,.96,.74),('metal_hit_03',635,.63,.77),('metal_hit_03',832,.38,.75)],
        'knock':[('wood_hit_05',0,.96,.87),('wood_hit_05',827,.83,.89),('wood_hit_05',1773,1,.85)],
        'pipe_b':[('metal_hit_05',0,.87,.84),('metal_hit_05',415,.55,.82)],
        'slam':[('door_close',0,1,.86),('wood_slam_01',285,.52,.88)]
    })
    layers.update({name:[(name,0,1,1)] for name in cuts})
    for key, events in layers.items():
        mix=[]
        for name,ms,gain,pitch in events:
            offset=round(ms*44.1)
            part=source(name,pitch)
            mix += [0.] * max(0, offset+len(part)-len(mix))
            for n,x in enumerate(part): mix[offset+n]+=gain*x
        if key in cuts:
            attack, release = (.27,.38) if key.startswith('voice') else (.004,.13)
            for i in range(len(mix)):
                mix[i] *= min(1,i/(44100*attack),(len(mix)-i-1)/(44100*release))
        # Remove DC and tame the loudest single-sample transients for small speakers.
        prev=val=0.
        for i,x in enumerate(mix):
            val=.992*val+x-prev
            prev=x
            mix[i]=math.tanh(val*(1.4 if key.startswith(("voice","swing")) else 2.7))
        peak=max(map(abs,mix))
        pcm=array.array('h',(round(29204*v/peak * min(1.,i/60.,(len(mix)-i-1)/990.)) for i,v in enumerate(mix)))
        if sys.byteorder != 'little': pcm.byteswap()
        with wave.open(str(dest/('foley_'+key+'.wav')),'wb') as out:
            out.setparams((1,2,44100,0,'NONE','not compressed'))
            out.writeframes(pcm.tobytes())
if __name__=='__main__': render(Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3])
