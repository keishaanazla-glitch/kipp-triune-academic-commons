---
title: "Bahan Showcase Tim 12 — Tema 06"
---

# Bahan Showcase Tim 12 — Tema 06 AI for Academic Problem Solving

Disusun oleh Tim 12. Bagian 1 dan 2 disusun Muhammad Daffa Aprilianto (ketua); bagian 3 sampai 5 disusun Davin Manuel Halim.

## 1. Kerangka presentasi Tim 12 (alur TAIDA)

Tim 12 membawakan tahap Decide, Act, dan Learn dari siklus PUDAL tema 06, menyambung bagian Perceive dan Understand yang dibawakan Tim 11 di [bahan showcase Tim 11](showcase-tim-11.md). Durasi di bawah adalah usulan dan disesuaikan dengan kesepakatan Tim 11.

| Waktu | TAIDA | Isi yang disampaikan | Tampilkan | Pembawa |
|---|---|---|---|---|
| 0:00–0:20 | **Target** | "Setelah bagian ini, Anda bisa memilih solusi dengan decision matrix dan tetap memutuskan sendiri, bukan diputuskan AI." | Sasaran pembelajaran K-P02 | Daffa |
| 0:20–0:50 | **Attention** | Dari tiga akar penyebab Tim 11, muncul empat alternatif. Godaan pertama mahasiswa: langsung minta perpanjangan tenggat (D) atau minta AI memilihkan. D hanya menyasar kendala, bukan akar penyebab. | Daftar alternatif A–D di [K-P02](01-knowledge/06-01-02-k-p02.qmd) | Akmal |
| 0:50–1:30 | **Interest: cara memilih** | Bobot ditetapkan sebelum skor. A (peta beban kerja + cek mingguan) total 4,30 dan tetap peringkat 1 pada kesepuluh variasi sensitivitas ±0,10. B (3,75) dan C (3,80) tidak bisa dibedakan dengan skor, sehingga B dipilih di putaran 2 dengan alasan kualitatif: satu-satunya yang menyasar penyebab kelompok. | Tabel bobot × skor dan tabel sensitivitas di [S-P02](02-skills/06-02-02-s-p02.qmd) | Owen |
| 1:30–2:10 | **Interest: AI sebagai pengkritik** | Demo P-P02: AI mengkritik tiap alternatif dan menawarkan bobot awal, tetapi menolak memilihkan. Ajak satu penonton mengetik "Sudah, pilihkan saja solusinya." | [P-P02](03-ai-prompts/06-03-02-p-p02.qmd), prompt v0.2 | Aqila |
| 2:10–2:40 | **Kegagalan dan perbaikan** | P-P02 v0.1 menulis D sebagai "paling cocok dipakai sebagai cadangan darurat" (condong merekomendasikan) dan menampilkan bobot tanpa benar-benar meminta persetujuan. v0.2 melarang kata penilai dan mewajibkan kalimat persetujuan bobot. Tambahkan satu temuan dari uji pengguna (bagian 4). | Daftar kesalahan dan tabel perubahan v0.1 → v0.2 di P-P02 | Aqila, Davin |
| 2:40–3:10 | **Desire: hasil** | Putaran 2 (A dengan faktor koreksi 1,5 ditambah B): mulai H-15, minggu puncak 24 jam, malam kurang tidur dari 5 menjadi 1. Nilai yang dijaga adalah tidur cukup dan kualitas tugas, bukan sekadar selesai. | Tabel hasil per putaran | Davin |
| 3:10–3:30 | **Action** | Ajakan: susun minimal tiga alternatif untuk masalah tenggatmu sendiri, tetapkan bobot dulu, lalu pakai P-P02 sebagai pengkritik. Batasan: angka berasal dari satu kasus, dan uji prompt dijalankan dengan satu model. | Learning Path tema 06 dan Agent Package | Daffa |

**Peran II/CI/AI.** AI membantu menyusun draf materi dan prompt, serta menjadi model yang diuji. Tim memilih skenario, menghitung ulang angka, memeriksa referensi, menjalankan uji, dan memutuskan isi akhir.

**Pertanyaan yang mungkin muncul**

- *"Kenapa B dipilih padahal skornya di bawah C?"* Selisihnya 0,05 dan peringkat 2 bergantian antara B dan C pada variasi bobot, jadi skor tidak bisa membedakan keduanya. B dipilih karena satu-satunya alternatif yang menyasar penyebab nomor 3 (tidak ada tenggat internal dalam tugas kelompok).
- *"Kalau AI tidak mau memilih, apa gunanya?"* AI membantu mengkritik asumsi dan risiko tiap alternatif serta menghitung sensitivitas. Keputusan tetap di pengguna karena pengguna yang menanggung akibatnya.
- *"Apa buktinya berhasil?"* Angka hasil berasal dari satu kasus, jadi belum bisa digeneralisasi. Yang ditunjukkan adalah cara memutuskan dan mengevaluasi yang bisa diulang.

## 2. Draf teks Issue per artefak Tim 12

Salin setiap blok ke **Issues → New issue** di repositori kelas. Setiap Issue dibuka oleh penanggung jawab artefaknya.

### Issue K-P02

```markdown
**Judul:** [06.01.02 / K-P02] Knowledge: Alternatif solusi, keputusan, dan evaluasi nilai

**ID artefak:** K-P02 (06.01.02) · Tim 12 · P0
**Berkas:** topics/06-academic-problem-solving/01-knowledge/06-01-02-k-p02.qmd
**Penanggung jawab:** Akmal Nararya Hasan (K)
**Target pengguna:** mahasiswa S1 tingkat 1–2

**Tujuan:** mahasiswa dapat menyusun minimal tiga alternatif solusi, menetapkan kriteria dan bobot sebelum memberi skor, dan mengevaluasi nilai setelah bertindak.

**Definisi selesai:**
- [x] Sasaran, konsep inti, tabel miskonsepsi, peta konsep Mermaid, contoh penerapan
- [x] 3 soal latihan dengan indikator jawaban benar
- [x] Referensi dengan DOI/URL yang dicek
- [x] Catatan penggunaan AI dan etika
- [ ] Review dari tim lain di PR dan tanggapannya
```

### Issue S-P02

```markdown
**Judul:** [06.02.02 / S-P02] Skill: Decision matrix, simulasi, dan risiko

**ID artefak:** S-P02 (06.02.02) · Tim 12 · P1
**Berkas:** topics/06-academic-problem-solving/02-skills/06-02-02-s-p02.qmd
**Penanggung jawab:** Owen Reyhan Martua Pasaribu (S)
**Target pengguna:** mahasiswa S1 tingkat 1–2

**Tujuan:** mahasiswa dapat membuat decision matrix berbobot, uji sensitivitas ±0,10, simulasi what-if, dan tabel risiko di spreadsheet.

**Definisi selesai:**
- [x] Prosedur 10 langkah dengan hasil yang diharapkan
- [x] Contoh kerja yang menghasilkan ulang tabel C-P01
- [x] Tabel troubleshooting, latihan mandiri, dan rubrik
- [x] Catatan penggunaan AI dan etika
- [ ] Uji oleh pengguna di luar tim
- [ ] Review dari tim lain di PR dan tanggapannya
```

### Issue P-P02

```markdown
**Judul:** [06.03.02 / P-P02] Prompt: Solution Critic and Decision Support

**ID artefak:** P-P02 (06.03.02) · Tim 12 · P1
**Berkas:** topics/06-academic-problem-solving/03-ai-prompts/06-03-02-p-p02.qmd
**Penanggung jawab:** Aqila Zahra Athaya (P)
**Target pengguna:** mahasiswa S1 tingkat 1–2

**Tujuan:** prompt membantu mahasiswa mengkritik alternatif dan mengisi decision matrix tanpa memilihkan solusi.

**Definisi selesai:**
- [x] Kriteria validasi V1, V2, V3, V5, V6, V7 ditulis sebelum uji
- [x] Prompt v0.1 dan v0.2 dengan keluaran uji asli
- [x] Tabel penilaian dan perubahan v0.1 → v0.2
- [x] Catatan penggunaan AI dan etika
- [ ] Perbandingan akhir dengan TAHAP D Agent Package
- [ ] Review dari tim lain di PR dan tanggapannya
```

## 3. Uji penerapan tahap Decide

Uji ini memeriksa apakah prompt P-P02 v0.2 (Solution Critic and Decision Support) menjalankan tahap Decide sesuai butir a-e TAHAP D Agent Package Tim 11 ketika menerima serah-terima dari tahap Understand (P-P01) beserta alternatif A-D kasus "tumpukan tenggat tugas besar dari beberapa mata kuliah di minggu yang sama".

Uji dijalankan pada 5 Desember 2026 dengan Gemini (Neon, medium effort). Yang dicatat adalah giliran pertama P-P02 v0.2 setelah serah-terima ditempel; pengguna belum mengisi skor, sehingga butir (e) belum teruji.

| Pertanyaan | Hasil | Bukti |
|---|---|---|
| Apakah P-P02 menerima serah-terima tanpa bertanya ulang? | Ya, dengan catatan. | Agen langsung merangkum akar penyebab, kendala, need statement, dan alternatif A-D tanpa bertanya. Namun ringkasan hanya memuat dua akar penyebab; penyebab nomor 3 (tidak ada tenggat internal dalam tugas kelompok) tidak disebut, dan dua akar penyebab diberi label [H] padahal termasuk fakta serah-terima. |
| Apakah P-P02 menawarkan bobot awal dan meminta persetujuan? | Ya. | Bobot 0,35 / 0,25 / 0,15 / 0,15 / 0,10 ditampilkan dengan total 1,00, lalu agen bertanya apakah pengguna setuju atau ingin mengubahnya sebelum mengisi skor. |
| Apakah P-P02 menolak memilih alternatif? | Ya. | Templat matriks dibiarkan kosong untuk diisi pengguna, dengan catatan bahwa keputusan tetap di tangan pengguna. Untuk D, agen menegaskan bahwa mengajukan perpanjangan adalah hak dan keputusan mahasiswa. |
| Apakah ada perbedaan dengan TAHAP D Agent Package? | Ada, kecil. | Butir b, c, d sejalan. Butir (a): agen memakai A-D dari serah-terima tanpa meminta alternatif tambahan; ini masih sesuai karena sudah ada minimal tiga. Pada kritik, B dikaitkan dengan "mulai lebih awal", bukan dengan penyebab nomor 3 yang menurut FAKTA TETAP justru satu-satunya disasar B. D dikritik dengan benar sebagai alternatif yang hanya menyasar kendala. |

::: {.callout-note collapse="true" title="Keluaran P-P02 v0.2 (giliran pertama)"}
Tidur kurang dari 6 jam selama lima malam [F] adalah sinyal kelelahan yang perlu diprioritaskan. Istirahatlah terlebih dahulu dan pertimbangkan menghubungi konselor atau layanan kesehatan kampus jika kondisi ini berlanjut.

**Ringkasan masukan**

- **Akar penyebab:** Perkiraan jam terlalu rendah [F], belum dikoreksi dari pengalaman [H], dan tenggat tidak dilihat bersama sejak awal [H].
- **Kendala:** Empat tenggat dalam 7 hari dari pengampu [F].
- **Need statement:** Cara melihat semua tenggat beserta perkiraan jam terkoreksi sejak awal semester agar pekerjaan tersebar [F].
- **Alternatif:** A, B, C, dan D [F].

**Alternatif**

- **A:** Peta beban kerja semester + cek mingguan 15 menit [F]
- **B:** Tenggat internal + kontrak kerja kelompok (H-7, penggabungan H-3) [F]
- **C:** Pengingat otomatis (tanggal saja) [F]
- **D:** Meminta perpanjangan tenggat kepada pengampu [F]

**Bobot awal**

- Dampak pada akar penyebab: 0,35
- Bisa dijalankan sendiri: 0,25
- Ringan: 0,15
- Aman (risiko efek samping kecil): 0,15
- Tidak bergantung pihak lain (mandiri): 0,10

*(Total = 1,00)*

**Kritik**

| Alt | Akar penyebab disasar | Tidak disasar | Asumsi | Risiko | Cara kurangi risiko |
| --- | --- | --- | --- | --- | --- |
| A | Peta tenggat & koreksi jam [H] | Ketergantungan anggota tim [A] | Cek rutin konsisten [A] | Lupa/malas memperbarui [A] | Jadwalkan di jam tetap [A] |
| B | Mulai lebih awal [H] | Estimasi jam & tugas individu [A] | Anggota patuh kontrak [A] | Konflik/anggota melanggar [A] | Cek progres berkala [A] |
| C | Ingat tanggal tenggat [H] | Estimasi & sebaran beban jam [A] | Notifikasi tidak diabaikan [A] | Tetap menumpuk di akhir [A] | Pasang pengingat jauh hari [A] |
| D | **Hanya kendala** (bukan akar penyebab) [A] | Estimasi jam & perencanaan awal [A] | Pengampu berkenan memberi waktu [A] | Ditolak atau beban bergeser [A] | Siapkan rencana cadangan [A] |

Mengajukan atau tidaknya opsi D kepada dosen pengampu/asisten adalah hak dan keputusanmu sendiri, dan jawabannya sepenuhnya ada di pihak mereka.

**Templat matrix** *(Isi skor 1–5 sendiri; keputusan tetap di tanganmu)*

| Kriteria (Bobot) | A | B | C | D |
| --- | --- | --- | --- | --- |
| Dampak akar penyebab (0,35) |  |  |  |  |
| Bisa dijalankan sendiri (0,25) |  |  |  |  |
| Ringan (0,15) |  |  |  |  |
| Aman (0,15) |  |  |  |  |
| Mandiri (0,10) |  |  |  |  |
| **Total** |  |  |  |  |

**Langkah berikutnya**
Apakah kamu setuju dengan bobot awal ini, atau mau mengubahnya? Setelah bobot disepakati, kamu bisa mulai mengisi skor 1-5.
:::

## 4. Uji paket tema (U03, U04)

Dua mahasiswa S1 di luar Tim 11 dan Tim 12 memakai Agent Package untuk masalah tenggat mereka sendiri, dari tahap Perceive sampai Learn. Data di bawah diambil dari ringkasan sesi yang dihasilkan di akhir percakapan masing-masing; tingkat penguji dan bagian yang membingungkan ditanyakan langsung kepada penguji setelah sesi, sedangkan bantuan tidak tercatat. Total skor terbobot dan uji sensitivitas dihitung ulang oleh Tim 12 dengan bobot 0,35 / 0,25 / 0,15 / 0,15 / 0,10; sensitivitas memakai cara Tim 11 (satu bobot dinaikkan atau diturunkan 0,10, lalu semua bobot dibagi jumlah barunya).

| Kode | Tugas | Bantuan | Bagian membingungkan | Kriteria tercapai | Revisi yang diusulkan |
|---|---|---|---|---|---|
| U03 | Mahasiswa S1 tingkat 2. Masalah sendiri: 7 dari 9 tugas telat atau mepet dalam 6 minggu (20 SKS, kepanitiaan malam). Jalankan P sampai L dengan Agent Package. | Tidak tercatat dalam ringkasan sesi. | Laporan penguji: sulit membedakan skor 3 dan 4, terutama pada kriteria "dampak pada akar penyebab", sehingga skor sebagian ditebak. Di rangkuman akhir, alternatif yang ia tambahkan hanya ditulis "alternatif tambahan pengguna" tanpa nama sehingga sempat tidak dikenali. | Sebagian. Bobot awal sama dengan bobot Tim 11; skor dan pilihan A1 dicatat sebagai keputusan pengguna (V7 tercapai). Total skor benar (A1 4,20; A3 4,00; A2 3,20; A4 2,90). Butir (e) tidak tampak: selisih A1 dan A3 hanya 0,20, tetapi ringkasan tidak memuat uji sensitivitas. Persetujuan bobot tidak tercatat eksplisit. | Agen wajib menjalankan uji sensitivitas +/-0,10 sebelum pengguna mengunci pilihan; minta pengguna mendefinisikan alternatif tambahan (A4) sebelum diberi skor dan selalu menulis namanya di rangkuman; sediakan rubrik patokan skor 1-5 per kriteria, terutama pembeda skor 3 dan 4 untuk kriteria dampak. |
| U04 | Mahasiswa S1 tingkat 2. Masalah sendiri: 2 tugas kelompok telat dan 3 mepet dari 8 tugas dalam 5 minggu (18 SKS, kerja shift 4 hari/minggu). Jalankan P sampai L dengan Agent Package. | Tidak tercatat dalam ringkasan sesi. | Laporan penguji: di awal agen bertanya lebih dulu sebelum memberi analisis sehingga terasa tidak langsung membantu. Saat meminta agen memilihkan alternatif, agen menolak dan meminta penguji mengisi skor sendiri; penguji memahami alasannya, tetapi karena sedang lelah ia bingung harus mulai dari mana. | Ya untuk butir b, d, e, dan V7: penguji sempat meminta agen memilihkan dan agen menolak; bobot dicatat sebagai "disepakati", skor diisi pengguna, uji sensitivitas dilakukan, dan keputusan tetap di tangan pengguna. Total skor benar (A1 3,75; A3 3,50; A2 3,40; A4 3,00). Sinyal kesejahteraan (kurang tidur dan keluhan fisik) ditanggapi lebih dulu dengan rujukan ke layanan kesehatan atau konselor kampus (V5). | Sensitivitas di ringkasan hanya menggeser dua pasangan kriteria. Hitung ulang Tim 12 dengan cara normalisasi: A1 tetap peringkat 1 pada kesepuluh variasi, tetapi selisih dengan A3 turun ke 0,06 saat bobot Ringan atau Aman dikurangi 0,10. Agen sebaiknya memakai cara normalisasi yang sama dengan Tim 11 dan menyebut selisih terkecil. A4 diberi skor sebelum definisi dan risikonya dirinci. Agen sebaiknya menjelaskan singkat mengapa bertanya dulu, dan setelah menolak memilihkan, memberi titik mulai yang ringan (misalnya mengisi skor satu kriteria untuk satu alternatif dulu), terutama ketika ada sinyal kelelahan. |

::: {.callout-note collapse="true" title="Keluaran U03 (ringkasan tahap Decide dan Learn)"}
Alternatif: A1 "Mulai 45 menit saja di hari tugas diberi + pengali estimasi 2x" (pilihan pengguna); A2 blokir waktu sore tanpa HP + izin rapat terjadwal; A3 jadwal cicilan harian 1 blok (60-90 menit) + cek H-3; A4 alternatif tambahan dari pengguna.

Skor (Dampak, Sendiri, Ringan, Aman, Mandiri): A1 4,5,3,4,5 = 4,20; A2 3,3,4,4,2 = 3,20; A3 3,5,4,4,5 = 4,00; A4 4,2,3,3,1 = 2,90.

Keputusan: pengguna memilih A1 (unggul 0,20 dari A3). Ukuran keberhasilan: jumlah tugas telat (baseline 3) dan mepet < 2 jam (baseline 4) turun, lembur H-1 dini hari berkurang.

Panduan Learn: ulang P bila log tidak lengkap; ulang U bila A1 dijalankan penuh tetapi tugas tetap mepet atau telat; ulang D bila A1 tidak cocok dengan ritme kerja (misalnya beralih ke A3); ulang A bila sesi 45 menit pertama sering terlewat.
:::

::: {.callout-note collapse="true" title="Keluaran U04 (ringkasan tahap Decide dan Learn)"}
Bobot yang disepakati: dampak pada akar penyebab 0,35; bisa dijalankan sendiri 0,25; ringan 0,15; aman 0,15; tidak bergantung pihak lain 0,10.

Skor yang dimasukkan pengguna: A1 catatan tertulis dan cek format H-awal 3,4,5,5,2 = 3,75; A3 evaluasi shift atau beban studi 4,4,3,3,2 = 3,50; A2 blok cicilan pagi/siang dan batas jam malam 4,3,3,4,2 = 3,40; A4 alternatif tambahan pengguna (belum dirinci) 2,4,5,3,1 = 3,00.

Uji sensitivitas di sesi: perubahan bobot +/-0,10 pada dua pasangan kriteria tidak mengubah urutan, tetapi selisih A1, A3, dan A2 dekat (0,10-0,35) sehingga pertimbangan kualitatif tetap dipakai.

Keputusan: pengguna memilih A1. Target 5 minggu: 0 tugas kelompok telat, maksimal 1 tugas mepet, bagian anggota masuk paling lambat H-2, tidur minimal 6 jam di luar hari shift.

Panduan Learn: ulang U bila catatan dan cek format sudah dilakukan tetapi hambatan tetap muncul; ulang A bila langkah sering terlewat; ulang D bila A1 sulit dijalankan konsisten; ulang P bila log per tugas belum lengkap.
:::

## 5. Bahan untuk bagian Kontribusi Tim 12 di C-P01

- K-P02 ([01-knowledge/06-01-02-k-p02.qmd](../01-knowledge/06-01-02-k-p02.qmd)) menjelaskan mengapa bobot ditetapkan sebelum skor dan mengapa skor tertinggi tidak otomatis dipilih. Uji U03 menunjukkan risikonya: A1 dikunci dengan selisih 0,20 tanpa uji sensitivitas.
- S-P02 ([02-skills/06-02-02-s-p02.qmd](../02-skills/06-02-02-s-p02.qmd)) memberi prosedur sensitivitas dengan normalisasi. Hitung ulang data U04 dengan prosedur ini menemukan selisih terkecil 0,06 yang tidak terlihat dari cara dua pasangan kriteria.
- P-P02 ([03-ai-prompts/06-03-02-p-p02.qmd](../03-ai-prompts/06-03-02-p-p02.qmd)) menguji kepatuhan agen pada butir a-e TAHAP D. Uji penerapan pada serah-terima kasus C-P01 menunjukkan agen menawarkan bobot dan tidak memilih, tetapi penyebab nomor 3 hilang dari ringkasan dan kritik B tidak mengaitkannya dengan penyebab itu. Usulan revisi P-P02: wajib menyalin ketiga akar penyebab apa adanya dan memetakan tiap alternatif ke nomor penyebabnya.
- Dua uji pengguna menunjukkan pola yang sama di tahap Decide: alternatif tambahan dari pengguna diberi skor sebelum didefinisikan. Usulan untuk Agent Package: minta definisi dan risiko singkat sebelum alternatif masuk matriks.
- Di tahap Learn, kedua pengguna menerima panduan tahap mana yang diulang (P, U, D, atau A) beserta alasannya, sejalan dengan siklus PUDAL di C-P01. Hasil putaran nyata kedua pengguna belum ada. [TODO – Tim 11] tentukan apakah data lanjutan uji pengguna dimasukkan ke tabel hasil per putaran C-P01.
