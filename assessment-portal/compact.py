import json,pathlib,re,sys
B=pathlib.Path(__file__).parent
sys.stdout.reconfigure(encoding='utf-8')
S=json.loads((B/'student-evidence.json').read_text(encoding='utf-8'));P=json.loads((B/'central-evidence.json').read_text(encoding='utf-8'))
def clip(t,n):return re.sub(r'\s+',' ',t or '')[:n]
for i in range(int(sys.argv[1]),min(len(S),int(sys.argv[1])+int(sys.argv[2]))):
 r=S[i];print('\n',i,r['nim'],r['nama'],'OWN',r['authored_prs'],'REVIEW',r['commented_prs'])
 for d in r['documents']:
  if not re.search('01-penugasan|02-review|04-refleksi',d['path']) or d['path'].endswith('.html'):continue
  if '[Isi].' not in d['content'] and '## [Nama' not in d['content']: print('DOC',d['path'],clip(d['content'],900))
 for p in P:
  own=p['number']in r['authored_prs'];cs=[c for c in p['comments'] if (c.get('user')or{}).get('login','').lower()==r['login']]
  if own:
   print('PR',p['number'],clip(p['body'],600))
   print('PATCH',clip(' '.join(f.get('patch','') for f in p['files'] if f['filename'].endswith(('.qmd','.md'))),700))
  if cs:print('COMMENTS',p['number'], ' | '.join(clip(c['body'],750) for c in cs[:2]))


