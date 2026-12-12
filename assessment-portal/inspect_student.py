import json,pathlib,re,sys
sys.stdout.reconfigure(encoding='utf-8');B=pathlib.Path(__file__).parent
S=json.loads((B/'student-evidence.json').read_text(encoding='utf-8'));P=json.loads((B/'central-evidence.json').read_text(encoding='utf-8'))
for r in S[int(sys.argv[1]):int(sys.argv[1])+int(sys.argv[2])]:
 print('\nSTUDENT',r['nim'],r['nama'],r['login'])
 for f in r['documents']:
  if not re.search('01-penugasan|02-review|04-refleksi',f['path']):continue
  t=f['content']
  if len(t)<1000 and '[Isi]'in t:continue
  if '<html'in t:
   from bs4 import BeautifulSoup
   soup=BeautifulSoup(t,'html.parser');main=soup.find('main')or soup;t=main.get_text(' ',strip=True)
  print('DOC',f['path'],re.sub(r'\s+',' ',t)[:800])
 relevant=[p for p in P if p['number']in r['authored_prs']or p['number']in r['commented_prs']]
 for p in relevant:
  own=p['author'].lower()==r['login'];print('PR',p['number'],'OWN'if own else'COMMENT',p['title'])
  if own:print('BODY',re.sub(r'\s+',' ',p['body'])[:1100]);print('FILES',', '.join(f['filename']for f in p['files']if f['filename'].endswith(('.qmd','.md'))))
  for c in p['comments']:
   if (c.get('user')or{}).get('login','').lower()==r['login']or own:
    print('COMMENT',c.get('url'),(c.get('user')or{}).get('login'),re.sub(r'\s+',' ',c.get('body')or'')[:950])
