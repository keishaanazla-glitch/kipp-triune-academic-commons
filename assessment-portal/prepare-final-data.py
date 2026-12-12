import pathlib,json,csv,hashlib,statistics
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
weekly=read(B/'weekly-data.json');ut=read(R/'assessment-uts/hasil-penilaian-uts-cpmk2-cpmk4.json');ta=read(R/'assessment-taida/hasil-penilaian-cpmk4-taida.json')
csvrows=list(csv.DictReader((R/'peserta.csv').open(encoding='utf-8-sig',newline='')))
W={r['nim']:r for r in weekly['ordered']};U={r['nim']:r for r in ut['mahasiswa']};T={r['NIM']:r for r in ta['peserta']}
prev=R/'outputs/penilaian-portal-cpmk4-20261211/penilaian-kontribusi-cpmk4.xlsx';book=load_workbook(prev,data_only=True);P={str(book['Penilaian'].cell(r,2).value):r for r in range(8,73)}
src={book['Sumber'].cell(r,2).value:book['Sumber'].cell(r,6).value for r in range(8,446)}
records=[];expected=[]
def avg(v):
 a=[x for x in v if isinstance(x,(int,float))];return statistics.mean(a)if a else'BT'
for row in csvrows:
 nim=row['NIM'];assert nim in W and nim in U and nim in T and nim in P
 r=P[nim];scores=[book['Penilaian'].cell(r,c).value for c in [5,6,8,9,10]];assert all(x=='BT'or isinstance(x,int)for x in scores)
 project=book['Penilaian'].cell(r,14).value
 if all(isinstance(x,int)for x in scores):assert abs(project-sum(x*w for x,w in zip(scores,[.1875,.25,.25,.1875,.125])))<1e-9
 else:assert project=='BT'
 stages={a['jenis']:a for a in T[nim]['artefak']};assert all(len(a['skor_tahap'])==5 for a in stages.values())
 us=U[nim]['sesi'];assert len(us)==5
 rec={'nim':nim,'nama':row['Nama'],'kind':W[nim]['kind'],'repo':row['repo'],'weekly':W[nim],'uts':U[nim],'taida':T[nim],'taida_stages':stages,'project_scores':scores,'project_score':project,'project_notes':book['Rekap CPMK4'].cell(r,11).value}
 records.append(rec)
 c1=avg([W[nim]['scores'][a]for a in ['A02','A03','A04']]);c3=avg([W[nim]['scores'][a]for a in ['A04','A05','A06','A07','A09','A10','A11','A12','A13']]);c2=U[nim]['cpmk2']['skor_4'];u4=U[nim]['cpmk4']['skor_4'];td=T[nim]['CPMK4_TAIDA_skor_4'];uas=avg([td,project]);c4=avg([u4,uas]);four=[c1,c2,c3,c4];vals=[x for x in four if isinstance(x,(int,float))]
 if rec['kind']!='Mahasiswa':four=['BT']*4;vals=[]
 final=statistics.mean(vals)*25 if len(vals)==4 else'BT';letter=next((l for cut,l in [(90,'A'),(80,'AB'),(70,'B'),(60,'BC'),(50,'C'),(40,'D'),(-1,'E')]if isinstance(final,(int,float))and final>=cut),'BT')
 expected.append({'nim':nim,'cpmk':four,'available':len(vals),'average':avg(vals),'final':final,'letter':letter})
sources={}
for label,p in [('peserta',R/'peserta.csv'),('mingguan',pathlib.Path(weekly['source'])),('uts',R/'assessment-uts/hasil-penilaian-uts-cpmk2-cpmk4.json'),('taida',R/'assessment-taida/hasil-penilaian-cpmk4-taida.json'),('proyek',prev),('rubrik',R/'rubrik.md')]:sources[label]={'file':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
data={'records':records,'expected':expected,'sources':sources,'policy':{'UTS_CPMK4':.5,'UAS_CPMK4':.5,'TAIDA_UAS':.5,'project_UAS':.5,'missing':'BT; bobot unit tersedia dibagi proporsional. Nilai akhir memerlukan empat CPMK numerik.'}}
(B/'final-data.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
from collections import Counter
print(json.dumps({'rows':len(records),'mahasiswa':sum(x['kind']=='Mahasiswa'for x in records),'numeric_per_cpmk':[sum(isinstance(r['cpmk'][i],(int,float))for r in expected)for i in range(4)],'final_numeric':sum(isinstance(r['final'],(int,float))for r in expected),'letters':dict(Counter(r['letter']for r in expected))}))
