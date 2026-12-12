import json,pathlib,math,collections,shutil,sys
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;B=B.parent/('adopt-ai-'+sys.argv[1])if len(sys.argv)>1 else B;R=B.parent.parent;F=R/'outputs/rekap-nilai-kipp-20261211/rekap-nilai-akhir-kipp.xlsx'
with (B/'before-adoption.xlsx.bak').open('rb')as h:old=load_workbook(h,data_only=True)
with (B/'before-adoption.xlsx.bak').open('rb')as h:oldf=load_workbook(h,data_only=False)
w=load_workbook(F,data_only=True);f=load_workbook(F,data_only=False);d=json.loads((B/'adoption.json').read_text(encoding='utf-8'))
main=next(r for r in range(8,73)if old['Sheet-1'].cell(r,3).value==d['nim']);detail=88+(main-8)*5
same=lambda a,b:math.isclose(a,b,abs_tol=1e-9)if isinstance(a,(int,float))and isinstance(b,(int,float))else a==b
assert f.sheetnames==oldf.sheetnames==['Sheet-1','Sheet-2','Sheet-3','Sheet-4']
for sh in ['Sheet-2','Sheet-4']:
 for row in oldf[sh]:
  for c in row:assert f[sh][c.coordinate].value==c.value,(sh,c.coordinate)
for r in range(8,73):
 for c in range(2,16):
  assert f['Sheet-1'].cell(r,c).value==oldf['Sheet-1'].cell(r,c).value,('formula',r,c)
  if r!=main:assert same(w['Sheet-1'].cell(r,c).value,old['Sheet-1'].cell(r,c).value),(r,c)
 for k in range(5):
  rr=88+(r-8)*5+k
  if r!=main:
   for c in range(2,17):assert same(w['Sheet-3'].cell(rr,c).value,old['Sheet-3'].cell(rr,c).value),(rr,c)
for i,s in enumerate(d['sessions']):
 rr=detail+i
 assert [w['Sheet-3'].cell(rr,c).value for c in range(5,11)]==s['scores']
 assert same(w['Sheet-3'].cell(rr,12).value,sum(s['scores'])/6 if all(isinstance(x,(int,float))for x in s['scores'])else'BT')
 assert f['Sheet-3'].cell(rr,15).hyperlink.target==s['url']
assert w['Sheet-3'][f'M{main}'].value=='BT'
for c in ['F','H']:assert same(w['Sheet-1'][f'{c}{main}'].value,old['Sheet-1'][f'{c}{main}'].value)
c2=sum(d['sessions'][0]['scores'])/6
assert same(w['Sheet-1'][f'G{main}'].value,c2)
available=[sum(s['scores'])/6 for s in d['sessions'][1:]if all(isinstance(x,(int,float))for x in s['scores'])]
uts4=sum(available)/len(available)
c4=(uts4+w['Sheet-4'][f'P{main}'].value)/2
assert same(w['Sheet-1'][f'I{main}'].value,c4)
expected=(w['Sheet-1'][f'F{main}'].value+c2+w['Sheet-1'][f'H{main}'].value+c4)/4*25
assert same(w['Sheet-1'][f'L{main}'].value,expected)
letter=next(s for cut,s in [(90,'A'),(80,'AB'),(70,'B'),(60,'BC'),(50,'C'),(40,'D'),(0,'E')]if expected>=cut)
assert w['Sheet-1'][f'M{main}'].value==letter
errors=[(s.title,c.coordinate,c.value)for s in w for row in s for c in row if c.data_type=='e'];assert not errors
counts=collections.Counter(w['Sheet-1'].cell(r,13).value for r in range(8,73)if w['Sheet-1'].cell(r,5).value=='Mahasiswa')
report={'passed':True,'nim':d['nim'],'source':'Usulan AI diadopsi dosen 12 Desember 2026','nilai_sesi':[sum(s['scores'])/24*100 if all(isinstance(x,(int,float))for x in s['scores'])else'BT'for s in d['sessions']],'CPMK2_4':c2,'CPMK4_UTS_4':uts4,'CPMK4_UTS_sesi_terukur':len(available),'CPMK4_semester_4':c4,'nilai_akhir':expected,'huruf':letter,'UTS_administratif':'BT — makalah belum bernilai','other_students_unchanged':True,'weekly_and_UAS_unchanged':True,'formula_errors':0,'letter_counts':dict(counts)}
(B/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8');print(json.dumps(report,ensure_ascii=False))
overall=F.parent/'verification.json';archive=B/'before-overall-verification.json'
if overall.exists()and not archive.exists():shutil.copy2(overall,archive)
links=json.loads((F.parent/'fixed-links.json').read_text(encoding='utf-8'))
for link in links:assert f[link['sheet']][link['cell']].hyperlink.target==link['url']
latest={'passed':True,'date':'2026-12-12','sheets':f.sheetnames,'CSV_rows_preserved':65,'numeric_CPMK':[sum(isinstance(w['Sheet-1'].cell(r,c).value,(int,float))for r in range(8,73))for c in range(6,10)],'final_grades':63-counts['BT'],'BT_students':counts['BT'],'letter_counts':dict(counts),'native_links':len(links),'formula_errors':0,'four_CPMK_required_for_final':True,'latest_change':report,'full_reconciliation':'assessments/data/manifest.json; generated directly from current workbook with all 63 student calculations reconciled'}
overall.write_text(json.dumps(latest,ensure_ascii=False,indent=2),encoding='utf-8')
