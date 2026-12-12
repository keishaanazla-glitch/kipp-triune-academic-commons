import pathlib,json,re,hashlib,sys
from lxml import html
B=pathlib.Path(__file__).parent;sys.stdout.reconfigure(encoding='utf-8');targets=json.loads((B/'targets.json').read_text(encoding='utf-8'));jobs=json.loads((B/'file-jobs.json').read_text(encoding='utf-8'));files={x['value']['sha']:x['value']for x in json.loads((B/'files.json').read_text(encoding='utf-8'))if x['status']=='fulfilled'and not x['value']['error']}
def clean(t):
 if '<html'in t.lower():
  s=html.fromstring(t);m=s.xpath('//main');m=m[0]if m else s
  for x in m.xpath('.//script|.//style'):x.drop_tree()
  return m.text_content()
 return t
allrows=[]
for i,r in enumerate(targets):
 cand=[]
 for j in jobs:
  if j['nim']!=r['nim']or j['sha']not in files:continue
  txt=clean(files[j['sha']]['content']);cand.append({**j,'text':txt,'length':len(txt),'own_nim':r['nim']in txt,'old_sha_match':hashlib.sha256(files[j['sha']]['content'].encode()).hexdigest()==r['old'].get('sha256')})
 # Prefer explicit UTS-1 source on main, retain all alternative sources in candidate archive.
 primary=[c for c in cand if c['branch']=='main'and c['path'].endswith(('.qmd','.md','.txt'))and re.search('hasil.?1|uts.?1|sesi.?1',c['path'],re.I)]
 primary.sort(key=lambda c:(r['nim']not in c['path'],len(c['path'])))
 allrows.append({**r,'primary':primary[0]if primary else None,'candidates':cand})
(B/'candidate-texts.json').write_text(json.dumps(allrows,ensure_ascii=False),encoding='utf-8')
start=int(sys.argv[1])if len(sys.argv)>1 else 0
count=int(sys.argv[2])if len(sys.argv)>2 else 28
mode=sys.argv[3]if len(sys.argv)>3 else'overview'
for i,r in enumerate(allrows[start:start+count],start):
 p=r['primary'];print('\nSTUDENT',i,r['nim'],r['nama'])
 if not p:print('NO PRIMARY');continue
 print('PATH',p['path'],'LEN',p['length'],'NIM',p['own_nim'],'UNCHANGED',p['old_sha_match'])
 if mode=='overview':print(re.sub(r'\s+',' ',p['text'])[:600]);continue
 if mode=='full':print(p['text']);continue
 t=p['text'];print(t[:1600])
 # Show all student speech plus neighbouring context, and all final reflection text.
 chunks=re.split(r'(?=^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}(?:U\d|AI\d|SIM-\d))',t,flags=re.M)
 us=[x for x in chunks if re.match(r'^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}U\d',x)]
 if us:
  for x in us:print(re.sub(r'\s+',' ',x)[:650])
 else:print(t[1600:12500])
 print('FINAL',t[-2600:])

