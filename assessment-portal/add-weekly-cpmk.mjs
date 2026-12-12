import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import {FileBlob,SpreadsheetFile} from '@oai/artifact-tool';
const base=import.meta.dirname,root=path.resolve(base,'..'),dest=path.join(root,'outputs/penilaian-portal-cpmk4-20261211');
const file=path.join(dest,'penilaian-kontribusi-cpmk4.xlsx'),backup=path.join(base,'before-weekly-cpmk.xlsx.bak');
try{await fs.access(backup);}catch{await fs.copyFile(file,backup);}
const wb=await SpreadsheetFile.importXlsx(await FileBlob.load(backup));
const data=JSON.parse(await fs.readFile(path.join(base,'weekly-data.json'),'utf8'));
const oldPreview=await wb.render({sheetName:'Rekap CPMK4',range:'B2:H11',scale:1,format:'png'});await fs.writeFile(path.join(dest,'before-weekly-cpmk.png'),new Uint8Array(await oldPreview.arrayBuffer()));
const oldGrades=wb.worksheets.getItem('Penilaian').getRange('Q8:S72').values;
const recap=wb.worksheets.add('Rekap CPMK1-3'),map=wb.worksheets.add('Peta Mingguan'),raw=wb.worksheets.add('Skor Mingguan');
const font='Helvetica Neue',blue='#233B50';
function setup(s,title,end){s.showGridLines=false;s.tabColor=blue;s.getRange(`A1:${end}95`).format={font:{name:font,size:10,color:'#222222'},verticalAlignment:'center',rowHeight:14,horizontalAlignment:'left'};s.getRange('A:A').format.columnWidth=2.83203125;s.getRange('B2').values=[[title]];s.getRange('B2').format.font={name:font,size:14,bold:true,color:blue};s.getRange(`B2:${end}2`).format.borders={bottom:{style:'thin',color:blue}};s.getRange('B2').format.rowHeight=24;s.getRange('B3').values=[[s.name]];s.getRange('B3').format.font={name:font,size:10,color:'#666666'};s.getRange('A7').values=[['x']];s.getRange('A7').format.font={name:font,size:10,color:'#DDDDDD'};s.freezePanes.freezeRows(7);s.freezePanes.freezeColumns(3);}
function head(s,range,labels){s.getRange(range).values=[labels];s.getRange(range).format={fill:'#F2F2F2',font:{name:font,size:10,bold:true,color:blue},horizontalAlignment:'center',verticalAlignment:'center',wrapText:true,rowHeight:43};}
function widths(s,cols){for(const [c,p]of Object.entries(cols))s.getRange(`${c}:${c}`).format.columnWidthPx=p;}
function table(s,range,name){const t=s.tables.add(range,true,name);t.style='TableStyleLight1';t.showFilterButton=true;}
setup(recap,'CPMK 1 dan CPMK 3 dari skor tugas mingguan','Q');setup(map,'Pemetaan topik tugas ke CPMK 1 dan CPMK 3','J');setup(raw,'Skor tugas mingguan dari tabel dosen','V');
const weeks=['A01','A02','A03','A04','A05','A06','A07','A09','A10','A11','A12','A13','A14','A15'];
const mapping=[
 ['A01',1,'Person, personality, character; peta karakter pribadi',0,0,'1.1–1.3 /3.1–3.3 sesuai domain','Belum terkonfirmasi','Skor tunggal belum menunjukkan domain yang benar-benar dianalisis. Tidak otomatis masuk semua CPMK/sub-CPMK.','rubrik.md bagian4; lk/lk-01.qmd Langkah1–2'],
 ['A02',2,'Dialog diri; tiga narasi satu peristiwa',1,0,'1.1','Pasti pada CPMK1','Skor tugas mendukung pengetahuan komunikasi dengan diri.','rubrik.md bagian4'],
 ['A03',3,'Keluarga dan sahabat; mendengarkan tanpa memperbaiki',1,0,'1.2 /1.3 sesuai kasus','Pasti pada CPMK1','Masuk CPMK1 sekali. Skor tunggal tidak dipisahkan menjadi skor keluarga dan sahabat.','rubrik.md bagian4; lk/lk-03.qmd'],
 ['A04',4,'Terjemahan lima bahasa tanpa distorsi makna',1,1,'1.3 /3.1 /3.3; 1.2 bersyarat','Lintas CPMK1 dan3','Penugasan mencakup sahabat, rekan teknis/manajer dan publik. Satu kali per CPMK, tanpa skor per-sub yang dibuat-buat. Keluarga tidak diasumsikan.','rubrik.md bagian4; lk/lk-04.qmd Tahap2; portfolio/week-04.qmd'],
 ['A05',5,'Discovery/wawancara kebutuhan',0,1,'3.1','Pasti pada CPMK3','Kebutuhan audiens profesional/pelanggan.','rubrik.md bagian4'],
 ['A06',6,'Target dan Attention; tiga pitch tiga pihak',0,1,'3.1','Pasti pada CPMK3','Pengetahuan kebutuhan dan perhatian audiens.','rubrik.md bagian4'],
 ['A07',7,'Interest; fitur–manfaat–nilai',0,1,'3.1','Pasti pada CPMK3','Pengetahuan pesan nilai bagi audiens.','rubrik.md bagian4'],
 ['A09',9,'Desire; kondisi tujuan, bukti dan risiko',0,1,'3.1','Pasti pada CPMK3','Pengetahuan bukti/risiko untuk keputusan audiens.','rubrik.md bagian4'],
 ['A10',10,'Action; kesepakatan dan lingkar komitmen',0,1,'3.1','Pasti pada CPMK3','Pengetahuan kesepakatan dan tindak lanjut.','rubrik.md bagian4'],
 ['A11',11,'Negosiasi banyak pihak',0,1,'3.1; 3.2 jika komunitas','Pasti pada CPMK3','Dipakai sekali pada CPMK3. Konteks komunitas tidak otomatis diklaim.','rubrik.md bagian4'],
 ['A12',12,'Deliberasi komunitas',0,1,'3.2','Pasti pada CPMK3','Keberagaman, partisipasi dan musyawarah komunitas.','rubrik.md bagian4'],
 ['A13',13,'Satu gagasan, empat bahasa publik',0,1,'3.3','Pasti pada CPMK3','Pengetahuan makna dan tanggung jawab pesan publik.','rubrik.md bagian4'],
 ['A14',14,'Peran kopilot dan risiko AI',0,0,'Sesuai konteks kasus','Belum terkonfirmasi','Skor agregat belum menunjukkan domain interpersonal/profesional/komunitas/publik yang benar-benar dianalisis.','rubrik.md bagian4; portfolio/week-14.qmd'],
 ['A15',15,'Capstone integratif perkuliahan',0,0,'Sesuai konteks kasus','Belum terkonfirmasi','Terpisah dari UAS. Skor agregat tidak otomatis menjadi skor pengetahuan semua CPMK atau demonstrasi CPMK2/4.','rubrik.md bagian4; portfolio/week-15.qmd']
];
head(map,'B7:J7',['Kode','Minggu','Topik','Masuk CPMK1','Masuk CPMK3','Sub-CPMK menurut rubrik','Status pemetaan','Dasar penggunaan /batas','Lokasi sumber']);map.getRange('B8:J21').values=mapping;table(map,'B7:J21','PemetaanMingguan');map.getRange('B8:J21').format.wrapText=true;map.getRange('B8:J21').format.rowHeight=87;map.getRange('E8:F21').format.horizontalAlignment='right';map.getRange('E8:F21').format.fill='#FFF2CC';map.getRange('E8:F21').dataValidation={rule:{type:'list',values:['0','1']}};widths(map,{B:72,C:70,D:290,E:90,F:90,G:205,H:190,I:460,J:320});
const policies=[
 ['Metode','Rata-rata setara antar-tugas terkait yang memiliki skor numerik. Nilai /100 = rata-rata /4 ×100. Satu minggu dihitung sekali per CPMK.'],
 ['BT dan cakupan','Skor yang tidak tercatat tetap BT. Rata-rata memakai tugas yang terukur; bila semuanya BT, skor dan nilai CPMK BT. Jumlah tugas terukur dan persentase cakupan selalu dilaporkan.'],
 ['Batas sub-CPMK','Hasil adalah agregasi pada tingkat CPMK berdasarkan pemetaan topik. Data satu skor per tugas tidak cukup untuk memisahkan skor setiap sub-CPMK atau empat kriteria rubrik tugas. Tidak direkonstruksi skor yang tidak tersedia.'],
 ['A04 lintas CPMK','A04 digunakan sekali di CPMK1 dan sekali di CPMK3 karena instruksi mencakup sahabat serta audiens profesional dan publik. Tidak dijumlahkan menjadi nilai semester.'],
 ['Pemetaan bersyarat','A01, A14, A15 tidak dipakai sampai konteks individual terkonfirmasi. Skornya tetap disimpan utuh. A11 tidak otomatis membuktikan sub3.2.'],
 ['Sumber nilai','assessments/bahan/nilai-sementara.md, diperbarui11Desember2026 11:00 WIB. Pernyataan sumber assessment.csv dicatat dari dokumen; CSV tersebut tidak tersedia pada salinan yang diperiksa. Tabel Markdown menjadi sumber angka.'],
 ['Identitas','Penggabungan memakai NIM, bukan posisi baris. NIM disimpan sebagai teks. Ali Baba dan dosen tetap disimpan sebagai baris sumber dan tidak diberi nilai mahasiswa.'],
 ['Dasar rubrik','rubrik.md bagian4 dan4.1. Agregasi tiga sub-CPMK pada bagian7.2 memerlukan skor per-sub terpisah; file ini tidak mengarang pemisahan tersebut.'],
 ['Bukan nilai semester','Hasil CPMK1/3 berasal hanya dari tugas mingguan. Tidak digabungkan ke UTS, UAS atau nilai CPMK4 pada file ini. Nilai huruf/bobot semester tidak ditambahkan.']
];
head(map,'B24:J24',['Pokok','Ketentuan','','','','','','','']);
policies.forEach(([label,txt],i)=>{const r=i+25;map.getRange(`B${r}:C${r}`).merge();map.getRange(`B${r}`).values=[[label]];map.getRange(`D${r}:J${r}`).merge();map.getRange(`D${r}`).values=[[txt]];map.getRange(`B${r}:J${r}`).format.wrapText=true;map.getRange(`B${r}:J${r}`).format.rowHeight=46;});
map.getRange('B35:C35').merge();map.getRange('B35').values=[['Sumber nilai SHA256']];map.getRange('D35:J35').merge();map.getRange('D35').values=[[data.source_sha256]];
map.getRange('B36:C36').merge();map.getRange('B36').values=[['Rubrik SHA256']];map.getRange('D36:J36').merge();map.getRange('D36').values=[[crypto.createHash('sha256').update(await fs.readFile(path.join(root,'rubrik.md'))).digest('hex')]];
raw.getRange('B5:C6').values=[['CPMK1','Pemetaan0/1'],['CPMK3','Pemetaan0/1']];
head(raw,'B7:V7',['NIM','Nama','Jenis baris',...weeks,'Jumlah skor terukur','Total pada sumber','Tugas terukur /14','Lokasi nilai sumber']);
for(let i=0;i<14;i++){
 const c=String.fromCharCode(69+i);raw.getRange(`${c}5`).formulas=[[`='Peta Mingguan'!E${8+i}`]];raw.getRange(`${c}6`).formulas=[[`='Peta Mingguan'!F${8+i}`]];
}
for(let i=0;i<65;i++){
 const r=i+8,d=data.ordered[i];raw.getRange(`B${r}:R${r}`).values=[[d.nim,d.name,d.kind,...weeks.map(k=>d.scores[k])]];raw.getRange(`S${r}`).formulas=[[`=IF(COUNT(E${r}:R${r})=0,"BT",SUM(E${r}:R${r}))`]];raw.getRange(`T${r}`).values=[[d.total==='—'?'BT':Number(d.total)]];raw.getRange(`U${r}`).formulas=[[`=COUNT(E${r}:R${r})`]];raw.getRange(`V${r}`).values=[[`nilai-sementara.md baris${d.line}`]];
}
table(raw,'B7:V72','NilaiMingguan');raw.getRange('E8:R72').format.fill='#FFF2CC';raw.getRange('E8:U72').format.horizontalAlignment='right';raw.getRange('E8:R72').dataValidation={rule:{type:'list',values:['1','2','3','4','BT']}};raw.getRange('C8:D72').format.wrapText=true;raw.getRange('B8:V72').format.rowHeight=34;raw.getRange('E5:R6').format.horizontalAlignment='right';raw.getRange('B75:V75').merge();raw.getRange('B75').values=[['Tanda — dari sumber ditulis BT. Angka dan total per NIM dipertahankan. A08/UTS tidak terdapat dalam tabel ini.']];raw.getRange('B76:V76').merge();raw.getRange('B76').values=[[data.source]];widths(raw,{B:105,C:255,D:100,S:105,T:105,U:100,V:270});for(const c of 'EFGHIJKLMNOPQR')raw.getRange(`${c}:${c}`).format.columnWidthPx=62;
head(recap,'B7:Q7',['NIM','Nama','Jenis baris','Tugas CPMK1 terukur','Tugas CPMK1 dipetakan','Cakupan CPMK1','Skor CPMK1 /4','Nilai CPMK1 /100','Keputusan CPMK1','Tugas CPMK3 terukur','Tugas CPMK3 dipetakan','Cakupan CPMK3','Skor CPMK3 /4','Nilai CPMK3 /100','Keputusan CPMK3','Batas pemetaan']);
recap.getRange('B5:J5').merge();recap.getRange('B5').values=[['Agregasi skor tugas per CPMK. BT tidak dihitung nol. Skor sub-CPMK tidak direkonstruksi dari skor tugas tunggal.']];recap.getRange('B5:J5').format.wrapText=true;recap.getRange('B5:J5').format.rowHeight=23;
recap.getRange('B6:J6').merge();recap.getRange('B6').values=[['CPMK1: A02–A04. CPMK3: A04–A07 dan A09–A13. A01/A14/A15 menunggu konfirmasi konteks. UTS tidak termasuk.']];recap.getRange('B6:J6').format.rowHeight=22;
for(let i=0;i<65;i++){
 const r=i+8,d=data.ordered[i];recap.getRange(`B${r}:D${r}`).formulas=[['B','C','D'].map(c=>`='Skor Mingguan'!${c}${r}`)];
 for(const [flag,count,expected,coverage,score,grade,status]of [[5,'E','F','G','H','I','J'],[6,'K','L','M','N','O','P']]){
  const countTerms=weeks.map((_,j)=>{const c=String.fromCharCode(69+j);return `IF(COUNT('Skor Mingguan'!${c}${r})=1,'Skor Mingguan'!${c}$${flag},0)`});
  recap.getRange(`${count}${r}`).formulas=[['='+countTerms.join('+')]];recap.getRange(`${expected}${r}`).formulas=[[`=SUM('Skor Mingguan'!$E$${flag}:$R$${flag})`]];recap.getRange(`${coverage}${r}`).formulas=[[`=IFERROR(${count}${r}/${expected}${r},"n.a.")`]];
  recap.getRange(`${score}${r}`).formulas=[[`=IF(D${r}<>"Mahasiswa","BT",IF(${count}${r}=0,"BT",SUMPRODUCT('Skor Mingguan'!E${r}:R${r},'Skor Mingguan'!$E$${flag}:$R$${flag})/${count}${r}))`]];
  recap.getRange(`${grade}${r}`).formulas=[[`=IF(COUNT(${score}${r})=1,${score}${r}/Metode!$C$7*Metode!$C$8,"BT")`]];recap.getRange(`${status}${r}`).formulas=[[`=IF(D${r}<>"Mahasiswa","Di luar penilaian",IF(COUNT(${score}${r})=0,"BT",IF(${score}${r}>=Metode!$C$6,"Tercapai secara agregat","Belum tercapai secara agregat")))`]];
 }
 recap.getRange(`Q${r}`).values=[[d.kind!=='Mahasiswa'?'Baris nonmahasiswa tidak dinilai.':'Cakupan menunjukkan tugas terukur, bukan jumlah konteks yang dikuasai. A01/A14/A15 belum dipetakan individual.']];
}
table(recap,'B7:Q72','CPMKMingguan');recap.getRange('B8:Q72').format.rowHeight=50;recap.getRange('C8:D72').format.wrapText=true;recap.getRange('J8:J72').format.wrapText=true;recap.getRange('P8:Q72').format.wrapText=true;recap.getRange('E8:P72').format.horizontalAlignment='right';recap.getRange('G8:G72').setNumberFormat('0%');recap.getRange('M8:M72').setNumberFormat('0%');for(const c of ['H','I','N','O'])recap.getRange(`${c}8:${c}72`).setNumberFormat('0.00');for(const c of ['H','I','J','N','O','P'])recap.getRange(`${c}8:${c}72`).conditionalFormats.add('containsText',{text:'BT',format:{fill:'#FFF0CE',font:{color:'#825800'}}});widths(recap,{B:105,C:255,D:100,E:95,F:100,G:95,H:100,I:105,J:215,K:95,L:100,M:95,N:100,O:105,P:215,Q:370});
head(recap,'B75:D75',['Ringkasan','Jumlah','Arti']);
[['CPMK1 memiliki nilai','=COUNT(I8:I72)','Mahasiswa dengan minimal satu tugas terkait terukur'],['CPMK1 masih BT','=COUNTIF(D8:D72,"Mahasiswa")-COUNT(I8:I72)','Seluruh tugas CPMK1 yang dipetakan belum bernilai'],['CPMK3 memiliki nilai','=COUNT(O8:O72)','Mahasiswa dengan minimal satu tugas terkait terukur'],['CPMK3 masih BT','=COUNTIF(D8:D72,"Mahasiswa")-COUNT(O8:O72)','Seluruh tugas CPMK3 yang dipetakan belum bernilai']].forEach((x,i)=>{let r=76+i;recap.getRange(`B${r}`).values=[[x[0]]];recap.getRange(`C${r}`).formulas=[[x[1]]];recap.getRange(`D${r}:J${r}`).merge();recap.getRange(`D${r}`).values=[[x[2]]];recap.getRange(`B${r}:J${r}`).format.rowHeight=25;});
wb.recalculate();
recap.getRange('B75:J79').format.rowHeight=14;
const near=(x,y)=>{if(typeof x!=='number'||Math.abs(x-y)>1e-9)throw new Error(`Expected ${y}, got${x}`)};
// Daffa: (4+2+4)/3 for CPMK1 and (4+3+3+2)/4 for CPMK3.
near(recap.getRange('H8').values[0][0],10/3);near(recap.getRange('O8').values[0][0],75);
const keep=recap.getRange('I9').values[0][0],original=raw.getRange('F8').values[0][0];
raw.getRange('F8').values=[['BT']];wb.recalculate();near(recap.getRange('H8').values[0][0],3);near(recap.getRange('G8').values[0][0],2/3);
raw.getRange('F8').values=[[0]];wb.recalculate();near(recap.getRange('H8').values[0][0],2);near(recap.getRange('G8').values[0][0],1);
raw.getRange('F8').values=[[original]];wb.recalculate();near(recap.getRange('I9').values[0][0],keep);
if(JSON.stringify(wb.worksheets.getItem('Penilaian').getRange('Q8:S72').values)!==JSON.stringify(oldGrades))throw new Error('CPMK4 changed');
if(recap.getRange('C76').values[0][0]!==58||recap.getRange('C78').values[0][0]!==57)throw new Error('Weekly counts differ');
for(const [sheetName,range]of [[recap.name,'B2:J13'],[map.name,'B2:I12'],[raw.name,'B2:M12']]){const p=await wb.render({sheetName,range,scale:1,format:'png'});await fs.writeFile(path.join(dest,`weekly-${sheetName.replaceAll(' ','-')}.png`),new Uint8Array(await p.arrayBuffer()));}
await (await SpreadsheetFile.exportXlsx(wb)).save(file);
console.log(JSON.stringify({updated:file,CPMK1:[58,5],CPMK3:[57,6],inputTests:'passed',CPMK4:'unchanged'}));

