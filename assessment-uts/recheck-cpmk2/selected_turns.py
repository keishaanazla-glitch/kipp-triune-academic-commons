import json,pathlib,re,sys
sys.stdout.reconfigure(encoding='utf-8')
rows=json.loads(pathlib.Path(__file__).with_name('candidate-texts.json').read_text(encoding='utf-8'))
for arg in sys.argv[1:]:
 i,ids=arg.split(':');r=rows[int(i)];t=r['primary']['text'];print('\nSTUDENT',r['nim'])
 chunks=re.split(r'(?=^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}(?:U\d|AI\d))',t,flags=re.M)
 for ident in ids.split(','):
  found=[x for x in chunks if re.match(r'^(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}'+ident+r'\b',x)]
  for x in found:print(x.split('# D)')[0])
