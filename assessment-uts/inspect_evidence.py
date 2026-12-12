import json,pathlib,re,sys
sys.stdout.reconfigure(encoding='utf-8')
B=pathlib.Path(__file__).parent
d=json.loads((B/'sources.json').read_text(encoding='utf-8'))
nims=list(dict.fromkeys(r['nim'] for r in d if r.get('gate')=='review'))
start=int(sys.argv[1]); count=int(sys.argv[2])
for nim in nims[start:start+count]:
 print('\nSTUDENT',nim)
 for r in d:
  if r['nim']!=nim:continue
  if r['kind']=='makalah':
   s=re.sub(r'^---[\s\S]*?---','',r['content'],count=1); print('MAKALAH',re.sub(r'\s+',' ',s)[:350]);continue
  if r['gate']!='review':print(r['kind'],r['gate']);continue
  s=r['content'];t=r['transcript']
  print('\nSESSION',r['kind'],'LEN',len(t))
  # Excerpts retain speaker IDs; they guide targeted full-source inspection.
  if len(t)<3200:print(t)
  else:
   chunks=re.split(r'(?=^(?:#{1,4}\s+|\*\*)(?:U\d|SIM-\d|Mahasiswa|AI\d))',t,flags=re.M)
   if len(chunks)>8:
    for c in chunks:
     if re.match(r'^(?:#{1,4}\s+|\*\*)(?:U\d|SIM-\d|Mahasiswa)',c):print(c[:230].replace('\n',' '))
    print('END-C',t[-700:])
   else:print(t[:900]+'\n[...]\n'+t[len(t)//2:len(t)//2+700]+'\n[...]\n'+t[-1100:])
  for pattern in [r'^##? .*?(?:Tujuan komunikasi|Kasus dan tujuan tindakan).*$',r'^##? .*?(?:Refleksi dan lesson learned mahasiswa|Refleksi mahasiswa|Pembelajaran|Uji ulang dan pembelajaran).*$',r'^##? .*?(?:batas bukti|Batasan|Keterbatasan).*$']:
   m=re.search(pattern,s,re.M|re.I)
   if m:print('CONTEXT',s[m.start():m.start()+650])
