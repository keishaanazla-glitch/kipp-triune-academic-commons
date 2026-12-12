import pathlib,json,re,hashlib
B=pathlib.Path(__file__).parent;R=B.parent;P=R/'assessments/bahan/nilai-sementara.md'
text=P.read_text(encoding='utf-8');lines=text.splitlines();rows=[];header=None
for no,line in enumerate(lines,1):
 if not line.startswith('|'):continue
 cells=[x.strip()for x in line.strip().strip('|').split('|')]
 if cells[0]=='No.':header=cells;continue
 if not cells[0].isdigit():continue
 assert header and len(cells)==len(header)
 raw=dict(zip(header,cells));scores={k:(int(v)if v.isdigit()else'BT')for k,v in raw.items()if re.fullmatch(r'A\d\d',k)}
 assert all(v=='BT'or 1<=v<=4 for v in scores.values())
 total=sum(v for v in scores.values()if isinstance(v,int));assert raw['Total']==str(total)or(total==0 and raw['Total']=='—'),raw['NIM']
 rows.append({'nim':raw['NIM'],'name':raw['Nama'],'scores':scores,'total':raw['Total'],'line':no,'raw':raw})
assert len(rows)==65 and len({r['nim']for r in rows})==65
students=json.loads((B/'workbook-data.json').read_text(encoding='utf-8'))['students'];assert {r['nim']for r in rows}=={r['nim']for r in students}
lookup={r['nim']:r for r in rows};ordered=[{**lookup[s['nim']],'kind':s['kind']}for s in students]
data={'source':str(P),'source_sha256':hashlib.sha256(P.read_bytes()).hexdigest(),'headers':header,'original_order':rows,'ordered':ordered,'scale':[1,4]}
(B/'weekly-data.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps({'source_rows':len(rows),'with_scores':sum(any(isinstance(x,int)for x in r['scores'].values())for r in rows),'missing_all':sum(all(x=='BT'for x in r['scores'].values())for r in rows),'totals_reconciled':True,'nim_matched':True}))
