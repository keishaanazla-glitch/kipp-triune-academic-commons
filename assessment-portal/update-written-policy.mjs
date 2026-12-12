import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import {FileBlob,SpreadsheetFile} from '@oai/artifact-tool';
const base=import.meta.dirname,root=path.resolve(base,'..'),dest=path.join(root,'outputs/penilaian-portal-cpmk4-20261211');
const file=path.join(dest,'penilaian-kontribusi-cpmk4.xlsx'),backup=path.join(base,'before-written-policy.xlsx.bak');
try{await fs.access(backup);}catch{await fs.copyFile(file,backup);}
const wb=await SpreadsheetFile.importXlsx(await FileBlob.load(backup));
const sh=n=>wb.worksheets.getItem(n),pen=sh('Penilaian'),main=sh('Rekap CPMK4'),met=sh('Metode'),buk=sh('Bukti'),src=sh('Sumber');
const data=JSON.parse(await fs.readFile(path.join(base,'workbook-data.json'),'utf8'));
const before=await wb.render({sheetName:main.name,range:'B2:H12',scale:1,format:'png'});await fs.writeFile(path.join(dest,'before-written-policy.png'),new Uint8Array(await before.arrayBuffer()));
console.log((await wb.inspect({kind:'region',sheetId:met.name,range:'D7:I8',maxChars:1200})).ndjson);
// K3 remains as an audit column. It has zero weight and is excluded from all completeness counts.
met.getRange('D8:I8').values=[[.1875,.25,0,.25,.1875,.125]];met.getRange('D8:I8').setNumberFormat('0.00%');
met.getRange('F7').values=[['K3 dikecualikan']];met.getRange('F8').format.fill='#F2F2F2';
met.getRange('B2').values=[['Rubrik CPMK 4 untuk aspek tertulis proyek']];
met.getRange('B5').values=[['Ketetapan dosen 11 Desember 2026: lima kriteria tertulis berbobot100%, tanpa penilaian lisan/nonverbal.']];
const policy={
16:'Subtotal dari lima kriteria tertulis dengan bobot baru. Jika kelimanya memiliki skor3, poin dan nilai sama-sama75/100. Jika satu kriteria tertulis masih BT, hanya poin parsial yang ditampilkan dan nilai lengkap tetap BT.',
17:'Jumlah bobot baru yang memiliki skor numerik. 100% berarti lima kriteria tertulis lengkap; 75% berarti dialog/adaptasi tertulis berbobot25% belum cukup terbukti. K3 berbobot0% dan tidak memengaruhi cakupan.',
18:'Penyampaian lisan/nonverbal dikecualikan untuk artefak tematik dan learning path sesuai ketetapan dosen. Kolom K3 dipertahankan sebagai catatan pemeriksaan sebelumnya dan tidak memengaruhi skor, nilai atau keputusan.',
19:'PR, review, discovery, respons dan revisi yang teratribusi mendukung komunikasi profesional4.1. Skor tertulis4.1 dihitung setelah kelima kriteria tertulis memiliki skor. Hasil ini tidak mengklaim kemampuan lisan/nonverbal telah terukur.',
21:'Rata-rata sub-CPMK yang memiliki skor; BT dikeluarkan dari penyebut hanya pada agregasi sub-CPMK. Skor rendah tetap masuk. Penghapusan K3 adalah perubahan instrumen yang ditetapkan dosen, bukan penghapusan bukti tertulis yang hilang.',
22:'55 mahasiswa memiliki nilai CPMK4 untuk aspek tertulis. Delapan masih BT: empat belum cukup bukti kontribusi individual dan empat belum cukup bukti dialog/adaptasi tertulis. Dua baris nonmahasiswa tidak dinilai.',
25:'Skor input dapat dimoderasi setelah lokasi bukti dicatat. Kelengkapan nilai hanya memerlukan K1, K2, K4, K5 dan K6. K3 tidak digunakan. Skor sub4.2/4.3 tetap memerlukan bukti konteks tersebut. Formula memperbarui rekap dari skor input.',
26:'CPMK4 pada file ini berarti aspek tertulis pada proyek artefak tematik dan learning path. Bukan nilai semester atau gabungan UTS/TAIDA. Tidak diberikan nilai huruf karena konversinya belum ditetapkan. Ketetapan ini tidak mengubah penilaian lisan pada bukti lain.',
27:'rubrik.md bagian6.1: bobot18,75% /25% /0% /25% /18,75% /12,5%. Skor per kriteria dan bukti individual dipertahankan. Lima kriteria tertulis harus lengkap sebelum nilai diberikan.'
};
for(const [r,text]of Object.entries(policy))met.getRange(`C${r}`).values=[[text]];
met.getRange('B18').values=[['Aspek dikecualikan']];met.getRange('B27').values=[['Dasar ketetapan baru']];
met.getRange('B33').values=[['K3 lisan/nonverbal (dikecualikan)']];
for(let k=0;k<6;k++)met.getRange(`C${31+k}`).formulas=[[`=${String.fromCharCode(68+k)}8`]];
met.getRange('C31:C36').setNumberFormat('0.00%');
pen.getRange('B2').values=[['Skor dan nilai CPMK 4 berdasarkan bukti tertulis']];
pen.getRange('B5').values=[['Lima kriteria tertulis dinormalisasi menjadi100%. K3 berbobot0% dan dikecualikan. Kriteria tertulis yang masih BT tetap menghalangi nilai lengkap.']];
pen.getRange('G7').values=[['K3 dikecualikan']];pen.getRange('K7').values=[['Kriteria tertulis terukur']];pen.getRange('L7').values=[['Cakupan bobot tertulis']];pen.getRange('M7').values=[['Poin tertulis terbukti /100']];pen.getRange('N7').values=[['Sub4.1 tertulis /4']];pen.getRange('Q7').values=[['CPMK4 tertulis /4']];pen.getRange('R7').values=[['Nilai CPMK4 tertulis /100']];pen.getRange('S7').values=[['Keputusan aspek tertulis']];
pen.getRange('G8:G72').format.fill='#F2F2F2';pen.getRange('B7:S7').format.rowHeight=46;
for(let i=0;i<data.students.length;i++){
 const r=i+8;
 pen.getRange(`K${r}`).formulas=[[`=COUNT(E${r}:F${r})+COUNT(H${r}:J${r})`]];
 const terms=['E','F','H','I','J'].map((c,k)=>`IF(COUNT(${c}${r})=1,Metode!$${['D','E','G','H','I'][k]}$8,0)`);
 pen.getRange(`L${r}`).formulas=[['='+terms.join('+')]];
 const points=['E','F','H','I','J'].map((c,k)=>`IF(COUNT(${c}${r})=1,${c}${r}*Metode!$${['D','E','G','H','I'][k]}$8/Metode!$C$7*Metode!$C$8,0)`);
 pen.getRange(`M${r}`).formulas=[[`=IF(K${r}=0,"BT",${points.join('+')})`]];
 pen.getRange(`N${r}`).formulas=[[`=IF(K${r}=5,SUMPRODUCT(E${r}:F${r},Metode!$D$8:$E$8)+SUMPRODUCT(H${r}:J${r},Metode!$G$8:$I$8),"BT")`]];
 // Q/R continue to aggregate the measurable sub-CPMK and convert /4 to /100.
 pen.getRange(`S${r}`).formulas=[[`=IF(D${r}<>"Mahasiswa","Di luar penilaian",IF(COUNT(Q${r})=0,"BT - bukti tertulis belum lengkap",IF(Q${r}>=Metode!$C$6,"Tercapai - aspek tertulis","Belum tercapai - aspek tertulis")))`]];
 const d=data.students[i];
 main.getRange(`K${r}`).values=[[d.kind!=='Mahasiswa'?'Dikeluarkan dari statistik mahasiswa.':d.scores.every(s=>s==='BT')?'Kontribusi individual belum cukup terverifikasi. BT bukan nol.':`${d.scores[3]==='BT'?'Dialog/adaptasi tertulis masih BT. ':''}CPMK4 aspek tertulis dalam konteks profesional4.1. K3 dikecualikan; konteks4.2/4.3 belum cukup terukur.${d.index===64?' Refleksi yang menyebut Kezia tidak diatribusikan pada Nasya.':''}`]];
 buk.getRange(`F${10+i*6}`).values=[['K3 dikecualikan dari penilaian tertulis sesuai ketetapan dosen. Bobot0%; tidak menjadi syarat kelengkapan dan tidak memengaruhi nilai CPMK4. Skor BT lama dipertahankan sebagai catatan bukti yang diperiksa.']];
}
main.getRange('B2').values=[['Nilai CPMK 4 berdasarkan kontribusi tertulis proyek']];
main.getRange('B5').formulas=[['=C79&" dari "&C76&" mahasiswa memperoleh nilai CPMK4 aspek tertulis. "&(C76-C79)&" masih BT."']];
main.getRange('B6').values=[['Lima kriteria tertulis berbobot100%. Aspek lisan/nonverbal dikecualikan sesuai ketetapan dosen.']];
main.getRange('D7').values=[['Skor CPMK4 tertulis /4']];main.getRange('E7').values=[['Nilai CPMK4 tertulis /100']];main.getRange('F7').values=[['Keputusan aspek tertulis']];main.getRange('G7').values=[['Cakupan bobot tertulis']];main.getRange('H7').values=[['Poin tertulis terbukti /100']];main.getRange('B7:K7').format.rowHeight=46;
main.getRange('B79').values=[['Nilai CPMK4 tertulis tersedia']];main.getRange('D79').values=[['Kelima kriteria tertulis terukur']];
// Refresh just the two affected table schemas so Excel's column names match the changed headers.
// Existing tables have no active filter selections or structured-reference formulas.
for(const [sheet,name,range]of [[main,'RekapHasil','B7:K72'],[pen,'SkorProyek','B7:S72']]){
 sheet.tables.items.find(t=>t.name===name).delete();
 const t=sheet.tables.add(range,true,name);t.style='TableStyleLight1';t.showFilterButton=true;
}
const rubric=await fs.readFile(path.join(root,'rubrik.md'));
const sourceRows=src.getRange('B8:H445').values;const ri=sourceRows.findIndex(x=>x[0]==='RUBRIK')+8;
if(ri<8)throw new Error('Rubrik source missing');
src.getRange(`E${ri}`).values=[['rubrik.md bagian6.1 (ketetapan tertulis)']];src.getRange(`G${ri}`).values=[[crypto.createHash('sha256').update(rubric).digest('hex')]];src.getRange(`H${ri}`).values=[['Ketetapan dosen11Desember2026 mengecualikan aspek lisan/nonverbal untuk artefak tematik dan learning path. Lima bobot tertulis menjadi18,75%/25%/25%/18,75%/12,5%. BT pada kriteria tertulis tetap memerlukan bukti.']];
wb.recalculate();
const near=(v,e)=>{if(typeof v!=='number'||Math.abs(v-e)>1e-8)throw new Error(`Expected ${e}, got ${v}`)};
near(pen.getRange('R8').values[0][0],68.75);
const neighbor=pen.getRange('R9').values[0][0],original=pen.getRange('E8').values[0][0];
pen.getRange('E8').values=[[0]];wb.recalculate();near(pen.getRange('R8').values[0][0],54.6875);near(main.getRange('E8').values[0][0],54.6875);
pen.getRange('E8').clear({applyTo:'contents'});wb.recalculate();if(pen.getRange('R8').values[0][0]!=='BT')throw new Error('Blank written score must leave grade BT');
pen.getRange('E8').values=[[original]];
// Oral entries have no effect, even if later an observer supplies one.
pen.getRange('G8').values=[[4]];wb.recalculate();near(pen.getRange('R8').values[0][0],68.75);pen.getRange('G8').values=[['BT']];
wb.recalculate();near(pen.getRange('R9').values[0][0],neighbor);
if(main.getRange('C79').values[0][0]!==55)throw new Error('Expected55 numerical grades');
for(const [sheetName,range]of [['Rekap CPMK4','B2:H14'],['Penilaian','B2:M13'],['Metode','B2:I22'],['Bukti','B7:F11']]){
 const p=await wb.render({sheetName,range,scale:1,format:'png'});await fs.writeFile(path.join(dest,`written-${sheetName.replaceAll(' ','-')}.png`),new Uint8Array(await p.arrayBuffer()));
}
await fs.writeFile(path.join(dest,'written-policy-inspection.json'),JSON.stringify(await wb.inspect({kind:'region',sheetId:pen.name,range:'K8:S10',maxChars:3500}),null,2));
await (await SpreadsheetFile.exportXlsx(wb)).save(file);
console.log(JSON.stringify({updated:file,numeric:55,btStudents:8,firstGrade:pen.getRange('R8').values[0][0],inputTests:'passed'}));
