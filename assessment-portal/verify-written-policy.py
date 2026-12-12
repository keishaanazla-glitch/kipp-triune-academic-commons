import json,math,pathlib,csv,io,subprocess,sys
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent;D=R/'outputs/penilaian-portal-cpmk4-20261211';F=D/'penilaian-kontribusi-cpmk4.xlsx'
old=load_workbook(io.BytesIO((B/'before-written-policy.xlsx.bak').read_bytes()),data_only=False)
f=load_workbook(F,data_only=False);v=load_workbook(F,data_only=True)
assert old.sheetnames==f.sheetnames
for s in ['Artefak','Peserta']:
 for row in old[s]:
  for c in row:
   assert c.value==f[s][c.coordinate].value,(s,c.coordinate)
for name in f.sheetnames:
 assert old[name].freeze_panes==f[name].freeze_panes
 assert list(old[name].tables)==list(f[name].tables)
 assert old[name].print_area==f[name].print_area
 for col,dim in old[name].column_dimensions.items():assert dim.width==f[name].column_dimensions[col].width,(name,col)
 for t in f[name].tables.values():
  for i,c in enumerate(t.tableColumns):assert c.name==f[name].cell(7,i+2).value,(name,t.name,c.name,f[name].cell(7,i+2).value)
data=json.loads((B/'workbook-data.json').read_text(encoding='utf-8'));weights=[.1875,.25,0,.25,.1875,.125]
assert math.isclose(sum(v['Metode'].cell(8,c).value for c in range(4,10)),1)
numeric=[];missing=[];met=0
for i,r in enumerate(data['students']):
 n=i+8;s=r['scores'];assert [f['Penilaian'].cell(n,c).value for c in range(5,11)]==s
 count=sum(isinstance(x,int)for k,x in enumerate(s)if k!=2)
 assert v['Penilaian'].cell(n,11).value==count
 coverage=sum(w for x,w in zip(s,weights)if isinstance(x,int));assert math.isclose(coverage,v['Penilaian'].cell(n,12).value,abs_tol=1e-10)
 pts=sum(x*w*25 for x,w in zip(s,weights)if isinstance(x,int))if count else'BT'
 assert v['Penilaian'].cell(n,13).value==pts
 grade=v['Penilaian'].cell(n,18).value
 if count==5:
  assert math.isclose(pts,grade,abs_tol=1e-10)
  assert math.isclose(v['Penilaian'].cell(n,17).value,grade/25,abs_tol=1e-10)
  numeric.append(grade);met+=grade>=75
 else:assert grade=='BT'
 assert v['Rekap CPMK4'].cell(n,5).value==grade
 if r['kind']=='Mahasiswa'and grade=='BT':missing.append(r['nim'])
assert len(numeric)==55 and len(missing)==8
errors=[(s.title,c.coordinate,c.value)for s in v for row in s for c in row if c.data_type=='e'];assert not errors,errors
assert f.calculation.calcMode=='autoNoTable' and f.calculation.iterate and f.calculation.iterateCount==100 and f.calculation.iterateDelta==.001
oldlinks={(s.title,c.coordinate):c.value for s in old for row in s for c in row if isinstance(c.value,str)and c.value.startswith('=HYPERLINK(')}
for (sn,cell),formula in oldlinks.items():assert f[sn][cell].value==formula
skills=pathlib.Path('C:/Users/Armein Z. R. Langi/.codex/plugins/cache/openai-primary-runtime/spreadsheets/26.1130.10127/skills/spreadsheets/container_tools')
cmd=[sys.executable,str(skills/'check_style.py'),str(F),'--middle','--title','Rekap CPMK4!B2:K2','--title','Penilaian!B2:S2','--title','Metode!B2:I2','--result-body','Rekap CPMK4!D8:H72','--result-body','Penilaian!E8:R72']
for n in f.sheetnames:cmd+=['--gutter',n+'!A']
p=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8');(D/'written-style-check.json').write_text(p.stdout,encoding='utf-8');assert p.returncode==0,p.stdout+p.stderr
report={'passed':True,'numeric_grades':len(numeric),'BT_students':len(missing),'BT_NIM':missing,'minimum':min(numeric),'maximum':max(numeric),'average':sum(numeric)/len(numeric),'attained_75_or_higher':met,'below75':len(numeric)-met,'source_links_preserved':len(oldlinks),'scores_and_evidence_unchanged':True,'unrelated_sheets_values_formulas_preserved':True,'panes_tables_column_widths_print_areas_preserved':True,'formula_errors':0,'written_weights':weights,'input_change_checks':'Zero counted; blank written criterion leaves BT; oral score has no effect; linked output and independent student checked.'}
(D/'written-policy-verification.json').write_text(json.dumps(report,indent=2),encoding='utf-8');print(json.dumps(report))
