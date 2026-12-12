import json,re,pathlib,sys
sys.stdout.reconfigure(encoding='utf-8');B=pathlib.Path(__file__).parent
d=json.loads((B/'sources.json').read_text(encoding='utf-8'))
nims=list(dict.fromkeys(r['nim']for r in d if r.get('gate')=='review'))
for nim in nims[int(sys.argv[1]):int(sys.argv[1])+int(sys.argv[2])]:
 print('\nSTUDENT',nim)
 for r in d:
  if r['nim']!=nim or r.get('gate')!='review':continue
  t=r['transcript'];s=r['content'];print('\nSESSION',r['kind'])
  chunks=re.split(r'(?=^(?:#{1,4}\s+|\*\*)(?:U\d|SIM-\d|Mahasiswa|AI\d))',t,flags=re.M)
  us=[c for c in chunks if re.match(r'^(?:#{1,4}\s+|\*\*)(?:U\d|SIM-\d|Mahasiswa)',c)]
  if len(us)>3:
   for c in us[:30]:print(re.sub(r'\s+',' ',c)[:145])
  else:print(re.sub(r'\s+',' ',t)[:650]); print('MID',re.sub(r'\s+',' ',t[len(t)//2:])[:450])
  print('END',re.sub(r'\s+',' ',t[-850:]))
  bad=list(re.finditer(r'(?:jamin|100%|0 detik|nol kesalahan|tidak.*(?:uji ulang|transkrip)|belum.*(?:uji ulang|transkrip)|parsial|rekonstruksi)',s,re.I))
  print('FLAGS','; '.join(re.sub(r'\s+',' ',s[max(0,m.start()-40):m.end()+100]) for m in bad[:4]))
