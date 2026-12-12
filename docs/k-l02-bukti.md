# K-L02 | Bukti pembelajaran dan protokol uji

Muhammad Orkhan · 18225091 · vescentongit · Tim 02 · [Modul](../topics/01-ai-learning/01-knowledge/01-01-02-k-l02.qmd) · [Deck publik sebelum revisi lokal](https://vescentongit.github.io/kipp-students/portfolio/UAS/deck-k-l02.html) · [Sumber deck lama](https://github.com/vescentongit/kipp-students/blob/597e7878464dfec0cddf6fa46582419f2897453d/portfolio/UAS/deck-k-l02.qmd) · [Sumber paper](https://github.com/vescentongit/kipp-students/blob/597e7878464dfec0cddf6fa46582419f2897453d/portfolio/UAS/paper-k-l02.qmd)

## Dari wawancara ke keputusan desain

Persona gabungan dari [ringkasan R01–R03, 6 Desember](https://github.com/azral1962/kipp-triune-academic-commons/blob/2c7ec02b197aed5cd8f33539a2b49ed754b1fbe5/topics/01-ai-learning/04-case-studies/01-04-01-c-l01.qmd#L49-L55) menggambarkan mahasiswa yang belum belajar probabilitas formal di perkuliahan, membutuhkan contoh konkret dan cenderung menafsirkan persentase sistem sebagai peluang kejadian. Tirta, Athaillah dan Rosianna melakukan wawancara. Kemampuan membaca pecahan adalah prasyarat modul. Jalur bagi mahasiswa yang sudah hafal rumus adalah pilihan desain tambahan. Jangan menyamakan kode responden wawancara dengan kode peserta uji.

| Kebutuhan dan asal | Keputusan | Alasan | Cara memeriksa |
|---|---|---|---|
| Contoh konkret, R01–R03 | Kotak pilihan sebelum notasi | Syarat membatasi siapa yang mungkin terambil | Minta pemula menunjuk 8 dan 18 tanpa rumus |
| Menafsirkan persentase alat, R01–R03 | Pasangkan 8/10 dengan 8/26 | Pembilang sama dapat menutupi pembalikan syarat | Minta pertanyaan yang cocok untuk setiap pecahan |
| Mendeteksi hafalan, hipotesis desain | Pembaca lancar mulai dari soal 2 | Prevalensi berubah saat kemampuan alat tetap | Jelaskan 16/(16+16) tanpa melihat contoh |
| Mengkritik chatbot, S4 pada C-L01 | Pisahkan arah peluang dan hitungan tanda keliru | Angka akhir benar bisa berasal dari salinan | Tes butir 2 harus memperoleh 2/2 |
| Waktu sempit, catatan U01 dan U03 | Pisahkan latihan 15 menit dan kritik 5 menit | Kekurangan waktu bisa tampak seperti kesalahan konsep | Catat menit aktual dan jawaban kosong karena waktu |

## Manfaat dan batas bukti untuk paper TAIDA (Desire)

Pilih K-L02 saat kamu bisa mengikuti contoh Bayes tetapi bingung menentukan penyebut pada soal baru. Dalam latihan 15 menit, kamu menghasilkan satu catatan kesalahan yang bisa diperiksa teman. Jawaban 8/10 dan 8/100 sama-sama keliru, tetapi langkah perbaikannya berbeda. Untuk 8/10, ganti kelompok acuan dari semua yang cacat menjadi semua yang ditandai. Untuk 8/100, keluarkan 74 komponen yang tidak ditandai. Kedua cara menghasilkan 8 dari 26. Kamu bisa menguji alasanmu tanpa akun AI dengan mengganti syarat menjadi “tidak ditandai”.

Pada 6 Desember 2026, skor empat peserta luar tim dalam [uji alur ringkas C-L01, tabel U01–U04](https://github.com/azral1962/kipp-triune-academic-commons/blob/2c7ec02b197aed5cd8f33539a2b49ed754b1fbe5/topics/01-ai-learning/04-case-studies/01-04-01-c-l01.qmd#proses-pengujian-dan-data) naik dari rata-rata 3 menjadi 7,5/10. Dua peserta memenuhi semua kriteria. Skor akhir kritik chatbot hanya 1, 1, 0, 1 dari maksimum 2. Waktu yang sempit dapat memengaruhi hasil. Menyalin koreksi AI juga bisa menyamarkan kekeliruan. Karena itu, tulis alasan sendiri lalu periksa dengan tabel. Sampel kecil dan beberapa artefak digunakan bersama. Efek tersendiri K-L02 serta daya ingat jangka panjang masih belum diketahui.

**Hitung ulang dari C-L01.** Skor awal (4 + 1 + 2 + 5)/4 = 3 dan akhir (7 + 8 + 6 + 9)/4 = 7,5. U02 dan U04 memenuhi nilai akhir minimal 8, transfer 2/2 dan gain ternormalisasi minimal 0,5. U01 dan U03 mencapai gain 0,5 tetapi belum mencapai ambang akhir dan transfer. Perbedaan formulir, waktu dan latihan berulang juga dapat memengaruhi skor. Data ini mendukung prioritas latihan kritik, tanpa mengisolasi pengaruh K-L02.

## Uji baca dan latihan K-L02 · 12 Desember 2026 {#uji-baca}

Menurut ringkasan Muhammad Orkhan, dua teman di luar Tim 01 dan Tim 02 (Teman A dan Teman B) membaca modul K-L02 dan mengerjakan latihannya. Keduanya menilai modul baik dan mudah dipahami. Ringkasan ini memparafrasakan umpan balik mereka.

**Keputusan penulis.** Saya mempertahankan isi dan urutan latihan karena kedua pembaca dapat mengikuti penjelasan menurut penilaian mereka sendiri dan tidak ada usulan perubahan spesifik yang dilaporkan. Saya belum dapat menyimpulkan apakah keduanya memilih penyebut yang benar atau mampu mengkritik jawaban AI. Untuk memeriksanya, saya perlu membandingkan alasan tertulis mereka pada dua soal yang setara.

**Batas bukti.** Ringkasan tidak memuat jawaban per butir, skor awal dan akhir, waktu, tingkat keyakinan atau penggunaan bantuan. Kedua peserta ini tidak dimasukkan ke perhitungan C-L01 maupun tabel skor A/B.

## Protokol pretest dan posttest K-L02 · Belum ada hasil A/B

Gunakan sesi terpisah dari asesmen C-L01. Rekrut minimal dua mahasiswa di luar Tim 01–02 yang memahami persentase. Minta persetujuan sukarela dan izinkan berhenti kapan saja. Catat kode acak, tanggal dan SHA modul. Jangan simpan identitas atau isi percakapan pribadi. Pengamat memegang kunci dan memberikan satu formulir pada satu waktu.

1. **Tes awal (5 menit).** Berikan A kepada peserta pertama, B kepada peserta kedua. Lanjutkan bergantian. Kumpulkan jawaban tanpa membahasnya.
2. **Latihan (15 + 5 menit).** Gunakan hanya K-L02, termasuk kritik simulasi. Catat waktu aktual, kapan kunci dibuka, langkah yang membingungkan dan bantuan. Jika peserta macet, tanyakan “Bagian mana yang perlu dibaca ulang?” Catat bantuan substantif sebagai pengerjaan terbimbing.
3. **Tes akhir (5 menit).** Tukar formulir. Kedua tes dikerjakan tanpa modul, teman, AI atau kunci. Kalkulator sederhana boleh pada keduanya. Jangan memberikan petunjuk saat tes.
4. **Dialog (3 menit).** Tanyakan “Bagaimana kamu memilih penyebut?” dan “Bagian mana yang akan kamu ubah?” Catat parafrasa anonim, konfirmasikan kepada peserta, baru bahas kesalahan. Minta peserta menyebut strategi berikutnya.

### Bahan pengamat

Cetak [lembar A](k-l02-tes-a.md) dan [lembar B](k-l02-tes-b.md) secara terpisah. Bagikan hanya lembar yang sedang dikerjakan. Simpan hasil di luar repositori. Catat persetujuan lisan sebelum mulai. Tanpa persetujuan, hentikan dan jangan simpan data. Minta izin terpisah sebelum memublikasikan ringkasan anonim. Hapus lembar mentah setelah verifikasi sesuai kesepakatan peserta.

Sesi berlangsung sekitar 33 menit. Tanpa AI sepanjang sesi, termasuk saat latihan. Pakai hanya klaim simulasi tercetak. Jangan buka dokumen pengamat selama tes. Pada kedua formulir, urutannya sama, yaitu menghitung dari kelompok bertanda, mengkritik arah peluang, lalu mentransfer ke proporsi baru. A naik dari 20% ke 40%, B turun dari 40% ke 20%. Kesetaraan rancangan belum menjamin kesetaraan kesulitan.

<details>
<summary>Kunci pengamat dan keputusan revisi</summary>

| Butir | A | B | Dua indikator, masing-masing 1 poin |
| --- | --- | --- | --- |
| 1 | 15/(15+20) = 42,86% | 20/(20+15) = 57,14% | Nilai benar dan penyebut dijelaskan sebagai semua yang ditandai beserta kedua jumlahnya |
| 2 | 75% dari spam ditandai, 20 surel biasa ikut ditandai | 50% dari buku rusak ditandai, 15 buku utuh ikut ditandai | Arah terbalik diidentifikasi dan kelompok non-target yang ditandai disebut |
| 3 | 30/(30+15) = 66,67%, naik | 10/(10+20) = 33,33%, turun | Nilai baru benar dan perubahan dijelaskan lewat proporsi awal target pada kinerja alat tetap |

Terima pecahan ekuivalen atau pembulatan tepat. Beri 0 untuk indikator salah atau kosong. Pisahkan keyakinan dari skor. Tandai arah terbalik, seluruh populasi, tanda keliru terabaikan atau proporsi awal diabaikan berdasarkan alasan tertulis. Jika alasan kosong, catat “belum dapat ditentukan”.

Target lokal per peserta ialah minimal 5/6 pada tes akhir dengan butir 1 dan 2 penuh tanpa bantuan. Laporkan skor awal, akhir, selisih dan jumlah yang mencapai target dari seluruh peserta. Skor tinggi sejak awal menunjukkan pemeliharaan bila tetap tinggi. Jangan menyimpulkan peningkatan dari skor akhir saja. Bila salah satu dari dua peserta pertama gagal, telusuri butir yang gagal, revisi petunjuk terkait dan uji ulang dengan peserta baru. Formulir belum dikalibrasi.

</details>

### Tindak lanjut yang ditetapkan sebelum uji

- Jika penyebut salah dengan keyakinan tinggi, minta peserta menggambar siapa yang masuk kotak. Bila arahnya terbalik, revisi kalimat syarat. Bila kelompok baik hilang, sorot tanda keliru di tabel.
- Jika kritik hanya menyebut hasil, pecah instruksi menjadi “Apa arti persentase alat?” dan “Berapa yang ikut ditandai?”. Bila waktu habis, tandai butir kosong dan pisahkan temuan waktu dari diagnosis konsep.
- Jika transfer gagal meski kritik benar, bandingkan dua tabel dengan kinerja alat sama. Jika seluruh peserta berhasil, pertahankan versi dan uji konteks baru sebelum memperluas klaim.
- Catat saran yang tidak diterapkan dan alasannya. Pisahkan hasil terbimbing dari hasil mandiri, laporkan peserta yang berhenti secara agregat dan jangan imputasi skor. Pakai versi baru dan peserta baru untuk uji ulang.

### Lembar pencatatan kosong

Gunakan [CSV kosong](k-l02-hasil.csv) satu baris per tahap per peserta. Catat skor butir 0–2, keyakinan rendah/sedang/tinggi dan menit aktual. Cocokkan kode untuk menghitung selisih akhir dikurangi awal. Simpan umpan balik yang sudah dikonfirmasi pada baris akhir.

| Kode, tanggal, SHA, urutan | Skor tiap butir awal → akhir, selisih total | Keyakinan dan miskonsepsi | Menit, bantuan, kendala | Saran, keputusan dan alasan | Sebelum → sesudah, commit, uji ulang |
| --- | --- | --- | --- | --- | --- |

### Batas verifikasi

Pemeriksaan teknis memeriksa render dan tautan. Perhitungan ulang kasus sintetis menghasilkan 8/26, 2/74 dan 16/32. Tes A menghasilkan 15/35 lalu 30/45. Tes B menghasilkan 20/35 lalu 10/30. Ini pemeriksaan kunci, bukan data peserta. Skor peserta yang tersedia berasal dari paket bersama C-L01. Uji baca K-L02 menghasilkan umpan balik kualitatif. CSV untuk pengukuran A/B tetap kosong.

## Jejak review sampai 12 Desember 2026

- **K-L01, Tim 01.** Pada 6 Desember Orkhan memeriksa 9/108 dan 40/135 lalu [mengusulkan agar peserta menjawab sebelum melihat kunci](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#discussion_r4817041339). [Farrel menanggapi](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#discussion_r4817378533). [Revisi 16966b5](https://github.com/azral1962/kipp-triune-academic-commons/commit/16966b5b0d18bb12a7e04586c320e4f1763c7905) melipat kedua kunci dan meminta kelompok penyebut pada soal kedua.
- **Pemeriksaan ulang 7 Desember.** [Orkhan mengonfirmasi perubahan](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#pullrequestreview-6214436378) dan meminta audiens eksplisit, tautan bukti yang dapat dibuka serta catatan review. [Respons Rosianna](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#issuecomment-7473675881) dan [revisi a6d3593](https://github.com/azral1962/kipp-triune-academic-commons/commit/a6d3593faf610b5c28be421b1950dd2dcebbac81) menunjukkan tambahan target pembaca, akses langsung ke transkrip S-L01 dan data C-L01 serta pengisian riwayat review melalui [#71](https://github.com/azral1962/kipp-triune-academic-commons/pull/71). Orkhan mengulas, penulis K-L01 dan tim menindaklanjuti.
- **K-L02.** [#53](https://github.com/azral1962/kipp-triune-academic-commons/pull/53) diajukan ambreluee untuk modul tulisan Orkhan. Permintaan ke Tim 03 belum mendapat komentar di PR. Revisi mandiri ini menambah diagnosis per penyebut, kritik chatbot dan dua tes pada versi yang sebelumnya hanya memberi latihan dan petunjuk observasi umum. Setelah ada review, tautkan komentar, keputusan beserta alasan, perubahan, SHA dan pemeriksaan ulang.
- **Karya bersama.** [#61](https://github.com/azral1962/kipp-triune-academic-commons/pull/61) memuat data C-L01. [Usulan sumber di #63](https://github.com/azral1962/kipp-triune-academic-commons/pull/63#discussion_r4819825286) berasal dari MOorrRRrr dan [diterapkan melalui #71](https://github.com/azral1962/kipp-triune-academic-commons/commit/7db754dc1f8bc8aeb3e3104d97e9fea6dd9f5e18). Penyusun awal Learning Path adalah Rosianna dan Winda.

Codex membantu merancang instrumen dan merangkum bukti. Penulis perlu meninjau draf dan menjalankan pengukuran A/B sesuai [panduan mutu UAS](https://azral1962.github.io/kipp-uas-2026/chapters/04-penjaminan-mutu-dan-etika-ai.html).

## Kontribusi dan keputusan yang bisa diperiksa

| Lokasi | Sebelum dan risiko | Tindak lanjut dan pemeriksaan |
|---|---|---|
| [Review awal #23](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#pullrequestreview-6211025180) | Kunci langsung terlihat sehingga jawaban mandiri sulit dibedakan dari salinan | Usulan diterima. Dua bagian lipat dan instruksi penyebut diperiksa kembali pada review kedua di atas. |
| [Transkrip](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#discussion_r4819898990) dan [tabel hasil](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#discussion_r4819898994) | Tautan relatif pada versi PR membuka templat sehingga klaim sulit dicek | Penulis menambahkan akses langsung melalui #71. Periksa [bukti dan riwayat versi gabungan](https://github.com/azral1962/kipp-triune-academic-commons/blob/2c7ec02b197aed5cd8f33539a2b49ed754b1fbe5/topics/01-ai-learning/01-knowledge/01-01-01-k-l01.qmd#L149-L161). |
| [Catatan review](https://github.com/azral1962/kipp-triune-academic-commons/pull/23#discussion_r4819898996) dan review kedua | Audiens tersirat dan riwayat kosong | Usulan diterima agar pembaca dapat menilai relevansi dan atribusi. Versi gabungan memuat target pembaca dan riwayat. |
| [K-L02 awal](https://github.com/azral1962/kipp-triune-academic-commons/commit/a5cd7f47c4bed7d6d11081ef260370077586d14a) dan [#76](https://github.com/azral1962/kipp-triune-academic-commons/pull/76/files) | Kunci sudah benar tetapi belum membedakan tindak lanjut tiap penyebut | Revisi mandiri 912421b menambah diagnosis, kritik dan tes. Revisi lokal berikutnya memisahkan lembar peserta agar kunci tidak ikut dibagikan. |
| [Learning Path awal #63](https://github.com/azral1962/kipp-triune-academic-commons/pull/63) dan [selisih #77](https://github.com/azral1962/kipp-triune-academic-commons/pull/77/files) | Penulis awal Rosianna dan Winda. Catatan diagnosis belum menjadi masukan eksplisit untuk latihan berikutnya | Usulan Orkhan 7fdfbc6 membawa catatan dari sesi 1 ke latihan, transfer dan refleksi. Periksa durasi 55 + 60 + 50 = 165 menit. Tidak ada perubahan baru pada berkas bersama dalam putaran ini. |

**Status 12 Desember 2026.** #23, #53, #61 dan #63 sudah digabung. #76 dan #77 ditutup oleh vescentongit tanpa merge dan tanpa alasan tertulis pada diskusi yang diperiksa. Commit lokal 6aece4d menggabungkan kedua usulan untuk validasi. [CI #76](https://github.com/azral1962/kipp-triune-academic-commons/actions/runs/48929346840/job/150487497625) dan [CI #77](https://github.com/azral1962/kipp-triune-academic-commons/actions/runs/48929503694/job/150488012491) gagal pada lima artefak yang juga gagal di upstream a4caeb8. Tidak ada bukti persetujuan revisi susulan.

### Permintaan review lintas tim · draf belum dikirim

Bisakah Anda mencoba soal kedua tanpa membuka kunci, lalu meninjau tiga hal berikut? Sebutkan bagian yang diperiksa dan satu contoh perbaikan bila perlu.

1. Apakah petunjuk 8/10 dan 8/100 membuat Anda memilih langkah berbeda? Apa yang masih ambigu?
2. Apakah koreksi chatbot yang hanya menyebut 50% layak mendapat nilai penuh? Uji terhadap dua indikator alasan.
3. Apakah waktu 15 menit cukup untuk latihan inti? Langkah mana yang sebaiknya dipersingkat tanpa membocorkan kunci?

**Pemeriksaan manusia tertunda.** Penulis perlu menghitung ulang secara independen, membuka rujukan, mencocokkan atribusi dan menandai versi yang ditinjau. Untuk setiap tanggapan baru, catat tautan, parafrasa yang dikonfirmasi, keputusan dan alasan, perubahan sebelum/sesudah, SHA serta hasil pemeriksaan ulang. Jangan mencatat persetujuan sebelum reviewer menyatakannya.
