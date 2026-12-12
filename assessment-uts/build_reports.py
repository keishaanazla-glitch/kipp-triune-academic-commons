"""Assemble the assessor's stored ratings, source excerpts and auditable aggregates.

This script does not assign ratings. All numeric ratings come from manual-scores.json.
"""
import collections, hashlib, json, pathlib, re

B = pathlib.Path(__file__).resolve().parent
ROOT = B.parent
ROWS = json.loads((B/'rows.json').read_text(encoding='utf-8'))
SOURCES = json.loads((B/'sources.json').read_text(encoding='utf-8'))
MANUAL = json.loads((B/'manual-scores.json').read_text(encoding='utf-8'))
PACKAGES = json.loads((B/'package-audit.json').read_text(encoding='utf-8'))
SRC = {(r['nim'],r['kind']):r for r in SOURCES}
PKG = {(r['nim'],r['sesi']):r for r in PACKAGES}
KINDS = ['uts-1','uts-2a','uts-2b','uts-3a','uts-3b']
DIMS = ['Tujuan dan konteks','Persepsi dan validasi','Pemilihan dan urutan repertoar',
        'Eksekusi jelas, peduli dan konsisten','Evaluasi dan adaptasi','Refleksi dan lesson learned']
LEVELS = [
 {1:'Tujuan kabur/tidak sesuai.',2:'Tujuan ada; batas atau indikator belum operasional.',3:'Tujuan, kebutuhan, batas dan indikator cukup layak.',4:'Benturan tujuan dikelola dan disesuaikan dengan alasan.'},
 {1:'Dugaan bertumpu pada asumsi atau label.',2:'Ada dugaan/pertanyaan; asumsi penting belum diperiksa.',3:'Dugaan diperiksa melalui respons yang tersedia.',4:'Dugaan keliru ditemukan/dikoreksi dengan mempertimbangkan ketidakpastian.'},
 {1:'Strategi tidak sesuai kebutuhan.',2:'Strategi sebagian sesuai; urutan/dukungan belum memadai.',3:'Strategi dan urutan sesuai kebutuhan/kesiapan yang terlihat.',4:'Alternatif strategi disesuaikan ketika kondisi berubah.'},
 {1:'Pesan membingungkan atau mengabaikan penerima.',2:'Kejelasan, akurasi, kepedulian atau batas klaim belum konsisten.',3:'Pesan cukup jelas, akurat, peduli dan menghormati pilihan.',4:'Kejelasan, kepedulian dan ketegasan dipertahankan pada tekanan/kendala.'},
 {1:'Respons diabaikan.',2:'Kendala/respons dikenali; perbaikan belum tepat atau belum diperiksa.',3:'Pendekatan diubah berdasarkan respons; pemeriksaan hasil masih terbatas.',4:'Hambatan baru ditanggapi dengan uji ulang dan perbaikan konkret dalam simulasi.'},
 {1:'Klaim pencapaian tanpa dukungan.',2:'Pelajaran umum atau kesimpulan lebih luas daripada bukti.',3:'Refleksi menautkan episode, koreksi, penerapan atau batas hasil.',4:'Transfer/perbedaan konteks beserta batasnya ditunjukkan secara spesifik.'}
]

def fmt(x):
    return 'BT' if x is None else f'{x:.2f}'.replace('.',',')

def esc(s):
    return str(s).replace('|','\\|').replace('\n',' ')

def excerpts(source, note):
    """Locate cited turns; never invent missing turns or convert narrative to dialogue."""
    s=source['content']; lines=s.splitlines(); chunks=[]
    marker=re.compile(r'^\s*(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}(U(?:-?[A-Z])?\d+|SIM-\d+)(?=\b|[ *—:(|])')
    stops=re.compile(r'^\s*(?:[*>]\s+)?(?:#{1,4}\s+)?\*{0,2}(?:AI\d+|U\d+|U-[A-Z]\d+|SIM-\d+)|^#{1,2} ')
    for i,line in enumerate(lines):
        m=marker.match(line)
        if m:
            buf=[line]
            for nxt in lines[i+1:]:
                if stops.match(nxt):break
                buf.append(nxt)
            body=' '.join(' '.join(buf).split())
            if m.group(1).startswith('SIM') and not re.search(r'Mahasiswa',line,re.I):continue
            chunks.append((m.group(1),body))
        elif re.match(r'^\|\s*U\d+',line):
            ident=re.search(r'U\d+',line).group();chunks.append((ident,' '.join(line.split())))
    expanded=note
    for m in re.finditer(r'(U|SIM-)(\d+)((?:[–/-]\d+)+)',note):
        width=len(m.group(2));nums=[m.group(2)]+re.findall(r'\d+',m.group(3))
        expanded+=' '+' '.join(m.group(1)+n.zfill(width)for n in nums)
    ids=list(dict.fromkeys(re.findall(r'\b(?:U(?:-?[A-Z])?\d+|SIM-\d+)\b',expanded)))
    selected=[]
    for ident in ids:
        found=next((c for c in chunks if c[0]==ident),None)
        if found and found not in selected:selected.append(found)
    if not selected:
        selected=chunks[:2]+chunks[-1:]
    if not selected:
        # Preserve original speaker labels for reports with nonstandard headings.
        for m in re.finditer(r'\*\*(?:Fathir|Saya|Respons saya):\*\*',s):
            end=re.search(r'\n(?:\*\*|#{1,3} )',s[m.end():])
            body=s[m.start():m.end()+(end.start()if end else 800)]
            selected.append(('Bagian transkrip',' '.join(body.split())))
        if not selected:
            t=source.get('transcript')or s
            selected=[('Bagian laporan',' '.join(t.split()))]
    if len(selected)>4:selected=selected[:3]+selected[-1:]
    return [{'locator':i,'excerpt':v[:480]+(' … [petikan dipotong]'if len(v)>480 else ''),
             'source_url':source['url']}for i,v in selected]

GATE_REASON={
 'template':'Template masih memuat instruksi pengisian (termasuk “Tempel pesan mahasiswa persis seperti sumber”); belum ada demonstrasi individual yang dapat dinilai.',
 'wrong_identity_example':'Berkas cocok dengan contoh lokal yang mengatasnamakan Ali Baba/07381119; tidak dapat diatribusikan kepada mahasiswa pada baris CSV ini.',
 'duplicate_session':'Tautan sesi 3b berisi berkas yang sama dengan 3a. Satu demonstrasi tidak diberi bobot dua kali; sesi kedua belum dapat ditetapkan.'
}

def assess(row,kind):
    nim=row['NIM'];source=SRC.get((nim,kind));decision=MANUAL.get(nim+'|'+kind)
    if not source:
        scores=[None]*6;note='Kolom tautan sesi pada peserta.csv kosong. Ini bukan kesimpulan bahwa mahasiswa tidak pernah mengerjakan UTS.';status='Tidak ada tautan'
    elif decision:
        scores=decision['scores'];note=decision['note'];status='Dapat dinilai'if all(v is not None for v in scores)else'Parsial/BT'
    else:
        scores=[None]*6;note=GATE_REASON[source['gate']];status='Tidak memadai/atribusi belum sah'
    assert len(scores)==6 and all(v is None or type(v)is int and 1<=v<=4 for v in scores)
    total=sum(scores)if all(v is not None for v in scores)else None
    return {'sesi':kind,'scores':scores,'jumlah_24':total,'skor_4':total/6 if total is not None else None,
            'nilai_100':total/24*100 if total is not None else None,'status':status,'catatan':note,
            'url':source['url']if source else row.get(kind,''),
            'sha256':hashlib.sha256(source['content'].encode('utf-8')).hexdigest()if source else None,
            'target_paket_lokal':PKG[(nim,kind)].get('target'),
            'petikan':excerpts(source,note)if source else []}

def aggregate(sessions,kind):
    selected=sessions[:1]if kind==2 else sessions[1:]
    values=[s['skor_4']for s in selected if s['skor_4']is not None]
    score=sum(values)/len(values)if values else None
    return {'skor_4':score,'nilai_100':score*25 if score is not None else None,
            'sesi_terukur':len(values),'sesi_diharapkan':len(selected),
            'sub_cpmk_terukur':'2.1'if kind==2 and values else'4.1'if values else None,
            'cakupan_sub_cpmk':1 if values else 0,
            'status':'BT'if score is None else'Tercapai agregat (ambang usulan)'if score>=3 else'Belum tercapai agregat (ambang usulan)'}

results=[]
for row in ROWS:
    sessions=[assess(row,k)for k in KINDS]
    results.append({'nim':row['NIM'],'nama':row['Nama'],'repo':row['repo'],
        'makalah':{'url':row.get('makalah',''),'status':'Tautan tersedia; pendukung konsep, tidak diberi skor demonstrasi'if (row['NIM'],'makalah')in SRC else'Tidak ada tautan',
                   'nilai_resmi':None},'sesi':sessions,'cpmk2':aggregate(sessions,2),'cpmk4':aggregate(sessions,4),
        'kasus1':sessions[0]['nilai_100'],
        'kasus2':sum(s['nilai_100']for s in sessions[1:3])/2 if all(s['nilai_100']is not None for s in sessions[1:3])else None,
        'kasus3':sum(s['nilai_100']for s in sessions[3:5])/2 if all(s['nilai_100']is not None for s in sessions[3:5])else None,
        'nilai_akhir_uts':None})

counts={'mahasiswa':len(results),'tautan_makalah':sum(r['kind']=='makalah'for r in SOURCES),
        'tautan_sesi':sum(r['kind']!='makalah'for r in SOURCES),
        'sesi_numerik':sum(s['nilai_100']is not None for r in results for s in r['sesi']),
        'sesi_bt':sum(s['nilai_100']is None for r in results for s in r['sesi'])}
for c in [2,4]:
    counts[f'cpmk{c}_numerik']=sum(r[f'cpmk{c}']['skor_4']is not None for r in results)
    counts[f'cpmk{c}_bt']=len(results)-counts[f'cpmk{c}_numerik']
payload={'status':'Usulan penilaian AI untuk moderasi dosen; bukan nilai resmi',
         'tanggal':'2026-12-10','rubrik':'../rubrik.md','pemetaan':'Arahan pengguna: S1→2.1; S2a/2b dan S3a/3b→4.1',
         'counts':counts,'mahasiswa':results}
(B/'hasil-penilaian-uts-cpmk2-cpmk4.json').write_text(json.dumps(payload,ensure_ascii=False,indent=2),encoding='utf-8')

intro='''# Usulan penilaian UTS — CPMK 2 dan CPMK 4

Tanggal pemeriksaan: 10 Desember 2026. **Seluruh skor adalah usulan AI untuk moderasi dosen, bukan nilai resmi.** Penilaian memakai `rubrik.md` dan prompt Minggu 08 pada `C:/github/kipp-students/assessment/llm-assessment-prompts.md`. Deskriptor operasional 1–4 berasal dari rubrik yang disusun bersama; paket lokal versi 2.0 menyatakan enam dimensi dan prinsip bukti yang sama. Ambang ketercapaian CPMK 3/4 (75/100) masih usulan rubrik, bukan ambang kelulusan UTS resmi.

## Pemetaan dan perhitungan

- Sesi 1 → sub-CPMK 2.1: demonstrasi komunikasi dengan diri sendiri. Dialog tokoh pembanding hanya pendukung; tidak menggantikan dialog diri.
- Sesi 2a/2b → komunikasi rekan sekerja, dan sesi 3a/3b → komunikasi pelanggan; keduanya mendukung sub-CPMK 4.1. Pemetaan ini mengikuti arahan terakhir pengguna, yang menempatkan kedua konteks pada CPMK 4. Bagian rubrik lama yang juga memetakan sesi 2 ke sahabat/2.3 tidak dipakai untuk menggandakan skor.
- Makalah pra-UTS mendukung pengenalan diri dan pemahaman konsep. Makalah tidak menggantikan demonstrasi dan tidak masuk skor CPMK 2/4 ini. Nilai makalah resmi belum tersedia.
- Enam dimensi sama bobot, skor bulat 1–4/BT. Nilai sesi = jumlah enam skor ÷ 24 × 100. Jika ada satu BT, nilai sesi **belum dihitung**, tanpa membuang dimensi yang hilang.
- CPMK 2 dari UTS = skor sesi 1. CPMK 4 dari UTS = rata-rata skor sesi 2a, 2b, 3a, 3b yang seluruh enam dimensinya dapat dinilai, sebagai unit bukti sebanding untuk **sub-CPMK 4.1**. Tidak memberi bobot tambahan pada berkas lebih panjang atau duplikat. Jumlah sesi yang dapat dinilai selalu ditampilkan.
- Ini agregasi kompetensi dari bukti yang tersedia, **bukan normalisasi bobot nilai administratif UTS**. Sesi berskor rendah tetap dihitung. Sesi BT tidak dianggap sudah dikuasai. Sub-CPMK BT dapat dikompensasi di dalam CPMK yang sama sesuai kesepakatan pengguna; tidak ada kompensasi pengetahuan terhadap demonstrasi atau lintas CPMK.
- CPMK 2 hanya terukur pada 2.1 (diri); keluarga/2.2 dan sahabat/2.3 belum terukur. CPMK 4 hanya terukur pada 4.1 (profesional); komunitas/4.2 dan publik umum/4.3 belum terukur. Skor tinggi dengan cakupan 1/3 bukan penguasaan tiga konteks.
- Rata-rata Kasus 2/3 administratif hanya dihitung jika kedua sesi sah. Nilai akhir UTS tetap **belum dihitung**: memerlukan nilai makalah dan lima sesi sah dengan bobot 10% + 5 × 18%. Keputusan kelulusan UTS menunggu ketetapan dosen. Tidak dibuat nilai huruf baru.

## Dasar dan batas bukti

URL yang dinilai mengikuti kolom CSV, termasuk commit yang tercantum. Tidak dilakukan pembaruan otomatis ke versi repo terbaru. Paket ZIP lokal diperiksa untuk acuan penugasan; semua 325 ZIP memiliki prompt umum identik. Rincian sasaran paket tersedia dalam `package-audit.json`; sasaran yang tertulis di artefak dan kutipan dialog menjadi dasar memeriksa perilaku, bukan dugaan tipe kepribadian.

Simulasi kasus fiktif diperbolehkan. Yang dibedakan adalah **percakapan simulasi yang benar-benar dijalani mahasiswa** dari contoh dialog/naskah ilustratif yang secara eksplisit bukan transkrip aktual. Persetujuan atau pujian simulator, panjang laporan, skor mandiri 4/4, serta tabel perubahan ASK bukan bukti tunggal kompetensi. Transkrip teks tidak membuktikan prosodi, bahasa tubuh atau perubahan perilaku di luar sesi. Identitas yang ditulis dalam berkas bukan verifikasi independen penulis.

Petikan terpilih dan catatan penilai disediakan untuk audit; penilaian tidak menilai kesehatan psikologis atau mendiagnosis MBTI. Bagian yang diparafrasakan, dikembangkan AI, terpotong atau hanya diringkas diberi batas kredit dan BT bila dimensi tidak cukup terbukti. Kesamaan dengan contoh dan identitas lain adalah masalah atribusi yang perlu diperiksa, **bukan kesimpulan pelanggaran akademik**. Kolom kosong berarti tidak ada tautan dalam data ini, bukan bukti tugas tidak pernah dikerjakan. Bukti tambahan yang disebut adalah log/artefak yang sudah ada; tidak diminta tugas baru.

'''
summary=[intro,'## Cakupan pemeriksaan\n',f"{counts['mahasiswa']} mahasiswa; {counts['tautan_makalah']} tautan makalah dan {counts['tautan_sesi']} tautan sesi berhasil diambil. Penilaian demonstrasi difokuskan pada laporan sesi; makalah tersedia sebagai pendukung konsep. Dari 325 slot sesi, {counts['sesi_numerik']} memperoleh nilai numerik dan {counts['sesi_bt']} BT (termasuk kolom kosong).\n",
f"CPMK 2: {counts['cpmk2_numerik']} numerik, {counts['cpmk2_bt']} BT. CPMK 4: {counts['cpmk4_numerik']} numerik, {counts['cpmk4_bt']} BT.\n",
'## Rekap individu\n\nSkor ditampilkan /4 dan nilai /100. Status T/B di bawah hanya memakai ambang **usulan** 3/4: T = tercapai agregat, B = belum tercapai agregat. BT berbeda dari B.\n',
'| NIM | Mahasiswa | CPMK 2 /4 | Nilai /100 | Status | CPMK 4 /4 | Nilai /100 | Status | Sesi profesional terukur /4 |\n|---|---|---:|---:|---|---:|---:|---|---:|']
for r in results:
    a=r['cpmk2'];b=r['cpmk4'];st=lambda c:'BT'if c['skor_4']is None else'T'if c['skor_4']>=3 else'B'
    summary.append(f"| {r['nim']} | [{esc(r['nama'])}](detail-penilaian-uts.md#nim-{r['nim']}) | {fmt(a['skor_4'])} | {fmt(a['nilai_100'])} | {st(a)} | {fmt(b['skor_4'])} | {fmt(b['nilai_100'])} | {st(b)} | {b['sesi_terukur']}/4 |")
summary+=['\n## Temuan yang memerlukan moderasi\n',
'- Template kosong dan contoh dengan identitas Ali Baba tidak diberi skor untuk pemilik baris CSV. Satu berkas Eka Suci pada 3b identik dengan 3a; dihitung sekali.\n- Contoh hipotetis Michelle 3b dan contoh Daffa 2b yang menyebut transkrip asli tidak tersedia berstatus BT.\n- Naufal hanya menyediakan ringkasan; beberapa sesi Pelangi, Banu, Ariya, Davindra, Ragawa dan Mouristio memiliki dimensi BT karena ucapan/segmen yang dibutuhkan tidak tersedia atau berkas terputus.\n- Fathir 3a/3b berisi pendampingan rekan mengolah data, bukan customer sebagaimana judul sesi. Bukti tetap relevan pada 4.1 profesional, tetapi tidak membuktikan cakupan pelanggan.\n- Cecilia 3b memuat konflik merge dan transkrip identitas lain; hanya bagian Cecilia yang dinilai.\n- Prioritas moderasi: periksa atribusi dan log asli yang sudah ada; lalu kalibrasi skor 2/3/4 pada sampel dialog, khususnya validasi dugaan, batas klaim solusi, dan perbedaan rencana dengan adaptasi yang didemonstrasikan. Tidak dibuat tugas tambahan.\n',
'Rincian enam skor, petikan sumber, alasan, BT, bobot administratif, serta adaptasi lintas sesi tersedia di [detail penilaian](detail-penilaian-uts.md). Data terstruktur tersedia di [JSON](hasil-penilaian-uts-cpmk2-cpmk4.json).\n']
(B/'hasil-penilaian-uts-cpmk2-cpmk4.md').write_text('\n'.join(summary),encoding='utf-8')

detail=['# Detail penilaian UTS per mahasiswa\n',
'Usulan AI untuk moderasi dosen, 10 Desember 2026. Baca [metode, pemetaan dan keterbatasan](hasil-penilaian-uts-cpmk2-cpmk4.md). D1–D6 sesuai urutan rubrik. Petikan di bawah adalah potongan teks sumber, bukan rekonstruksi giliran yang hilang. Narasi pihak ketiga dalam sumber tidak diperlakukan sebagai kutipan langsung mahasiswa. Skor parsial tidak digunakan menghitung nilai sesi.\n']
for r in results:
    detail +=[f'<a id="nim-{r["nim"]}"></a>\n',f'## {r["nim"]} — {r["nama"]}\n',f"[Repo pada CSV]({r['repo']})\n",
      f"Makalah: {r['makalah']['status']}. "+(f"[Sumber makalah]({r['makalah']['url']})."if r['makalah']['url']else'')+' Nilai makalah BT; tidak digabungkan ke demonstrasi.\n']
    for s in r['sesi']:
        detail +=[f"### {s['sesi']} — {s['status']}\n",
                  (f"[Artefak sumber]({s['url']})"if s['url']else'Tidak ada tautan pada CSV.')+f" Sasaran paket lokal: {s['target_paket_lokal'] or 'tidak terbaca'}.\n",
                  f"**Catatan penilai:** {s['catatan']}\n",
                  '| Dimensi | Skor /4 | Alasan operasional (dibaca bersama catatan/petikan sesi) |\n|---|---:|---|']
        for i,v in enumerate(s['scores']):
            reason='Bukti dimensi belum cukup; tidak diubah menjadi nol atau dihapus dari rumus sesi.'if v is None else LEVELS[i][v]
            detail.append(f'| D{i+1}. {DIMS[i]} | {v if v is not None else "BT"} | {reason} |')
        detail.append(f"\nJumlah /24: {s['jumlah_24']if s['jumlah_24']is not None else'Belum dihitung'}; skor /4: {fmt(s['skor_4'])}; nilai /100: **{fmt(s['nilai_100'])}**.\n")
        if s['petikan']:
            detail.append('**Petikan untuk audit catatan di atas:**\n')
            for p in s['petikan']:detail.append(f"- {p['locator']}: {esc(p['excerpt'])}")
            detail.append('')
    detail +=['### Rekap kompetensi dan administratif\n',
      '| Komponen | Skor /4 | Nilai /100 | Cakupan/keterangan |\n|---|---:|---:|---|']
    for c in [2,4]:
        a=r[f'cpmk{c}'];detail.append(f"| CPMK {c} dari UTS | {fmt(a['skor_4'])} | {fmt(a['nilai_100'])} | {a['status']}; {a['sesi_terukur']}/{a['sesi_diharapkan']} sesi; {a['cakupan_sub_cpmk']}/3 sub-CPMK |")
    for k in [1,2,3]:detail.append(f"| Ringkasan Kasus {k} | — | {fmt(r['kasus'+str(k)])} | Rata-rata hanya jika semua sesi kasus sah |")
    detail +=['\n| Komponen UTS administratif | Bobot | Nilai /100 | Kontribusi pada UTS |\n|---|---:|---:|---:|','| Makalah | 10% | BT | Belum dihitung |']
    for s in r['sesi']:detail.append(f"| {s['sesi']} | 18% | {fmt(s['nilai_100'])} | {fmt(s['nilai_100']*.18 if s['nilai_100']is not None else None)} |")
    detail+=['| Nilai akhir UTS | 100% | **Belum dihitung** | Makalah dan seluruh sesi wajib sah; tidak dinormalisasi |\n',
       '**Perbandingan adaptasi:** rujuk catatan 2a versus 2b untuk rekan kerja dan 3a versus 3b untuk pelanggan. Perbedaan strategi tidak diberi skor tambahan; bila salah satu sesi BT, transfer lintas kedua target belum dapat disimpulkan. Segmen yang tidak berisi customer dicatat pada sesi terkait.\n',
       '**Prioritas moderasi:** untuk sesi BT, periksa log asli/versi lengkap atau atribusi artefak yang sudah ada. Untuk sesi numerik, gunakan catatan penilai untuk mengkalibrasi bukti validasi, akurasi klaim dan respons adaptif. Tidak diperlukan tugas baru. Nilai ketercapaian agregat tetap dibatasi konteks UTS yang benar-benar terlihat.\n']
(B/'detail-penilaian-uts.md').write_text('\n'.join(detail),encoding='utf-8')

manifest={'tanggal':'2026-12-10','files':{},'counts':counts,
          'source_counts':dict(collections.Counter(r['kind']for r in SOURCES)),
          'nilai_resmi':False,'input_csv_modified':False}
for p in [ROOT/'peserta.csv',ROOT/'rubrik.md',pathlib.Path('C:/github/kipp-students/assessment/llm-assessment-prompts.md')]:
    manifest['files'][str(p)]=hashlib.sha256(p.read_bytes()).hexdigest()
(B/'audit-manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(counts,ensure_ascii=False))
