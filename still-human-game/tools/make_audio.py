"""Gera sons originais discretos. Só edição; nenhuma dependência externa."""
from pathlib import Path
import math, random, struct, wave
ROOT=Path(__file__).resolve().parents[1]/'assets/audio'
ROOT.mkdir(exist_ok=True)
RATE=22050
random.seed(73)
def save(name,seconds,sample):
    with wave.open(str(ROOT/name),'wb') as f:
        f.setparams((1,2,RATE,0,'NONE','not compressed'))
        f.writeframes(b''.join(struct.pack('<h',int(max(-1,min(1,sample(i/RATE)))*32767)) for i in range(int(seconds*RATE))))
save('footstep.wav',.14,lambda t:(random.uniform(-1,1)*.22+math.sin(t*2*math.pi*90)*.12)*math.exp(-t*34)*min(1,t*600))
save('door.wav',.55,lambda t:(math.sin(2*math.pi*(160*t+28*t*t))*0.12+random.uniform(-1,1)*.035)*math.sin(math.pi*t/.55)**2)
# Sopro filtrado sem notas musicais; silêncio nas extremidades evita estalo no loop.
wind=0.0
def air(t):
    global wind
    wind=wind*.985+random.uniform(-1,1)*.015
    return wind*.6*(.6+.4*math.sin(math.pi*t/8)**2)*min(1,t*4,(8-t)*4)
save('wind.wav',8,air)
