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

# Efeitos adicionais originais, provisórios. Ruído filtrado e envelopes curtos.
def burst(t, frequency, decay, noise=.15):
    return (random.uniform(-1,1)*noise+math.sin(2*math.pi*frequency*t)*.12)*math.exp(-t*decay)*min(1,t*700)
save('collect.wav',.22,lambda t:burst(t,330,22,.07))
save('repair.wav',.42,lambda t:burst(t% .14,125,32,.22)*(.8 if t>.28 else 1))
save('swing.wav',.24,lambda t:random.uniform(-1,1)*.12*math.sin(math.pi*t/.24)**2)
save('impact.wav',.18,lambda t:burst(t,75,28,.28))
save('hurt.wav',.30,lambda t:burst(t,58,16,.12))
save('ui.wav',.08,lambda t:burst(t,440,60,.02))
save('shelter.wav',8,lambda t:(math.sin(2*math.pi*55*t)*.016+math.sin(2*math.pi*82.5*t)*.008)*min(1,t*4,(8-t)*4))
save('night.wav',8,lambda t:(math.sin(2*math.pi*42*t)*.025+math.sin(2*math.pi*63*t)*.012)*(0.6+0.4*math.sin(math.pi*t/8)**2)*min(1,t*4,(8-t)*4))

# Ruído de fim de disco e pequenos gestos domésticos, não uma gravação musical.
save('record_noise.wav',8,lambda t: (random.uniform(-1,1)*.025 + burst(t%1.6,180,100,.08)*.15)*min(1,t*8,(8-t)*8))
save('domestic.wav',8,lambda t: burst(t%4,160,45,.05)*.25*min(1,(8-t)*8))
save('knock.wav',.9,lambda t: burst(t% .3,85,45,.08)*.7)
