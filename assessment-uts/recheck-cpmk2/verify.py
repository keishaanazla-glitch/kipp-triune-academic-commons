import json,pathlib,math,collections,sys,subprocess
from openpyxl import load_workbook
B=pathlib.Path(__file__).parent;R=B.parent.parent;F=R/'outputs/rekap-nilai-kipp-20261211/rekap-nilai-akhir-kipp.xlsx'
with (B/'before-recheck.xlsx.bak').open('rb')as h:old=load_workbook(h,data_only=True)
with (B/'before-recheck.xlsx.bak').open('rb')as h:oldf=load_workbook(h,data_only=False)
v=load_workbook(F,data_only=True);f=load_workbook(F,data_only=False);ds=json.loads((B/'decisions.json').read_text(encoding='utf-8'))
assert f.sheetnames==oldf.sheetnames==['Sheet-1','Sheet-2','Sheet-3','Sheet-4']
eq=lambda a,b:math.isclose(a,b,abs_tol=1e-9)if isinstance(a,(int,float))and isinstance(b,(int,float))else a==b
target={d['index']:d for d in ds};changed=[];remaining=[];counts=collections.Counter()
for i in range(65):
 r=i+8
 assert v['Sheet-1'].cell(r,3).value==old['Sheet-1'].cell(r,3).value
 for c in [6,8,9]:assert eq(v['Sheet-1'].cell(r,c).value,old['Sheet-1'].cell(r,c).value),(r,c)
 for sh in ['Sheet-2','Sheet-4']:
  for row in oldf[sh]:
   for cell in row:assert f[sh][cell.coordinate].value==cell.value,(sh,cell.coordinate)
 if i in target:
  d=target[i];rr=88+i*5
  assert [v['Sheet-3'].cell(rr,c).value for c in range(5,11)]==d['scores']
  numeric=all(isinstance(x,(int,float))for x in d['scores']);expected=sum(d['scores'])/6 if numeric else'BT'
  assert eq(v['Sheet-1'].cell(r,7).value,expected)
  if numeric:changed.append({'nim':d['nim'],'nama':d['nama'],'CPMK2_skor_4':expected,'CPMK2_nilai_100':expected*25,'nilai_akhir':v['Sheet-1'].cell(r,12).value,'huruf':v['Sheet-1'].cell(r,13).value})
  else:remaining.append({'nim':d['nim'],'nama':d['nama'],'penyebab':'; '.join(x for j,x in enumerate(d['rationales'])if len(d['rationales'])!=6 or d['scores'][j]=='BT')})
 else:assert eq(v['Sheet-1'].cell(r,7).value,old['Sheet-1'].cell(r,7).value)
 for k in range(5):
  rr=88+i*5+k
  if k or i not in target:
   for c in range(5,14):assert eq(v['Sheet-3'].cell(rr,c).value,old['Sheet-3'].cell(rr,c).value),(rr,c)
 for c in range(6,14):assert f['Sheet-1'].cell(r,c).value==oldf['Sheet-1'].cell(r,c).value
 cp=[v['Sheet-1'].cell(r,c).value for c in range(6,10)];nums=[x for x in cp if isinstance(x,(int,float))]
 if v['Sheet-1'].cell(r,5).value=='Mahasiswa':
  assert eq(v['Sheet-1'].cell(r,11).value,sum(nums)/len(nums)if nums else'BT')
  value=sum(cp)/4*25 if len(nums)==4 else'BT'
  assert eq(v['Sheet-1'].cell(r,12).value,value)
  letter=next((s for t,s in [(90,'A'),(80,'AB'),(70,'B'),(60,'BC'),(50,'C'),(40,'D'),(0,'E')]if value>=t),'E')if value!='BT'else'BT'
  assert v['Sheet-1'].cell(r,13).value==letter
  counts[letter]+=1
links=json.loads((R/'outputs/rekap-nilai-kipp-20261211/fixed-links.json').read_text(encoding='utf-8'))
for x in links:assert f[x['sheet']][x['cell']].hyperlink.target==x['url']
errors=[(s.title,c.coordinate,c.value)for s in v for row in s for c in row if c.data_type=='e'];assert not errors,errors
report={'passed':True,'reviewed':28,'new_numeric_CPMK2':len(changed),'remaining_BT_CPMK2':len(remaining),'numeric_CPMK2_total':sum(isinstance(v['Sheet-1'].cell(r,7).value,(int,float))for r in range(8,73)),'final_letters':dict(counts),'final_numeric_total':63-counts['BT'],'native_links':len(links),'unchanged_CPMK1_3_4_and_other_UTS':True,'formula_errors':errors,'changed':changed,'remaining':remaining}
(B/'verification.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
md=['# Pemeriksaan ulang UTS-1 — 11 Desember 2026','','28 repo diperiksa pada cabang yang tersedia dan salinan halaman terbit. Sumber versi commit, hash, enam skor, serta alasan per dimensi disimpan dalam decisions.json dan Sheet-3. Simulasi tertulis dinilai sebagai demonstrasi teks; bukan bukti perubahan kebiasaan nyata. Skor usulan AI dalam laporan tidak disalin.','','## CPMK2 memperoleh skor','','|NIM|Nama|Skor /4|Nilai /100|Nilai akhir|Huruf|','|---|---|---:|---:|---:|---|']
for d in changed:md.append(f"|{d['nim']}|{d['nama']}|{d['CPMK2_skor_4']:.2f}|{d['CPMK2_nilai_100']:.2f}|{d['nilai_akhir'] if isinstance(d['nilai_akhir'],str) else format(d['nilai_akhir'],'.2f')}|{d['huruf']}|")
md+=['','## CPMK2 masih BT','','|NIM|Nama|Penyebab|','|---|---|---|']
for d in remaining:md.append(f"|{d['nim']}|{d['nama']}|{d['penyebab']}|")
(B/'hasil-periksa-ulang.md').write_text('\n'.join(md)+'\n',encoding='utf-8')
print(json.dumps({k:x for k,x in report.items()if k not in ['changed','remaining']},ensure_ascii=False))
