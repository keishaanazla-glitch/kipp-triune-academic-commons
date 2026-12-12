import fs from 'node:fs/promises';
import path from 'node:path';
import {Workbook,SpreadsheetFile} from '@oai/artifact-tool';
const base=import.meta.dirname,root=path.resolve(base,'..'),out=path.join(root,'outputs/rekap-nilai-kipp-20261211');
await fs.mkdir(out,{recursive:true});
const data=JSON.parse(await fs.readFile(path.join(base,'final-data.json'),'utf8'));
const csvwb=await Workbook.fromCSV(await fs.readFile(path.join(root,'peserta.csv'),'utf8'),{sheetName:'CSV'});
const csv=csvwb.worksheets.getItem('CSV').getUsedRange().values;
if(csv.length!==66)throw new Error('Unexpected peserta rows');
data.records.forEach((r,i)=>{if(csv[i+1][0]!==r.nim||csv[i+1][1]!==r.nama)throw new Error('CSV identity/order mismatch')});
const wb=Workbook.create(),s1=wb.worksheets.add('Sheet-1'),s2=wb.worksheets.add('Sheet-2'),s3=wb.worksheets.add('Sheet-3'),s4=wb.worksheets.add('Sheet-4');
const font='Helvetica Neue',blue='#233B50',amber='#FFF2CC';
function setup(s,title,end,rows){s.getRange(`A1:${end}${rows}`).format={font:{name:font,size:10,color:'#222222'},verticalAlignment:'center',horizontalAlignment:'left',rowHeight:14};s.getRange('A:A').format.columnWidth=2.83203125;s.showGridLines=false;s.tabColor=s===s1?blue:'#336B87';s.getRange('B2').values=[[title]];s.getRange('B2').format.font={name:font,size:14,bold:true,color:blue};s.getRange('B2').format.rowHeight=24;s.getRange(`B2:${end}2`).format.borders={bottom:{style:'thin',color:blue}};s.getRange('B3').values=[[s.name]];s.getRange('B3').format.font={name:font,size:10,color:'#666666'};s.getRange('A7').values=[['x']];s.getRange('A7').format.font={name:font,size:10,color:'#DDDDDD'};s.freezePanes.freezeRows(7);s.freezePanes.freezeColumns(s===s1?4:3);}
function head(s,range,labels,height=43){s.getRange(range).values=[labels];s.getRange(range).format={fill:'#F2F2F2',font:{name:font,size:10,bold:true,color:blue},horizontalAlignment:'center',verticalAlignment:'center',wrapText:true,rowHeight:height};}
function widths(s,p){for(const [c,n]of Object.entries(p))s.getRange(`${c}:${c}`).format.columnWidthPx=n;}
function table(s,range,name){const t=s.tables.add(range,true,name);t.style='TableStyleLight1';t.showFilterButton=true;}
function input(s,range){s.getRange(range).format.fill=amber;s.getRange(range).dataValidation={rule:{type:'list',values:['0','1','2','3','4','BT']}};s.getRange(range).format.horizontalAlignment='right';}
function bt(s,range){s.getRange(range).conditionalFormats.add('containsText',{text:'BT',format:{fill:'#FFF0CE',font:{color:'#825800'}}});}
function noteLine(s,range,text,height=24){s.getRange(range).merge();const cell=range.split(':')[0];s.getRange(cell).values=[[text]];s.getRange(range).format.wrapText=true;s.getRange(range).format.rowHeight=height;}
function source(s,row,label,key,end){noteLine(s,`B${row}:${end}${row}`,`${label}: ${data.sources[key].file}`,25);noteLine(s,`B${row+1}:${end}${row+1}`,`SHA256: ${data.sources[key].sha256}`,20);}
setup(s1,'Rekap CPMK dan nilai akhir KIPP','O',100);setup(s2,'Nilai tugas mingguan dan perhitungan CPMK 1/3','Z',120);setup(s3,'Nilai UTS dan kontribusi CPMK 2/4','P',424);setup(s4,'Nilai UAS: TAIDA dan kontribusi proyek tertulis','S',236);
// SHEET 2: supplied weekly scores, with explicit topic flags and BT handling.
const weeks=['A01','A02','A03','A04','A05','A06','A07','A09','A10','A11','A12','A13','A14','A15'];
const flags1=[0,1,1,1,0,0,0,0,0,0,0,0,0,0],flags3=[0,0,0,1,1,1,1,1,1,1,1,1,0,0];
const topics=['Person/personality/character','Dialog diri','Keluarga dan sahabat','Terjemahan lima bahasa','Discovery kebutuhan','Target dan Attention','Interest: fitur–manfaat–nilai','Desire: tujuan, bukti dan risiko','Action: kesepakatan','Negosiasi banyak pihak','Deliberasi komunitas','Empat bahasa publik','Kopilot dan risiko AI','Capstone perkuliahan'];
s2.getRange('B5:C6').values=[['CPMK1','Pemetaan 0/1'],['CPMK3','Pemetaan 0/1']];
head(s2,'B7:Z7',['NIM','Nama','Jenis baris',...weeks,'Tugas CPMK1 terukur','CPMK1 /4','Tugas CPMK3 terukur','CPMK3 /4','Jumlah skor tercatat','Total sumber','Baris sumber','Catatan']);
head(s2,'B83:H83',['Kode','Topik','Sub-CPMK /batas','Masuk CPMK1','Masuk CPMK3','Status','Dasar']);
const sub=['1.1–1.3 /3.1–3.3 bersyarat','1.1','1.2 /1.3 sesuai kasus','1.3 /3.1 /3.3','3.1','3.1','3.1','3.1','3.1','3.1;3.2 bersyarat','3.2','3.3','Sesuai konteks','Sesuai konteks'];
for(let k=0;k<14;k++){const r=84+k,c=String.fromCharCode(69+k);s2.getRange(`B${r}:H${r}`).values=[[weeks[k],topics[k],sub[k],flags1[k],flags3[k],[0,12,13].includes(k)?'Menunggu konteks individual':'Dipakai pada tingkat CPMK',[0,12,13].includes(k)?'Satu skor belum mengonfirmasi domain kasus':'Setiap tugas dihitung sekali dalam satu CPMK']];s2.getRange(`${c}5`).formulas=[[`=E${r}`]];s2.getRange(`${c}6`).formulas=[[`=F${r}`]];}
table(s2,'B83:H97','PetaTopikMingguan');s2.getRange('B84:H97').format.wrapText=true;s2.getRange('B84:H97').format.rowHeight=58;s2.getRange('E84:F97').format.horizontalAlignment='right';s2.getRange('E84:F97').format.fill=amber;s2.getRange('E84:F97').dataValidation={rule:{type:'list',values:['0','1']}};
noteLine(s2,'B75:Z75','BT tidak dihitung nol. Rata-rata memakai tugas terkait yang terukur; seluruh tugas terkait BT menghasilkan BT.',23);
source(s2,76,'Sumber skor mingguan','mingguan','Z');
noteLine(s2,'B80:Z80','CPMK1: A02–A04. CPMK3: A04–A07 dan A09–A13. A01/A14/A15 belum dipakai karena konteksnya belum terkonfirmasi. A08/UTS terpisah.',24);
noteLine(s2,'B100:Z100','A04 mendukung CPMK1 dan CPMK3 karena tugas mencakup sahabat, profesional dan publik. Skor tunggal tidak direkonstruksi menjadi skor setiap sub-CPMK.',24);
noteLine(s2,'B101:Z101','Ini agregasi per tugas pada tingkat CPMK sesuai rubrik bagian4.1, bukan nilai per-sub-CPMK yang direka dari satu skor. Tugas yang hilang tetap BT; cakupan dilaporkan.',24);
// SHEET 3: five UTS sessions, each calculated from its six existing dimension scores.
noteLine(s3,'B5:O5','UTS1 berkontribusi ke CPMK2. UTS2a/2b dan UTS3a/3b ke CPMK4. Hanya sesi yang lengkap enam dimensi mendapat skor.',25);
head(s3,'B7:O7',['NIM','Nama','UTS1 /4','UTS2a /4','UTS2b /4','UTS3a /4','UTS3b /4','Sesi CPMK2 terukur /1','CPMK2 /4','Sesi CPMK4 terukur /4','CPMK4 UTS /4','Nilai UTS administratif /100','Cakupan konteks','Catatan']);
noteLine(s3,'B75:P75','Rata-rata sesi numerik dipakai dalam CPMK. Sesi BT tidak diberi nol. Cakupan: CPMK2 terbatas pada2.1 dan CPMK4 pada4.1 sesuai laporan UTS.',25);
source(s3,77,'Sumber penilaian UTS','uts','P');
noteLine(s3,'B80:P80','Nilai UTS administratif memerlukan nilai makalah pra-UTS dan seluruh sesi sesuai bobot instrumen. Data yang belum tersedia tetap BT, terpisah dari agregasi CPMK.',25);
head(s3,'B87:P87',['NIM','Nama','Sesi','Tujuan/konteks','Persepsi/validasi','Repertoar','Eksekusi','Adaptasi','Refleksi','Jumlah /24','Skor /4','Nilai /100','Status bukti','URL sesi','Alasan /batas']);
const kinds=['uts-1','uts-2a','uts-2b','uts-3a','uts-3b'];
// SHEET 4: TAIDA paper/slide mean is one aspect, project is another, each50%.
noteLine(s4,'B5:R5','UAS = aspek TAIDA50% + proyek tertulis50%, memakai komponen yang memiliki skor. Bukti BT tidak dihitung nol dan cakupan tetap ditampilkan.',25);
head(s4,'B7:S7',['NIM','Nama','Paper TAIDA /4','Slide TAIDA /4','Jenis TAIDA terukur /2','Aspek TAIDA /4','Proyek: audiens','Proyek: makna/bukti','Proyek: dialog tertulis','Proyek: tindak lanjut','Proyek: akuntabilitas','Kriteria proyek terukur /5','Proyek tertulis /4','Aspek UAS terukur /2','CPMK4 UAS /4','UAS /100','Cakupan bukti','Repo peserta']);
head(s4,'B76:C76',['Aspek UAS','Bobot'],28);s4.getRange('B77:C78').values=[['TAIDA',.5],['Proyek tertulis',.5]];s4.getRange('C77:C78').setNumberFormat('0%');s4.getRange('C77:C78').format.fill=amber;s4.getRange('C77:C78').format.horizontalAlignment='right';
head(s4,'H76:L76',['Audiens','Makna/bukti','Dialog tertulis','Tindak lanjut','Akuntabilitas'],30);s4.getRange('H77:L77').values=[[.1875,.25,.25,.1875,.125]];s4.getRange('H77:L77').setNumberFormat('0.00%');s4.getRange('H77:L77').format.horizontalAlignment='right';
noteLine(s4,'B80:S80','Proyek memakai lima kriteria tertulis. Semua lima kriteria harus cukup terbukti sebelum skor proyek diberikan; aspek lisan/nonverbal dikecualikan.',24);
noteLine(s4,'B81:S81','TAIDA paper dan slide dinilai dari lima tahap berbobot sama. Jika hanya satu jenis artefak terukur, aspek TAIDA memakai jenis itu dan mencatat cakupannya.',24);
head(s4,'B87:N87',['NIM','Nama','Jenis','Target','Attention','Interest','Desire','Action','Tahap terukur /5','Skor TAIDA /4','Nilai /100','URL artefak','Alasan /batas']);
// SHEET 1: equal average of four CPMK, with a strict completeness gate for final marks.
noteLine(s1,'B5:M5','Rata-rata CPMK memakai skor yang tersedia. Nilai akhir /100 dan huruf hanya diterbitkan bila keempat CPMK memiliki skor.',24);
noteLine(s1,'B6:M6','CPMK4: UTS50% + UAS50%. Komponen BT dikeluarkan dari bobot tersedia; ini bukan skor nol.',22);
head(s1,'B7:O7',['No.','NIM','Nama','Jenis baris','CPMK1 /4','CPMK2 /4','CPMK3 /4','CPMK4 /4','CPMK terukur /4','Rata-rata terukur /4','Nilai akhir /100','Huruf','Bukti CPMK4','Status nilai akhir']);
head(s1,'B76:F76',['Aturan perhitungan','','','','Nilai'],28);
const settings=[['Skala maksimum CPMK',4],['Skala nilai akhir',100],['Jumlah CPMK wajib',4],['Bobot UTS untuk CPMK4',.5],['Bobot UAS untuk CPMK4',.5]];
settings.forEach((x,i)=>{const r=78+i;s1.getRange(`B${r}:E${r}`).merge();s1.getRange(`B${r}`).values=[[x[0]]];s1.getRange(`F${r}`).values=[[x[1]]];s1.getRange(`B${r}:F${r}`).format.rowHeight=20;});
s1.getRange('F81:F82').setNumberFormat('0%');s1.getRange('F81:F82').format.fill=amber;s1.getRange('F78:F83').format.horizontalAlignment='right';s1.getRange('B83:E83').merge();s1.getRange('B83').values=[['Total bobot UTS/UAS']];s1.getRange('F83').formulas=[['=SUM(F81:F82)']];s1.getRange('F83').setNumberFormat('0%');
head(s1,'H77:K77',['Batas bawah /100','Huruf','Rentang','Jumlah'],30);
const bands=[[90,'A','90 ≤ x ≤100'],[80,'AB','80 ≤ x <90'],[70,'B','70 ≤ x <80'],[60,'BC','60 ≤ x <70'],[50,'C','50 ≤ x <60'],[40,'D','40 ≤ x <50'],[0,'E','x <40']];
s1.getRange('H78:J84').values=bands;s1.getRange('H78:H84').format.horizontalAlignment='right';s1.getRange('H78:K84').format.rowHeight=20;
for(let k=0;k<7;k++)s1.getRange(`K${78+k}`).formulas=[[`=COUNTIF(M8:M72,I${78+k})`]];
s1.getRange('H86:J86').merge();s1.getRange('H86').values=[['Mahasiswa dengan nilai akhir BT']];s1.getRange('K86').formulas=[['=COUNTIFS(E8:E72,"Mahasiswa",M8:M72,"BT")']];s1.getRange('H87:J87').merge();s1.getRange('H87').values=[['Baris contoh/dosen tidak dinilai']];s1.getRange('K87').formulas=[['=COUNTIF(E8:E72,"<>Mahasiswa")']];
source(s1,90,'Daftar identitas','peserta','O');
noteLine(s1,'B93:O93','Nilai dari bukti yang tersedia tetap disertai cakupan. CPMK1/3 berdasarkan topik mingguan; CPMK2 dari UTS; CPMK4 menggabungkan UTS dan aspek UAS yang telah dinilai.',26);
// Populate all identity-aligned rows and detail inputs before formulas recalculate.
for(let i=0;i<65;i++){
 const r=i+8,d=data.records[i],w=d.weekly;
 s2.getRange(`B${r}:R${r}`).values=[[d.nim,d.nama,d.kind,...weeks.map(k=>w.scores[k])]];
 for(const [flag,count,score]of [[5,'S','T'],[6,'U','V']]){
  const ct=weeks.map((_,k)=>{const c=String.fromCharCode(69+k);return `IF(COUNT(${c}${r})=1,${c}$${flag},0)`});
  s2.getRange(`${count}${r}`).formulas=[['='+ct.join('+')]];s2.getRange(`${score}${r}`).formulas=[[`=IF(D${r}<>"Mahasiswa","BT",IF(${count}${r}=0,"BT",SUMPRODUCT(E${r}:R${r},$E$${flag}:$R$${flag})/${count}${r}))`]];
 }
 s2.getRange(`W${r}`).formulas=[[`=IF(COUNT(E${r}:R${r})=0,"BT",SUM(E${r}:R${r}))`]];s2.getRange(`X${r}:Z${r}`).values=[[w.total==='—'?'BT':Number(w.total),w.line,'BT tetap BT; A01/A14/A15 belum dipetakan individual']];
 s3.getRange(`B${r}:C${r}`).values=[[d.nim,d.nama]];
 for(let k=0;k<5;k++){
  const dr=88+i*5+k,s=d.uts.sesi.find(x=>x.sesi===kinds[k]);if(!s)throw new Error('Missing UTS session');
  s3.getRange(`B${dr}:J${dr}`).values=[[d.nim,d.nama,kinds[k],...s.scores.map(v=>v===null?'BT':v)]];
  s3.getRange(`K${dr}`).formulas=[[`=IF(COUNT(E${dr}:J${dr})=6,SUM(E${dr}:J${dr}),"BT")`]];s3.getRange(`L${dr}`).formulas=[[`=IF(COUNT(K${dr})=1,K${dr}/6,"BT")`]];s3.getRange(`M${dr}`).formulas=[[`=IF(COUNT(L${dr})=1,L${dr}*25,"BT")`]];s3.getRange(`N${dr}:P${dr}`).values=[[s.status,s.url||'BT',s.catatan||'BT']];
  s3.getRange(`${String.fromCharCode(68+k)}${r}`).formulas=[[`=L${dr}`]];
 }
 s3.getRange(`I${r}`).formulas=[[`=COUNT(D${r})`]];s3.getRange(`J${r}`).formulas=[[`=D${r}`]];s3.getRange(`K${r}`).formulas=[[`=COUNT(E${r}:H${r})`]];s3.getRange(`L${r}`).formulas=[[`=IF(K${r}=0,"BT",AVERAGE(E${r}:H${r}))`]];s3.getRange(`M${r}:O${r}`).values=[[d.uts.nilai_akhir_uts??'BT','CPMK2:2.1; CPMK4:4.1','Skor sesi dan catatan lengkap ada pada tabel detail di bawah.']];
 s4.getRange(`B${r}:C${r}`).values=[[d.nim,d.nama]];
 for(let k=0;k<2;k++){
  const dr=88+i*2+k,kind=k===0?'paper':'slide',a=d.taida_stages[kind];const ss=['Target','Attention','Interest','Desire','Action'].map(t=>a?.skor_tahap[t]??'BT');
  s4.getRange(`B${dr}:I${dr}`).values=[[d.nim,d.nama,kind,...ss]];s4.getRange(`J${dr}`).formulas=[[`=COUNT(E${dr}:I${dr})`]];s4.getRange(`K${dr}`).formulas=[[`=IF(J${dr}=5,AVERAGE(E${dr}:I${dr}),"BT")`]];s4.getRange(`L${dr}`).formulas=[[`=IF(COUNT(K${dr})=1,K${dr}*25,"BT")`]];s4.getRange(`M${dr}:N${dr}`).values=[[a?.sumber||'BT',a?.alasan||'Belum cukup bukti artefak yang dapat dinilai.']];s4.getRange(`${k===0?'D':'E'}${r}`).formulas=[[`=K${dr}`]];
 }
 s4.getRange(`F${r}`).formulas=[[`=COUNT(D${r}:E${r})`]];s4.getRange(`G${r}`).formulas=[[`=IF(F${r}=0,"BT",AVERAGE(D${r}:E${r}))`]];
 s4.getRange(`H${r}:L${r}`).values=[d.project_scores];s4.getRange(`M${r}`).formulas=[[`=COUNT(H${r}:L${r})`]];s4.getRange(`N${r}`).formulas=[[`=IF(M${r}=5,SUMPRODUCT(H${r}:L${r},$H$77:$L$77),"BT")`]];
 s4.getRange(`O${r}`).formulas=[[`=COUNT(G${r},N${r})`]];
 s4.getRange(`P${r}`).formulas=[[`=IF(O${r}=0,"BT",IFERROR((IF(COUNT(G${r})=1,G${r}*$C$77,0)+IF(COUNT(N${r})=1,N${r}*$C$78,0))/(IF(COUNT(G${r})=1,$C$77,0)+IF(COUNT(N${r})=1,$C$78,0)),"BT"))`]];
 s4.getRange(`Q${r}`).formulas=[[`=IF(COUNT(P${r})=1,P${r}*25,"BT")`]];s4.getRange(`R${r}`).formulas=[[`=F${r}&"/2 artefak TAIDA; "&M${r}&"/5 kriteria proyek"`]];s4.getRange(`S${r}`).values=[[d.repo]];
 s1.getRange(`B${r}:E${r}`).values=[[i+1,d.nim,d.nama,d.kind]];
 s1.getRange(`F${r}:H${r}`).formulas=[[`=IF(E${r}<>"Mahasiswa","BT",'Sheet-2'!T${r})`,`=IF(E${r}<>"Mahasiswa","BT",'Sheet-3'!J${r})`,`=IF(E${r}<>"Mahasiswa","BT",'Sheet-2'!V${r})`]];
 s1.getRange(`I${r}`).formulas=[[`=IF(E${r}<>"Mahasiswa","BT",IF(COUNT('Sheet-3'!L${r},'Sheet-4'!P${r})=0,"BT",IFERROR((IF(COUNT('Sheet-3'!L${r})=1,'Sheet-3'!L${r}*$F$81,0)+IF(COUNT('Sheet-4'!P${r})=1,'Sheet-4'!P${r}*$F$82,0))/(IF(COUNT('Sheet-3'!L${r})=1,$F$81,0)+IF(COUNT('Sheet-4'!P${r})=1,$F$82,0)),"BT")))`]];
 s1.getRange(`J${r}`).formulas=[[`=COUNT(F${r}:I${r})`]];s1.getRange(`K${r}`).formulas=[[`=IF(J${r}=0,"BT",AVERAGE(F${r}:I${r}))`]];
 s1.getRange(`L${r}`).formulas=[[`=IF(J${r}=$F$80,K${r}/$F$78*$F$79,"BT")`]];
 let grade='$I$84';for(let k=5;k>=0;k--)grade=`IF(L${r}>=$H$${78+k},$I$${78+k},${grade})`;
 s1.getRange(`M${r}`).formulas=[[`=IF(E${r}<>"Mahasiswa","—",IF(COUNT(L${r})=0,"BT",${grade}))`]];
 s1.getRange(`N${r}`).formulas=[[`=COUNT('Sheet-3'!L${r},'Sheet-4'!P${r})&"/2 instrumen; UTS "&'Sheet-3'!K${r}&"/4 sesi; UAS "&'Sheet-4'!O${r}&"/2 aspek"`]];
 s1.getRange(`O${r}`).formulas=[[`=IF(E${r}<>"Mahasiswa","Tidak dinilai",IF(J${r}=$F$80,"Empat CPMK tersedia","BT: baru "&J${r}&"/4 CPMK"))`]];
}
table(s1,'B7:O72','RekapNilaiAkhir');table(s2,'B7:Z72','SkorTugas');table(s3,'B7:O72','RekapUTS');table(s3,'B87:P412','DetailUTS');table(s4,'B7:S72','RekapUAS');table(s4,'B87:N217','DetailTAIDA');
widths(s1,{B:45,C:105,D:255,E:105,F:90,G:90,H:90,I:90,J:95,K:110,L:110,M:80,N:235,O:200});
s1.getRange('B8:C72').setNumberFormat('@');s1.getRange('B8:B72').setNumberFormat('0');s1.getRange('B8:B72').format.horizontalAlignment='right';s1.getRange('F8:M72').format.horizontalAlignment='right';s1.getRange('F8:I72').setNumberFormat('0.00');s1.getRange('K8:L72').setNumberFormat('0.00');s1.getRange('D8:E72').format.wrapText=true;s1.getRange('N8:O72').format.wrapText=true;s1.getRange('B8:O72').format.rowHeight=48;bt(s1,'F8:M72');bt(s1,'O8:O72');
widths(s2,{B:105,C:255,D:120,S:100,T:95,U:100,V:95,W:110,X:105,Y:90,Z:320});for(const c of 'EFGHIJKLMNOPQR')s2.getRange(`${c}:${c}`).format.columnWidthPx=65;
input(s2,'E8:R72');s2.getRange('E5:R6').format.horizontalAlignment='right';s2.getRange('S8:Y72').format.horizontalAlignment='right';s2.getRange('T8:T72').setNumberFormat('0.00');s2.getRange('V8:V72').setNumberFormat('0.00');s2.getRange('C8:D72').format.wrapText=true;s2.getRange('Z8:Z72').format.wrapText=true;s2.getRange('B8:Z72').format.rowHeight=35;bt(s2,'T8:T72');bt(s2,'V8:V72');
widths(s3,{B:105,C:255,D:90,E:90,F:90,G:90,H:90,I:100,J:100,K:110,L:105,M:130,N:180,O:280,P:590});
s3.getRange('B8:O72').format.rowHeight=47;s3.getRange('C8:C72').format.wrapText=true;s3.getRange('N8:O72').format.wrapText=true;s3.getRange('D8:M72').format.horizontalAlignment='right';s3.getRange('D8:H72').setNumberFormat('0.00');s3.getRange('J8:J72').setNumberFormat('0.00');s3.getRange('L8:M72').setNumberFormat('0.00');input(s3,'E88:J412');s3.getRange('K88:M412').format.horizontalAlignment='right';s3.getRange('L88:M412').setNumberFormat('0.00');s3.getRange('B88:P412').format.wrapText=true;bt(s3,'D8:M72');bt(s3,'K88:M412');
widths(s4,{B:105,C:255,D:110,E:110,F:100,G:100,H:120,I:120,J:115,K:115,L:125,M:115,N:220,O:110,P:105,Q:105,R:310,S:110});
s4.getRange('B8:S72').format.rowHeight=46;s4.getRange('C8:C72').format.wrapText=true;s4.getRange('R8:R72').format.wrapText=true;s4.getRange('D8:Q72').format.horizontalAlignment='right';for(const c of ['D','E','G','N','P','Q'])s4.getRange(`${c}8:${c}72`).setNumberFormat('0.00');input(s4,'H8:L72');input(s4,'E88:I217');s4.getRange('J88:L217').format.horizontalAlignment='right';s4.getRange('K88:L217').setNumberFormat('0.00');s4.getRange('B88:N217').format.wrapText=true;bt(s4,'D8:Q72');bt(s4,'K88:L217');
source(s4,221,'Sumber skor proyek tertulis','proyek','S');source(s4,224,'Sumber asesmen TAIDA','taida','S');
noteLine(s4,'B227:S227','TAIDA dan proyek digabung sebagai dua aspek UAS. Aspek BT dikeluarkan dari penyebut bobot tersedia. Perubahan bobot tidak mengubah skor kriteria sumber.',24);
noteLine(s4,'B228:S228','UAS di file ini mencakup penerapan TAIDA pada dokumen dan kontribusi tertulis proyek. Tidak menyatakan semua konteks komunikasi publik atau kualitas lisan telah terukur.',24);
const links=[];
function link(s,cell,url,label){if(!url?.startsWith('https://'))return;s.getRange(cell).formulas=[[`=HYPERLINK("${url.replaceAll('"','""')}","${label}")`]];s.getRange(cell).format.font={name:font,size:10,color:'#245C88'};links.push({sheet:s.name,cell,url,label});}
for(let i=0;i<65;i++){
 const d=data.records[i],r=i+8;link(s4,`S${r}`,d.repo,'Repo peserta');
 for(let k=0;k<5;k++){const dr=88+i*5+k,s=d.uts.sesi.find(x=>x.sesi===kinds[k]);link(s3,`O${dr}`,s.url,'Buka transkrip');s3.getRange(`B${dr}:P${dr}`).format.rowHeight=Math.max(67,Math.ceil((s.catatan||'').length/85)*14+14);}
 for(let k=0;k<2;k++){const dr=88+i*2+k,a=d.taida_stages[k===0?'paper':'slide'];link(s4,`M${dr}`,a?.sumber,k===0?'Buka paper':'Buka slide');s4.getRange(`B${dr}:N${dr}`).format.rowHeight=Math.max(76,Math.ceil((a?.alasan||'').length/30)*14+16);}
}
s1.getRange('B78:K84').format.rowHeight=14;
wb.recalculate();
const near=(x,y)=>{if(typeof x!=='number'||Math.abs(x-y)>1e-8)throw new Error(`Expected${y}, got${x}`)};
for(let i=0;i<65;i++){
 const r=i+8,e=data.expected[i],scores=s1.getRange(`F${r}:I${r}`).values[0];scores.forEach((v,k)=>{if(typeof e.cpmk[k]==='number')near(v,e.cpmk[k]);else if(v!=='BT')throw new Error(`Expected BT for ${e.nim}`)});
 if(typeof e.final==='number')near(s1.getRange(`L${r}`).values[0][0],e.final);else if(s1.getRange(`L${r}`).values[0][0]!=='BT')throw new Error('Incomplete CPMK gave final score');
 const letter=s1.getRange(`M${r}`).values[0][0];if(letter!==(data.records[i].kind==='Mahasiswa'?e.letter:'—'))throw new Error('Letter mismatch');
}
// Exercise every exact letter boundary on the formula-driven grade cell, then restore its formula.
const f=s1.getRange('L8').formulas[0][0],neighbor=s1.getRange('L9').values[0][0];
for(const [value,expected]of [[100,'A'],[90,'A'],[89.999,'AB'],[80,'AB'],[79.999,'B'],[70,'B'],[69.999,'BC'],[60,'BC'],[59.999,'C'],[50,'C'],[49.999,'D'],[40,'D'],[39.999,'E'],[0,'E']]){s1.getRange('L8').values=[[value]];wb.recalculate();if(s1.getRange('M8').values[0][0]!==expected)throw new Error('Boundary grade failed');}
s1.getRange('L8').formulas=[[f]];wb.recalculate();
const dim=s3.getRange('E88').values[0][0];s3.getRange('E88').values=[['BT']];wb.recalculate();if(s1.getRange('G8').values[0][0]!=='BT'||s1.getRange('L8').values[0][0]!=='BT'||s1.getRange('M8').values[0][0]!=='BT')throw new Error('Missing CPMK2 must block final grade');s3.getRange('E88').values=[[dim]];
s1.getRange('F81').values=[[1]];s1.getRange('F82').values=[[0]];wb.recalculate();near(s1.getRange('I8').values[0][0],data.records[0].uts.cpmk4.skor_4);s1.getRange('F81:F82').values=[[.5],[.5]];wb.recalculate();if(s1.getRange('L9').values[0][0]!==neighbor)throw new Error('Independent student changed');near(s1.getRange('L8').values[0][0],data.expected[0].final);
await fs.writeFile(path.join(out,'fixed-links.json'),JSON.stringify(links,null,2));
await fs.writeFile(path.join(out,'formula-inspection.json'),JSON.stringify(await wb.inspect({kind:'region',sheetId:s1.name,range:'F8:O11',maxChars:3500}),null,2));
for(const [sheetName,range]of [['Sheet-1','B2:M14'],['Sheet-2','B2:M12'],['Sheet-3','B2:O12'],['Sheet-4','B2:R12']]){const p=await wb.render({sheetName,range,scale:1,format:'png'});await fs.writeFile(path.join(out,`preview-${sheetName}.png`),new Uint8Array(await p.arrayBuffer()));}
await(await SpreadsheetFile.exportXlsx(wb)).save(path.join(out,'rekap-nilai-akhir-kipp.xlsx'));
console.log(JSON.stringify({file:path.join(out,'rekap-nilai-akhir-kipp.xlsx'),sheets:4,rows:65,complete:33,letterBoundaryTests:14,driverTests:'passed',links:links.length}));

