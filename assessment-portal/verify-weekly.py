import json,io,pathlib,math,sys,subprocess
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent;D=R/'outputs/penilaian-portal-cpmk4-20261211';F=D/'penilaian-kontribusi-cpmk4.xlsx'
old=load_workbook(io.BytesIO((B/'before-weekly-cpmk.xlsx.bak').read_bytes()),data_only=False);oldv=load_workbook(io.BytesIO((B/'before-weekly-cpmk.xlsx.bak').read_bytes()),data_only=True)
f=load_workbook(F,data_only=False);v=load_workbook(F,data_only=True);data=json.loads((B/'weekly-data.json').read_text(encoding='utf-8'))
assert f.sheetnames[:len(old.sheetnames)]==old.sheetnames
for sn in old.sheetnames:
 for row in old[sn]:
  for c in row:assert c.value==f[sn][c.coordinate].value,(sn,c.coordinate,c.value,f[sn][c.coordinate].value)
 assert old[sn].freeze_panes==f[sn].freeze_panes
 assert old[sn].print_area==f[sn].print_area
 assert str(old[sn].data_validations)==str(f[sn].data_validations)
 assert list(old[sn].tables)==list(f[sn].tables)
 for c,d in old[sn].column_dimensions.items():assert d.width==f[sn].column_dimensions[c].width
 for row in oldv[sn]:
  for c in row:
   a,b=c.value,v[sn][c.coordinate].value
   if isinstance(a,(int,float))and isinstance(b,(int,float)):assert math.isclose(a,b,abs_tol=1e-9),(sn,c.coordinate)
   else:assert a==b,(sn,c.coordinate,a,b)
weeks=['A01','A02','A03','A04','A05','A06','A07','A09','A10','A11','A12','A13','A14','A15']
groups=[['A02','A03','A04'],['A04','A05','A06','A07','A09','A10','A11','A12','A13']];stats=[[],[]];missing=[[],[]];coverage=[[],[]]
for i,r in enumerate(data['ordered']):
 n=i+8;assert v['Skor Mingguan'].cell(n,2).value==r['nim'];assert v['Skor Mingguan'].cell(n,3).value==r['name']
 for k,w in enumerate(weeks):assert v['Skor Mingguan'].cell(n,5+k).value==r['scores'][w]
 assert v['Skor Mingguan'].cell(n,19).value==v['Skor Mingguan'].cell(n,20).value
 for j,g in enumerate(groups):
  expected=[r['scores'][w]for w in g if isinstance(r['scores'][w],int)];count=len(expected);start=5 if j==0 else 11
  assert v['Rekap CPMK1-3'].cell(n,start).value==count
  assert v['Rekap CPMK1-3'].cell(n,start+1).value==len(g)
  assert math.isclose(v['Rekap CPMK1-3'].cell(n,start+2).value,count/len(g),abs_tol=1e-9)
  score=v['Rekap CPMK1-3'].cell(n,start+3).value;grade=v['Rekap CPMK1-3'].cell(n,start+4).value
  if count and r['kind']=='Mahasiswa':
   assert math.isclose(score,sum(expected)/count,abs_tol=1e-9)
   assert math.isclose(grade,score*25,abs_tol=1e-9)
   stats[j].append(grade);coverage[j].append(count)
  else:
   assert score=='BT'and grade=='BT'
   if r['kind']=='Mahasiswa':missing[j].append(r['nim'])
assert [len(x)for x in stats]==[58,57];assert [len(x)for x in missing]==[5,6]
errors=[(s.title,c.coordinate,c.value)for s in v for row in s for c in row if c.data_type=='e'];assert not errors,errors
assert f.calculation.calcMode=='autoNoTable'and f.calculation.iterate and f.calculation.iterateCount==100 and f.calculation.iterateDelta==.001
for sn in ['Rekap CPMK1-3','Peta Mingguan','Skor Mingguan']:
 assert f[sn].freeze_panes=='D8'
 for t in f[sn].tables.values():
  for i,c in enumerate(t.tableColumns):assert c.name==f[sn].cell(7,i+2).value
skills=pathlib.Path('C:/Users/Armein Z. R. Langi/.codex/plugins/cache/openai-primary-runtime/spreadsheets/26.1130.10127/skills/spreadsheets/container_tools')
cmd=[sys.executable,str(skills/'check_style.py'),str(F),'--middle']
for sn,end in [('Rekap CPMK1-3','Q'),('Peta Mingguan','J'),('Skor Mingguan','V')]:cmd+=['--title',f'{sn}!B2:{end}2','--gutter',sn+'!A','--neutral-header',f'{sn}!B7:{end}7']
cmd+=['--result-body','Rekap CPMK1-3!E8:P72']
p=subprocess.run(cmd,capture_output=True,text=True,encoding='utf-8');(D/'weekly-style-check.json').write_text(p.stdout,encoding='utf-8');assert p.returncode==0,p.stdout+p.stderr
report={'passed':True,'source_rows_reconciled':65,'NIM_join_verified':True,'existing7sheets_preserved':True,'CPMK4_unchanged':True,'CPMK1':{'numeric':len(stats[0]),'BT':missing[0],'mean':sum(stats[0])/len(stats[0])},'CPMK3':{'numeric':len(stats[1]),'BT':missing[1],'mean':sum(stats[1])/len(stats[1])},'pending_conditional_mapping':['A01','A14','A15'],'formula_errors':0,'tests':'BT excludes task from mean; zero remains numeric; output/cakupan recalculate; independent student and CPMK4 unchanged'}
(D/'weekly-verification.json').write_text(json.dumps(report,indent=2),encoding='utf-8');print(json.dumps(report))
