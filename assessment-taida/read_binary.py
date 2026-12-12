import json, pathlib, urllib.request, concurrent.futures, zipfile, io, xml.etree.ElementTree as ET
from pypdf import PdfReader
base=pathlib.Path(__file__).parent
jobs=json.loads((base/'binary-jobs.json').read_text())
prior=json.loads((base/'binary-text.json').read_text(encoding='utf-8')) if (base/'binary-text.json').exists() else []
cached={(r['nim'],r['kind']):r for r in prior if r.get('content')}
def run(j):
    if (j['nim'],j['kind']) in cached: return cached[(j['nim'],j['kind'])]
    try:
        raw=j['url'].replace('https://github.com/','https://raw.githubusercontent.com/').replace('/blob/','/',1)
        data=urllib.request.urlopen(raw,timeout=40).read()
        out=base/'binary';out.mkdir(exist_ok=True)
        suffix='.pdf' if data.startswith(b'%PDF') else pathlib.Path(j['url']).suffix
        path=out/(j['nim']+'-'+j['kind']+suffix);path.write_bytes(data)
        pages=[]
        if suffix=='.pdf': pages=[p.extract_text() or '' for p in PdfReader(io.BytesIO(data)).pages]
        else:
            z=zipfile.ZipFile(io.BytesIO(data))
            names=['word/document.xml'] if suffix=='.docx' else sorted([n for n in z.namelist() if n.startswith('ppt/slides/slide') and n.endswith('.xml')],key=lambda n:int(n.split('slide')[-1].split('.')[0]))
            for name in names:
                root=ET.fromstring(z.read(name));pages.append('\n'.join(e.text for e in root.iter() if e.tag.endswith('}t') and e.text))
        return {**j,'local':str(path),'pages':pages,'content':'\n\n'.join('PAGE '+str(i+1)+'\n'+p for i,p in enumerate(pages))}
    except Exception as e:return {**j,'error':str(e)}
with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex: results=list(ex.map(run,jobs))
(base/'binary-text.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps([{k:v for k,v in r.items() if k not in ['pages','content']}|{'characters':len(r.get('content',''))} for r in results],ensure_ascii=False))
