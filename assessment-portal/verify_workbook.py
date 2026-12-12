import json,csv,pathlib,math,subprocess,sys
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent;D=R/'outputs/penilaian-portal-cpmk4-20261211';F=D/'penilaian-kontribusi-cpmk4.xlsx'
j=json.loads((B/'workbook-data.json').read_text(encoding='utf-8')); v=load_workbook(F,data_only=True); f=load_workbook(F,data_only=False)
errors=[(s.title,c.coordinate,c.value)for s in v for row in s for c in row if c.data_type=='e'];assert not errors,errors
raw=list(csv.reader((R/'peserta.csv').open(encoding='utf-8-sig',newline='')))
saved=[[v['Peserta'].cell(i+7,k+2).value or '' for k in range(14)]for i in range(66)]
assert raw==saved,'CSV source values differ'
ids=[x[0]for x in j['sources']];assert len(ids)==len(set(ids)),'Duplicate source IDs'
for i,r in enumerate(j['students']):
 n=i+8;s=r['scores'];ns=[x for x in s if isinstance(x,int)];w=[.15,.2,.2,.2,.15,.1]
 assert [v['Penilaian'].cell(n,k).value for k in range(5,11)]==s
 assert v['Penilaian'].cell(n,11).value==len(ns)
 cover=sum(t for x,t in zip(s,w)if isinstance(x,int));assert math.isclose(v['Penilaian'].cell(n,12).value,cover,abs_tol=1e-10)
 pts=sum(x*t*25 for x,t in zip(s,w)if isinstance(x,int))if ns else'BT'
 assert v['Penilaian'].cell(n,13).value==pts,(r['nim'],pts)
 assert v['Penilaian'].cell(n,18).value=='BT'
 assert v['Rekap CPMK4'].cell(n,5).value=='BT'
 assert all(z in ids for z in r['source_ids'])
assert [v['Rekap CPMK4'].cell(i,3).value for i in range(76,81)]==[63,59,4,0,2]
assert f.calculation.calcMode=='autoNoTable' and f.calculation.iterate and f.calculation.iterateCount==100 and f.calculation.iterateDelta==.001
links=sum(isinstance(c.value,str)and c.value.startswith('=HYPERLINK(')for s in f for row in s for c in row)
assert links>300
skills=pathlib.Path('C:/Users/Armein Z. R. Langi/.codex/plugins/cache/openai-primary-runtime/spreadsheets/26.1130.10127/skills/spreadsheets/container_tools')
args=[sys.executable,str(skills/'check_style.py'),str(F),'--middle']
ends={'Rekap CPMK4':'K','Penilaian':'S','Bukti':'H','Artefak':'I','Metode':'I','Sumber':'H','Peserta':'O'}
for name,end in ends.items():args+=['--title',f'{name}!B2:{end}2','--gutter',f'{name}!A']
for n,end in ends.items():
 if n!='Metode':args+=['--neutral-header',f'{n}!B7:{end}7']
args+=['--neutral-header','Metode!D7:I7','--result-body','Rekap CPMK4!D8:H72','--result-body','Penilaian!E8:R72']
p=subprocess.run(args,capture_output=True,text=True,encoding='utf-8');(D/'style-check.json').write_text(p.stdout,encoding='utf-8');assert p.returncode==0,(p.stdout,p.stderr)
report={'passed':True,'rows':65,'students':63,'partial_scores':59,'students_without_individual_evidence':4,'nonstudents':2,'criterion_rows':390,'artifacts':48,'source_entries':len(ids),'hyperlinks':links,'formula_errors':len(errors),'csv_preserved':True,'editable_driver_test':'Passed in builder: oral3 yields70, audience0 yields58.75, restoring BT restores missing full grade; neighbor unchanged.'}
(D/'verification.json').write_text(json.dumps(report,indent=2),encoding='utf-8');print(json.dumps(report))
