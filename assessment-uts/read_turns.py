import json,re,sys,pathlib
sys.stdout.reconfigure(encoding='utf-8');B=pathlib.Path(__file__).parent
D=json.loads((B/'sources.json').read_text(encoding='utf-8'))
nims=list(dict.fromkeys(r['nim']for r in D if r.get('gate')=='review'))
for nim in nims[int(sys.argv[1]):int(sys.argv[1])+int(sys.argv[2])]:
 print('\nSTUDENT',nim)
 for r in D:
  if r['nim']!=nim or r.get('gate')!='review' or (len(sys.argv)>3 and r['kind']!=sys.argv[3]):continue
  t=r['transcript'];print('\nSESSION',r['kind'])
  # Speaker headings only; exclude simulator answers and report self-ratings.
  chunks=re.split(r'(?=^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}(?:U\d|AI\d|SIM-\d))',t,flags=re.M)
  us=[c for c in chunks if re.match(r'^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}U\d',c)]
  if us:
   for c in us:
    c=re.sub(r'\s+',' ',c)
    print(c[:360]+(' … '+c[-200:] if len(c)>560 else c[360:]))
  else:print(re.sub(r'\s+',' ',t)[:2200])
