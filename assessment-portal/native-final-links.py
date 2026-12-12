"""Write fixed citation URLs as native Excel relationships; values were authored by Artifact Tool."""
import pathlib,json,posixpath,zipfile,os
from lxml import etree as E
B=pathlib.Path(__file__).parent;D=B.parent/'outputs/rekap-nilai-kipp-20261211';F=D/'rekap-nilai-akhir-kipp.xlsx'
M='http://schemas.openxmlformats.org/spreadsheetml/2006/main';R='http://schemas.openxmlformats.org/officeDocument/2006/relationships';P='http://schemas.openxmlformats.org/package/2006/relationships'
with zipfile.ZipFile(F)as z:infos=z.infolist();parts={x.filename:z.read(x)for x in infos}
wb=E.fromstring(parts['xl/workbook.xml']);rels=E.fromstring(parts['xl/_rels/workbook.xml.rels']);targets={x.get('Id'):x.get('Target')for x in rels}
locations={x.get('name'):posixpath.normpath(posixpath.join('xl',targets[x.get('{'+R+'}id')])).lstrip('/')for x in wb.find('{'+M+'}sheets')}
links=json.loads((D/'fixed-links.json').read_text(encoding='utf-8'));by={}
for r in links:by.setdefault(r['sheet'],[]).append(r)
suffix={'printOptions','pageMargins','pageSetup','headerFooter','rowBreaks','colBreaks','customProperties','cellWatches','ignoredErrors','smartTags','drawing','legacyDrawing','legacyDrawingHF','picture','oleObjects','controls','webPublishItems','tableParts','extLst'}
for name,items in by.items():
 p=locations[name];ws=E.fromstring(parts[p]);rp=posixpath.join(posixpath.dirname(p),'_rels',posixpath.basename(p)+'.rels')
 rel=E.fromstring(parts[rp])if rp in parts else E.Element('{'+P+'}Relationships',nsmap={None:P})
 ids={x.get('Id')for x in rel};hl=ws.find('{'+M+'}hyperlinks')
 if hl is None:
  hl=E.Element('{'+M+'}hyperlinks');at=next((i for i,x in enumerate(ws)if E.QName(x).localname in suffix),len(ws));ws.insert(at,hl)
 existing={x.get('ref'):x for x in hl}
 cells={c.get('r'):c for c in ws.iter('{'+M+'}c')}
 for n,r in enumerate(items,1):
  c=cells[r['cell']]
  for child in list(c):
   if E.QName(child).localname in {'f','v','is'}:c.remove(child)
  c.set('t','inlineStr');E.SubElement(E.SubElement(c,'{'+M+'}is'),'{'+M+'}t').text=r['label']
  if r['cell']in existing:
   rid=existing[r['cell']].get('{'+R+'}id')
   target=next((x for x in rel if x.get('Id')==rid),None)
   if target is not None:target.set('Target',r['url'])
   continue
  rid='rIdNative'+str(n)
  while rid in ids:rid+='x'
  ids.add(rid);E.SubElement(rel,'{'+P+'}Relationship',Id=rid,Type=R+'/hyperlink',Target=r['url'],TargetMode='External')
  x=E.SubElement(hl,'{'+M+'}hyperlink',ref=r['cell']);x.set('{'+R+'}id',rid)
 parts[p]=E.tostring(ws,xml_declaration=True,encoding='UTF-8',standalone=True);parts[rp]=E.tostring(rel,xml_declaration=True,encoding='UTF-8',standalone=True)
tmp=F.with_suffix('.native.tmp');known={i.filename for i in infos}
with zipfile.ZipFile(tmp,'w',compression=zipfile.ZIP_DEFLATED)as z:
 for i in infos:z.writestr(i,parts[i.filename])
 for p,b in parts.items():
  if p not in known:z.writestr(p,b)
os.replace(tmp,F);print('Native source hyperlinks:',len(links))
