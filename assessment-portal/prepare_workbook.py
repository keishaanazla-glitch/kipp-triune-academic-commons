import json,csv,pathlib,re,hashlib
B=pathlib.Path(__file__).parent; R=B.parent
def read(n):return json.loads((B/n).read_text(encoding='utf-8'))
S=read('student-evidence.json');P=read('central-evidence.json');heads=read('branch-heads.json');trees=read('repo-trees.json')
assert all(x['status']=='fulfilled' for x in heads)
th={x['nim']:x['result']['sha']for x in trees}
head=th # Ref snapshot matches the actual documents assessed; branch may move later.
manual=[]
for line in (B/'manual-ratings.txt').read_text(encoding='utf-8').splitlines():
 if not line or line.startswith('#'):continue
 a=line.split('|');assert len(a)==6,(len(a),line[:70])
 i=int(a[0]); sc=[int(z)if z!='BT'else z for z in a[3].split(',')];ns=a[4].split(';');assert len(ns)==5 and len(sc)==6,(i,ns)
 refs=[int(z)for z in a[5].split(',')if z]
 manual.append((i,a,sc,ns,refs))
assert len(manual)==65 and sorted(x[0]for x in manual)==list(range(65))
out=[];sources=[]
for i,a,sc,ns,refs in manual:
 r=S[i];prs=list(dict.fromkeys(refs+r['authored_prs']+r['commented_prs']))
 if i in [44,45]:prs=[]
 reason=[ns[0],ns[1],'Belum ada observasi/rekaman yang cukup untuk menilai suara, tempo, bahasa tubuh atau adaptasi lisan. Durasi, skrip, slide dan rencana showcase tidak menggantikan bukti pelaksanaan.',ns[2],ns[3],ns[4]]
 srcrefs=[]
 for d in r['documents']:
  if d['path'].endswith('.html'):continue
  sid=f"DOC-{i+1:02}-{len(srcrefs)+1:02}";srcrefs.append(sid)
  sources.append([sid,r['nim'],'Dokumen portfolio',d['path'],d['url'],d['sha'],'Snapshot repo: '+head[r['nim']]])
 for n in prs:
  p=next(q for q in P if q['number']==n);sid=f'PR-{n}';srcrefs.append(sid)
 for n in prs:
  p=next(q for q in P if q['number']==n)
  for k,c in enumerate(p['comments']):
   if (c.get('user')or{}).get('login','').lower()!=r['login'] or not c.get('body','').strip():continue
   sid=f'KOM-{n}-{k+1}';srcrefs.append(sid)
   sources.append([sid,r['nim'],'Komentar/review individual',f"PR #{n}: {c.get('path')or'percakapan PR'}",c.get('url')or p['url'],p['head_sha'],re.sub(r'\s+',' ',c['body'])[:1200]])
 if i==42:srcrefs.append('COMMIT-NAUFAL')
 if i==64:srcrefs.append('COMMIT-NASYA')
 out.append({**r,'index':i,'kind':'Contoh'if i==44 else'Dosen'if i==45 else'Mahasiswa','artifacts':a[1],'learning_path':a[2],'scores':sc,'reasons':reason,'prs':prs,'source_ids':srcrefs,'head':head[r['nim']]})
for p in P:
 sources.append([f"PR-{p['number']}",'Lintas mahasiswa','Pull request + diff',p['title'],p['url']+'/files',p['head_sha'],f"Pembuka: {p['author']}; merged={p['merged']}. Pembuka PR bukan otomatis penulis semua berkas. "+re.sub(r'\s+',' ',p['body'])[:1050]])
sources.extend([
 ['COMMIT-NAUFAL','18225113','Commit terverifikasi','K-R02, akun palnopal18','https://github.com/azral1962/kipp-triune-academic-commons/commit/7251c39796bb72d5e03411e9a8b30a35271fcfd0','7251c39796bb72d5e03411e9a8b30a35271fcfd0','Identitas alternatif dinyatakan pada portfolio Naufal dan commit berisi perubahan K-R02.'],
 ['COMMIT-NASYA','18225111','Commit terverifikasi','C-R01, akun Archilune','https://github.com/azral1962/kipp-triune-academic-commons/commit/4152b0f6879dde7f2f01c924bb809386a7eb9cd9','4152b0f6879dde7f2f01c924bb809386a7eb9cd9','Bagian draf Nasya dikonfirmasi tabel kontribusi C-R01. Refleksi portfolio yang menyebut Kezia tidak diatribusikan ke Nasya.'],
 ['RUBRIK','Semua','Rubrik lokal','rubrik.md bagian6–7',str(R/'rubrik.md'),hashlib.sha256((R/'rubrik.md').read_bytes()).hexdigest(),'Bobot15/20/20/20/15/10%; BT bukan nol. Kriteria BT tidak dihapus untuk menormalisasi nilai artefak.'],
 ['PESERTA','Semua','Daftar peserta','peserta.csv',str(R/'peserta.csv'),hashlib.sha256((R/'peserta.csv').read_bytes()).hexdigest(),'65 baris, termasuk contoh Ali Baba dan dosen; NIM dipertahankan sebagai teks.']])
arts=list(csv.DictReader((R/'ARTIFACT_REGISTER.csv').open(encoding='utf-8-sig')))
for p in (R/'learning-paths').glob('*.qmd'):
 if p.name=='index.qmd':continue
 text=p.read_text(encoding='utf-8');title=re.search('title: "(.*?)"',text)
 arts.append({'id':'LP-'+p.name[:2],'type':'learning path','title':title[1]if title else p.stem,'file':p.relative_to(R).as_posix(),'owner':'Pasangan tim tema '+p.name[:2]})
assert len(arts)==48
# Inventory lists direct artifact authors and separate reviewers, not every name in the team.
for art in arts:
 aid=art['id'];num=aid[3:]if aid.startswith('LP-')else None
 art['contributors']=[];art['reviewers']=[]
 for r in out:
  if r['kind']!='Mahasiswa':continue
  text=r['learning_path']if num else r['artifacts']
  pattern='LP'+num if num else aid
  if pattern in text:
   target=art['reviewers']if 'review' in text.lower()[:max(0,text.find(pattern))] and ('penyusun'not in text.lower()) else art['contributors']
   target.append(r['nim']+' '+r['nama'])
 art['note']='Daftar kontribusi ringkas; lihat penilaian individual dan bukti. Integrasi/review tidak sama dengan penulisan seluruh artefak.'
# Explicit attribution for shared cases/modules, not inferred from PR ownership.
extra={'C-L01':[27,36,48,56,58],'C-V01':[4,13,23],'C-W01':[16,20,55],'C-R01':[1,9,22,64],'C-C01':[10,14,32],'K-L02':[34],'S-L02':[17],'P-L02':[0],'LP-01':[27,56],'LP-02':[1,3,22],'LP-03':[16,20,55],'LP-04':[10,24],'LP-05':[4,23],'LP-06':[8]}
for a in arts:
 if a['id']in extra:a['contributors']=[out[i]['nim']+' '+out[i]['nama']for i in extra[a['id']]]
data={'date':'2026-12-11','students':out,'sources':sources,'artifacts':arts,'rubric_sha256':hashlib.sha256((R/'rubrik.md').read_bytes()).hexdigest()}
(B/'workbook-data.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
print('Rows',len(out),'students',sum(r['kind']=='Mahasiswa'for r in out),'with criterion scores',sum(any(isinstance(x,int)for x in r['scores'])for r in out),'sources',len(sources),'artifacts',len(arts))
