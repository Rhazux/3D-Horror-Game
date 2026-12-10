"""Prepare licensed room and storm recordings. See SOUND-SOURCES.md."""
from pathlib import Path
import array, math, subprocess, sys, wave

RATE = 44100

def decode(folder, ff, name, start, seconds, hz):
    pcm = subprocess.check_output([ff, '-v', 'error', '-i', folder/(name+'.mp3'),
        '-ss', str(start), '-t', str(seconds), '-af', 'highpass=f='+str(hz),
        '-ac', '1', '-ar', str(RATE), '-f', 'f32le', 'pipe:1'])
    data = array.array('f', pcm)
    if sys.byteorder != 'little': data.byteswap()
    assert len(data) >= (seconds-.05)*RATE
    return data

def render(folder, dest, ff):
    dest.mkdir(exist_ok=True, parents=True)
    for key, name, start, duration, hz, target in [
        ('weather_rain','854720',4,47,85,-20),
        ('weather_wind','567356',2,46,55,-20)
    ]:
        data = decode(folder,ff,name,start,duration,hz)
        # Fold the end into the beginning. Both neighbours of the loop seam
        # come from the same uninterrupted sample sequence in the original.
        n = RATE*3
        for j in range(n):
            t = j/(n-1)*math.pi/2
            data[j] = data[-n+j]*math.cos(t)+data[j]*math.sin(t)
        del data[-n:]
        rms = math.sqrt(sum(v*v for v in data)/len(data))
        gain = min(.82/max(map(abs,data)),10**(target/20)/rms)
        buf = array.array('f',(x*gain for x in data))
        if sys.byteorder != 'little': buf.byteswap()
        subprocess.run([ff,'-v','error','-y','-f','f32le','-ar',str(RATE),'-ac','1','-i','pipe:0',
            '-c:a','libvorbis','-q:a','6','-map_metadata','-1',dest/(key+'.ogg')],input=buf.tobytes(),check=True)
    for key,name,start,duration,hz in [
        ('storm1','721072',.43,14,34),
        ('storm2','536902',6.60,14.5,32),
        ('storm3','536900',1.67,11.1,34),
        ('tube1','574100',1.78,1.03,90),
        ('tube2','574100',3.03,1.49,90),
        ('tube3','145118',1.29,1.14,90),
        ('tick1','574100',2.52,.38,95),
        ('tick2','145118',1.835,.51,95)
    ]:
        data=decode(folder,ff,name,start,duration,hz)
        storm=key.startswith('storm')
        peak=max(map(abs,data))
        j=next(i for i,v in enumerate(data) if abs(v)>peak*(.118 if storm else .09))
        del data[:max(0,j-600)]
        release=round((1.55 if storm else .085)*RATE)
        drive=1.4 if storm else 2.45
        pcm=array.array('h',(round(28400*math.tanh(x/peak*drive)/math.tanh(drive)
            *min(1,i/245,(len(data)-i-1)/release)) for i,x in enumerate(data)))
        if sys.byteorder != 'little': pcm.byteswap()
        with wave.open(str(dest/('field_'+key+'.wav')),'wb') as fh:
            fh.setparams((1,2,RATE,0,'NONE','not compressed'))
            fh.writeframes(pcm.tobytes())

if __name__=='__main__':
    render(Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3])
