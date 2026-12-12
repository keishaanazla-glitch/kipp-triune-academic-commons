import fs from 'node:fs/promises';
import path from 'node:path';
import {FileBlob,SpreadsheetFile} from '@oai/artifact-tool';
const root=path.resolve(import.meta.dirname,'..'),audit=path.join(root,'assessment-uts/recheck-cpmk2'),out=path.join(root,'outputs/rekap-nilai-kipp-20261211'),file=path.join(out,'rekap-nilai-akhir-kipp.xlsx'),backup=path.join(audit,'before-recheck.xlsx.bak');
try{await fs.access(backup);}catch{await fs.copyFile(file,backup);}
const wb=await SpreadsheetFile.importXlsx(await FileBlob.load(backup));
console.log((await wb.inspect({kind:'sheet',include:'id,name',maxChars:1500})).ndjson);
const s=wb.worksheets.getItem('Sheet-3');
await fs.writeFile(path.join(audit,'before.png'),new Uint8Array(await (await wb.render({sheetName:'Sheet-3',range:'B87:M94',scale:1.5,format:'png'})).arrayBuffer()));
const ds=JSON.parse(await fs.readFile(path.join(audit,'decisions.json'),'utf8'));
const links=JSON.parse(await fs.readFile(path.join(out,'fixed-links.json'),'utf8'));
for(const d of ds){
 const row=88+5*d.index,main=8+d.index;
 if(s.getRange(`B${row}`).values[0][0]!==d.nim)throw Error('NIM mismatch '+d.nim);
 s.getRange(`E${row}:J${row}`).values=[d.scores];
 s.getRange(`N${row}`).values=[[d.status]];
 const note='Periksa ulang 11 Des 2026. '+d.rationales.map((x,i)=>d.rationales.length===6?`D${i+1}=${d.scores[i]}: ${x}`:x).join(' | ')+'. Penilaian CPMK2 hanya konteks2.1; bukan bukti keluarga/sahabat atau performa lisan. Skor usulan AI dalam laporan tidak disalin.';
 s.getRange(`P${row}`).values=[[note]];
 s.getRange(`O${main}`).values=[[d.status+'. '+(d.rationales.length===6?d.rationales.filter((x,i)=>d.scores[i]==='BT').join('; '):d.rationales[0])]];
 s.getRange(`E${row}:J${row}`).format.horizontalAlignment='right';
 if(d.source){
  const url=d.source.url,label='Buka bukti UTS-1';
  s.getRange(`O${row}`).formulas=[[`=HYPERLINK("${url}","${label}")`]];
  const entry=links.find(x=>x.sheet==='Sheet-3'&&x.cell===`O${row}`);
  if(entry)Object.assign(entry,{url,label});else links.push({sheet:'Sheet-3',cell:`O${row}`,url,label});
 }
 wb.notes.add({id:`recheck:${d.nim}`,target:{cell:{sheetName:'Sheet-3',address:`P${row}`}},authorId:'',createdAt:'',body:{plainText:note+'\nSumber: '+(d.source?.url??'Tidak ditemukan')+'\nSHA256: '+(d.sha256??'—')}});
}
s.getRange('B82:P82').merge();s.getRange('B82').values=[['Pemeriksaan ulang 11 Des 2026: 28 repo; 16 CPMK2 memperoleh skor, 12 tetap BT. Detail skor, alasan dan tautan versi bukti ada di tabel bawah.']];s.getRange('B82:P82').format.wrapText=true;s.getRange('B82:P82').format.rowHeight=28;
wb.recalculate();
// Test missing dimension propagates to CPMK2 and final gate, then restore.
const test=ds.find(d=>d.scores.every(x=>typeof x==='number')),rr=88+5*test.index,mr=8+test.index;
s.getRange(`E${rr}`).values=[['BT']];wb.recalculate();
if(s.getRange(`J${mr}`).values[0][0]!=='BT'||wb.worksheets.getItem('Sheet-1').getRange(`M${mr}`).values[0][0]!=='BT')throw Error('BT propagation failed');
s.getRange(`E${rr}`).values=[[test.scores[0]]];wb.recalculate();
await fs.writeFile(path.join(audit,'after-uts.png'),new Uint8Array(await (await wb.render({sheetName:'Sheet-3',range:'B87:M94',scale:1.5,format:'png'})).arrayBuffer()));
await fs.writeFile(path.join(audit,'after-final.png'),new Uint8Array(await (await wb.render({sheetName:'Sheet-1',range:'B7:M16',scale:1.5,format:'png'})).arrayBuffer()));
const x=await SpreadsheetFile.exportXlsx(wb);await x.save(file);
await fs.writeFile(path.join(out,'fixed-links.json'),JSON.stringify(links,null,2));
console.log('Updated 28 UTS1 records; missing-dimension driver test passed.');
