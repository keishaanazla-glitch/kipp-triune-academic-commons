import json,pathlib,math,csv,collections,sys,subprocess
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent;D=R/'outputs/rekap-nilai-kipp-20261211';F=D/'rekap-nilai-akhir-kipp.xlsx';data=json.loads((B/'final-data.json').read_text(encoding='utf-8'))
f=load_workbook(F,data_only=False);v=load_workbook(F,data_only=True)
assert f.sheetnames==['Sheet-1','Sheet-2','Sheet-3','Sheet-4']
csvrows=list(csv.DictReader((R/'peserta.csv').open(encoding='utf-8-sig',newline='')))
near=lambda a,b: isinstance(a,(int,float))and math.isclose(a,b,rel_tol=1e-10,abs_tol=1e-9)
def same(a,b):
 if isinstance(b,(int,float)):assert near(a,b),(a,b)
 else:assert a==('BT'if b is None else b),(a,b)
weeks=['A01','A02','A03','A04','A05','A06','A07','A09','A10','A11','A12','A13','A14','A15'];letters=collections.Counter();numeric=[0]*4
for i,(d,e,c)in enumerate(zip(data['records'],data['expected'],csvrows)):
 r=i+8;assert v['Sheet-1'].cell(r,3).value==c['NIM'];assert v['Sheet-1'].cell(r,3).data_type=='s';assert v['Sheet-1'].cell(r,4).value==c['Nama'];assert v['Sheet-1'].cell(r,2).value==i+1
 for k,a in enumerate(weeks):same(v['Sheet-2'].cell(r,5+k).value,d['weekly']['scores'][a])
 assert v['Sheet-2'].cell(r,23).value==v['Sheet-2'].cell(r,24).value
 for k,u in enumerate(d['uts']['sesi']):
  rr=88+i*5+k
  for j,score in enumerate(u['scores']):same(v['Sheet-3'].cell(rr,5+j).value,score)
  same(v['Sheet-3'].cell(rr,12).value,u['skor_4']);same(v['Sheet-3'].cell(rr,13).value,u['nilai_100'])
 same(v['Sheet-3'].cell(r,10).value,d['uts']['cpmk2']['skor_4']);same(v['Sheet-3'].cell(r,12).value,d['uts']['cpmk4']['skor_4'])
 for j,sc in enumerate(d['project_scores']):same(v['Sheet-4'].cell(r,8+j).value,sc)
 same(v['Sheet-4'].cell(r,14).value,d['project_score'])
 same(v['Sheet-4'].cell(r,4).value,d['taida']['paper_skor_4']);same(v['Sheet-4'].cell(r,5).value,d['taida']['slide_skor_4']);same(v['Sheet-4'].cell(r,7).value,d['taida']['CPMK4_TAIDA_skor_4'])
 for k in range(4):
  same(v['Sheet-1'].cell(r,6+k).value,e['cpmk'][k]);assert f['Sheet-1'].cell(r,6+k).data_type=='f'
  numeric[k]+=isinstance(v['Sheet-1'].cell(r,6+k).value,(int,float))
 same(v['Sheet-1'].cell(r,10).value,e['available']);same(v['Sheet-1'].cell(r,11).value,e['average']);same(v['Sheet-1'].cell(r,12).value,e['final'])
 label=e['letter']if d['kind']=='Mahasiswa'else'—';assert v['Sheet-1'].cell(r,13).value==label;letters[label]+=1
 for col in [10,11,12,13]:assert f['Sheet-1'].cell(r,col).data_type=='f'
assert numeric==[58,35,57,60];assert sum(letters[k]for k in ['A','AB','B','BC','C','D','E'])==33;assert letters['BT']==30 and letters['—']==2
for k,label in enumerate(['A','AB','B','BC','C','D','E']):assert v['Sheet-1'].cell(78+k,11).value==letters[label]
assert near(v['Sheet-1']['F83'].value,1);assert near(sum(v['Sheet-4'].cell(77,c).value for c in range(8,13)),1)
links=json.loads((D/'fixed-links.json').read_text(encoding='utf-8'))
for a in links:
 c=f[a['sheet']][a['cell']];assert c.hyperlink and c.hyperlink.target==a['url'];assert c.value==a['label']
for s in f:
 assert s.freeze_panes==('E8'if s.title=='Sheet-1'else'D8')
 for t in s.tables.values():
  from openpyxl.utils.cell import range_boundaries
  a,b,c,d=range_boundaries(t.ref)
  for j,column in enumerate(t.tableColumns):assert column.name==s.cell(b,a+j).value
errors=[(s.title,c.coordinate,c.value)for s in v for row in s for c in row if c.data_type=='e'];assert not errors,errors
assert f.calculation.calcMode=='autoNoTable'and f.calculation.iterate and f.calculation.iterateCount==100 and f.calculation.iterateDelta==.001
tools=pathlib.Path('C:/Users/Armein Z. R. Langi/.codex/plugins/cache/openai-primary-runtime/spreadsheets/26.1130.10127/skills/spreadsheets/container_tools')
cmd=[sys.executable,str(tools/'check_style.py'),str(F),'--middle','--print-output','Sheet-1','--print-input','Sheet-2','--print-input','Sheet-3','--print-input','Sheet-4']
for name,end in [('Sheet-1','O'),('Sheet-2','Z'),('Sheet-3','P'),('Sheet-4','S')]:cmd+=['--title',f'{name}!B2:{end}2','--gutter',f'{name}!A']
for name,end in [('Sheet-1','O'),('Sheet-2','Z'),('Sheet-3','O'),('Sheet-4','S')]:cmd+=['--neutral-header',f'{name}!B7:{end}7']
cmd+=['--result-body','Sheet-1!F8:M72','--result-body','Sheet-3!D8:M72','--result-body','Sheet-4!D8:Q72']
p=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8');(D/'style-verification.json').write_text(p.stdout,encoding='utf-8');assert p.returncode==0,p.stdout+p.stderr
report={'passed':True,'sheets':f.sheetnames,'CSV_rows_preserved':65,'numeric_CPMK':numeric,'final_grades':33,'BT_students':30,'nonstudents':2,'letter_counts':dict(letters),'native_links':len(links),'formula_errors':0,'raw_UTS_TAIDA_project_weekly_reconciled':True,'four_CPMK_required_for_final':True,'weights':data['policy'],'boundary_tests':'14 exact/adjacent thresholds checked in authoring engine','driver_tests':'Missing UTS dimension propagated to CPMK2 and final BT; UTS/UAS weight change propagated; all inputs restored.'}
(D/'verification.json').write_text(json.dumps(report,indent=2),encoding='utf-8');print(json.dumps(report))
