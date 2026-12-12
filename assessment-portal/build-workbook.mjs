import fs from 'node:fs/promises';
import path from 'node:path';
import {Workbook,SpreadsheetFile} from '@oai/artifact-tool';
const root=path.resolve(import.meta.dirname,'..');
const dest=path.join(root,'outputs','penilaian-portal-cpmk4-20261211');
await fs.mkdir(dest,{recursive:true});
const data=JSON.parse(await fs.readFile(path.join(import.meta.dirname,'workbook-data.json'),'utf8'));
const imported=await Workbook.fromCSV(await fs.readFile(path.join(root,'peserta.csv'),'utf8'),{sheetName:'Asli'});
const csv=imported.worksheets.getItem('Asli').getUsedRange().values;
if(csv.length!==66||csv[1][0]!=='18222009'||csv[45][0]!=='07381119')throw new Error('CSV strings/order differ');
const wb=Workbook.create();
const names=['Rekap CPMK4','Penilaian','Bukti','Artefak','Metode','Sumber','Peserta'];
const sheets=Object.fromEntries(names.map(n=>[n,wb.worksheets.add(n)]));
const font='Helvetica Neue',blue='#233B50',link='#245C88';
const titles={'Rekap CPMK4':'Penilaian kontribusi proyek dan CPMK 4','Penilaian':'Skor rubrik dan agregasi CPMK 4','Bukti':'Dasar skor per kriteria dan mahasiswa','Artefak':'Inventaris 42 artefak tematik dan 6 learning path','Metode':'Rubrik, batas bukti, dan cara membaca hasil','Sumber':'Sumber bukti yang dapat ditelusuri','Peserta':'Daftar peserta asli dari peserta.csv'};
const ends={'Rekap CPMK4':'K',Penilaian:'S',Bukti:'H',Artefak:'I',Metode:'I',Sumber:'H',Peserta:'O'};
function setup(s,last,rows=100){
 const a=s.getRange(`A1:${last}${rows}`);a.format.font={name:font,size:10,color:'#222222'};a.format.verticalAlignment='center';a.format.rowHeight=14;a.format.horizontalAlignment='left';
 s.showGridLines=false;s.tabColor=s.name==='Rekap CPMK4'?blue:'#336B87';
 s.getRange('A:A').format.columnWidth=2.83203125;
 s.getRange('B2').values=[[titles[s.name]]];s.getRange(`B2:${last}2`).format.borders={bottom:{style:'thin',color:blue}};s.getRange('B2').format.font={name:font,size:14,bold:true,color:blue};s.getRange('B2').format.rowHeight=23;
 s.getRange('B3').values=[[s.name]];s.getRange('B3').format.font={name:font,size:10,color:'#666666'};
 s.getRange('A6').values=[['x']];s.getRange('A6').format.font={name:font,size:10,color:'#DDDDDD'};
 s.freezePanes.freezeRows(7);s.freezePanes.freezeColumns(3);
}
function headers(s,range,vals){s.getRange(range).values=[vals];s.getRange(range).format={fill:'#F2F2F2',font:{name:font,size:10,bold:true,color:blue},wrapText:true,horizontalAlignment:'center',verticalAlignment:'center',rowHeight:33};}
function widths(s,values){for(const [col,px] of Object.entries(values))s.getRange(`${col}:${col}`).format.columnWidthPx=px;}
function table(s,ref,name){const t=s.tables.add(ref,true,name);t.style='TableStyleLight1';t.showFilterButton=true;return t;}
function note(s,cell,body){wb.notes.add({id:`${s.name}:${cell}`,target:{cell:{sheetName:s.name,sheetId:s.sheetId,address:cell}},authorId:'',createdAt:'',body:{plainText:body}});}
function stripeStatus(s,range){s.getRange(range).conditionalFormats.add('containsText',{text:'BT',format:{fill:'#FFF0CE',font:{color:'#825800'}}});}
for(const n of names)setup(sheets[n],ends[n],n==='Bukti'?400:n==='Sumber'?450:100);
const met=sheets.Metode;
met.getRange('B5:I5').merge();met.getRange('B5').values=[['II2100 KIPP. Penilaian AI berbasis bukti, 11 Desember 2026; usulan untuk moderasi dan penetapan dosen.']];met.getRange('B5:I5').format.wrapText=true;met.getRange('B5:I5').format.rowHeight=29;
met.getRange('B6:C8').values=[['Ambang CPMK (usulan)',3],['Skala maksimum',4],['Konversi ke nilai',100]];
headers(met,'D7:I7',['K1 audiens','K2 makna','K3 lisan','K4 dialog','K5 tindak lanjut','K6 akuntabilitas']);
met.getRange('D8:I8').values=[[.15,.20,.20,.20,.15,.10]];met.getRange('D8:I8').setNumberFormat('0%');met.getRange('C6:C8').format.fill='#FFF2CC';met.getRange('D8:I8').format.fill='#FFF2CC';
met.getRange('C6:C8').format.horizontalAlignment='right';met.getRange('D8:I8').format.horizontalAlignment='right';
const policies=[
 ['Lingkup','63 mahasiswa dan dua baris nonmahasiswa (contoh Ali Baba serta dosen). 48 artefak: 42 tematik dan enam learning path. Peserta.csv tidak diubah.'],
 ['Unit penilaian','Satu portofolio kontribusi proyek individual: artefak, learning path, review dan revisi yang teratribusi. Bukan rata-rata nilai tim dan bukan jumlah commit. Bukti yang sama tidak diberi bobot berulang.'],
 ['Kontribusi learning path','Penulisan, integrasi, uji dan review dibedakan. Pemilik modul yang dipakai learning path tidak otomatis menjadi penulis learning path. Lihat kolom kontribusi pada rekap dan inventaris.'],
 ['BT','Belum cukup bukti, bukan nol. Nilai rendah yang benar-benar teramati tetap dihitung. Tidak ada skor nol yang diberikan hanya karena tugas/bukti hilang.'],
 ['Poin terbukti','Jumlah kontribusi skor kriteria yang tersedia terhadap bobot asli /100. Contoh lima kriteria dengan bobot total80% dan semua skor3 menghasilkan60 poin, bukan75/100 sebagai nilai CPMK. Poin ini bukan nilai akhir atau dasar ranking bila cakupan berbeda.'],
 ['Cakupan bobot','Jumlah bobot kriteria yang memiliki skor numerik. 80% berarti aspek lisan20% belum terukur. 60% berarti ada kriteria tambahan yang belum terukur.'],
 ['Bukti lisan','Belum ditemukan observasi/rekaman yang cukup untuk menilai kualitas suara, tempo dan nonverbal mahasiswa. Skrip, slide, durasi latihan yang dilaporkan, atau video milik penguji lain tidak membuktikan kinerja lisan mahasiswa. K3 tetap BT.'],
 ['Konteks profesional 4.1','PR, review, discovery, respons dan revisi mendukung aspek komunikasi profesional. Enam kriteria harus cukup terukur sebelum skor bukti 4.1 dan nilai /100 ditetapkan. Tulisan mendukung aspek lain tetapi tidak menggantikan pelaksanaan berbicara.'],
 ['Konteks 4.2 dan 4.3','Belum cukup bukti individual pelaksanaan fasilitasi komunitas dan berbicara kepada khalayak umum. Keanggotaan tim dan rencana showcase tidak otomatis membuktikan konteks ini.'],
 ['Kompensasi CPMK','Rata-rata sub-CPMK yang memiliki skor; BT dikeluarkan dari penyebut pada tingkat sub-CPMK. Skor rendah tetap masuk. Kompensasi ini tidak menghapus kriteria BT pada satu bukti atau mengganti demonstrasi dengan pengetahuan.'],
 ['Status saat penilaian','Semua nilai CPMK4 penuh masih BT karena bukti pelaksanaan lisan belum cukup. 59 mahasiswa memiliki skor aspek proyek yang dapat dinilai, empat mahasiswa belum cukup bukti kontribusi individual; dua baris lain tidak dinilai.'],
 ['Atribusi','Pembuka PR berbeda dari penulis artefak: PR52/53/54 dibuka Winda tetapi menyebut Maura/Orkhan/Daffa sebagai penulis; PR28 adalah integrasi Tim12; PR59 membagi teks prompt Aquilla dan pengujian Olsen. Naufal memakai akun alternatif palnopal18.'],
 ['Keterbatasan sumber','Snapshot immutable repo dan commit digunakan. Portofolio dapat tertinggal dari PR. Beberapa penggabungan menimpa metadata/isi versi lain; skor merujuk kontribusi individual yang terperiksa, bukan klaim semua isi versi terbaru dibuat orang yang membuka PR. Skenario dan uji nyata dipisahkan.'],
 ['Moderasi dosen','Kuning pada Penilaian menunjukkan skor input yang dapat dimoderasi. Tambahkan lokasi bukti sebelum mengganti BT. Kolom sub4.2/4.3 dapat diisi hanya jika bukti konteks itu tersedia. Jangan mengisi lisan berdasarkan dugaan. Perubahan skor mengalir ke rekap melalui formula.'],
 ['Batas hasil','Bukan nilai semester, bukan penggabungan UTS/TAIDA sebelumnya. Tidak diberikan huruf nilai karena konversi huruf belum ditetapkan. Rubrik berstatus rancangan dan belum dikalibrasi antarpenilai.'],
 ['Sumber rubrik','rubrik.md bagian6–7. SHA256: '+data.rubric_sha256]
];
headers(met,'B11:I11',['Pokok','Ketentuan','','','','','','']);
policies.forEach((r,i)=>{const n=i+12;met.getRange(`B${n}`).values=[[r[0]]];met.getRange(`C${n}:I${n}`).merge();met.getRange(`C${n}`).values=[[r[1]]];met.getRange(`B${n}:I${n}`).format.wrapText=true;met.getRange(`B${n}:I${n}`).format.rowHeight=i===15?40:55;});
const crit=['Kesesuaian audiens dan tujuan','Makna, struktur dan bukti','Penyampaian lisan/nonverbal','Mendengarkan, dialog dan adaptasi','Partisipasi dan tindak lanjut','Akuntabilitas komunikasi'];
headers(met,'B30:I30',['Kriteria','Bobot','Skor0','Skor1','Skor2','Skor3','Skor4','BT']);
const desc=[
 ['Generik/tidak relevan','Sebagian sesuai','Sesuai kebutuhan, tujuan dan konteks','Menyesuaikan terhadap perbedaan khalayak dan respons'],
 ['Terputus/klaim menyesatkan','Struktur ada; bukti/batas kurang','Alur jelas, makna akurat, klaim berbukti dan berbatas','Menjelaskan kompleksitas tanpa distorsi dan menimbang bukti'],
 ['Sulit dipahami','Dapat diikuti; tempo/media kurang mendukung','Suara, tempo, bahasa dan media mendukung pemahaman','Luwes dan tetap jelas ketika situasi berubah'],
 ['Mengabaikan pertanyaan','Jawaban sebagian, pemahaman belum diperiksa','Klarifikasi, jawaban relevan dan penyesuaian penjelasan','Mengelola keberatan sulit serta ketidakpastian secara produktif'],
 ['Kabur/memaksa','Langkah ada, belum operasional','Partisipasi difasilitasi; keputusan/perbedaan dan tindak lanjut jelas','Mengelola kepentingan berbeda menjadi langkah layak dan dapat ditinjau'],
 ['Klaim/kontribusi tak dapat dipertanggungjawabkan','Verifikasi/atribusi sebagian','Menguasai pesan, memverifikasi klaim, menjaga privasi dan menjelaskan AI','Menemukan/memperbaiki kekeliruan serta menjelaskan konsekuensi']
];
crit.forEach((c,i)=>{met.getRange(`B${31+i}:I${31+i}`).values=[[c,[.15,.2,.2,.2,.15,.1][i],'Kesempatan ada; respons aktual belum menunjukkan kemampuan',...desc[i],'Belum cukup bukti/kesempatan']];});
met.getRange('B31:I36').format.wrapText=true;met.getRange('B31:I36').format.rowHeight=100;met.getRange('C31:C36').setNumberFormat('0%');
widths(met,{B:210,C:90,D:150,E:150,F:150,G:180,H:180,I:160});met.freezePanes.freezeRows(3);met.freezePanes.freezeColumns(1);
const pen=sheets.Penilaian;
pen.getRange('B5:S5').merge();pen.getRange('B5').values=[['Input kuning: skor 0–4 atau BT. K3 tetap BT tanpa bukti lisan; poin terbukti tidak dinormalisasi. Lihat alasan per kriteria pada Bukti.']];pen.getRange('B5:S5').format.wrapText=true;pen.getRange('B5:S5').format.rowHeight=30;
headers(pen,'B7:S7',['NIM','Nama','Jenis baris','K1 audiens','K2 makna','K3 lisan','K4 dialog','K5 tindak lanjut','K6 akuntabilitas','Kriteria terukur','Cakupan bobot','Poin terbukti /100','Sub4.1 /4','Sub4.2 /4','Sub4.3 /4','CPMK4 /4','Nilai CPMK4 /100','Keputusan CPMK4']);
const detail=[];
for(let i=0;i<data.students.length;i++){
 const r=data.students[i],n=i+8;
 pen.getRange(`B${n}:J${n}`).values=[[r.nim,r.nama,r.kind,...r.scores]];
 pen.getRange(`K${n}`).formulas=[[`=COUNT(E${n}:J${n})`]];
 const terms=['E','F','G','H','I','J'].map((c,k)=>`IF(COUNT(${c}${n})=1,Metode!$${String.fromCharCode(68+k)}$8,0)`);
 pen.getRange(`L${n}`).formulas=[['='+terms.join('+')]];
 const points=['E','F','G','H','I','J'].map((c,k)=>`IF(COUNT(${c}${n})=1,${c}${n}*Metode!$${String.fromCharCode(68+k)}$8/Metode!$C$7*Metode!$C$8,0)`);
 pen.getRange(`M${n}`).formulas=[[`=IF(K${n}=0,"BT",${points.join('+')})`]];
 pen.getRange(`N${n}`).formulas=[[`=IF(COUNT(E${n}:J${n})=6,SUMPRODUCT(E${n}:J${n},Metode!$D$8:$I$8),"BT")`]];
 pen.getRange(`O${n}:P${n}`).values=[['BT','BT']];
 pen.getRange(`Q${n}`).formulas=[[`=IF(COUNT(N${n}:P${n})=0,"BT",SUM(N${n}:P${n})/COUNT(N${n}:P${n}))`]];
 pen.getRange(`R${n}`).formulas=[[`=IF(COUNT(Q${n})=1,Q${n}/Metode!$C$7*Metode!$C$8,"BT")`]];
 pen.getRange(`S${n}`).formulas=[[`=IF(D${n}<>"Mahasiswa","Di luar penilaian",IF(COUNT(Q${n})=0,"BT - bukti belum lengkap",IF(Q${n}>=Metode!$C$6,"Tercapai secara agregat","Belum tercapai secara agregat")))`]];
 note(pen,`E${n}`,`Dasar skor: Bukti baris ${8+i*6}–${13+i*6}. Sumber: ${r.source_ids.join(', ')}. Tidak dinilai berdasarkan jumlah commit.`);
 r.scores.forEach((sc,k)=>detail.push([r.nim,r.nama,`K${k+1} ${crit[k]}`,sc,r.reasons[k],r.source_ids.filter(z=>!z.startsWith('DOC')).join(', ')||'Dokumen portfolio dan daftar sumber',r.source_ids.filter(z=>z.startsWith('DOC')).join(', ')||'Tidak ada dokumen portfolio terkait yang dapat diperiksa']));
}
table(pen,'B7:S72','SkorProyek');pen.getRange('E8:J72').format.fill='#FFF2CC';pen.getRange('O8:P72').format.fill='#FFF2CC';pen.getRange('E8:R72').format.horizontalAlignment='right';pen.getRange('E8:J72').dataValidation={rule:{type:'list',values:['0','1','2','3','4','BT']}};pen.getRange('O8:P72').dataValidation={rule:{type:'list',values:['0','1','2','3','4','BT']}};
pen.getRange('B8:S72').format.rowHeight=34;pen.getRange('C8:D72').format.wrapText=true;pen.getRange('S8:S72').format.wrapText=true;pen.getRange('L8:L72').setNumberFormat('0%');pen.getRange('M8:R72').setNumberFormat('0.00');stripeStatus(pen,'N8:S72');widths(pen,{B:105,C:255,D:95,E:85,F:85,G:85,H:90,I:100,J:115,K:95,L:100,M:115,N:95,O:95,P:95,Q:95,R:115,S:215});
const main=sheets['Rekap CPMK4'];
main.getRange('B5:H5').merge();main.getRange('B5').formulas=[['=C76&" mahasiswa. "&C77&" memiliki skor aspek proyek; "&C78&" belum cukup bukti kontribusi individual."']];main.getRange('B5:H5').format.wrapText=true;main.getRange('B5:H5').format.rowHeight=23;
main.getRange('B6:H6').merge();main.getRange('B6').values=[['11 Desember 2026. Nilai CPMK4 penuh BT tanpa bukti lisan. Poin terbukti bukan nilai akhir.']];main.getRange('B6:H6').format.rowHeight=22;
headers(main,'B7:K7',['NIM','Nama','Skor CPMK4 /4','Nilai CPMK4 /100','Keputusan','Cakupan bobot','Poin terbukti /100','Kontribusi artefak tematik','Kontribusi learning path','Batas dan catatan']);
for(let i=0;i<data.students.length;i++){
 const n=i+8,r=data.students[i];main.getRange(`B${n}:H${n}`).formulas=[['B','C','Q','R','S','L','M'].map(c=>`=Penilaian!${c}${n}`)];
 main.getRange(`I${n}:K${n}`).values=[[r.artifacts,r.learning_path,r.kind!=='Mahasiswa'?'Dikeluarkan dari statistik mahasiswa.':r.scores.every(x=>x==='BT')?'Kontribusi individual belum cukup terverifikasi; BT bukan nol.':`K3 lisan BT. ${r.scores[3]==='BT'?'K4 dialog juga BT. ':''}Aspek profesional 4.1; konteks4.2/4.3 belum cukup terukur. ${r.index===64?'Refleksi yang menyebut Kezia tidak diatribusikan pada Nasya.':''}`]];
}
table(main,'B7:K72','RekapHasil');main.getRange('B8:K72').format.rowHeight=78;main.getRange('C8:K72').format.wrapText=true;main.getRange('D8:H72').format.horizontalAlignment='right';main.getRange('D8:E72').setNumberFormat('0.00');main.getRange('G8:G72').setNumberFormat('0%');main.getRange('H8:H72').setNumberFormat('0.00');stripeStatus(main,'D8:F72');widths(main,{B:105,C:245,D:100,E:115,F:205,G:95,H:110,I:360,J:290,K:330});
main.getRange('B75:D75').values=[['Ringkasan','Jumlah','Arti']];headers(main,'B75:D75',['Ringkasan','Jumlah','Arti']);
const stats=[['Mahasiswa','=COUNTIF(Penilaian!D8:D72,"Mahasiswa")','Di luar contoh dan dosen'],['Memiliki skor aspek proyek','=COUNTIFS(Penilaian!D8:D72,"Mahasiswa",Penilaian!K8:K72,">0")','Ada minimal satu kriteria numerik'],['Belum cukup bukti kontribusi','=COUNTIFS(Penilaian!D8:D72,"Mahasiswa",Penilaian!K8:K72,0)','BT seluruh kriteria'],['Nilai CPMK4 penuh tersedia','=COUNT(Penilaian!R8:R72)','Enam kriteria terukur pada minimal satu konteks'],['Baris nonmahasiswa','=COUNTA(Penilaian!D8:D72)-COUNTIF(Penilaian!D8:D72,"Mahasiswa")','Tidak diberi nilai mahasiswa']];
stats.forEach((r,i)=>{const n=76+i;main.getRange(`B${n}`).values=[[r[0]]];main.getRange(`C${n}`).formulas=[[r[1]]];main.getRange(`D${n}:H${n}`).merge();main.getRange(`D${n}`).values=[[r[2]]];main.getRange(`B${n}:H${n}`).format.rowHeight=29;main.getRange(`B${n}:H${n}`).format.wrapText=true;});
const buk=sheets.Bukti;headers(buk,'B7:H7',['NIM','Nama','Kriteria','Skor /4','Perilaku dan alasan terhadap rubrik','ID sumber PR/komentar','ID dokumen portfolio']);buk.getRange(`B8:H${detail.length+7}`).values=detail;table(buk,`B7:H${detail.length+7}`,'DasarSkor');buk.getRange(`B8:H${detail.length+7}`).format.wrapText=true;buk.getRange(`B8:H${detail.length+7}`).format.rowHeight=88;buk.getRange(`E8:E${detail.length+7}`).format.horizontalAlignment='right';stripeStatus(buk,`E8:E${detail.length+7}`);widths(buk,{B:105,C:230,D:210,E:70,F:540,G:280,H:230});
const art=sheets.Artefak;headers(art,'B7:I7',['ID','Jenis','Judul register','Tim pemilik','Kontribusi langsung yang teridentifikasi','Review terkait','Lokasi berkas','Catatan']);const ar=data.artifacts.map(a=>[a.id,a.type,a.title,a.owner,a.contributors.join('\n')||'Lihat penilaian dan sumber individual',a.reviewers.join('\n')||'Lihat sumber PR',a.file,a.note]);art.getRange(`B8:I${ar.length+7}`).values=ar;table(art,`B7:I${ar.length+7}`,'InventarisArtefak');art.getRange(`B8:I${ar.length+7}`).format.wrapText=true;art.getRange(`B8:I${ar.length+7}`).format.rowHeight=100;widths(art,{B:80,C:105,D:270,E:135,F:390,G:260,H:390,I:330});
const src=sheets.Sumber;headers(src,'B7:H7',['ID sumber','NIM / cakupan','Jenis sumber','Lokasi / judul','URL / jalur lokal','SHA snapshot / berkas','Cuplikan / batas sumber']);src.getRange(`B8:H${data.sources.length+7}`).values=data.sources;table(src,`B7:H${data.sources.length+7}`,'SumberBukti');src.getRange(`B8:H${data.sources.length+7}`).format.wrapText=true;src.getRange(`B8:H${data.sources.length+7}`).format.rowHeight=115;src.getRange(`F8:F${data.sources.length+7}`).format.font={name:font,size:10,color:link};widths(src,{B:125,C:125,D:160,E:330,F:490,G:210,H:620});
const peserta=sheets.Peserta;headers(peserta,'B7:O7',csv[0]);peserta.getRange('B8:O72').values=csv.slice(1);peserta.getRange('B8:O72').setNumberFormat('@');table(peserta,'B7:O72','PesertaAsli');peserta.getRange('B8:O72').format.rowHeight=38;peserta.getRange('B8:O72').format.wrapText=true;widths(peserta,{B:105,C:250,D:120,E:390,F:240,G:350,H:350,I:350,J:350,K:350,L:350,M:100,N:350,O:350});
// Row heights allow the full evidence text and source IDs to remain readable.
detail.forEach((r,i)=>{const lines=Math.max(Math.ceil(String(r[4]).length/77),Math.ceil(String(r[5]).length/39),Math.ceil(String(r[6]).length/32));buk.getRange(`B${i+8}:H${i+8}`).format.rowHeight=Math.max(58,lines*14+15);});
data.sources.forEach((r,i)=>{const lines=Math.max(Math.ceil(String(r[3]).length/47),Math.ceil(String(r[4]).length/65),Math.ceil(String(r[6]).length/85));src.getRange(`B${i+8}:H${i+8}`).format.rowHeight=Math.max(62,lines*14+16);});
// Native Excel HYPERLINK formulas preserve clickable source URLs. Formula results are verified below.
for(let i=0;i<data.sources.length;i++){const u=data.sources[i][4];if(u.startsWith('https://'))src.getRange(`F${i+8}`).formulas=[[`=HYPERLINK("${u.replaceAll('"','""')}","${u.replaceAll('"','""')}")`]];}
wb.recalculate();
await fs.writeFile(path.join(dest,'inspection.json'),JSON.stringify(await wb.inspect({kind:'region',sheetId:pen.name,range:'K8:S10',maxChars:3500}),null,2));
// Exercise a real editable score, including zero and BT, then restore.
const original=pen.getRange('G8').values[0][0],neighbor=pen.getRange('M9').values[0][0];
pen.getRange('G8').values=[[3]];wb.recalculate();
if(Math.abs(pen.getRange('R8').values[0][0]-70)>1e-8)throw new Error('Oral input did not flow into CPMK: '+JSON.stringify(pen.getRange('N8:R8').values));
if(main.getRange('E8').values[0][0]!==pen.getRange('R8').values[0][0])throw new Error('Output link stale');
pen.getRange('E8').values=[[0]];wb.recalculate();if(Math.abs(pen.getRange('R8').values[0][0]-58.75)>1e-8)throw new Error('Zero not counted correctly');
pen.getRange('E8').values=[[3]];pen.getRange('G8').values=[[original]];wb.recalculate();
if(pen.getRange('R8').values[0][0]!=='BT'||pen.getRange('M9').values[0][0]!==neighbor)throw new Error('Restore or independence failed');
// Source HYPERLINK is Excel-native; unsupported preview caches must not become error cells.
const hv=src.getRange('F8').values[0][0];if(typeof hv==='string'&&/^#/.test(hv))throw new Error('Hyperlink calculation failed '+hv);
const previews={'Rekap CPMK4':'B2:H14',Penilaian:'B2:M13',Bukti:'B2:F11',Artefak:'B2:F11',Metode:'B2:I17',Sumber:'B2:F10',Peserta:'B2:E13'};
for(const [sheetName,range]of Object.entries(previews)){const p=await wb.render({sheetName,range,scale:1,format:'png'});await fs.writeFile(path.join(dest,`preview-${sheetName.replaceAll(' ','-')}.png`),new Uint8Array(await p.arrayBuffer()));}
const output=await SpreadsheetFile.exportXlsx(wb);await output.save(path.join(dest,'penilaian-kontribusi-cpmk4.xlsx'));
console.log(JSON.stringify({file:path.join(dest,'penilaian-kontribusi-cpmk4.xlsx'),summary:main.getRange('C76:C80').values,editTest:'passed',hyperlink:hv}));
