import json,pathlib
from openpyxl import load_workbook
R=pathlib.Path(__file__).resolve().parent.parent;B=R/'assessment-uts/recheck-cpmk2';B.mkdir(exist_ok=True)
d=json.loads((R/'assessment-portal/final-data.json').read_text(encoding='utf-8'));m=json.loads((R/'assessment-portal/repo-metadata-resolved.json').read_text(encoding='utf-8'));meta={r['nim']:r['data']for r in m}
w=load_workbook(R/'outputs/rekap-nilai-kipp-20261211/rekap-nilai-akhir-kipp.xlsx',data_only=True);rows=[]
for i,r in enumerate(d['records']):
 if r['kind']!='Mahasiswa'or w['Sheet-1'].cell(i+8,7).value!='BT':continue
 rows.append({'index':i,'nim':r['nim'],'nama':r['nama'],'csv_repo':r['repo'],'resolved_repo':meta[r['nim']]['full_name'],'branch':meta[r['nim']]['default_branch'],'old':r['uts']['sesi'][0]})
assert len(rows)==28
(B/'targets.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8');print([(r['nim'],r['resolved_repo'])for r in rows])
