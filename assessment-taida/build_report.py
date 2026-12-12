import json, pathlib, hashlib, statistics, re
B=pathlib.Path(__file__).parent
rows=json.loads((B/'rows.json').read_text(encoding='utf-8'))
scores=json.loads((B/'scores.json').read_text(encoding='utf-8'))
sources=json.loads((B/'sources-complete.json').read_text(encoding='utf-8'))
binaries=json.loads((B/'binary-text.json').read_text(encoding='utf-8'))
for r in binaries:
 if r.get('content'): sources.append({**r,'i':0,'fallback':True})
lookup={(r['nim'],r['kind'],r['i']):r for r in sources}
choices={('18225055','paper'):1,('18225055','slide'):1,('18225093','slide'):1}
excluded={('18225091','paper',1),('18225091','paper',2)}
def selected(r):return (r[0],r[1],r[2]) not in excluded and r[2]==choices.get((r[0],r[1]),0)
def fmt(v):return 'BT' if v is None else f'{v:.2f}'
def esc(s):return str(s).replace('|','\\|').replace('\n',' ')
results=[];details=[]
stage_names=['Target','Attention','Interest','Desire','Action']
stage_focus=['audiens, kondisi dan perubahan yang dituju','pembuka/masalah yang relevan','hubungan masalah, mekanisme dan alasan menyimak','manfaat realistis, bukti dan batas','langkah awal, kelayakan, hasil dan tindak lanjut']
for row in rows:
 records=[r for r in scores if r[0]==row['NIM'] and selected(r)]
 bykind={r[1]:r for r in records}
 vals={k:sum(r[3])/5 for k,r in bykind.items()}
 score=statistics.mean(vals.values()) if vals else None
 extra=[k for k,r in bykind.items() if lookup[(r[0],r[1],r[2])].get('fallback')]
 status='BT' if score is None else ('Tercapai pada aspek TAIDA' if score>=3 else 'Belum tercapai pada aspek TAIDA')
 rec={'NIM':row['NIM'],'Nama':row['Nama'],'paper_skor_4':vals.get('paper'),'paper_nilai_100':vals.get('paper')*25 if 'paper'in vals else None,'slide_skor_4':vals.get('slide'),'slide_nilai_100':vals.get('slide')*25 if 'slide'in vals else None,'CPMK4_TAIDA_skor_4':score,'CPMK4_TAIDA_nilai_100':score*25 if score is not None else None,'status_aspek_TAIDA':status,'CPMK4_rubrik_UAS_lengkap':'BT: penyampaian dan dialog aktual belum dinilai','kelengkapan':f'{len(vals)}/2 jenis artefak','sumber_tambahan_repo':extra,'artefak':[]}
 details.append(f"## {row['NIM']} — {row['Nama']}\n\nSkor kontribusi TAIDA CPMK 4: **{fmt(score)}/4; {fmt(rec['CPMK4_TAIDA_nilai_100'])}/100**. {status}. Kelengkapan: {len(vals)}/2 jenis artefak.\n")
 if not records:
  details.append('Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas `portfolio/UAS` serta `bukti`. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.\n')
 for r in records:
  src=lookup[(r[0],r[1],r[2])];s=src['content'];p=sum(r[3])/5
  src['sha256']=hashlib.sha256(s.encode()).hexdigest()
  name=src['url'].split('/')[-1]
  details.append(f"### {r[1].capitalize()}: {fmt(p)}/4 = {fmt(p*25)}/100\n\n[Sumber {esc(name)}]({src['url']})"+(' — ditemukan melalui repo, kolom CSV kosong.' if src.get('fallback') else ' — mengikuti versi tautan CSV.')+'\n')
  details.append('| Tahap | Fokus bukti | Skor /4 |\n|---|---|---:|')
  for k,f,v in zip(stage_names,stage_focus,r[3]):details.append(f'| {k} | {f} | {v} |')
  details.append('\n**Alasan dan prioritas perbaikan:** '+r[4]+'\n')
  # Locators and excerpts are retrieval aids, never inputs to automated scoring.
  lines=s.splitlines();loc=[]
  for n,l in enumerate(lines):
   if re.match(r'^#{1,4}\s',l) or re.match(r'^PAGE \d+',l):loc.append((n+1,l))
  details.append('**Lokasi pemeriksaan:** '+ '; '.join(f'L{n}: {esc(l)}' for n,l in loc[:28])+'.\n')
  clean=re.sub(r'\s+',' ',re.sub(r'^---[\s\S]*?---','',s,count=1)).strip()
  details.append('**Cuplikan orientasi:** '+esc(clean[:260])+' …\n')
  rec['artefak'].append({'jenis':r[1],'sumber':src['url'],'tambahan_repo':bool(src.get('fallback')),'skor_tahap':dict(zip(stage_names,r[3])),'skor_4':p,'nilai_100':p*25,'alasan':r[4],'sha256_teks':src['sha256']})
 if len(vals)==1:details.append('**Batas agregasi:** hanya satu jenis artefak terukur. Nilai aspek memakai bukti itu saja; bukan klaim kelengkapan paper dan slide.\n')
 variants=[r for r in scores if r[0]==row['NIM'] and not selected(r)]
 if variants:details.append('**Versi/artefak tidak diagregasikan:** '+ '; '.join(f"{r[1]} varian {r[2]+1}: {r[4]}" for r in variants)+'. Tidak diberi bonus jumlah dokumen.\n')
 results.append(rec)
method='''# Penilaian Penerapan TAIDA — Kontribusi CPMK 4

Tanggal pemeriksaan: 10 Desember 2026 (Asia/Jakarta). Status: usulan penilaian AI untuk moderasi dosen. Daftar identitas mengikuti peserta.csv; nama tidak dikoreksi berdasarkan perbedaan ejaan pada karya.

## Ruang lingkup dan hubungan dengan rubrik.md

Permintaan penilaian dibatasi pada keberhasilan menerapkan TAIDA dalam paper dan slide komunikasi profesional. Dokumen ini mengoperasionalkan skala 0–4 dan prinsip bukti pada rubrik.md untuk menilai **rancangan pesan yang telah diwujudkan dalam artefak**, terutama kontribusi sub-CPMK 4.1. Tidak otomatis menyalin skor ke 4.2 dan 4.3; konteks yang tidak terukur dicatat BT dan dapat dikompensasi dalam CPMK yang sama sesuai kebijakan dosen.

Rubrik UAS lengkap dalam rubrik.md memiliki enam kriteria: audiens/tujuan 15%, makna/struktur/bukti 20%, penyampaian 20%, dialog/adaptasi 20%, partisipasi/tindak lanjut 15%, akuntabilitas 10%. Paper dan file slide saja tidak cukup untuk menilai seluruhnya. Karena itu, **nilai numerik dalam laporan ini adalah nilai aspek TAIDA artefak yang berkontribusi pada CPMK 4, bukan nilai lengkap enam kriteria UAS atau bukti penguasaan lisan**. Kolom penilaian lengkap tetap BT. Tidak menghapus BT lalu menormalisasi bobot enam kriteria tersebut.

Untuk menjawab lingkup khusus TAIDA, lima tahap berikut digunakan sebagai subrubrik analitik, masing-masing 20%. Ini merupakan pengoperasian tambahan untuk tugas penilaian ini, bukan bobot yang sudah tertulis dalam rubrik.md. Berkas rubrik asli tidak diubah.

| Tahap | Hubungan dengan rubrik UAS | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| Target | Audiens dan tujuan | Sasaran kabur | Sasaran ada, tujuan umum | Audiens dan perubahan sesuai konteks | Kondisi/prasyarat, keluaran atau indikator sasaran operasional |
| Attention | Audiens; makna dan struktur | Pembuka tidak relevan | Masalah umum | Masalah/pembuka relevan bagi sasaran | Kontras, kasus atau bukti spesifik membuat persoalan langsung dapat diperiksa |
| Interest | Makna, struktur dan bukti | Fitur/istilah tanpa hubungan | Hubungan solusi sebagian | Mekanisme dan relevansi solusi jelas | Mekanisme, alternatif dan contoh menghubungkan masalah dengan manfaat secara kuat |
| Desire | Makna/bukti; akuntabilitas pesan | Janji tanpa dasar | Manfaat normatif | Manfaat realistis disertai alasan dan batas | Nilai diperjelas dengan bukti konkret, trade-off, kegagalan atau batas yang proporsional |
| Action | Bagian rancangan tindak lanjut | Tidak jelas tindakan yang diminta | Saran/komitmen umum | Langkah layak dan hasil awal jelas | Langkah awal spesifik dengan waktu/pemicu, keluaran, pemeriksaan atau jalur respons yang sesuai |

Skor 0 hanya jika kesempatan tersedia dan isi positif menunjukkan fungsi tahap tidak hadir atau bertentangan; BT berarti bukti tidak cukup. Skor tinggi menilai mutu rancangan pada dokumen, bukan menyatakan audiens sungguh berpindah state. Label berbeda seperti Audience–Intent–Design atau Trust tidak dihukum otomatis; fungsi pesan diperiksa. Bila tulisan berhenti menjelaskan teori atau memakai model foresight yang berbeda, kesesuaian terhadap tugas TAIDA komunikasi dicatat berdasarkan isi.

## Perhitungan

- Skor satu artefak /4 = (T + Attention + Interest + Desire + Action) / 5.
- Nilai artefak /100 = skor /4 × 25.
- Skor kontribusi CPMK 4 aspek TAIDA = rata-rata skor paper dan slide yang dapat dinilai, dengan bobot sama per jenis.
- Bila satu jenis belum terukur, gunakan jenis yang tersedia dan tandai kelengkapan 1/2. Bila keduanya BT, hasil tetap BT; tidak menjadi nol.
- Ambang usulan aspek TAIDA adalah 3/4 atau 75/100 sesuai ambang agregat usulan rubrik.md. Keputusan dosen tetap diperlukan; tidak menetapkan konversi nilai huruf.
- Versi paralel tidak menambah bobot. Untuk Dimas dipilih paper.qmd dan slide-uas.qmd; Fathir dipilih versi revisi; Agastya dipilih slides-taida.qmd, bukan halaman preview; Tristan dipilih deck pesan yang sesuai paper. Paper K-L02 Muhammad Orkhan digunakan untuk nilainya; dua paper tentang artefak Daffa/Cecilia tidak diagregasikan sebagai tambahan kontribusi personal tanpa verifikasi kepengarangan.

## Prosedur dan batas bukti

Seluruh 93 tautan terisi pada kolom paper/slide berhasil diambil melalui konektor GitHub, termasuk versi paralel dan halaman preview. Untuk kolom kosong, dilakukan pencarian terbatas pada portfolio/UAS dan bukti di repo terdaftar. Bukti tambahan dipisahkan dari snapshot commit yang ditautkan CSV; tidak membandingkan versi terbaru dengan versi lama tanpa penanda. Tidak mengklaim pemeriksaan menyeluruh semua branch, Drive atau halaman eksternal.

Skor merupakan pertimbangan analitik atas isi, bukan penghitungan kata TAIDA atau skor uji teknis mahasiswa. Angka hasil uji, status PR dan verifikasi sumber di dalam karya dibaca sebagai klaim yang dilaporkan penulis, bukan seluruhnya diverifikasi ulang secara independen. Kutipan, halaman dan catatan menjadi jejak moderasi; pemeriksaan ini bukan audit plagiarisme, reliabilitas penelitian, atau kepengarangan mandiri tanpa AI. Referensi hukum/medis yang muncul sebagai konteks tidak digunakan sebagai nasihat atau dinyatakan benar oleh laporan ini.

Sumber QMD diperiksa sebagai teks termasuk catatan pembicara; render final QMD dan aset eksternal tidak semuanya diperiksa. PDF tambahan diperiksa melalui teks per halaman dan orientasi visual halaman pertama. Nilai tidak mencakup estetika hasil render, suara, tempo aktual, nonverbal, atau tanya jawab nyata. Klaim waktu presentasi dalam sumber merupakan rencana/laporan, bukan pengamatan penilai.

Semua hasil disimpan lokal; tidak dikirim ke mahasiswa dan tidak dipublikasikan atau di-commit ke GitHub. File peserta.csv serta rubrik.md tidak diubah.

## Rekap seluruh peserta

Nilai pada tabel berikut khusus aspek TAIDA artefak. **Nilai lengkap CPMK 4 menurut enam kriteria UAS masih BT untuk seluruh peserta pada pemeriksaan terbatas ini.**

| NIM | Nama | Paper /100 | Slide /100 | Skor TAIDA /4 | Nilai kontribusi CPMK 4 TAIDA /100 | Kelengkapan | Status aspek |
|---|---|---:|---:|---:|---:|---|---|
'''
table=[]
for r in results:table.append('| '+' | '.join([r['NIM'],esc(r['Nama']),fmt(r['paper_nilai_100']),fmt(r['slide_nilai_100']),fmt(r['CPMK4_TAIDA_skor_4']),fmt(r['CPMK4_TAIDA_nilai_100']),r['kelengkapan'],r['status_aspek_TAIDA']])+' |')
measured=[r for r in results if r['CPMK4_TAIDA_skor_4'] is not None]
summary={'peserta':len(rows),'dinilai':len(measured),'BT':len(rows)-len(measured),'dua_artefak':sum(r['kelengkapan']=='2/2 jenis artefak' for r in results),'tercapai_aspek':sum(r['CPMK4_TAIDA_skor_4']>=3 for r in measured),'rata_rata_nilai_aspek':statistics.mean(r['CPMK4_TAIDA_nilai_100'] for r in measured)}
(B/'hasil-penilaian-cpmk4-taida.md').write_text(method+'\n'.join(table)+'\n\n## Ringkasan\n\n'+ '\n'.join(f'- {k}: {v}' for k,v in summary.items())+'\n\n[Detail penilaian per artefak](detail-penilaian-taida.md).\n',encoding='utf-8')
(B/'detail-penilaian-taida.md').write_text('# Detail Penilaian TAIDA per Mahasiswa\n\nBaca [metode dan batas penggunaan](hasil-penilaian-cpmk4-taida.md) sebelum menggunakan skor. Skor berikut khusus rancangan TAIDA artefak untuk kontribusi CPMK 4, bukan keseluruhan demonstrasi lisan.\n\n'+'\n'.join(details),encoding='utf-8')
(B/'hasil-penilaian-cpmk4-taida.json').write_text(json.dumps({'metode':'Aspek TAIDA artefak; lima tahap 20% masing-masing; bukan rubrik UAS lengkap','summary':summary,'peserta':results},ensure_ascii=False,indent=2),encoding='utf-8')
assert len(results)==65 and len({r['NIM'] for r in results})==65
assert all(0<=r['CPMK4_TAIDA_skor_4']<=4 for r in measured)
assert all(abs(r['CPMK4_TAIDA_nilai_100']-r['CPMK4_TAIDA_skor_4']*25)<1e-9 for r in measured)
print(json.dumps(summary,ensure_ascii=False))
