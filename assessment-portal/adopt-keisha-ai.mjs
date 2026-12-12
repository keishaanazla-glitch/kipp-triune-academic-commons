import fs from 'node:fs/promises';
import path from 'node:path';
import {FileBlob,SpreadsheetFile} from '@oai/artifact-tool';
const nim=process.argv[2]??'18225059';
const root=path.resolve(import.meta.dirname,'..'),audit=path.join(root,`assessment-uts/adopt-ai-${nim}`),out=path.join(root,'outputs/rekap-nilai-kipp-20261211'),file=path.join(out,'rekap-nilai-akhir-kipp.xlsx'),backup=path.join(audit,'before-adoption.xlsx.bak');
try{await fs.access(backup);}catch{await fs.copyFile(file,backup);await fs.copyFile(path.join(out,'fixed-links.json'),path.join(audit,'before-links.json'));}
const d=JSON.parse(await fs.readFile(path.join(audit,'adoption.json'),'utf8'));
const wb=await SpreadsheetFile.importXlsx(await FileBlob.load(file)),s=wb.worksheets.getItem('Sheet-3');
const index=wb.worksheets.getItem('Sheet-1').getRange('C8:C72').values.findIndex(x=>x[0]===nim);if(index<0)throw Error('NIM missing');const main=8+index,detail=88+5*index,range=`B${detail}:M${detail+4}`;
console.log((await wb.inspect({kind:'region',sheetId:'Sheet-3',range,maxChars:900})).ndjson);
await fs.writeFile(path.join(audit,'before.png'),new Uint8Array(await(await wb.render({sheetName:'Sheet-3',range,scale:1.3,format:'png'})).arrayBuffer()));
if(process.argv.includes('--preview')){console.log('Before preview ready; workbook unchanged.');process.exit(0);}
const links=JSON.parse(await fs.readFile(path.join(out,'fixed-links.json'),'utf8'));
for(let k=0;k<5;k++){
 const r=detail+k,a=d.sessions[k];if(s.getRange(`B${r}`).values[0][0]!==d.nim||s.getRange(`D${r}`).values[0][0]!==a.sesi)throw Error('Identity mismatch');
 s.getRange(`E${r}:J${r}`).values=[a.scores];s.getRange(`N${r}`).values=[['Usulan AI diadopsi dosen — 12 Des 2026']];
 s.getRange(`O${r}`).formulas=[[`=HYPERLINK("${a.url}","Buka laporan ${a.sesi}")`]];
 const note=d.policy+' '+a.ai_rows.map(x=>{const c=x.split('|').slice(1,-1).map(z=>z.trim());return `${c[0]}=${c[1]}: ${c[2]}; ${c[3]}`;}).join(' | ')+' Batas: '+d.limitations;
 s.getRange(`P${r}`).values=[[note]];
 const entry={sheet:'Sheet-3',cell:`O${r}`,url:a.url,label:`Buka laporan ${a.sesi}`},old=links.find(x=>x.sheet===entry.sheet&&x.cell===entry.cell);if(old)Object.assign(old,entry);else links.push(entry);
}
s.getRange(`O${main}`).values=[[d.decision_type?`12 Des 2026: ${d.decision_type}; makalah tetap BT. Lihat detail sesi dan audit adopsi.`:'12 Des 2026: lima skor usulan AI dalam laporan diadopsi dosen; makalah tetap BT. Lihat detail sesi dan audit adopsi.']];
s.getRange('B82').values=[['Riwayat: pemeriksaan ulang 28 repo pada 11 Des 2026. Pada 12 Des, dosen mengadopsi skor AI Keisha dan Rijal serta penilaian ulang Ihsan, Olsen, Grasella, dan Maximillian. Jejak per dimensi, BT dan sumber tercatat di bawah.']];s.getRange('B82:P82').format.rowHeight=40;
wb.recalculate();
const expected=d.sessions.map(x=>x.scores.every(v=>typeof v==='number')?x.scores.reduce((a,b)=>a+b,0):'BT');for(let k=0;k<5;k++){const n=s.getRange(`K${detail+k}`).values[0][0];if(n!==expected[k])throw Error('Score total mismatch');}
if(s.getRange(`M${main}`).values[0][0]!=='BT')throw Error('Makalah must keep administrative UTS BT');
const first=s.getRange(`E${detail}`).values[0][0];s.getRange(`E${detail}`).values=[['BT']];wb.recalculate();if(wb.worksheets.getItem('Sheet-1').getRange(`M${main}`).values[0][0]!=='BT')throw Error('BT final gate failed');s.getRange(`E${detail}`).values=[[first]];wb.recalculate();
await fs.writeFile(path.join(audit,'after.png'),new Uint8Array(await(await wb.render({sheetName:'Sheet-3',range,scale:1.3,format:'png'})).arrayBuffer()));
await fs.writeFile(path.join(audit,'after-final.png'),new Uint8Array(await(await wb.render({sheetName:'Sheet-1',range:`C${main-1}:M${main+1}`,scale:1.3,format:'png'})).arrayBuffer()));
await(await SpreadsheetFile.exportXlsx(wb)).save(file);await fs.writeFile(path.join(out,'fixed-links.json'),JSON.stringify(links,null,2));
console.log('Adopted five UTS AI score vectors; BT propagation and administrative UTS checks passed.');
