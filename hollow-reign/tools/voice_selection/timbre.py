import sys, subprocess, numpy as np, librosa, itertools, json
R="/home/user/auto/hollow-reign/marketing/audition/"
F={"D(m)":"designed_round2_knight_m/knight_m_d_raw.mp3","E(m)":"designed_round2_knight_m/knight_m_e_raw.mp3","F(m)":"designed_round2_knight_m/knight_m_f_raw.mp3",
   "A(m)":"designed_round1/knight_m_a_raw.mp3","B(m)":"designed_round1/knight_m_b_raw.mp3","C(m)":"designed_round1/knight_m_c_raw.mp3",
   "D(f)":"designed_round2_knight_f/knight_f_d_raw.mp3","E(f)":"designed_round2_knight_f/knight_f_e_raw.mp3","F(f)":"designed_round2_knight_f/knight_f_f_raw.mp3"}
feat={}
for k,f in F.items():
    x=np.frombuffer(subprocess.run(["ffmpeg","-v","error","-i",R+f,"-ac","1","-ar","16000","-f","f32le","-"],capture_output=True).stdout,dtype=np.float32).copy()
    m=librosa.feature.mfcc(y=x,sr=16000,n_mfcc=20,n_fft=512,hop_length=160)
    e=librosa.feature.rms(y=x,frame_length=512,hop_length=160)[0]
    keep=e>np.percentile(e,40)
    mm=m[1:,keep]
    c=librosa.feature.spectral_centroid(y=x,sr=16000,n_fft=512,hop_length=160)[0][keep]
    feat[k]=(mm.mean(1),mm.std(1),float(np.median(c)))
# standardise each coefficient across speakers so no single coefficient dominates
M=np.array([v[0] for v in feat.values()]); mu=M.mean(0); sd=M.std(0)+1e-9
z={k:(v[0]-mu)/sd for k,v in feat.items()}
print("spectral centroid Hz:", {k:round(v[2]) for k,v in feat.items()})
for a,b in [("D(m)","E(m)"),("D(m)","F(m)"),("D(m)","A(m)"),("D(m)","B(m)"),("D(m)","C(m)"),("E(m)","F(m)"),("D(f)","E(f)"),("D(f)","F(f)"),("E(f)","F(f)")]:
    print(a,b,"timbre distance %.2f"%np.linalg.norm(z[a]-z[b]))
