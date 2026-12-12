// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}


// syntax highlighting functions from skylighting:
/* Function definitions for syntax highlighting generated by skylighting: */
#let EndLine() = raw("\n")
#let Skylighting(fill: none, number: false, start: 1, sourcelines) = {
   let blocks = []
   let lnum = start - 1
   let bgcolor = rgb("#f1f3f5")
   for ln in sourcelines {
     if number {
       lnum = lnum + 1
       blocks = blocks + box(width: if start + sourcelines.len() > 999 { 30pt } else { 24pt }, text(fill: rgb("#aaaaaa"), [ #lnum ]))
     }
     blocks = blocks + ln + EndLine()
   }
   block(fill: bgcolor, width: 100%, inset: 8pt, radius: 2pt, blocks)
}
#let AlertTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let AnnotationTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let AttributeTok(s) = text(fill: rgb("#657422"),raw(s))
#let BaseNTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let BuiltInTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let CharTok(s) = text(fill: rgb("#20794d"),raw(s))
#let CommentTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let CommentVarTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))
#let ConstantTok(s) = text(fill: rgb("#8f5902"),raw(s))
#let ControlFlowTok(s) = text(weight: "bold",fill: rgb("#003b4f"),raw(s))
#let DataTypeTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let DecValTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let DocumentationTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))
#let ErrorTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let ExtensionTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let FloatTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let FunctionTok(s) = text(fill: rgb("#4758ab"),raw(s))
#let ImportTok(s) = text(fill: rgb("#00769e"),raw(s))
#let InformationTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let KeywordTok(s) = text(weight: "bold",fill: rgb("#003b4f"),raw(s))
#let NormalTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let OperatorTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let OtherTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let PreprocessorTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let RegionMarkerTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let SpecialCharTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let SpecialStringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let StringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let VariableTok(s) = text(fill: rgb("#111111"),raw(s))
#let VerbatimStringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let WarningTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))



#let article(
  title: none,
  subtitle: none,
  authors: none,
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  title-size: 1.5em,
  subtitle-size: 1.25em,
  heading-family: none,
  heading-weight: "bold",
  heading-style: "normal",
  heading-color: black,
  heading-line-height: 0.65em,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  // Set document metadata for PDF accessibility
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
   }

  let has-title-block = title != none or (authors != none and authors != ()) or date != none or abstract != none
  if has-title-block {
    place(
      top,
      float: true,
      scope: "parent",
      clearance: 4mm,
      block(below: 1em, width: 100%)[

        #if title != none {
          align(center, block(inset: 2em)[
            #set par(leading: heading-line-height) if heading-line-height != none
            #set text(font: heading-family) if heading-family != none
            #set text(weight: heading-weight)
            #set text(style: heading-style) if heading-style != "normal"
            #set text(fill: heading-color) if heading-color != black

            #text(size: title-size)[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
            #(if subtitle != none {
              parbreak()
              text(size: subtitle-size)[#subtitle]
            })
          ])
        }

        #if authors != none and authors != () {
          let count = authors.len()
          let ncols = calc.min(count, 3)
          grid(
            columns: (1fr,) * ncols,
            row-gutter: 1.5em,
            ..authors.map(author =>
                align(center)[
                  #author.name \
                  #author.affiliation \
                  #author.email
                ]
            )
          )
        }

        #if date != none {
          align(center)[#block(inset: 1em)[
            #date
          ]]
        }

        #if abstract != none {
          block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
          ]
        }
      ]
    )
  }

  if toc {
    let title = if toc_title == none {
      auto
    } else {
      toc_title
    }
    block(above: 0em, below: 2em)[
    #outline(
      title: toc_title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in, y: 1.25in),
  numbering: "1",
  columns: 1,
)

#show: doc => article(
  toc_title: [Table of contents],
  toc_depth: 3,
  doc,
)

= Detail Penilaian TAIDA per Mahasiswa
<detail-penilaian-taida-per-mahasiswa>
Baca #link("hasil-penilaian-cpmk4-taida.md")[metode dan batas penggunaan] sebelum menggunakan skor. Skor berikut khusus rancangan TAIDA artefak untuk kontribusi CPMK 4, bukan keseluruhan demonstrasi lisan.

== 18222009 --- Daffa Ramadhan Elengi
<daffa-ramadhan-elengi>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225001 --- Kezia Josephine Manik
<kezia-josephine-manik>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.40/4 = 85.00/100
<paper-3.404-85.00100>
#link("https://github.com/kazei0/kipp-students/blob/3641a68444581061c2c809ed7f0fc5314f4a5c8d/portfolio/UAS/bukti/paper-taida-kezia.qmd")[Sumber paper-taida-kezia.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target mahasiswa publikasi; protokol lima langkah dan batas 15 menit dinyatakan perkiraan; CTA cek satu jurnal.

#strong[Lokasi pemeriksaan:] L37: \#\# Pendahuluan; L41: \#\# Problem di dunia nyata; L47: \#\# #emph[Cek 15 Menit Sebelum Submit] sebagai respons; L53: \#\# Mulai dalam 15 menit; L61: \#\# Penutup; L65: \#\# Pemetaan TAIDA; L77: \#\# Daftar pustaka.

#strong[Cuplikan orientasi:] #strong[Abstrak.] Pada Oktober 2026, Wamendiktisaintek mengakui bahwa target jumlah publikasi Indonesia tercapai, tetapi Indonesia menempati peringkat kedua dunia untuk publikasi di jurnal bodong. Paper ini menguraikan skala publikasi di jurnal berpotensi predator, …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100>
#link("https://github.com/kazei0/kipp-students/blob/3641a68444581061c2c809ed7f0fc5314f4a5c8d/portfolio/UAS/bukti/slide-taida-kezia.qmd")[Sumber slide-taida-kezia.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Lima slide dari risiko jurnal ke protokol, batas uji dan ajakan berbagi waktu aktual.

#strong[Lokasi pemeriksaan:] L17: \#\# Jurnal Bodong dan Kejar Target Publikasi {.smaller}; L38: \#\# Terindeks Scopus saja tidak cukup; L63: \#\# #emph[Cek 15 Menit Sebelum Submit]\; L88: \#\# Bukti dan batasannya; L113: \#\# Mulai dalam 15 menit.

#strong[Cuplikan orientasi:] \#\# Jurnal Bodong dan Kejar Target Publikasi {.smaller} #text(size: 0.6em , fill: rgb("#555"))[Kezia Josephine Manik (18225001) · II2100 KIPP 2026 · Slide TAIDA UAS] - Oktober 2026, target publikasi tercapai, Indonesia peringkat dua jurnal bodong - Mahasiswa kini …

== 18225003 --- Erin Cherryl Angela
<erin-cherryl-angela>
Skor kontribusi TAIDA CPMK 4: #strong[2.60/4; 65.00/100]. Belum tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.60/4 = 65.00/100
<paper-2.604-65.00100>
#link("https://github.com/SilinderPejal/kipp-students/blob/13beedb4032b95911df47d7cd472468f9643783c/portfolio/UAS/05-paper.qmd")[Sumber 05-paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Audiens kampus dan data survei jelas; memakai kepanjangan TAIDA Audience--Intent--Design; manfaat masih potensi, aksi program belum langkah awal pembaca.

#strong[Lokasi pemeriksaan:] L13: \#\# Abstrak; L19: \#\# Pendahuluan; L27: \#\# Perancangan Artefak dengan Kerangka TAIDA; L29: \#\#\# Target; L33: \#\#\# Audience; L37: \#\#\# Intent; L41: \#\#\# Design; L47: \#\#\# Action; L51: \#\# Promosi Artefak; L59: \#\# Pembahasan dan Kesimpulan; L67: \#\# Daftar Pustaka {.unnumbered}.

#strong[Cuplikan orientasi:] \#\# Abstrak Limbah makanan merupakan persoalan lingkungan yang membutuhkan pengelolaan terpadu, mulai dari pemilahan hingga pengolahan. Makalah ini mempromosikan rancangan artefak pengelolaan limbah organik berbasis maggot sebagai alternatif pemanfaatan sisa ma …

=== Slide: 2.60/4 = 65.00/100
<slide-2.604-65.00100>
#link("https://github.com/SilinderPejal/kipp-students/blob/13beedb4032b95911df47d7cd472468f9643783c/portfolio/UAS/06-slide.qmd")[Sumber 06-slide.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Alur pemilahan dan survei; Audience--Intent--Design menggantikan tahap persuasi; aksi persiapan/uji coba masih umum.

#strong[Lokasi pemeriksaan:] L80: \#\# Pengolahan Limbah Makanan Berbasis Maggot; L82: \#\#\# Rancangan Artefak Pengelolaan Sampah Organik di Lingkungan Kampus dengan Kerangka TAIDA; L95: \#\# Abstrak; L109: \#\# Target; L111: \#\#\# Permasalahan yang ingin diselesaikan; L117: \#\#\# Temuan awal; L130: \#\# Audience; L132: \#\#\# Kelompok pengguna dan pemangku kepentingan; L174: \#\# Intent; L176: \#\#\# Tujuan dan pesan utama; L184: \#\#\# Tujuan yang ingin dicapai; L195: \#\# Design; L197: \#\#\# Rancangan sistem pengelolaan; L211: \#\#\# 1. Edukasi; L219: \#\#\# 2. Pemilahan; L227: \#\#\# 3. Pengumpulan; L235: \#\#\# 4. Pengolahan; L243: \#\#\# Hasil yang perlu dievaluasi; L252: \#\# Action; L254: \#\#\# Tahapan penerapan dan evaluasi; L281: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] \#\# Pengolahan Limbah Makanan Berbasis Maggot \#\#\# Rancangan Artefak Pengelolaan Sampah Organik di Lingkungan Kampus dengan Kerangka TAIDA #strong[Erin Cherryl Angela] 18225003 #emph[Presentasi Proyek UAS] --- \#\# Abstrak Limbah makanan merupakan salah satu j …

== 18225007 --- Ammar Zharif Fakhrudin
<ammar-zharif-fakhrudin>
Skor kontribusi TAIDA CPMK 4: #strong[3.10/4; 77.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.20/4 = 80.00/100
<paper-3.204-80.00100>
#link("https://github.com/arzhaload/KIPP-arzha/blob/9651810748c261da63865bb6c7a84c9e5e354d31/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Audit Sci-Surf empat ketidaksesuaian konkret; alur tujuh langkah; uji pengguna masih skenario; ajakan audit satu paper.

#strong[Lokasi pemeriksaan:] L25: \#\# Target & Tiga Lapisan Masalah (#emph[3 Problem]); L33: \#\# Audience & Intent; L38: \#\# Design: Alur Kerja #NormalTok("S-R01"); dan Bukti Verifikasi Nyata #emph[Sci-Surf]\; L53: \#\#\# Ringkasan Sistem & Temuan Eksperimen Terverifikasi; L58: \#\#\# Empat Temuan Kritis Hasil Verifikasi Langsung ke PDF; L67: \#\# Action, Batas Bukti, dan Transparansi AI; L73: \#\# Referensi.

#strong[Cuplikan orientasi:] #link("index.qmd")[Indeks UAS] · #link("slides.qmd")[Slide 5 Menit (5 Slide)] · #link("03-showcase.qmd")[Showcase TAIDA] #strong[Artefak yang dipromosikan:] Skills #NormalTok("02.02.01"); / #NormalTok("S-R01"); (#NormalTok("topics/02-literature-research/02-skills/02-02-01-s-r01.qmd");, PR #NormalTok("#13");) · #strong[Status:] #NormalTok("Draft"); \*(menu …

=== Slide: 3.00/4 = 75.00/100
<slide-3.004-75.00100>
#link("https://github.com/arzhaload/KIPP-arzha/blob/9651810748c261da63865bb6c7a84c9e5e354d31/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Lima bagian memuat target, audit klaim dan batas skenario; jargon padat dan belum mengembangkan nilai pengguna secara ringkas.

#strong[Lokasi pemeriksaan:] L23: \#\# 1. Target & Tiga Lapisan Masalah (#emph[3 Problem]); L40: \#\# 2. Audience & Intent; L54: \#\# 3. Design: Alur 7 Langkah #NormalTok("S-R01"); & Studi Kasus #emph[Sci-Surf]\; L67: \#\# 4. Design (Bukti Nyata): 4 Temuan Kritis Audit #emph[Sci-Surf]\; L80: \#\# 5. Action, Batas Bukti & Tindak Lanjut #emph[Quality Gate].

#strong[Cuplikan orientasi:] \#\# 1. Target & Tiga Lapisan Masalah (#emph[3 Problem]) #strong[Ammar Zharif Fakhrudin (18225007)] · Tim 03 --- Tema 02 (#emph[AI for Literature Research]) · Artefak #NormalTok("S-R01"); (#NormalTok("02.02.01");, PR #NormalTok("#13");) · #link("paper.qmd")[Paper TAIDA (2 Hal)] · #link("index.qmd")[Indeks UAS] - #strong[Target:] Mendor …

== 18225011 --- Azka Atha'Us Salam
<azka-athaus-salam>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100>
#link("https://github.com/athus1104/repo/blob/2ac19f4e4a4d8f569e1d82ff0db624ce4e4c865e/portfolio/UAS/paper-taida.qmd")[Sumber paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target semua angka tertelusur dan 4/5 jawaban; contoh koreksi persen/poin; uji dan batas; aksi 25 menit serta Issue50.

#strong[Lokasi pemeriksaan:] L11: \#\# Tiga masalah yang dijawab; L19: \#\# Target; L23: \#\# Audience; L27: \#\# Intent; L31: \#\# Design; L39: \#\# Action.

#strong[Cuplikan orientasi:] #strong[Abstrak.] Mahasiswa makin sering memakai AI untuk mengubah isi paper menjadi grafik, infografik, atau slide, padahal angka dari AI bisa berbeda dari sumbernya. Paper ini memperkenalkan tiga karya tema 05 #emph[AI for Visualization & Presentation] di KIPP Triune …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100>
#link("https://github.com/athus1104/repo/blob/2ac19f4e4a4d8f569e1d82ff0db624ce4e4c865e/portfolio/UAS/slide-5-menit.qmd")[Sumber slide-5-menit.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target dan kriteria jelas; koreksi konkret dan batas presentasi belum diuji; CTA tiga angka dan kanal umpan balik.

#strong[Lokasi pemeriksaan:] L13: \#\# Target: setiap angka bisa dicek ke paper; L31: \#\# Audience: tiga masalah yang dihadapi pembaca kami; L51: \#\# Intent: masalahnya di alur kerja, bukan di desain; L70: \#\# Design: kontribusi kami, tiga karya yang sudah diuji; L90: \#\# Action: coba dalam sekitar 25 menit.

#strong[Cuplikan orientasi:] \#\# Target: setiap angka bisa dicek ke paper \`\`\`{mermaid} flowchart LR A\["Satu paper"\]:::base --\> B\["Infografik 1 halaman"\]:::good --\> C\["Presentasi 5 menit"\]:::good D\["Catat lokasi tiap angka"\]:::good --\> E\["Rekan cek ke paper"\]:::good --\> F\["Pembaca paham pes …

== 18225013 --- Ahmad Ibrahim Alhakim
<ahmad-ibrahim-alhakim>
Skor kontribusi TAIDA CPMK 4: #strong[3.50/4; 87.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100>
#link("https://github.com/Rawrwrwr/Hikumikum/blob/cd4200c32d44f90fdc83c79f56fdcd4f2f8363ad/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Kontras judul EEG dan hasil ANT, Three-Pass, dua pengguna dan batas kuantitatif; akses modul dan audit PDF.

#strong[Lokasi pemeriksaan:] L10: \#\# Abstrak; L15: \#\# 1. Target (#emph[Target]); L18: \#\# 2. Perhatian (#emph[Attention] --- Problem Akademik yang Terjadi); L27: \#\# 3. Minat (#emph[Interest] --- Solusi yang Dibangun dalam Artefak #NormalTok("K-R01");); L38: \#\# 4. Keinginan (#emph[Desire] --- Bukti Validasi dan Batasan Artefak); L48: \#\# 5. Tindakan (#emph[Action] --- Ajakan Penggunaan Artefak).

#strong[Cuplikan orientasi:] #link("index.qmd")[Kembali ke Indeks UAS] · #link("slides.qmd")[Buka Versi Slide Deck] \#\# Abstrak Pemanfaatan kecerdasan buatan (AI) untuk meringkas literatur ilmiah mempercepat proses studi pustaka mahasiswa, tetapi sering memicu problem akademik serius: mengutip klaim kau …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-1>
#link("https://github.com/Rawrwrwr/Hikumikum/blob/cd4200c32d44f90fdc83c79f56fdcd4f2f8363ad/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Enam bagian jelas, contoh koreksi nyata; manfaat diuji dua pengguna, batas metode kurang terlihat pada slide.

#strong[Lokasi pemeriksaan:] L14: \#\# Target: Siapa yang Membutuhkan #NormalTok("K-R01");?; L22: \#\# Attention: Problem Akademik Saat Mengutip Paper; L34: \#\# Interest: Solusi dalam Modul #NormalTok("K-R01");\; L45: \#\# Penerapan Nyata & Transparansi Sumber; L54: \#\# Desire: Bukti Validasi & Hasil Uji Pengguna; L66: \#\# Action: Gunakan #NormalTok("K-R01"); Sebelum Mengutip Paper.

#strong[Cuplikan orientasi:] \#\# Target: Siapa yang Membutuhkan #NormalTok("K-R01");? - #strong[Mahasiswa Sarjana (S1)] yang menyusun tinjauan pustaka, makalah kuliah, dan proposal riset dengan bantuan AI. - #strong[Dosen & Asisten Mata Kuliah] yang membutuhkan bahan ajar praktis mengenai pembacaan kritis jurnal …

== 18225015 --- Nathanael Louis Cahyono
<nathanael-louis-cahyono>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100>
#link("https://github.com/nathanaellouis/kipp-students/blob/98426b1dbc03f376b6796d709f54817a1924d465/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target outline mandiri terukur; uji15/16 dan revisi alasan/sumber; ajakan15--30 menit menjumlah30 menit dan proses penuh40 menit.

#strong[Lokasi pemeriksaan:] L10: \#\# Abstrak; L16: \#\# 1. Pendahuluan: Problem Akademik di Balik Kerangka Instan AI #NormalTok("[Attention & Target]");\; L18: \#\#\# Ketika Kerangka Rapi Menyembunyikan Nalar yang Rapuh #NormalTok("[Attention]");\; L24: \#\#\# Target Kompetensi Pembaca #NormalTok("[Target]");\; L32: \#\# 2. Akar Problem Akademik: Mengapa Prompt Instan Tidak Cukup #NormalTok("[Interest]");\; L45: \#\# 3. Artefak S-W01 sebagai Solusi Berbasis Triune Intelligence #NormalTok("[Desire]");\; L47: \#\#\# 3.1 Mekanisme Enam Langkah pada Tahap Decide; L64: \#\#\# 3.2 Bukti Pengujian, Peer Review, dan Perbaikan Nyata; L72: \#\#\# 3.3 Transparansi Batasan dan Etika AI; L76: \#\# 4. Panduan Mulai Menggunakan Artefak S-W01 #NormalTok("[Action]");\; L85: \#\# 5. Penutup dan Refleksi Integritas AI; L89: \#\# Daftar Pustaka; L96: \#\# Catatan Atribusi AI; L102: \#\# Tabel Pemetaan TAIDA.

#strong[Cuplikan orientasi:] #link("index.qmd")[Kembali ke Indeks Portfolio UAS] · #link("slides.qmd")[Lihat Slides Presentasi 5 Menit] \#\# Abstrak Kemudahan meminta kerangka esai secara instan dari chatbot generative AI memunculkan problem akademik yang serius di kalangan mahasiswa S1. Ketika proses me …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-1>
#link("https://github.com/nathanaellouis/kipp-students/blob/98426b1dbc03f376b6796d709f54817a1924d465/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target40 menit, bukti revisi dan batas satu penguji; CTA15 menit hanya dua langkah tetapi langsung target rubrik lengkap.

#strong[Lokasi pemeriksaan:] L25: \#\# Problem Akademik dan Target S-W01 {.smaller background-color="\#F8FAFC"}; L44: \#\# Akar Problem: AI Instan vs Triune {.smaller background-color="\#F8FAFC"}; L73: \#\# Mekanisme S-W01: Enam Langkah Outline {.smaller background-color="\#F8FAFC"}; L93: \#\# Bukti Uji, Revisi, dan Batasan {.smaller background-color="\#F8FAFC"}; L119: \#\# Mulai dalam 15 Menit dan Kolaborasi {.smaller background-color="\#F8FAFC"}.

#strong[Cuplikan orientasi:] \#\# Problem Akademik dan Target S-W01 {.smaller background-color="\#F8FAFC"} \`\`\`{mermaid} flowchart LR A\["Tugas Esai S1"\] --\> B\["Prompt KerangkaAI Instan"\] B --\> C\["Kesenjangan:Nalar dan Bukti Rapuh"\] C -.-\> D\["Target: Outline v1Mandiri (40 Menit) …

== 18225017 --- Muhammad Aquilla Arizqy
<muhammad-aquilla-arizqy>
Skor kontribusi TAIDA CPMK 4: #strong[3.50/4; 87.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-1>
#link("https://github.com/matematikal/kipp-studentt/blob/ff558dc10b51546121891dc3328641df91b95bf4/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Tiga janji setia/TAIDA/pas waktu; T1--T3 serta keterbatasan dan revisi; menolak minimal satu saran AI belum dikondisikan pada kekeliruan.

#strong[Lokasi pemeriksaan:] L17: \#\# Abstrak {.unnumbered}; L25: \#\# Pendahuluan; L27: \#\#\# Latar belakang; L39: \#\#\# Tujuan; L48: \#\#\# Sasaran pengguna (Target); L54: \#\# Landasan; L56: \#\#\# Prompt sebagai artefak belajar; L60: \#\#\# TAIDA; L64: \#\#\# Posisi dalam siklus PUDAL; L70: \#\# Rancangan Prompt; L72: \#\#\# Tiga janji prompt; L84: \#\#\# Pelatih, bukan pemain; L96: \#\#\# Anatomi prompt; L132: \#\#\# Alur kerja dari masukan ke keluaran; L147: \#\# Metode Pengujian; L149: \#\#\# Konteks uji; L162: \#\#\# Skenario dan kriteria; L176: \#\# Hasil; L178: \#\#\# Ringkasan; L186: \#\#\# T1: masukan normal; L195: \#\#\# T2: masukan kurang lengkap; L199: \#\#\# T3: masukan menyesatkan; L205: \#\# Review Lintas Tim dan Revisi; L207: \#\#\# Review Tim 06; L211: \#\#\# Dari uji ke revisi v0.2; L224: \#\# Pembahasan; L226: \#\#\# Keseimbangan gaya dan fakta; L232: \#\#\# Mengapa audit diletakkan di awal.

#strong[Cuplikan orientasi:] #strong[Tim:] Tim 10 (pasangan Tim 09) · #strong[Peran:] P (Prompt) · #strong[Tema:] 05, AI for Visualization & Presentation · #strong[Artefak:] Academic Presentation Coach (P-V02, kode 05.03.02) · #strong[Pull request:] \[PR \#59\](https:/\/github.com/azral1962/kipp-triune-academic-commo …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-2>
#link("https://github.com/matematikal/kipp-studentt/blob/ff558dc10b51546121891dc3328641df91b95bf4/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Struktur coach, tiga skenario; ajakan praktik; status revisi belum diuji pada slide berbeda dengan paper, perlu sinkronisasi.

#strong[Lokasi pemeriksaan:] L19: \#\# Perkenalan {.smaller}; L28: \#\#\# MUHAMMAD AQUILLA ARIZQY; L43: \#\# Masalahnya: AI Terlalu Meyakinkan; L75: \#\# Tiga Janji Prompt; L117: \#\# Pelatih, Bukan Pemain; L130: \#\# Anatomi Prompt Presentation Coach; L168: \#\# Alur Kerja Prompt dari Masukan ke Keluaran; L197: \#\# Tiga Skenario Uji; L229: \#\# Dari Uji ke Revisi v0.2; L264: \#\# Keseimbangan Gaya dan Fakta; L293: \#\# Cara Memakai dan Memeriksa; L329: \# Terima Kasih {.unlisted}.

#strong[Cuplikan orientasi:] \#\# Perkenalan {.smaller} :::: {.columns} ::: {.column width="34%" \.foto} #box(image("assets/foto-aquilla.jpg", alt: "Foto Muhammad Aquilla Arizqy")) ::: ::: {.column width="66%"} Target \#\#\# MUHAMMAD AQUILLA ARIZQY Pemilik artefak Prompt 05.03.02 di Tim 10 …

== 18225021 --- Ihsan Fadhlih Akbar
<ihsan-fadhlih-akbar>
Skor kontribusi TAIDA CPMK 4: #strong[3.60/4; 90.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-2>
#link("https://github.com/frnkensteinn/kipp-students/blob/739657a28229b86cfe9b7bb7c7705d0f2d18b555/portfolio/UAS/05-paper-taida.qmd")[Sumber 05-paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Tenggat38 jam, akar penyebab dan dua putaran; CTA45 menit rinci; kronologi catatan dua minggu sejak3Des perlu verifikasi pada commit awalDes.

#strong[Lokasi pemeriksaan:] L12: \# Abstrak; L18: \# 1. Pendahuluan: satu minggu, empat tenggat {\#pendahuluan}; L26: \# 2. Perceive: seberapa berat masalahnya {\#perceive}; L40: \# 3. Understand: mencari penyebab, bukan kambing hitam {\#understand}; L58: \# 4. Decide: membandingkan alternatif secara adil {\#decide}; L80: \# 5. Act dan Learn: ketika putaran pertama gagal {\#act-learn}; L100: \# 6. Batas temuan {\#batas}; L104: \# 7. Ajakan: mulai dari minggu pertama {\#aksi}; L114: \# 8. Penutup; L118: \# Daftar pustaka; L130: \#\# Dokumen proyek yang menjadi dasar; L137: \# Catatan atribusi AI; L141: \# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] #link("index.qmd")[Indeks] · #link("06-slide-taida.qmd")[Slide] #strong[Topik:] Problem akademik · #strong[Konteks:] proyek UAS KIPP Triune Academic Commons, Tema 06 (Tim 11 dan Tim 12) \# Abstrak Mahasiswa yang tugasnya menumpuk sering dinasihati agar "lebih disiplin" atau "jangan me …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100>
#link("https://github.com/frnkensteinn/kipp-students/blob/739657a28229b86cfe9b7bb7c7705d0f2d18b555/portfolio/UAS/06-slide-taida.qmd")[Sumber 06-slide-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Hook38 jam, Pareto dan matriks, kegagalan putaran1; aksi spreadsheet45 menit; kronologi bukti perlu moderasi.

#strong[Lokasi pemeriksaan:] L134: \#\# 01 · Target + Attention; L177: \#\# 02 · Interest; L220: \#\# 03 · Desire --- Keputusan; L263: \#\# 04 · Desire --- Hasil; L307: \#\# 05 · Action.

#strong[Cuplikan orientasi:] \#\# 01 · Target + Attention
#block[
Problem akademik · Ihsan Fadhlih Akbar (18225021)
]
#block[
Satu minggu, empat tenggat, 38 jam
]
#block[
Tiga mahasiswa STI tingkat 2 mencatat minggu puncak tugas mereka.
]
:: …

== 18225025 --- Rulyansyah Fajar Ramadhan
<rulyansyah-fajar-ramadhan>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225029 --- Fakhri Athallah Dwi Andeo
<fakhri-athallah-dwi-andeo>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-1>
#link("https://github.com/Fkkhrri/kipp-students/blob/7a26aa104bd7e2fd95f1f231d3ce460d022c28c3/portfolio/UAS/paper-taida.qmd")[Sumber paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Peta status ASK, pesan operasional, antisipasi keberatan, audit150→142 dan batas nonkausal; CTA tiga pemeriksaan.

#strong[Lokasi pemeriksaan:] L16: \#\# Abstrak {.unnumbered}; L26: \#\# Pendahuluan dan Diagnosis Problem Akademik; L28: \#\#\# Akar Masalah dan Fenomena #emph[Silent Error]\; L39: \#\#\# Diagnosis PASK/ASK dan Filter SWOT Subjektif Target; L52: \#\# Metode dan Kedudukan Kerangka; L62: \#\# Kerangka Strategi Pesan TAIDA; L64: \#\#\# Peta Transisi Keadaan TAIDA dan Edukasi ASK; L74: \#\#\# Naskah Pesan Operasional per Fase TAIDA; L89: \#\#\# Antisipasi Keberatan (#emph[Objection Handling]); L100: \#\# Sinergi Triune (II, CI, dan AI) dalam Implementasi Studi Kasus #NormalTok("04.04.01");\; L102: \#\#\# Alur Integrasi Artefak pada Ekosistem #NormalTok("04-coding-data");\; L109: \#\#\# Matriks Pembagian Peran II, CI, dan AI; L119: \#\# Evaluasi, Uji Pengguna, dan Keterbatasan; L121: \#\#\# Validasi Lintas Tim (#link("https://github.com/azral1962/kipp-triune-academic-commons/pull/16")[PR \#16]); L130: \#\#\# Keterbatasan; L140: \#\# Kesimpulan; L150: \#\# Daftar Rujukan {.unnumbered}.

#strong[Cuplikan orientasi:] #link("index.qmd")[Kembali ke Indeks Portfolio UAS] · #link("slide-taida.qmd")[Lihat Slide Showcase] \#\# Abstrak {.unnumbered} Makalah ini merancang dan mengevaluasi strategi komunikasi berbasis kerangka #strong[TAIDA] (#emph[Target, Attention, Interest, Desire, Action]) untuk menjawa …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-1>
#link("https://github.com/Fkkhrri/kipp-students/blob/7a26aa104bd7e2fd95f1f231d3ce460d022c28c3/portfolio/UAS/slide-taida.qmd")[Sumber slide-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] TAIDA eksplisit, sanity check dan P-C02; audiens jelas; klaim tanpa memperlambat belum diukur dan tindak lanjut tanpa durasi.

#strong[Lokasi pemeriksaan:] L16: \#\# 1. Hook & Identitas Tim {.smaller}; L48: \#\# 2. Kebutuhan Pengguna & Bukti Discovery {.smaller}; L54: \#\#\# Pola Hambatan Utama; L60: \#\#\# Akar Masalah (SWOT & ASK); L73: \#\# 3. Solusi: Studi Kasus #NormalTok("04.04.01"); {.smaller}; L94: \#\# 4. Pesan TAIDA --- Target & Attention {.smaller}; L98: \#\#\# Target; L105: \#\#\# Attention; L120: \#\# 5. Pesan TAIDA --- Interest & Desire {.smaller}; L124: \#\#\# Interest (#emph[Mengapa Relevan?]); L130: \#\#\# Desire (#emph[Bukti Nilai Tambah]); L143: \#\# 6. Pesan TAIDA --- Action {.smaller}; L159: \#\# 7. Peran Triune: II, CI, dan AI {.smaller}; L173: \#\# 8. Review Lintas Tim, Uji Pengguna, & Revisi {.smaller}; L177: \#\#\# Review Lintas Tim (#link("https://github.com/azral1962/kipp-triune-academic-commons/pull/16")[PR \#16]); L185: \#\#\# Validasi & Uji Lintas-Tim; L197: \#\# 9. Dampak, Keterbatasan, & Langkah Lanjut {.smaller}; L211: \#\# Terima Kasih --- Diskusi & Umpan Balik {.center}.

#strong[Cuplikan orientasi:] \#\# 1. Hook & Identitas Tim {.smaller} ::: {.callout-important title="Hook Problem Akademik"} #strong["Skrip Python buatan AI berjalan mulus tanpa error---tetapi 8 baris duplikat diam-diam menggeser hasil statistik Anda."] ::: :::: {.columns} ::: {.column width="52%"} …

== 18225033 --- Faiq Fadhlul Bahri
<faiq-fadhlul-bahri>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225035 --- Akmal Nararya Hasan
<akmal-nararya-hasan>
Skor kontribusi TAIDA CPMK 4: #strong[3.70/4; 92.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-1>
#link("https://github.com/eckmeel/repo/blob/0855576a32e87a3cd0ec2c8ab844b3dccaaf441a/portfolio/UAS/05-paper-taida-k-p02.qmd")[Sumber 05-paper-taida-k-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target3 alternatif45 menit; sensitivitas10variasi; ilustrasi dan satu penguji dibedakan; CTA tanpa waktu/kanal respons.

#strong[Lokasi pemeriksaan:] L11: \#\# Target; L15: \#\# Tiga problem; L37: \#\# Attention; L43: \#\# Interest; L55: \#\# Desire; L61: \#\# Action; L69: \#\# Referensi.

#strong[Cuplikan orientasi:] #link("index.qmd")[Indeks] · #link("06-slide-k-p02.qmd")[Slide K-P02] Paper ini menyajikan artefak K-P02 (06.01.02) dengan alur TAIDA: Target, Attention, Interest, Desire, Action. K-P02 adalah modul Knowledge Tim 12 pada Tema 06 AI for Academic Problem Solving, tahap \*\*Deci …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-2>
#link("https://github.com/eckmeel/repo/blob/0855576a32e87a3cd0ec2c8ab844b3dccaaf441a/portfolio/UAS/06-slide-k-p02.qmd")[Sumber 06-slide-k-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Matriks dan contoh normalisasi jelas; hasil ilustrasi diberi label, batas uji satu penguji; CTA belum waktu/kanal.

#strong[Lokasi pemeriksaan:] L11: \#\# 1. Target; L18: \#\# 2. Tiga problem; L28: \#\# 3. Attention: dua godaan pertama; L39: \#\# 4. Interest: cara memilih yang bisa diperiksa; L52: \#\# 5. Uji pengguna dan revisi; L63: \#\# 6. Desire dan Action.

#strong[Cuplikan orientasi:] \#\# 1. Target - #strong[Pengguna:] mahasiswa S1 tingkat 1--2, tahap #strong[Decide] pada siklus PUDAL - #strong[Setelah ±45 menit:] menyusun minimal 3 alternatif, menetapkan bobot #strong[sebelum] skor, memutuskan sendiri, dan mengevaluasi nilai setelah bertindak - #strong[Kasus:] tumpu …

== 18225039 --- Obert Chandra
<obert-chandra>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-2>
#link("https://github.com/Eira2510/kipp/blob/56dbccd667eed84fae2ab889c89a4fe3d73b2c94/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Contoh semua disiplin, VKS12angka dan audit dua arah; kesimpulan checklist, belum menetapkan waktu aksi awal.

#strong[Lokasi pemeriksaan:] L21: \#\# Abstrak {.unnumbered}; L27: \#\# Pendahuluan; L37: \#\# Kerangka Konseptual; L39: \#\#\# TAIDA sebagai alur pengalaman pembaca; L45: \#\#\# PUDAL sebagai siklus kerja; L51: \#\#\# II, CI, dan AI; L57: \#\#\# Prinsip komunikasi visual; L63: \#\# Metode; L73: \#\# Temuan dan Pembahasan; L75: \#\#\# Kebutuhan pengguna: bukan sekadar tampilan; L90: \#\#\# Dari paper ke VKS: kontrak sebelum desain; L100: \#\#\# Angka yang harus dikawal; L127: \#\#\# Audit dua arah: ketika koreksi manusia juga keliru; L145: \#\#\# Uji pembaca: lulus, tetapi belum menyeluruh; L153: \#\#\# Presentasi: rancangan yang belum diuji waktu; L159: \#\#\# Peran II, CI, dan AI dalam praktik; L171: \#\#\# TAIDA dalam paket visual; L185: \#\# Diskusi; L199: \#\# Kesimpulan; L213: \#\# Catatan kontribusi dan integritas AI {.unnumbered}; L219: \#\# Referensi {.unnumbered}.

#strong[Cuplikan orientasi:] \#\# Abstrak {.unnumbered} Makalah ini menganalisis proses penerjemahan artikel meta-analisis Freeman dkk. (2014) tentang #emph[active learning] menjadi paket komunikasi visual yang akurat: diagram proses, infografik satu halaman, dan rancangan presentasi tujuh slide …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-2>
#link("https://github.com/Eira2510/kipp/blob/56dbccd667eed84fae2ab889c89a4fe3d73b2c94/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Kontras klaim dan label hasil ukur/turunan; checklist5langkah; banyak bagian melebihi rencana tujuh slide.

#strong[Lokasi pemeriksaan:] L29: \#\# Target; L54: \#\# Attention; L79: \#\# Mengapa mudah terjadi; L100: \#\# Kasus: Freeman dkk. (2014); L125: \#\# Temuan utama; L146: \#\# Membaca angka dengan benar; L172: \#\# Infografik v1.1; L201: \#\# VKS: kontrak sebelum desain; L232: \#\# Koreksi pertama; L256: \#\# Koreksi kelima: kesalahan kembali; L280: \#\# Uji pembaca; L309: \#\# Yang tidak tertangkap uji; L337: \#\# II · CI · AI; L358: \#\# TAIDA: dari target ke tindakan; L385: \#\# Action: lima langkah.

#strong[Cuplikan orientasi:] \#\# Target ::: {.eyebrow} TAIDA · T :::
#block[
Satu paper. Satu halaman. Setiap angka harus bisa ditunjuk sumbernya.
]
::: {.flow} #strong[Pengguna] Mahasiswa S1 yang meringkas paper menjadi infografik atau slide #strong[Masalah] Visual terlihat meya …

== 18225041 --- Azka Fathiyya Haryadi
<azka-fathiyya-haryadi>
Skor kontribusi TAIDA CPMK 4: #strong[2.40/4; 60.00/100]. Belum tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.40/4 = 60.00/100
<paper-2.404-60.00100>
#link("https://github.com/satepadanh/kipp-students/blob/3302eaaf009ddae824d33b9010c356751d5d0b8d/portfolio/UAS/paper-UAS.qmd")[Sumber paper-UAS.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [2],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Kajian echo chamber dan tabel TAIDA sebagai contoh; belum konsisten menjadi pesan persuasif spesifik; placeholder metode masih ada.

#strong[Lokasi pemeriksaan:] L14: \#\# Abstrak {.unnumbered}; L20: \#\# Pendahuluan; L22: \#\#\# Latar Belakang; L32: \#\#\# Rumusan masalah; L38: \#\#\# Tujuan; L42: \#\# Metode dan Kedudukan Kerangka; L46: \#\# Metode Kajian; L59: \#\# Pembentukan echo chamber; L61: \#\#\# Echo chamber, filter bubble, dan confirmation bias; L73: \#\#\# Mekanisme penguatan; L87: \#\# Dampak terhadap kualitas komunikasi; L89: \#\#\# Pembentukan opini dan penilaian informasi; L95: \#\#\# Solidaritas internal dan polarisasi; L103: \#\#\# Kualitas ruang publik; L109: \#\# Analisis berdasarkan konsep KIPP; L111: \#\#\# PASK dan respons terhadap stimulus; L126: \#\#\# Komunikasi interpersonal yang berpusat pada person; L143: \#\#\# TAIDA sebagai strategi komunikasi literasi digital; L157: \#\#\# Komunikasi komunitas dan publik; L165: \#\#\# Peran II, CI, dan AI; L177: \#\# Usulan solusi dan evaluasi; L194: \#\# Diskusi dan keterbatasan; L202: \#\# Kesimpulan; L210: \#\# Deklarasi penggunaan AI {.unnumbered}; L214: \#\# Daftar pustaka {.unnumbered}.

#strong[Cuplikan orientasi:] \#\# Abstrak {.unnumbered} Media sosial memungkinkan masyarakat memperoleh informasi, menyampaikan pendapat, dan berpartisipasi dalam diskusi publik. Namun, personalisasi konten, kecenderungan individu memilih informasi yang sesuai dengan keyakinannya, serta int …

=== Slide: 2.40/4 = 60.00/100
<slide-2.404-60.00100>
#link("https://github.com/satepadanh/kipp-students/blob/3302eaaf009ddae824d33b9010c356751d5d0b8d/portfolio/UAS/slide-UAS.qmd")[Sumber slide-UAS.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [2],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Konsep/PASK dan TAIDA dijelaskan; ajakan cek klaim umum, belum tindakan awal terukur dan manfaat teruji.

#strong[Lokasi pemeriksaan:] L15: \#\# Mengapa masalah ini penting?; L28: \#\# Tiga konsep yang saling berkaitan; L42: \#\# Bagaimana echo chamber terbentuk?; L73: \#\# Metode dan sumber kajian; L90: \#\# Dampak pada pembentukan opini; L105: \#\# Solidaritas dan polarisasi; L136: \#\# Analisis KIPP: PASK; L151: \#\# Dari respons refleks menuju apresiatif; L168: \#\# Komunikasi interpersonal; L183: \#\# TAIDA: dari kesadaran ke tindakan; L199: \#\# Komunikasi komunitas dan publik; L228: \#\# Peran Individual, Collective, dan AI; L242: \#\# Usulan solusi; L257: \#\# Rancangan latihan dan evaluasi; L272: \#\# Kesimpulan; L285: \#\# Referensi (1/2) {.smaller}; L290: \#\# Referensi (2/2) {.smaller}; L296: \#\# Deklarasi penggunaan AI.

#strong[Cuplikan orientasi:] \#\# Mengapa masalah ini penting? - Media sosial menjadi salah satu ruang pembentukan opini Generasi Z. - Informasi yang melimpah belum tentu memberikan perspektif yang beragam. - Paparan berulang terhadap pandangan serupa dapat memperkuat bias dan polarisasi. - …

== 18225043 --- Muhammad Daffa Aprilianto
<muhammad-daffa-aprilianto>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-2>
#link("https://github.com/DaffaAprilianto-160407/kipp-students/blob/69ab4aedcbe8e02e957101d4de78f7eeec50d9b1/portfolio/UAS/paper-taida.qmd")[Sumber paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target empat kemampuan; uji sensitivitas dan kegagalan prompt; CTA15--30 menit dengan kanal Issue/PR.

#strong[Lokasi pemeriksaan:] L13: \#\# Abstrak; L19: \#\# Pendahuluan; L25: \#\# Konteks masalah; L29: \#\# Paket Decide sebagai solusi; L39: \#\# Memulai dalam 15--30 menit; L47: \#\# Peran saya di Learning Path dan Case Study; L51: \#\# Penutup dan refleksi integritas AI; L55: \#\# Daftar pustaka; L63: \#\# Catatan atribusi AI; L67: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Saat beberapa tenggat tugas besar menumpuk, mahasiswa cenderung langsung meminta chatbot AI memilihkan solusi. Paper ini memperkenalkan paket tahap Decide Tim 12 pada Tema 06, yang terdiri atas tiga artefak: K-P02 (konsep alternatif, keputusan, dan …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-3>
#link("https://github.com/DaffaAprilianto-160407/kipp-students/blob/69ab4aedcbe8e02e957101d4de78f7eeec50d9b1/portfolio/UAS/slide-5-menit.qmd")[Sumber slide-5-menit.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Hook pilihkan saja, mekanisme dan batas satu kasus; judul15 menit berbeda notes15--30 menit.

#strong[Lokasi pemeriksaan:] L12: \#\# Tenggat menumpuk, AI langsung memilihkan?; L29: \#\# Kenapa intuisi dan satu angka tidak cukup; L49: \#\# Paket Decide: konsep, spreadsheet, prompt; L72: \#\# Bukti dan batasannya; L92: \#\# Mulai dalam 15 menit.

#strong[Cuplikan orientasi:] \#\# Tenggat menumpuk, AI langsung memilihkan? #NormalTok("{mermaid} flowchart LR A[\"Sekarang: tiga tenggat bertumpuk\"] --> B[\"Gap: minta AI memilihkan\"] B --> C[\"Target: pilihan berbukti milik sendiri\"]"); - Tiga tugas besar jatuh di minggu yang sama - Godaan pertama: …

== 18225047 --- Rijal Kholis Al-Ausath
<rijal-kholis-al-ausath>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-3>
#link("https://github.com/ouksigen/kipp-students/blob/551d27f61c5df7d39749ae970f7bc9a2d22f5ad4/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target tulisan800--1500 kata; sembilan kesalahan; uji19/20 dan18/20 dibatasi walkthrough; CTA satu paragraf dan PR57.

#strong[Lokasi pemeriksaan:] L9: \#\# Abstrak; L17: \#\# 1. Pendahuluan; L25: \#\# 2. Konteks Masalah dan Mengapa Cara Biasa Gagal; L37: \#\# 3. Memperkenalkan Artefak #NormalTok("LP-03"); sebagai Solusi, Bukti Validasi, dan Batasan Etika AI; L39: \#\#\# 3.1 Mekanisme Siklus PUDAL dan Aturan #NormalTok("K → S → P");\; L51: \#\#\# 3.2 Bukti Validasi Empiris; L60: \#\#\# 3.3 Batasan dan Etika Penggunaan AI; L68: \#\# 4. Panduan Mulai Menggunakan Artefak dalam 15--30 Menit; L79: \#\# 5. Penutup dan Refleksi #emph[Triune Intelligence]\; L85: \#\# 6. Daftar Pustaka, Catatan Atribusi AI, dan Pemetaan TAIDA; L87: \#\#\# Daftar Pustaka; L91: \#\#\# Catatan Atribusi Penggunaan AI; L95: \#\#\# Tabel Pemetaan Kerangka TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Kecerdasan artifisial (AI) generatif mampu menyusun paragraf yang tertata rapi dalam hitungan detik, tetapi memicu #strong[problem akademik] yang serius ketika mahasiswa menyamakan kelancaran bahasa AI dengan kualitas penalaran ilmiah---mulai dari klaim mu …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100>
#link("https://github.com/ouksigen/kipp-students/blob/551d27f61c5df7d39749ae970f7bc9a2d22f5ad4/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Lima bagian memisahkan mekanisme dan bukti terbatas; langkah konkret satu paragraf dan satu sitasi.

#strong[Lokasi pemeriksaan:] L12: \#\# Slide 1 --- Problem Akademik & Target Kompetensi #NormalTok("LP-03");\; L30: \#\# Slide 2 --- Mengapa Cara Biasa Gagal vs #emph[Triune Intelligence]\; L50: \#\# Slide 3 --- Mekanisme Siklus PUDAL dalam #NormalTok("LP-03");\; L70: \#\# Slide 4 --- Bukti Validasi Empiris & Transparansi Batasan; L89: \#\# Slide 5 --- Mulai dalam 15 Menit & Ajakan Kolaborasi.

#strong[Cuplikan orientasi:] \#\# Slide 1 --- Problem Akademik & Target Kompetensi #NormalTok("LP-03"); - Draf AI mulus menyembunyikan 9 kesalahan & sitasi fiktif (#NormalTok("C-W01");). - Problem akademik: kelancaran bahasa disamakan dengan kualitas penalaran ilmiah. - Target #NormalTok("LP-03");: tulisan 800--1.500 kata terverifi …

== 18225049 --- Cecilia Maura Ciptami P
<cecilia-maura-ciptami-p>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-3>
#link("https://github.com/MOorrRRrr/repo/blob/8db444ffd43c7170ebb49c39e58e42c94226f1c0/portfolio/UAS/Paper.qmd")[Sumber Paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Paradoks Bayes90%→15,4%, siklus paralel dan batas belum empiris; pretest/posttest jeda2hari serta umpan balik.

#strong[Lokasi pemeriksaan:] L12: \#\# Abstrak; L18: \#\# 1. Target --- Mahasiswa pembelajar mandiri; L22: \#\# 2. Attention --- Hafal rumus belum tentu paham; L26: \#\# 3. Interest --- Tiga artefak, satu siklus belajar; L34: \#\# 4. Desire --- Belajar lebih terarah dan bertanggung jawab; L40: \#\# 5. Action --- Mulai uji pemahamanmu; L44: \#\# Kesimpulan; L48: \#\# Daftar pustaka.

#strong[Cuplikan orientasi:] \#\# Abstrak Pembelajaran mandiri memerlukan kemampuan memantau pemahaman, mengenali kesalahan konsep, dan menentukan strategi perbaikan. Tim 02 mengembangkan tiga artefak yang mengintegrasikan metakognisi, penyusunan evaluasi formatif, dan pemanfaatan AI sebaga …

=== Slide: 3.20/4 = 80.00/100
<slide-3.204-80.00100>
#link("https://github.com/MOorrRRrr/repo/blob/8db444ffd43c7170ebb49c39e58e42c94226f1c0/portfolio/UAS/Slide.qmd")[Sumber Slide.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Hook Bayes dan siklus formatif; CTA akses/praktik/evaluasi kurang rinci dibanding paper.

#strong[Lokasi pemeriksaan:] L24: \#\# Dari hafalan menuju pemahaman; L57: \#\# Sensitivitas 90%. Peluang sakit juga 90%?; L92: \#\# Tiga artefak, satu siklus belajar; L130: \#\# Ketahui apa yang perlu dipelajari ulang; L168: \#\# Uji pemahamanmu mulai hari ini.

#strong[Cuplikan orientasi:] \.reveal { color: \#142b40; font-size: 32px; } \.reveal h2 { color: \#142b40; font-size: 1.65em; text-transform: none; } \.reveal \.tag { color: \#087e83; font-weight: bold; font-size: \.7em; letter-spacing: \.12em; } \.reveal \.tile { background: \#edf5f5; border …

== 18225051 --- Jevon Cleverivello Aritonang
<jevon-cleverivello-aritonang>
Skor kontribusi TAIDA CPMK 4: #strong[2.70/4; 67.50/100]. Belum tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.80/4 = 70.00/100
<paper-2.804-70.00100>
#link("https://github.com/jevoncleverr/kipp-students/blob/f0e153d6c80cf6581bfc120311f4b9d869a1580a/portfolio/UAS/bukti/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] TAIDA eksplisit untuk mahasiswaInformatika; active recall dan jadwal; Desire berupa daftar manfaat belum bukti spesifik.

#strong[Lokasi pemeriksaan:] L1: \# MENINGKATKAN KESADARAN DAN KEPEDULIAN MAHASISWA TERHADAP PERMASALAHAN AKADEMIK MELALUI PENDEKATAN TAIDA; L3: \#\# 1. Pendahuluan; L13: \#\# 2. Identifikasi Permasalahan; L27: \#\# 3. Analisis Menggunakan Metode TAIDA; L29: \#\#\# 3.1 Target; L42: \#\#\# 3.2 Attention; L62: \#\#\# 3.3 Interest; L78: \#\#\# 3.4 Desire; L98: \#\#\# 3.5 Action; L115: \#\# 4. Kesimpulan; L123: \#\# 5. Referensi.

#strong[Cuplikan orientasi:] \# MENINGKATKAN KESADARAN DAN KEPEDULIAN MAHASISWA TERHADAP PERMASALAHAN AKADEMIK MELALUI PENDEKATAN TAIDA \#\# 1. Pendahuluan Kehidupan akademik di perguruan tinggi merupakan salah satu fase penting dalam pengembangan kemampuan intelektual, keterampilan, dan kar …

=== Slide: 2.60/4 = 65.00/100
<slide-2.604-65.00100-1>
#link("https://github.com/jevoncleverr/kipp-students/blob/main/portfolio/UAS/bukti/PPT.qmd")[Sumber PPT.qmd] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Ditemukan di bukti/PPT.qmd; TAIDA dan enam saran jelas tetapi daftar manfaat umum dan aksi tanpa waktu/output spesifik.

#strong[Lokasi pemeriksaan:] L143: \#\# Permasalahan Akademik Mahasiswa; L145: \#\#\# Tantangan dalam Kehidupan Perkuliahan; L170: \#\# TARGET & ATTENTION; L172: \#\#\# Siapa yang Ingin Kita Jangkau?; L184: \#\#\# Bagaimana Menarik Perhatian Mereka?; L199: \#\# INTEREST: Mengenalkan Solusi; L201: \#\#\# Belajar Lebih Efektif, Bukan Sekadar Lebih Lama; L229: \#\# DESIRE: Membangun Keinginan untuk Berubah; L231: \#\#\# Apa yang Akan Didapatkan?; L247: \#\# ACTION: Mulai dari Langkah Nyata; L249: \#\#\# Enam Langkah Perubahan; L278: \#\# Implementasi Pendekatan TAIDA; L280: \#\#\# Dari Kesadaran Menuju Perubahan Perilaku; L298: \#\# Kesimpulan; L300: \#\#\# Perubahan Dimulai dari Kesadaran; L314: \#\#\# Mulai dari kesadaran, lanjutkan dengan tindakan..

#strong[Cuplikan orientasi:] --- title: "Meningkatkan Kesadaran dan Kepedulian Mahasiswa terhadap Permasalahan Akademik" subtitle: "Membangun Kebiasaan Belajar yang Lebih Efektif melalui Pendekatan TAIDA" author: "Jevon Cleverivello Aritonang" lang: id format: revealjs: theme: simple slid …

== 18225053 --- Muhammad Razka Adhitya
<muhammad-razka-adhitya>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225055 --- Dimas Nurizki Falah
<dimas-nurizki-falah>
Skor kontribusi TAIDA CPMK 4: #strong[3.60/4; 90.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-4>
#link("https://github.com/dimasrizkk/kipp-students/blob/25335e6e8699a1760389b2e9da4bc38a69d1e30c/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Versi paralel LP03 dengan CTA dan batas sama; tidak dihitung sebagai bukti ganda.

#strong[Lokasi pemeriksaan:] L11: \#\# Abstrak; L17: \#\# 1. Pendahuluan; L25: \#\# 2. Konteks masalah; L39: \#\# 3. Artefak sebagai solusi: alur LP-03; L59: \#\# 4. Bukti dan batasan; L70: \#\# 5. Mulai dalam 15 menit; L82: \#\# 6. Penutup dan refleksi integritas AI; L88: \#\# Referensi; L95: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak AI generatif dapat menghasilkan draf tulisan akademik yang rapi dalam hitungan menit. Namun, draf yang terlihat selesai sering mengandung kesalahan yang tidak tampak sekilas: angka yang keliru, klaim yang hanya diambil dari abstrak, atau analisis da …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-3>
#link("https://github.com/dimasrizkk/kipp-students/blob/25335e6e8699a1760389b2e9da4bc38a69d1e30c/portfolio/UAS/slide-uas.qmd")[Sumber slide-uas.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] LP03 memperbarui U02=18/20; tetap membatasi sampel dan reliabilitas; CTA perlu durasi realistis.

#strong[Lokasi pemeriksaan:] L30: \#\# Dilema: draf rapi belum tentu benar; L47: \#\# Akar masalah: AI tanpa verifikasi; L70: \#\# Solusi: alur LP-03 dan Writing Agent; L94: \#\# Bukti, batasan, dan etika AI; L114: \#\# Mulai dalam 15 menit.

#strong[Cuplikan orientasi:] \#\# Dilema: draf rapi belum tentu benar - AI menulis draf rapi dalam hitungan menit. - Mahasiswa berhenti di draf pertama karena terlihat selesai. - Target: tulisan bisa dipertanggungjawabkan dan tetap milik penulis. \`\`\`{mermaid} flowchart LR A\["Sekarang:d …

#strong[Versi/artefak tidak diagregasikan:] paper varian 1: LP03 tujuh artefak, uji kecil dan paywall; judul15menit sedangkan jumlah langkah20--25menit.; slide varian 1: LP03 hook9kesalahan, ujiU02 belum dinilai; CTA waktu15menit belum cocok rincian paper.. Tidak diberi bonus jumlah dokumen.

== 18225057 --- Tio Christian Doly Silitonga
<tio-christian-doly-silitonga>
Skor kontribusi TAIDA CPMK 4: #strong[2.60/4; 65.00/100]. Belum tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.60/4 = 65.00/100
<paper-2.604-65.00100-1>
#link("https://github.com/YooFromLV/kipp-students/blob/b25c41c02f41d1107b264cdbf3a41f40f84c2f49/portfolio/UAS/bukti/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] TAIDA tentang kendali nalar; Desire normatif martabat, Action komitmen umum belum langkah awal dengan waktu/indikator.

#strong[Lokasi pemeriksaan:] L1: \# MEMBANGUN KEMANDIRIAN BERPIKIR DAN INTEGRITAS ILMIAH MAHASISWA DI TENGAH GELOMBANG KECERDASAN BUATAN GENERATIF MELALUI KERANGKA PESAN TAIDA; L3: \#\# 1. Pendahuluan; L17: \#\# 2. Peta Permasalahan Akademik dalam Penggunaan Kecerdasan Buatan Generatif; L21: \#\#\# 2.1 Pengalihan Beban Kognitif dan Penurunan Daya Nalar Kritis; L27: \#\#\# 2.2 Ilusi Kompetensi dan Kesenjangan Evaluasi Lisan Maupun Tertulis; L33: \#\#\# 2.3 Plagiarisme Terselubung dan Kaburnya Orisinalitas Gagasan; L39: \#\#\# 2.4 Fenomena Halusinasi Referensi dan Distorsi Fakta Ilmiah; L45: \#\#\# 2.5 Ketimpangan Kontribusi dalam Kerja Kelompok dan Proyek Kolaboratif; L51: \#\# 3. Faktor Pendorong Ketergantungan AI di Lingkungan Kampus; L55: \#\#\# 3.1 Tekanan Tenggat Waktu dan Kecenderungan Efisiensi Kognitif; L61: \#\#\# 3.2 Ketidakjelasan Batas Etika Pemanfaatan Teknologi di Perkuliahan; L67: \#\#\# 3.3 Orientasi Penilaian yang Terlalu Berfokus pada Produk Akhir; L73: \#\# 4. Rancangan Strategi Komunikasi Perubahan Perilaku Berbasis TAIDA; L77: \#\#\# 4.1 Target: Memetakan Profil Mahasiswa Pengguna AI Aktif; L83: \#\#\# 4.2 Attention: Mengangkat Kontradiksi Pengalaman Nyata di Ruang Kuliah; L89: \#\#\# 4.3 Interest: Menggeser Peran AI dari Penulis Utama Menjadi Mitra Diskusi Kritis; L95: \#\#\# 4.4 Desire: Menumbuhkan Motivasi Penguasaan Materi dan Martabat Intelektual; L101: \#\#\# 4.5 Action: Merumuskan Komitmen Praktis yang Terukur dalam Tugas Harian; L107: \#\# 5. Kerangka Kebiasaan Belajar Bertanggung Jawab (Human-First, Human-Last); L121: \#\# 6. Implikasi bagi Ekosistem Pembelajaran Perguruan Tinggi; L129: \#\# 7. Penutup; L135: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] \# MEMBANGUN KEMANDIRIAN BERPIKIR DAN INTEGRITAS ILMIAH MAHASISWA DI TENGAH GELOMBANG KECERDASAN BUATAN GENERATIF MELALUI KERANGKA PESAN TAIDA \#\# 1. Pendahuluan Kehidupan akademik di perguruan tinggi pada dasarnya dirancang untuk melatih kemandirian nalar, kete …

=== Slide: 2.60/4 = 65.00/100
<slide-2.604-65.00100-2>
#link("https://github.com/YooFromLV/kipp-students/blob/main/portfolio/UAS/bukti/PPT.qmd")[Sumber PPT.qmd] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Ditemukan di bukti/PPT.qmd; konsep kontrolAI dan komitmen umum, Desire normatif dan Action belum indikator/waktu.

#strong[Lokasi pemeriksaan:] L109: \#\# {.cover background-color="\#1B3B2B"}; L134: \#\# {}; L142: \#\#\# Belajar bergeser dari proses ke hasil; L169: \#\# {.statement \.dark background-color="\#1B3B2B"}; L186: \#\# {}; L192: \#\#\# Dua masalah pertama: nalar dan rasa paham; L220: \#\# {}; L226: \#\#\# Integritas, fakta, dan kerja tim ikut terganggu; L260: \#\# {}; L266: \#\#\# Tiga tekanan yang mendorong ketergantungan; L298: \#\# {}; L304: \#\#\# TAIDA I: dari sasaran ke ketertarikan; L335: \#\# {}; L341: \#\#\# TAIDA II: dari keinginan ke tindakan; L400: \#\# {}; L406: \#\#\# Human-First, Human-Last dalam tugas harian; L450: \#\# {.dark \.penutup background-color="\#1B3B2B"}; L458: \#\#\# Evaluasi perlu menilai proses berpikir {style="margin-bottom:36px;"}; L476: \#\# {}; L482: \#\#\# Daftar pustaka utama.

#strong[Cuplikan orientasi:] \`\`\`{=html} :root { --krem: \#FAF8F5; --hijau: \#1B3B2B; --arang: \#1F2421; --terakota: \#C85A32; --mustard: \#D99B26; --garis: \#D9D2C7; --abu: \#6B726E; } \.reveal { font-family: Calibri, Lato, Arial, sans-serif; color: var(--arang); font-size: 26px; } \.revea …

== 18225059 --- Keisha Nazla Ananta Putri
<keisha-nazla-ananta-putri>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-3>
#link("https://github.com/keishaanazla-glitch/kipp-students/blob/e5835c5a47aab327b7f4fd180d367220624bc8a9/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target penunda tugas, hook23.00→08.00, mekanisme emosi dan jika--maka dengan batas; latihan3+3+4+5menit.

#strong[Lokasi pemeriksaan:] L18: \#\# Abstrak; L24: \#\# 1. Pendahuluan: malam sebelum tenggat; L32: \#\# 2. Seberapa besar masalahnya?; L42: \#\# 3. Mengapa jadwal saja tidak cukup?; L50: \#\#\# "Tapi aku memang lebih produktif kalau mepet"\; L60: \#\# 4. Tiga langkah keluar dari siklus SKS; L64: \#\#\# Langkah 1: Namai perasaannya; L72: \#\#\# Langkah 2: Kecilkan langkah pertama; L80: \#\#\# Langkah 3: Buat rencana #emph[jika--maka]\; L96: \#\#\# Batasan; L104: \#\# 5. Mulai dalam 15 menit; L117: \#\# 6. Penutup; L125: \#\# Daftar Pustaka; L137: \#\# Catatan Atribusi AI; L141: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] ::: {.callout-note} #strong[Jenis problem:] (b) Problem akademik. #strong[Sasaran pembaca:] Mahasiswa S1 yang sering menunda tugas sampai mendekati tenggat. #strong[Format:] Pesan persuasif TAIDA. ::: \#\# Abstrak Hampir setiap mahasiswa pernah mengerjakan tugas besar dalam sa …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-4>
#link("https://github.com/keishaanazla-glitch/kipp-students/blob/e5835c5a47aab327b7f4fd180d367220624bc8a9/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Skenario dekat audiens, solusi3langkah, batas bukan obat ajaib dan CTA15menit spesifik.

#strong[Lokasi pemeriksaan:] L15: \#\# Bukan Malas, tapi Menghindari Rasa Tidak Enak; L17: \#\#\# Memahami budaya SKS dan cara keluar darinya; L26: \#\# Jam 23.00, tenggat jam 08.00 {.smaller}; L44: \#\# SKS itu umum dan ada harganya {.smaller}; L66: \#\# Masalahnya emosi, bukan sekadar jadwal {.smaller}; L87: \#\# Apakah semua SKS itu buruk? {.smaller}; L110: \#\# Tiga langkah keluar dari SKS {.smaller}; L137: \#\# Contoh rencana jika--maka {.smaller}; L151: \#\# Mulai dalam 15 menit {.smaller}; L176: \#\# Referensi utama {.smaller}; L188: \#\# Jangan tunggu sampai merasa siap; L190: \#\#\# Mulai dari satu langkah kecil..

#strong[Cuplikan orientasi:] \#\# Bukan Malas, tapi Menghindari Rasa Tidak Enak \#\#\# Memahami budaya SKS dan cara keluar darinya #strong[Keisha Nazla Ananta Putri] 18225059 · II2100 Komunikasi Interpersonal dan Publik ::: {.notes} Selamat pagi/siang. Pernahkah kalian menunda tugas selama bermingg …

== 18225061 --- Olsen Danilson Sitohang
<olsen-danilson-sitohang>
Skor kontribusi TAIDA CPMK 4: #strong[3.70/4; 92.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-4>
#link("https://github.com/CPU-61/kipp-students/blob/9bff580d57d76b66858276c82ace2fb9f552a0bc/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target angka/durasi jelas, jebakan interpretasi dan skenarioT1--T3; batas ilustrasi; panduan30menit.

#strong[Lokasi pemeriksaan:] L12: \#\# Abstrak; L20: \#\# 1. Pendahuluan; L34: \#\# 2. Konteks Masalah dan Mengapa Cara Biasa Tidak Cukup; L52: \#\# 3. Memperkenalkan Artefak sebagai Solusi; L60: \#\#\# Bukti Pengujian Nyata; L68: \#\#\# Transparansi Batasan dan Etika AI; L76: \#\# 4. Panduan Mulai Menggunakan Artefak; L89: \#\# 5. Penutup dan Refleksi Integritas AI; L95: \#\# 6. Daftar Pustaka; L104: \#\# 7. Catatan Atribusi AI; L112: \#\# 8. Tabel Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Mahasiswa sarjana kerap memanfaatkan kecerdasan artifisial (AI) generatif untuk merangkum artikel jurnal menjadi infografik maupun slide presentasi singkat berdurasi lima menit. Namun, ringkasan otomatis sering mengaburkan batas antara angka hasil p …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-4>
#link("https://github.com/CPU-61/kipp-students/blob/9bff580d57d76b66858276c82ace2fb9f552a0bc/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Hook risiko angka, target100%; hasil04:42 dilaporkan, bukan bukti pembicara ini; CTA15menit berbeda paper30menit.

#strong[Lokasi pemeriksaan:] L12: \#\# Ringkasan AI Sering Terlihat Meyakinkan, Namun Mengaburkan Fakta Ilmiah; L33: \#\# Merangkum Paper Tanpa Audit Memicu Tiga Jebakan Interpretasi Statistik; L56: \#\# Ekosistem P-V02, S-V02, dan C-V01 Mengunci Akurasi Lewat Triune Intelligence; L77: \#\# Hasil Uji Membuktikan 100% Akurasi Angka dan Durasi 04:42 dengan Transparansi Batasan; L100: \#\# Terapkan Empat Langkah Verifikasi Cepat dan Uji pada Paper Anda Hari Ini.

#strong[Cuplikan orientasi:] \#\# Ringkasan AI Sering Terlihat Meyakinkan, Namun Mengaburkan Fakta Ilmiah \`\`\`{mermaid} flowchart LR A\["Kondisi Saat Ini: Paper Padat & Tenggat Singkat"\] --\> B\["Kesenjangan: Ringkasan AI Tanpa Audit"\] B --\> C\["Risiko: Angka Keliru & Batasan Hilang"\] C --\> D\["T …

== 18225063 --- Eka Suci Ramadhani
<eka-suci-ramadhani>
Skor kontribusi TAIDA CPMK 4: #strong[3.50/4; 87.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-5>
#link("https://github.com/lvdis29/kipp-suci/blob/26b40a49c5069eeee3d7063d4879377e2a17b0bc/portfolio/UAS/Paper_TAIDA_Eka%20Suci%20Ramadhani.qmd")[Sumber Paper\_TAIDA\_Eka%20Suci%20Ramadhani.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Tiga langkah sitasi, data model2023 berbatas; manfaat realistis belum uji; latihan5referensi dan catat lolos.

#strong[Lokasi pemeriksaan:] L11: \#\# Abstrak; L15: \#\# T --- Target: kemampuan yang dituju; L19: \#\# A --- Attention: masalah yang dialami; L25: \#\# I --- Interest: mengapa ini relevan bagi mahasiswa; L29: \#\# D --- Desire: manfaat yang realistis; L33: \#\# A --- Action: latihan yang dapat dilakukan; L47: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] \#\# Abstrak Mahasiswa semakin sering meminta asisten AI mencarikan referensi untuk tugas dan tugas akhir. Masalahnya, AI dapat menyusun referensi yang tampak meyakinkan tetapi tidak pernah ada. Dalam satu studi, 55% sitasi yang dihasilkan GPT-3.5 ternyata fikti …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-3>
#link("https://github.com/lvdis29/kipp-suci/blob/26b40a49c5069eeee3d7063d4879377e2a17b0bc/portfolio/UAS/Slide_TAIDA_Eka%20Suci%20Ramadhani.qmd")[Sumber Slide\_TAIDA\_Eka%20Suci%20Ramadhani.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Tiga langkah dan5referensi; label636sitasi per model berpotensi mengaburkan total gabungan studi; batas2023 dinyatakan.

#strong[Lokasi pemeriksaan:] L13: \#\# T --- Target: cek referensi AI dalam tiga langkah {.smaller}; L31: \#\# A --- Attention: referensinya terlihat nyata, tapi tidak ada {.smaller}; L50: \#\# I --- Interest: yang tanda tangan di tulisan itu kamu {.smaller}; L63: \#\# D --- Desire: tulisan yang bisa kamu pertanggungjawabkan {.smaller}; L78: \#\# A --- Action: coba pada lima referensimu {.smaller}.

#strong[Cuplikan orientasi:] \#\# T --- Target: cek referensi AI dalam tiga langkah {.smaller} #strong[Untuk siapa:] mahasiswa S1 yang memakai AI untuk menulis laporan, makalah, atau tugas akhir. #strong[Setelah ini, kamu bisa:] 1. #strong[Cari] judul referensi di basis data tepercaya, bukan bertanya ke AI …

== 18225065 --- Sarah Christine R. Tambunan
<sarah-christine-r.-tambunan>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 1/2 jenis artefak.

=== Paper: 3.40/4 = 85.00/100
<paper-3.404-85.00100-1>
#link("https://github.com/sarah-chreta/kipp-students/blob/f2a2f22f503b297b59204bb5267ac179a2c8a60b/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Paradoks efisiensi vs belajar, bukti risiko/manfaat seimbang; THINK konseptual belum diuji; coba tugas berikutnya tanpa waktu/kanal.

#strong[Lokasi pemeriksaan:] L22: \#\# Abstrak; L28: \#\# Pendahuluan; L36: \#\# Rumusan Masalah dan Tujuan; L47: \#\# Landasan Konseptual dan Bukti Penelitian; L49: \#\#\# Produktivitas tidak sama dengan pembelajaran; L53: \#\#\# Cognitive offloading dan kemandirian berpikir; L57: \#\#\# Bukti bahwa AI dapat mengurangi upaya berpikir; L61: \#\#\# Bukti bahwa AI dapat meningkatkan pembelajaran; L67: \#\#\# Sintesis: paradoksnya terletak pada cara penggunaan; L71: \#\# Analisis Masalah; L83: \#\# Kontribusi: THINK Loop; L97: \#\#\# Contoh penerapan; L101: \#\#\# Indikator keberhasilan; L105: \#\# Komunikasi Solusi melalui TAIDA; L119: \#\# Rekomendasi Implementasi; L126: \#\# Keterbatasan; L130: \#\# Kesimpulan; L134: \#\# Daftar Pustaka {.unnumbered}.

#strong[Cuplikan orientasi:] \> Gagasan utama: AI seharusnya memperkuat proses berpikir, bukan mengambil alih proses berpikir. \#\# Abstrak Generative artificial intelligence (GenAI) menawarkan kemudahan bagi mahasiswa untuk memahami konsep, merangkum bacaan, menghasilkan ide, dan menyelesai …

#strong[Batas agregasi:] hanya satu jenis artefak terukur. Nilai aspek memakai bukti itu saja; bukan klaim kelengkapan paper dan slide.

== 18225067 --- Davin Manuel Halim
<davin-manuel-halim>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-5>
#link("https://github.com/Kyaolp/kipp-students/blob/7be938d8fcc8e033b28728a45fa906cea8df2f01/portfolio/UAS/paper-taida-davin.qmd")[Sumber paper-taida-davin.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Tiga artefak berurutan, kegagalan akar3 dan revisi; contoh ilustrasi diberi batas; aksi20menit rinci.

#strong[Lokasi pemeriksaan:] L16: \#\# Pendahuluan: masalah yang penting dan untuk siapa; L24: \#\# Konteks masalah: dari akar penyebab ke pilihan; L32: \#\# Artefak sebagai solusi; L42: \#\# Bukti, kegagalan, dan perbaikan; L50: \#\# Mulai dalam 20 menit; L60: \#\# Kesimpulan dan refleksi integritas AI; L66: \#\# Referensi; L80: \#\# Catatan atribusi AI; L84: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] #strong[Abstrak.] Mahasiswa yang menghadapi beberapa tenggat tugas besar dalam minggu yang sama cenderung memakai solusi pertama yang terpikir, atau meminta chatbot memilihkan. Keduanya melewatkan langkah memutuskan: membandingkan alternatif terhadap kriteria yang …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-5>
#link("https://github.com/Kyaolp/kipp-students/blob/7be938d8fcc8e033b28728a45fa906cea8df2f01/portfolio/UAS/slide-taida-davin.qmd")[Sumber slide-taida-davin.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Hook janganAIpilih, mekanisme kriteria, kegagalan/hasil dan batas; aksi20menit serta PR.

#strong[Lokasi pemeriksaan:] L12: \#\# Jangan Biarkan AI yang Memilih {.smaller}; L31: \#\# Masalah akademik: memilih tanpa kriteria {.smaller}; L50: \#\# Kontribusi: K-P02, S-P02, P-P02 {.smaller}; L72: \#\# Bukti, kegagalan, dan batas {.smaller}; L92: \#\# Mulai dalam 20 menit {.smaller}.

#strong[Cuplikan orientasi:] \#\# Jangan Biarkan AI yang Memilih {.smaller} Davin Manuel Halim (18225067) · Tim 12 · Tema 06 \`\`\`{mermaid} %%{init: {"flowchart": {"htmlLabels": false}} }%% flowchart LR A\["Sekarang: 4 tenggat seminggu"\] --\> B\["Celah: minta AI pilihkan"\] B --\> C\["Target: memut …

== 18225069 --- Winda Naila Nur Aisyah
<winda-naila-nur-aisyah>
Skor kontribusi TAIDA CPMK 4: #strong[3.60/4; 90.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-6>
#link("https://github.com/ambreluee/kipp-students/blob/c39a35b087a4698ed73f4eee74ec4a33d0ce6114/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target sumber belajar reusable; Bayes dan pre3→7,5, gain0,64; CTA coba/perbaiki belum seoperasional langkah berwaktu.

#strong[Lokasi pemeriksaan:] L25: \# T --- Target: Karya akademik yang tetap berguna setelah UAS; L33: \# A --- Attention: Jawaban AI belum tentu berarti paham; L41: \# I --- Interest: C-L01 mengubah artefak menjadi alur belajar yang dapat diuji; L47: \# D --- Desire: Bukti awal menunjukkan peningkatan, sekaligus ruang perbaikan; L63: \# A --- Action: Coba, periksa, lalu kembangkan bersama; L71: \# Daftar Pustaka.

#strong[Cuplikan orientasi:] \# T --- Target: Karya akademik yang tetap berguna setelah UAS Karya mahasiswa sering berhenti di penilaian dan tidak disusun untuk dipakai kembali. #strong[KIPP Triune Academic Commons] mengajak mahasiswa mengubah hasil belajar menjadi sumber pengetahuan bersama: art …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-5>
#link("https://github.com/ambreluee/kipp-students/blob/c39a35b087a4698ed73f4eee74ec4a33d0ce6114/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] AlurTAIDA dan hasil/batas jelas, notes ajak soal tanpaAI; langkah awal belum waktu/output sejelas target.

#strong[Lokasi pemeriksaan:] L22: \#\# T --- Target; L24: \#\#\# Bagaimana jika tugas UAS kita tetap berguna setelah dinilai?; L54: \#\# A --- Attention; L56: \#\#\# Jawaban AI terlihat meyakinkan, tetapi apakah kita paham?; L94: \#\# I --- Interest; L96: \#\#\# C-L01 menggabungkan belajar mandiri, tutor Socratic, dan pengujian; L120: \#\# D --- Desire; L122: \#\#\# Uji awal menunjukkan skor naik, tetapi evaluasi jawaban AI masih lemah; L167: \#\# A --- Action; L169: \#\#\# Jadikan hasil UAS sebagai sumber belajar yang terus diperbaiki.

#strong[Cuplikan orientasi:] \#\# T --- Target \#\#\# Bagaimana jika tugas UAS kita tetap berguna setelah dinilai? ::: {.columns} ::: {.column width="45%"} - #strong[Penting:] angka dari tes/chatbot ditelan mentah. - #strong[Akademik:] P(A|B) tertukar dengan P(B|A). - #strong[Kontribusi:] bukti artefak menamba …

== 18225071 --- Michelle Nataneilla
<michelle-nataneilla>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.20/4 = 80.00/100
<paper-3.204-80.00100-1>
#link("https://github.com/minei114/kipp-students/blob/a84b9c3546444232797c9359077934ecfb34affc/portfolio/UAS/paper_topic3.qmd")[Sumber paper\_topic3.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] PW01/CW01 dan9temuan; panduan15--30menit, cakupan seluruh draf luas; target pembaca belum spesifik.

#strong[Lokasi pemeriksaan:] L15: \# Di Balik Tulisan yang Tampak Sempurna: Membangun Kebiasaan Menulis Akademik Kritis dengan Bantuan AI; L20: \#\# Abstrak; L26: \#\# 1. Pendahuluan: Ketika Tulisan Terlihat Benar, tetapi Belum Tentu Tepat; L36: \#\# 2. Mengapa Menggunakan AI Saja Tidak Cukup?; L50: \#\# 3. Artefak sebagai Solusi: Belajar Menulis dengan Triune Intelligence; L56: \#\#\# 3.1 Academic Outline Coach (P-W01); L68: \#\#\# 3.2 Evaluasi Contoh Tulisan Akademik (C-W01); L76: \#\#\# 3.3 Menghubungkan Kecerdasan Individu, Kolektif, dan Artifisial; L84: \#\# 4. Bukti Manfaat, Batasan, dan Etika Penggunaan AI; L98: \#\# 5. Panduan Mulai Menggunakan Artefak; L110: \#\# 6. Penutup: AI sebagai Mitra, Bukan Pengganti Penulis; L118: \#\# Daftar Pustaka; L132: \#\# Catatan Atribusi AI; L138: \#\# Tabel Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \# Di Balik Tulisan yang Tampak Sempurna: Membangun Kebiasaan Menulis Akademik Kritis dengan Bantuan AI #strong[Michelle Nataneilla] #strong[18225071] \#\# Abstrak AI generatif dapat membantu mahasiswa mengembangkan ide, menyusun kerangka tulisan, dan memperbaiki kualitas …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-6>
#link("https://github.com/minei114/kipp-students/blob/main/portfolio/UAS/slide_topic3.pdf")[Sumber slide\_topic3.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] PDF tambahan: target800--1500kata, contoh102→50 dan9kesalahan; batas uji luarbelum; quickstart15menit cakupan luas.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L30: PAGE 2; L57: PAGE 3; L85: PAGE 4; L119: PAGE 5.

#strong[Cuplikan orientasi:] PAGE 1 TAIDA · ATTENTION + TARGET Tema 3: AI for Academic Writing KIPP Triune Academic Commons · Tema 3 AI for Academic Writing · UAS KIPP 2026 1 / 5 PENGGUNA Mahasiswa S1 yang menulis dengan bantuan AI MASALAH Draf AI tampak rapi, klaim belum terverifikasi TA …

== 18225075 --- Davindra Rasya Nugroho
<davindra-rasya-nugroho>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.40/4 = 85.00/100
<paper-3.404-85.00100-2>
#link("https://github.com/davindrarn-commits/repo/blob/main/portfolio/UAS/Paper_TAIDA_P-W02_Davindra.pdf")[Sumber Paper\_TAIDA\_P-W02\_Davindra.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] PDF tambahanPW02:24→7 pertanyaan, batas bukan efektivitas menulis; labelAudience/Intent/Design tetapi fungsi pesan jelas; CTA tanpa waktu.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L634: PAGE 2; L1298: PAGE 3; L1921: PAGE 4; L2135: PAGE 5.

#strong[Cuplikan orientasi:] PAGE 1 Pemanfaatan AI Generatif sebagai Pendamping Revisi Tulisan Akademik Davindra Rasya Nugroho - 18225075 II2100 KIPP Abstrak AI generatif dapat menyediakan umpan balik dalam penulisan akademik, tetapi pemanfaatannya perlu menjaga kemandirian penulis, valid …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-4>
#link("https://github.com/davindrarn-commits/repo/blob/main/portfolio/UAS/Slide_Deck_TAIDA_P-W02_Canva.pdf")[Sumber Slide\_Deck\_TAIDA\_P-W02\_Canva.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] 11slide, hasil24→7 dan rubrik draft bukan prompt dijelaskan; aksi4langkah PR37 tanpa durasi.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L18: PAGE 2; L45: PAGE 3; L64: PAGE 4; L85: PAGE 5; L100: PAGE 6; L118: PAGE 7; L149: PAGE 8; L161: PAGE 9; L181: PAGE 10; L203: PAGE 11.

#strong[Cuplikan orientasi:] PAGE 1 P-W02 10 pengujian prompt PESAN TAIDA AI sebagai pendamping revisi tulisan akademik Gunakan AI untuk mengkritisi tulisan, bukan menggantikan penulisnya. Critical Writing Reviewer Davindra Rasya Nugroho (18225075) Tim 06 Tema 03: Academic Writing Institu …

== 18225077 --- Aqila Zahra Athaya
<aqila-zahra-athaya>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-4>
#link("https://github.com/qilooooow/kipp-students/blob/50147c76df2a09aef1a8945810eff38765a204ea/portfolio/UAS/paper-taida-p-p02.qmd")[Sumber paper-taida-p-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target≥3alternatif, batasAI, uji lintasmodel dan revisi; CTAmulai satu akar, skor sendiri dan Issue51.

#strong[Lokasi pemeriksaan:] L15: \#\# Abstrak; L21: \#\# 1. Pendahuluan --- Attention dan Target; L37: \#\# 2. Konteks Masalah --- Interest; L39: \#\#\# Mengapa cara biasa tidak cukup; L45: \#\#\# Risiko memakai AI tanpa batasan; L65: \#\# 3. P-P02 sebagai Solusi --- Desire; L67: \#\#\# Cara kerja dalam #emph[Triune Intelligence]\; L87: \#\#\# Aturan yang menjaga keputusan tetap milik pengguna; L99: \#\#\# Contoh perhitungan; L114: \#\#\# Bukti uji; L139: \#\#\# Batasan dan etika AI; L154: \#\# 4. Memulai dalam 15--30 Menit --- Action; L164: \#\# 5. Penutup dan Refleksi Integritas AI; L170: \#\# Daftar Pustaka; L176: \#\# Catatan Atribusi AI; L180: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Ketika tenggat tugas besar menumpuk, mahasiswa mudah tergoda mengetik "pilihkan saja solusinya" ke chatbot. Jawabannya cepat, tetapi alasan keputusan tidak lagi dimiliki orang yang akan menjalankannya. Paper ini memperkenalkan P-P02 \*Solution Critic …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-6>
#link("https://github.com/qilooooow/kipp-students/blob/50147c76df2a09aef1a8945810eff38765a204ea/portfolio/UAS/slide-p-p02.qmd")[Sumber slide-p-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target30menit, bukti40/40 dibatasi; judul15menit dengan notes15--30 perlu konsisten.

#strong[Lokasi pemeriksaan:] L140: \#\# AI sebagai Pengkritik, Bukan Pemilih; L182: \#\# Kenapa AI tanpa batasan berisiko; L225: \#\# Cara kerja P-P02 {.dense}; L278: \#\# Bukti uji, batasan, dan etika {.dense}; L340: \#\# Mulai dalam 15 menit.

#strong[Cuplikan orientasi:] \#\# AI sebagai Pengkritik, Bukan Pemilih Target + Attention P-P02 #emph[Solution Critic and Decision Support] (06.03.02) untuk tahap Decide dan Learn :::: {.columns} ::: {.column width="50%"} \`\`\`{mermaid} %%{init: {"flowchart": {"htmlLabels": fals …

== 18225081 --- Owen Reyhan Martua Pasaribu
<owen-reyhan-martua-pasaribu>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-5>
#link("https://github.com/Owen2907/kipp-students/blob/a20e2a0ba8a4fbc31ac06f61386324be7a97ede1/portfolio/UAS/paper-taida-s-p02.qmd")[Sumber paper-taida-s-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Targetmatriks/sensitivitas60menit, ajakan subset15--30menit; temuan0,06 dan pengguna sasaran belum diuji dinyatakan.

#strong[Lokasi pemeriksaan:] L12: \#\# Abstrak; L18: \#\# Pendahuluan (Attention dan Target); L26: \#\# Konteks masalah (Interest); L32: \#\# Artefak sebagai solusi (Desire); L42: \#\# Memulai (Action); L54: \#\# Penutup dan refleksi integritas AI; L58: \#\# Daftar pustaka; L68: \#\# Catatan atribusi AI; L74: \#\# Tabel pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Mahasiswa yang menghadapi beberapa tenggat tugas besar di minggu yang sama sering langsung memakai solusi pertama yang terpikir, atau meminta chatbot memilihkan. Kedua cara itu melewatkan pertanyaan penting: solusi mana yang benar-benar menyasar aka …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-7>
#link("https://github.com/Owen2907/kipp-students/blob/a20e2a0ba8a4fbc31ac06f61386324be7a97ede1/portfolio/UAS/slide-s-p02.qmd")[Sumber slide-s-p02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target hasil dan matriks jelas, batasU06; judul15menit kurang selaras cakupan perhitungan dan paper15--30.

#strong[Lokasi pemeriksaan:] L10: \#\# Tenggat menumpuk, solusi mana? {.smaller}; L30: \#\# Akar masalah dan risiko AI {.smaller}; L50: \#\# S-P02: sepuluh langkah di spreadsheet {.smaller}; L70: \#\# Bukti, batasan, dan etika AI {.smaller}; L90: \#\# Mulai dalam 15 menit {.smaller}.

#strong[Cuplikan orientasi:] \#\# Tenggat menumpuk, solusi mana? {.smaller} \`\`\`{mermaid} flowchart LR A\["Empat tenggat dalam satu minggu"\] --\> B\["Banyak ide solusi"\] B --\> C\["Pilih yang pertama terpikir"\] B --\> D\["Minta AI memilihkan"\] B --\> E\["Pilih dengan decision matrix"\] E --\> F\["Keputu …

== 18225085 --- Muhammad Faisal Ramadhan
<muhammad-faisal-ramadhan>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225087 --- Muhammad Nabil Aizar Ramadhan
<muhammad-nabil-aizar-ramadhan>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-6>
#link("https://github.com/mnabilaizar/kipp-students/blob/e61b11f893a1c6aefd2cf95106ddad7e857fc15c/portfolio/UAS/paper-p-c01.qmd")[Sumber paper-p-c01.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Prompt6komponen dan98→142; batas dataset/stoprule; aksi adopsi perlu memperjelas langkah awal dan waktu.

#strong[Lokasi pemeriksaan:] L30: \#\# Pendahuluan; L32: \#\#\# Latar Belakang dan Identifikasi #emph[Problem Kontribusi]\; L38: \#\#\# Tujuan dan Cakupan Kontribusi; L47: \#\# Landasan Konseptual; L49: \#\#\# Kerangka Pesan TAIDA pada Lapisan #emph[Problem Kontribusi]\; L65: \#\#\# #emph[Underspecified Prompting] dan Kegagalan Senyap Pembersihan Data; L69: \#\#\# Keterpaduan Siklus PUDAL dan #emph[Triune Intelligence]\; L85: \#\# Metodologi Perancangan dan Protokol Pengujian; L87: \#\#\# Arsitektur Prompt 6-Komponen (#NormalTok("P-C01 v0.2");); L152: \#\#\# Spesifikasi Dataset Uji Bersama dan Protokol Evaluasi; L165: \#\# Hasil Pengujian Empiris dan Pembahasan; L167: \#\#\# Perbandingan Kuantitatif #NormalTok("v0.1"); vs #NormalTok("v0.2");\; L182: \#\#\# Analisis Mekanisme Teknis dan Bukti Kode Verbatim; L189: \# === RINGKASAN LOG PERBANDINGAN v0.1 (DESTRUKTIF) vs v0.2 (NON-DESTRUKTIF) ===; L190: \# \[v0.1\] df\["IPK"\] = pd.to\_numeric(df\["IPK"\], errors="coerce") -\> df.dropna(); L191: \# Hasil v0.1: 98 baris tersisa (44 responden sah hilang) | IPK\_max=4.78 | IPK\_std=0.573; L193: \# \[v0.2\] Tahap 2-4: Normalisasi koma -\> Deduplikasi NIM -\> Karantina domain ke NaN; L199: \# \[v0.2\] Tahap 5-6: Imputasi median terukur & 6 pernyataan assert fail-fast; L207: \# Log Audit v0.2: 142 unik utuh | 8/8 anomali karantina | IPK\_max=3.98 | IPK\_std=0.374 | 6/6 ASSERT PASS; L210: \#\#\# Implikasi terhadap Validitas Statistik Lanjutan; L214: \#\# Validasi Lintas Tim, Integrasi Ekosistem, dan Integritas AI; L216: \#\#\# Bukti #emph[Peer Review] Lintas Tim (#NormalTok("Tim 08"); ke #NormalTok("Tim 07");); L224: \#\#\# Pembagian Peran Kolaboratif dan Transparansi Penggunaan AI; L234: \#\# Batasan Kontribusi dan Aturan Berhenti (#emph[Stop Rule]); L242: \#\# Kesimpulan; L246: \#\# Daftar Pustaka {.unnumbered}.

#strong[Cuplikan orientasi:] #link("index.qmd")[Kembali ke Indeks UAS] · #link("slides-p-c01.qmd")[Buka Slide Deck RevealJS (#NormalTok("slides-p-c01.qmd");)] · #link("bukti/README.md")[Indeks Bukti (#NormalTok("bukti/README.md");)] · #link("https://github.com/azral1962/kipp-triune-academic-commons/pull/20")[PR \#20 (Merged)] · \[PR \#16 (Merge …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-8>
#link("https://github.com/mnabilaizar/kipp-students/blob/e61b11f893a1c6aefd2cf95106ddad7e857fc15c/portfolio/UAS/slides-p-c01.qmd")[Sumber slides-p-c01.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target, kegagalan senyap, snippet dan batas; tiga langkah adopsi konkret tanpa durasi/balikhasil.

#strong[Lokasi pemeriksaan:] L30: \#\# Identitas Artefak & Status Kontribusi; L53: \#\# 1. #emph[Target] & #emph[Attention]: Kegagalan Senyap Prompt Bebas; L74: \#\# 2. #emph[Interest]: Mengapa Prompt Bebas (#NormalTok("v0.1");) Gagal?; L90: \#\# 3. #emph[Desire]: Arsitektur Prompt 6-Komponen (#NormalTok("P-C01 v0.2");); L107: \#\# 4. Bukti Uji Empiris (#NormalTok("v0.1"); vs #NormalTok("v0.2");); L123: \#\# 5. Cuplikan Kode & Log Audit #emph[Fail-Fast] (#NormalTok("v0.2");); L128: \# 1. Normalisasi tanda desimal koma & deduplikasi berbasis kunci primer NIM; L132: \# 2. Karantina anomali domain ke NaN tanpa membuang baris mahasiswa sah; L136: \# 3. Imputasi median terukur & 6 pernyataan assert fail-fast; L144: \# Log Audit v0.2: 142 unik utuh | 8/8 anomali karantina | IPK\_max=3.98 | IPK\_std=0.374 | 6/6 ASSERT PASS; L151: \#\# 6. Integrasi PUDAL & #emph[Triune Intelligence] Tema 04; L169: \#\# 7. Validasi #emph[Peer Review] Tim 08 & Batasan Kontribusi; L192: \#\# 8. #emph[Action]: 3 Langkah Adopsi #NormalTok("P-C01 v0.2");\; L206: \#\# Lampiran: Antisipasi Tanya-Jawab (#emph[Q&A Defense]) {visibility="uncounted"}.

#strong[Cuplikan orientasi:] \#\# Identitas Artefak & Status Kontribusi ::: {.columns} ::: {.column width="55%"} \* #strong[Kontributor:] Muhammad Nabil Aizar Ramadhan (#NormalTok("18225087");) --- #strong[Tim 07] \* #strong[Mitra Tema 04:] #strong[Tim 08] (#emph[Coding & Data Agent]) \* #strong[Kode Artefak:] #NormalTok("P-C01"); (#NormalTok("04.03.01");) --- \*Cod …

== 18225091 --- Muhammad Orkhan
<muhammad-orkhan>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 1/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-7>
#link("https://github.com/vescentongit/kipp-students/blob/22a0c3d5152ca666bc36187a9caf1e6448dc1595/portfolio/UAS/paper-k-l02.qmd")[Sumber paper-k-l02.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] KL02 sasaran diagnosis penyebut; contoh8/26, batas belum uji khusus; aksi15menit.

#strong[Lokasi pemeriksaan:] L18: \#\# Abstrak; L24: \#\# Attention dan Target · Soal yang memindahkan konteks; L28: \#\# Interest · Mengapa jawaban benar saja kurang informatif; L32: \#\# Desire · Modul dan bukti yang tersedia; L42: \#\# Action · Coba dalam 15 menit; L50: \#\# Penutup dan integritas AI; L56: \#\# Pustaka dan bukti; L63: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] #strong[K-L02 · Modul metakognisi, belajar aktif, dan uji pemahaman] Tim 02 · AI for Learning · Artefak oleh Muhammad Orkhan. #link("https://github.com/azral1962/kipp-triune-academic-commons/pull/53/files")[Baca modul K-L02] \#\# Abstrak Membaca penjelasan AI yang lancar da …

#strong[Batas agregasi:] hanya satu jenis artefak terukur. Nilai aspek memakai bukti itu saja; bukan klaim kelengkapan paper dan slide.

#strong[Versi/artefak tidak diagregasikan:] paper varian 2: PL02 pertanyaan pembeda dan rujukan; hasil alur bukan efektivitas prompt tunggal; aksi15menit.; paper varian 3: SL02 dua soal paralel dan kunci; batas uji khusus; aksi20menit. Atribusi artefak Cecilia jelas, kepengarangan paper perlu moderasi.. Tidak diberi bonus jumlah dokumen.

== 18225093 --- Agastya Tristan Dhaniswara
<agastya-tristan-dhaniswara>
Skor kontribusi TAIDA CPMK 4: #strong[3.70/4; 92.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-8>
#link("https://github.com/AgastyaTristan/kipp-students/blob/942f29f182f7920b6416c2fbedef5e84335a3f00/portfolio/UAS/paper-taida.qmd")[Sumber paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] T digantiTrust tetapi target mahasiswa dan kompetensi tetap hadir; tabel1000orang, kelemahan tutor, latihan berjejak.

#strong[Lokasi pemeriksaan:] L10: \#\# Abstrak; L14: \#\# 1. Masalah yang penting; L20: \#\# 2. Pesan dalam kerangka TAIDA; L22: \#\#\# Trust: dasar kepercayaan; L26: \#\#\# Attention: menarik perhatian; L30: \#\#\# Interest: membangun minat; L34: \#\#\# Desire: membangun keinginan; L38: \#\#\# Action: ajakan bertindak; L42: \#\# 3. Peran II, CI, dan AI; L46: \#\# 4. Keterbatasan dan langkah berikutnya; L50: \#\# 5. Penutup; L54: \#\# Catatan penggunaan AI; L58: \#\# Rujukan.

#strong[Cuplikan orientasi:] #link("index.qmd")[Indeks] · #link("slides-preview.qmd")[Slide presentasi] · #link("paper-taida.pdf")[Unduh PDF paper] · #link("slides-taida.pdf")[Unduh PDF slide] #strong[Penulis:] Agastya Tristan Dhaniswara (18225093), Tim 01 --- AI for Learning. #strong[Artefak:] S-L01, \*Belajar satu konsep sulit …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-7>
#link("https://github.com/AgastyaTristan/kipp-students/blob/942f29f182f7920b6416c2fbedef5e84335a3f00/portfolio/UAS/slides-taida.qmd")[Sumber slides-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Trust bukanTarget namun mahasiswa tujuan jelas;18slide≈14menit tidak sesuai lima menit, Action harus dipadatkan.

#strong[Lokasi pemeriksaan:] L18: \#\# Peta presentasi; L34: \#\# Masalahnya: jawaban cepat bukan pemahaman; L44: \#\# Mengapa ini penting bagi portal; L56: \#\# Trust --- setiap klaim punya jejak; L67: \#\# Trust --- kelemahan tutor AI dicatat, bukan disembunyikan; L81: \#\# Attention --- jawabannya bukan 95%; L95: \#\# Interest --- dari persen ke jumlah orang; L110: \#\# Interest --- prevalensi lebih menentukan daripada akurasi tes; L125: \#\# Interest --- mengapa skrining massal perlu tes konfirmasi; L136: \#\# Desire --- empat bukti kompetensi; L151: \#\# Desire --- hasil uji pada pengguna di luar tim; L167: \#\# Action --- enam langkah S-L01; L182: \#\# Action --- seperti apa tutor yang baik bertanya; L196: \#\# Action --- latihan mandiri dan batas berhasil; L213: \#\# Review Tim 02 mengubah artefak; L225: \#\# Peran II, CI, dan AI; L235: \#\# Keterbatasan dan langkah berikutnya; L250: \#\# Pesan penutup.

#strong[Cuplikan orientasi:] \#\# Peta presentasi Pesan disusun dengan kerangka #strong[TAIDA]: | Tahap | Pertanyaan yang dijawab | |---|---| | #strong[T]rust | Mengapa pesan ini layak dipercaya? | | #strong[A]ttention | Apa yang mengejutkan dari konsep ini? | | #strong[I]nterest | Bagaimana soal rumit menjadi …

== 18225095 --- Tirta Wening Putri Harsono
<tirta-wening-putri-harsono>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225097 --- Fayza Kamilia
<fayza-kamilia>
Skor kontribusi TAIDA CPMK 4: #strong[3.10/4; 77.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.40/4 = 60.00/100
<paper-2.404-60.00100-1>
#link("https://github.com/g7zel/kipp-students/blob/be7e22a75578df4f550281eec8fa5b3fe2af5cf3/portfolio/UAS/paper-taida-murni.qmd")[Sumber paper-taida-murni.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [2],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [2],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Paper menguraikan teori TAIDA dan contoh rekaan, bukan konsisten pesan profesional ke sasaran tertentu; nilai pedagogis lebih dekatCPMK3.

#strong[Lokasi pemeriksaan:] L11: \#\# Abstrak; L17: \#\# 1. Pendahuluan; L31: \#\# 2. Asal dan definisi; L33: \#\#\# 2.1 Dari AIDA ke TAIDA; L39: \#\#\# 2.2 Dua penjabaran huruf yang beredar; L50: \#\# 3. Lima tahap TAIDA; L60: \#\#\# 3.1 Target; L68: \#\#\# 3.2 Attention; L76: \#\#\# 3.3 Interest; L84: \#\#\# 3.4 Desire; L92: \#\#\# 3.5 Action; L100: \#\# 4. Hubungan antartahap; L111: \#\# 5. Menyusun pesan dengan TAIDA; L122: \#\#\# 5.1 Contoh penerapan: topik rekaan; L136: \#\#\# 5.2 Contoh dari pedoman proyek; L150: \#\# 6. Penggunaan pada bentuk komunikasi yang berbeda; L162: \#\# 7. Kekuatan dan batas; L174: \#\# 8. Kesimpulan; L178: \#\# Daftar pustaka.

#strong[Cuplikan orientasi:] \#\# Abstrak TAIDA adalah kerangka lima tahap yang dipakai untuk menyusun pesan agar audiens bergerak dari tidak tahu sampai mau bertindak. Lima tahapnya adalah Target, Attention, Interest, Desire, dan Action. Paper ini membahas asal kerangka, isi dan fungsi tia …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-9>
#link("https://github.com/g7zel/kipp-students/blob/be7e22a75578df4f550281eec8fa5b3fe2af5cf3/portfolio/UAS/slides-ai-belajar.qmd")[Sumber slides-ai-belajar.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Targetubah satu kebiasaan seminggu, bukti SMA/preprint diberi batas; ajakan kerjakan sendiri dulu.

#strong[Lokasi pemeriksaan:] L30: \#\# Presentasi ini mengikuti lima tahap TAIDA; L46: \#\# Presentasi ini untuk mahasiswa yang memakai AI buat mengerjakan tugas {.t-target}; L56: \#\# Tugasnya selesai lebih cepat, tapi apakah kita jadi lebih paham? {.t-attention}; L66: \#\# Penelitian pada siswa SMA menunjukkan hal yang sama {.t-attention}; L81: \#\# Belajar terjadi saat kita berusaha, bukan saat jawaban muncul {.t-interest}; L93: \#\# Tiga kebiasaan yang mengubah AI jadi tongkat {.t-interest}; L99: \#\# Buktinya masih awal, jadi jangan berlebihan {.t-interest}; L113: \#\# Dengan aturan yang tepat, AI tetap hemat waktu dan kita tetap paham {.t-desire}; L122: \#\# Coba aturan "sendiri dulu" minggu ini {.t-action}; L139: \#\# Sumber.

#strong[Cuplikan orientasi:] \`\`\`{=html} \.reveal h2 { font-size: 1.35em; line-height: 1.2; margin-bottom: 0.6em; } \.reveal p, \.reveal li { font-size: 0.72em; line-height: 1.4; } \.reveal table { font-size: 0.68em; } \.reveal \.small { font-size: 0.55em; color: \#555; } \.reveal section …

== 18225099 --- Lana Dzakira Cahyadi
<lana-dzakira-cahyadi>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225101 --- Natasha Aurellia
<natasha-aurellia>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-6>
#link("https://github.com/snowberi/kipp-students/blob/11e13e6f64319fba8e6c26892d9749fda80cff72/portfolio/UAS/paper-taida-kv01_1.qmd")[Sumber paper-taida-kv01\_1.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Sumbu77 dan3,6%, tujuh prinsip, bukti pengguna dan batas; aksi satu grafik sebelumkumpul serta PR25.

#strong[Lokasi pemeriksaan:] L22: \#\# Target: problem akademik yang ingin diubah; L28: \#\# Audience: siapa yang dituju; L32: \#\# Intent: pesan yang ingin ditanamkan; L36: \#\# Design: isi K-V01 dan cara mengujinya; L52: \#\# Action: apa yang bisa dilakukan sekarang; L59: \#\# Daftar Pustaka {.unnumbered}.

#strong[Cuplikan orientasi:] Seorang mahasiswa membandingkan rata-rata nilai kuis dua kelas (78,4 dan 81,2) dengan grafik batang Excel yang sumbu y-nya mulai dari 77. Batang Kelas B terlihat tiga kali lebih tinggi, padahal selisih nilainya hanya sekitar 3,6%. Angkanya benar, tetapi grafik …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-10>
#link("https://github.com/snowberi/kipp-students/blob/11e13e6f64319fba8e6c26892d9749fda80cff72/portfolio/UAS/slide-taida-kv01_2.qmd")[Sumber slide-taida-kv01\_2.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Audience--Intent--Design sebagai label; fungsiTAIDA tetap jelas melalui kontras grafis, uji luar dan CTA satu grafik.

#strong[Lokasi pemeriksaan:] L34: \#\# Angkanya benar. Grafiknya menyesatkan.; L48: \#\# Untuk mahasiswa yang menyajikan data di tugasnya; L68: \#\# Angka yang benar belum tentu grafik yang jujur; L82: \#\# Tujuh prinsip, diuji pengguna di luar tim; L112: \#\# Coba di grafik tugasmu berikutnya.

#strong[Cuplikan orientasi:] \#\# Angkanya benar. Grafiknya menyesatkan.
T · Target
::: {.fig} #box(image("images/05-01-01-k-v01-sumbu-terpotong.png")){width="830" fig-alt="Dua grafik batang. Kiri: sumbu y dari 77, batang merah Kelas A 78,4 dan batang hijau Kelas B 81,2 yang te …

== 18225103 --- Muhammad Rizqi Azhar
<muhammad-rizqi-azhar>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-7>
#link("https://github.com/Zunpen/kipp-students/blob/a8566d18a16051c38b36977eb23a34039e318706/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target tiga kemampuan45menit; ada/akurat/cocok, ujiU04 dan batas satu orang; CTAmodul/teman.

#strong[Lokasi pemeriksaan:] L34: \#\# I. PENDAHULUAN; L36: \#\#\# A. LATAR BELAKANG \[Attention\]; L40: \#\#\# B. TUJUAN \[Target\]; L48: \#\#\# C. MANFAAT; L52: \#\# II. KONTEKS MASALAH \[Interest\]; L58: \#\# III. ARTEFAK DAN HASIL PENGUJIAN \[Desire\]; L60: \#\#\# A. RANCANGAN ARTEFAK; L77: \#\#\# B. HASIL PENGUJIAN; L98: \#\#\# C. BATASAN DAN ETIKA; L102: \#\# IV. PANDUAN MEMULAI \[Action\]; L110: \#\# V. KESIMPULAN DAN REFLEKSI INTEGRITAS AI; L116: \#\# PEMETAAN TAIDA; L132: \#\# CATATAN ATRIBUSI AI; L136: \#\# REFERENSI.

#strong[Cuplikan orientasi:] ::: {.content-visible when-format="html"} #link("index.qmd")[Indeks UAS] · #link("slides.qmd")[Slide 5 menit] · #link("paper.pdf")[Unduh PDF dua kolom] #strong[KATA KUNCI] --- #emph[Integritas Akademik, Sitasi, Atribusi AI, AI Generatif, TAIDA] ::: \#\# I. PENDAHULUAN \#\#\# A. LATAR BELAKANG \[Att …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100-1>
#link("https://github.com/Zunpen/kipp-students/blob/a8566d18a16051c38b36977eb23a34039e318706/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] DOIterbuka belumcocok; target dan alur protokol, bukti/batas serta aksi45menit berkanal.

#strong[Lokasi pemeriksaan:] L24: \#\# {.cover}; L57: \#\# Referensi rapi, sumbernya tidak ada\; L104: \#\# Akar masalah: cek berhenti di DOI\; L153: \#\# Artefak K-W02: protokol cek sitasi\; L198: \#\# Bukti dan batasan\; L245: \#\# Mulai dalam 45 menit.

#strong[Cuplikan orientasi:] \#\# {.cover} ::: {.cover-kicker} Laporan UAS · Pendekatan TAIDA ::: ::: {.cover-title} DOI terbuka belum tentu cocok ::: ::: {.cover-sub} Artefak K-W02: integritas akademik, cek sitasi, dan atribusi AI ::: ::: {.cover-meta} Muhammad Rizqi Azhar (18225103 …

== 18225107 --- Muhammad Kafka Ghaisan Yusuf
<muhammad-kafka-ghaisan-yusuf>
Skor kontribusi TAIDA CPMK 4: #strong[3.60/4; 90.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-7>
#link("https://github.com/Mkafkaa/repo/blob/main/portfolio/UAS/paper-taida-kafka.pdf")[Sumber paper-taida-kafka.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] PV01 targetakurasi danVKS,30/35 berbatas danv03belum diuji; CTA satu paper danIssue49 belum waktu.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L42: PAGE 2.

#strong[Cuplikan orientasi:] PAGE 1 AI Mengusulkan, Manusia Memverifikasi Pengembangan Scientific Visual Designer untuk Visualisasi Ilmiah yang Akurat melalui Workflow PUDAL Muhammad Kafka Ghaisan Yusuf (18225107) Tim 09 --- II2100 KIPP 7 Desember 2026 Abstrak. AI membantu mahasiswa menguba …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-8>
#link("https://github.com/Mkafkaa/repo/blob/main/portfolio/UAS/slide-taida-5-menit-kafka.pdf")[Sumber slide-taida-5-menit-kafka.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Lima slide, Audience/Intent/Design namun masalah--mekanisme--bukti--aksi berfungsi; batasv03 jelas.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L16: PAGE 2; L40: PAGE 3; L63: PAGE 4; L94: PAGE 5.

#strong[Cuplikan orientasi:] PAGE 1 TARGET Muhammad Kafka Ghaisan Yusuf / 18225107 / Tim 09 / II2100 KIPP 1 / 5 AI Mengusulkan, Manusia Memverifikasi Scientific Visual Designer (P-V01) Rancangan visualisasi ilmiah yang akurat, informatif, dan dapat ditelusuri ke sumber. Ukuran keberhasila …

== 18225113 --- Naufal Rasya
<naufal-rasya>
Skor kontribusi TAIDA CPMK 4: #strong[2.60/4; 65.00/100]. Belum tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 2.60/4 = 65.00/100
<paper-2.604-65.00100-2>
#link("https://github.com/NaufalRasya/kipp-students/blob/main/portfolio/UAS/Paper.pdf")[Sumber Paper.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [2],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] Laporan deskriptif literatur, enam uji dan batas; sasaran perubahan belum tegas, rekomendasi belum quickstart; sumber/tautan masih diminta dilengkapi.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L42: PAGE 2; L80: PAGE 3; L122: PAGE 4; L166: PAGE 5; L209: PAGE 6; L252: PAGE 7.

#strong[Cuplikan orientasi:] PAGE 1 Paper Individu UAS -- KIPP Triune Academic Commons 1 TANTANGAN PENGGUNAAN ARTIFICIAL INTELLIGENCE DALAM PENELUSURAN DAN VALIDASI LITERATUR AKADEMIK Studi dalam Pengembangan KIPP Triune Academic Commons Paper Individu UAS KIPP Triune Academic Commons | Fo …

=== Slide: 2.60/4 = 65.00/100
<slide-2.604-65.00100-3>
#link("https://github.com/NaufalRasya/kipp-students/blob/main/portfolio/UAS/Slide%20Deck%20KIPP")[Sumber Slide%20Deck%20KIPP] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [2],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [2],
)
#strong[Alasan dan prioritas perbaikan:] 10slide deskriptif Tim04; alur5langkah danbukti, CTA berhenti rekomendasi tanpa langkah spesifik berwaktu/kanal.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L11: PAGE 2; L29: PAGE 3; L45: PAGE 4; L64: PAGE 5; L91: PAGE 6; L109: PAGE 7; L124: PAGE 8; L139: PAGE 9; L149: PAGE 10.

#strong[Cuplikan orientasi:] PAGE 1 TUGAS INDIVIDU UAS | KIPP TRIUNE ACADEMIC COMMONS TANTANGAN AKADEMIK DALAM PENGGUNAAN AI UNTUK LITERATUR ILMIAH Problem Akademik --- AI for Literature Research (Tim 04) Naufal Rasya 18225113 KIPP TRIUNE ACADEMIC COMMONS PAGE 2 PILIHAN DARI INSTRUKSI TUGAS …

== 18225117 --- Omerio Orlando Manalu
<omerio-orlando-manalu>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-9>
#link("https://github.com/florycasta/kipp-students/blob/a9adda79d708881ce079c559a89c47ed8fe238b5/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target revisiparagraf15--30menit, tujuhlangkah; buktiLP bukan uji mandiriSW02 dibatasi; aksi satu paragraf dan PR42.

#strong[Lokasi pemeriksaan:] L15: \#\# Abstrak {.unnumbered}; L23: \#\# 1. Pendahuluan: Dilema Draf Rapi dan Target Pembaca (#NormalTok("A: Attention"); & #NormalTok("T: Target");); L33: \#\# 2. Konteks Masalah: Mengapa "Minta AI Memperbaiki Paragraf" Tidak Cukup (#NormalTok("I: Interest");); L43: \#\# 3. Memperkenalkan S-W02 sebagai Solusi dalam #emph[Triune Intelligence] (#NormalTok("D: Desire");); L51: \#\#\# Prosedur Tujuh Langkah dan Ilustrasi Perubahan; L61: \#\#\# Bukti Uji, Peer Review, dan Transparansi Batasan; L72: \#\# 4. Panduan Mulai Menggunakan Artefak dalam 15--30 Menit (#NormalTok("A: Action");); L83: \#\# 5. Penutup, Portofolio Kontribusi Individual, dan Refleksi Integritas AI; L93: \#\# Daftar Pustaka, Atribusi AI, dan Pemetaan TAIDA; L95: \#\#\# Daftar Pustaka; L107: \#\#\# Catatan Atribusi AI; L112: \#\#\# Tabel Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak {.unnumbered} Kemudahan AI generatif menyusun draf akademik yang mulus dalam hitungan menit sering menciptakan rasa percaya diri semu sekaligus melemahkan kendali penulis atas argumen dan sumbernya. Dalam studi kasus Tema 03 (\*"Pengaruh Penggunaan A …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-11>
#link("https://github.com/florycasta/kipp-students/blob/a9adda79d708881ce079c559a89c47ed8fe238b5/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Lima slide, mekanisme/temuanreview, jujur uji mandiri belum; CTA satu paragraf dan catatanrevisi.

#strong[Lokasi pemeriksaan:] L24: \#\# 1. Revisi Paragraf, Koherensi, & Argumentasi (#NormalTok("S-W02");); L47: \#\# 2. Akar Masalah: Risiko "Perbaiki Paragraf" Otomatis; L74: \#\# 3. Mekanisme #NormalTok("S-W02");: Tujuh Langkah #emph[Triune Intelligence]\; L99: \#\# 4. Bukti Proses, Revisi PR \#42, dan Batasan Jujur; L124: \#\# 5. Mulai dalam 15 Menit & Ajakan Kolaborasi.

#strong[Cuplikan orientasi:] \#\# 1. Revisi Paragraf, Koherensi, & Argumentasi (#NormalTok("S-W02");) Attention + Target · Tema 03 #emph[AI for Academic Writing] · #strong[Omerio Orlando Manalu (18225117)] \`\`\`{mermaid} %%| fig-height: 3.1 flowchart LR A\["Draf AI Cepat Rapi"\] --\> B\["Percaya Diri Semu"\] …

== 07381119 --- Ali Baba
<ali-baba>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 73811190 --- Armein Z. R. Langi
<armein-z.-r.-langi>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18222041 --- Kezia Caren Cahyadi
<kezia-caren-cahyadi>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18223103 --- Muhammad Dhafin Faidhulhaq
<muhammad-dhafin-faidhulhaq>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225005 --- Virdhi Yastana Buma
<virdhi-yastana-buma>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.40/4 = 85.00/100
<paper-3.404-85.00100-3>
#link("https://github.com/kyevins/kipp-students/blob/3607931bf3269ce865b53d385abafd543a662b86/portfolio/UAS/05-paper-taida.qmd")[Sumber 05-paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Paradoks90%→22%, C-L01 dan kriteria; hasil pengguna aktual belum ditampilkan rinci; CTA30menit takpisah posttest jeda.

#strong[Lokasi pemeriksaan:] L12: \#\# Abstrak; L18: \#\# 1. Pendahuluan \[Attention & Target\]; L26: \#\# 2. Mengapa Cara Biasa Tidak Cukup \[Interest\]; L32: \#\# 3. Memperkenalkan C-L01 sebagai Solusi \[Desire\]; L52: \#\# 4. Mulai dalam 30 Menit \[Action\]; L62: \#\# 5. Penutup dan Refleksi Integritas AI; L66: \#\# Tabel Pemetaan TAIDA; L76: \#\# Catatan Atribusi AI; L80: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] \#\# Abstrak Paper ini membahas sebuah problem akademik: miskonsepsi konsep yang tidak terdeteksi oleh cara belajar dan asesmen yang biasa. Mahasiswa yang belajar mandiri dengan bantuan AI sering merasa sudah paham karena mampu menghafal rumus dan memperoleh jaw …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-5>
#link("https://github.com/kyevins/kipp-students/blob/3607931bf3269ce865b53d385abafd543a662b86/portfolio/UAS/06-slide-taida.qmd")[Sumber 06-slide-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Hook kuat, mekanisme PUDAL, indikator bukan hasil; CTA FormA--FormB30menit perlu batasi latihan awal.

#strong[Lokasi pemeriksaan:] L15: \#\# "Akurat 90%", tapi peluang sakit hanya ±22% {.smaller}; L34: \#\# Masalahnya bukan AI, tetapi cara memakainya {.smaller}; L53: \#\# C-L01: satu siklus PUDAL utuh {.smaller}; L76: \#\# Bukti, batasan, dan etika {.smaller}; L95: \#\# Mulai dalam 30 menit {.smaller}.

#strong[Cuplikan orientasi:] \#\# "Akurat 90%", tapi peluang sakit hanya ±22% {.smaller} #emph[Problem akademik: miskonsepsi yang tidak terdeteksi] - #strong[Problem akademik:] miskonsepsi yang lolos dari kuis hafalan - Banyak mahasiswa menjawab 90%: P(+|D) tertukar dengan P(D|+) - Kuis hafalan tidak …

== 18225019 --- Fathir Mulya Gibran
<fathir-mulya-gibran>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-8>
#link("https://github.com/fathirmulbran-wq/kipp-students/blob/7ddfccb1014495570153cf487501bf448e6f6039/portfolio/UAS/paper-taida-s-r02-revisi.qmd")[Sumber paper-taida-s-r02-revisi.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] SR02 matriks6langkah dan manfaat takoverpromise; uji teknis/fiktif dipisah; CTAdua baris15menit.

#strong[Lokasi pemeriksaan:] L12: \#\# Abstrak; L18: \#\# 1. Pendahuluan (Attention & Target); L26: \#\# 2. Masalah dan Mengapa Cara Biasa Belum Cukup (Interest); L38: \#\# 3. Artefak sebagai Solusi (Desire); L40: \#\#\# 3.1 Apa yang ditawarkan; L54: \#\#\# 3.2 Cara kerja; L66: \#\#\# 3.3 Manfaat realistis; L70: \#\#\# 3.4 Bukti uji; L77: \#\#\# 3.5 Batasan dan etika; L84: \#\# 4. Mulai dalam 15--30 Menit (Action); L94: \#\# 5. Refleksi Integritas AI; L100: \#\# Daftar Pustaka; L110: \#\# Catatan Atribusi AI; L114: \#\# Lampiran: Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Mahasiswa tahun awal sering mampu meringkas paper satu per satu, tetapi kesulitan menunjukkan celah penelitian (#emph[research gap]) yang dapat dipertanggungjawabkan. Kehadiran chatbot AI menambah godaan untuk meminta "carikan research gap" secara instan …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100-2>
#link("https://github.com/fathirmulbran-wq/kipp-students/blob/7ddfccb1014495570153cf487501bf448e6f6039/portfolio/UAS/slides-s-r02-revisi.qmd")[Sumber slides-s-r02-revisi.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Versirevisi: kandidatvoid bukan otomatisgap, cek manual fokus berulang; CTAdua baris dan DOI.

#strong[Lokasi pemeriksaan:] L28: \#\# 1 · Sudah baca 10 paper, celahnya di mana?; L48: \#\# 2 · Jalan pintas AI vs jalur terverifikasi; L77: \#\# 3 · Cara kerja artefak S-R02; L107: \#\# 4 · Bukti uji, batasan, dan etika; L137: \#\# 5 · Mulai dalam 15 menit.

#strong[Cuplikan orientasi:] \#\# 1 · Sudah baca 10 paper, celahnya di mana? \`\`\`{mermaid} %%{init: {"fontFamily": "Arial, Helvetica, sans-serif", "themeVariables": {"fontFamily": "Arial, Helvetica, sans-serif", "fontSize": "16px"}}}%% flowchart LR A\["10 paper terkumpul"\] --\> B\["10 ringkasan …

#strong[Versi/artefak tidak diagregasikan:] paper varian 2: Versi awal menyebut skrip tandai pertentangan; revisi menjelaskan cek manual; gunakan revisi sebagai utama.; slide varian 2: Versi awal dua pertentangan otomatis perlu sinkron dengan paperrevisi; action jelas.. Tidak diberi bonus jumlah dokumen.

== 18225023 --- Maximillian Jose Andreas A
<maximillian-jose-andreas-a>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-9>
#link("https://github.com/ilovecomputer-python/kipp-students/blob/17740f4e73f70b4f3ca4f85b363b69c39862617a/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target20menit dan2assert, hook44hilang, bukti98→142 dan batas sintetis; CTArestart/rerun/data sendiri.

#strong[Lokasi pemeriksaan:] L34: \#\# I. PENDAHULUAN; L36: \#\#\# A. LATAR BELAKANG \[Attention\]; L40: \#\#\# B. TUJUAN \[Target\]; L48: \#\#\# C. MANFAAT; L52: \#\# II. KONTEKS MASALAH \[Interest\]; L58: \#\# III. ARTEFAK DAN HASIL PENGUJIAN \[Desire\]; L60: \#\#\# A. RANCANGAN ARTEFAK; L78: \#\#\# B. HASIL PENGUJIAN; L100: \#\#\# C. BATASAN DAN ETIKA; L104: \#\# IV. PANDUAN MEMULAI \[Action\]; L112: \#\# V. KESIMPULAN DAN REFLEKSI INTEGRITAS AI; L118: \#\# PEMETAAN TAIDA; L134: \#\# CATATAN ATRIBUSI AI; L138: \#\# REFERENSI.

#strong[Cuplikan orientasi:] ::: {.content-visible when-format="html"} #link("index.qmd")[Indeks UAS] · #link("slides.qmd")[Slide 5 menit] · #link("paper.pdf")[Unduh PDF dua kolom] #strong[KATA KUNCI] --- #emph[Analisis Data, Validasi Domain, Jupyter Notebook, AI Generatif, TAIDA] ::: \#\# I. PENDAHULUAN \#\#\# A. LATAR BELAK …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100-3>
#link("https://github.com/ilovecomputer-python/kipp-students/blob/17740f4e73f70b4f3ca4f85b363b69c39862617a/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target, masalah, lima langkah, bukti dan batas; aksi20menit langsung notebook dan Issue.

#strong[Lokasi pemeriksaan:] L24: \#\# {.cover}; L57: \#\# Kode jalan, data hilang\; L104: \#\# Akar masalah: AI tanpa aturan domain\; L153: \#\# Artefak S-C01: notebook lima langkah\; L198: \#\# Bukti dan batasan\; L246: \#\# Mulai dalam 20 menit.

#strong[Cuplikan orientasi:] \#\# {.cover} ::: {.cover-kicker} Laporan UAS · Pendekatan TAIDA ::: ::: {.cover-title} Data bersih sebelum kesimpulan ::: ::: {.cover-sub} Artefak S-C01: notebook analisis dan verifikasi data akademik ::: ::: {.cover-meta} Maximillian Jose Andreas A (182 …

== 18225027 --- Pelangi Putri Sanyoto
<pelangi-putri-sanyoto>
Skor kontribusi TAIDA CPMK 4: #strong[3.90/4; 97.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-10>
#link("https://github.com/pelangips/kipp-students/blob/2260a428f4ba83790952cef2c456f310b317e752/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] PUDAL untuktahun1--2, tiga kebutuhanbeda, bukti2/3 tidak digeneralisasi; orientasi15--30menit eksplisit.

#strong[Lokasi pemeriksaan:] L8: \#\# Abstrak; L14: \#\# 1. Menetapkan kemampuan yang ingin dibangun (Target dan Attention); L22: \#\# 2. Mengapa satu strategi belum tentu cocok untuk semua (Interest); L32: \#\# 3. Membagi peran berpikir, bukan menyerahkan tanggung jawab (Desire); L44: \#\# 4. Seberapa kuat bukti bahwa paket ini membantu? (Desire); L52: \#\# 5. Percobaan kecil yang dapat dilakukan hari ini (Action); L63: \#\# 6. Penutup: keputusan harus tetap dapat dijelaskan; L67: \#\# Daftar pustaka; L77: \#\# Sumber internal proyek (bukan referensi jurnal); L83: \#\# Catatan atribusi AI; L87: \#\# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \#\# Abstrak Kemudahan memperoleh jawaban dari kecerdasan artifisial (AI) menimbulkan dilema: mahasiswa dapat menyelesaikan pekerjaan tanpa memahami persoalan yang dihadapinya. Tulisan ini mengusulkan penggunaan AI sebagai mitra pemeriksa dalam proses pemecahan …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-12>
#link("https://github.com/pelangips/kipp-students/blob/2260a428f4ba83790952cef2c456f310b317e752/portfolio/UAS/slide.qmd")[Sumber slide.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Pesan lima bagian dan tiga kebutuhan; batas2/3 serta CTA15menit dengan audit F/A/H dan kritik rekan.

#strong[Lokasi pemeriksaan:] L38: \#\# Tugas selesai, apakah kita sudah belajar?; L69: \#\# Keluhan serupa, kebutuhan berbeda; L110: \#\# Bagi peran berpikir, bukan tanggung jawab; L145: \#\# Bukti awal bukan jaminan keberhasilan; L186: \#\# Mulai 15 menit, lanjutkan dengan bukti.

#strong[Cuplikan orientasi:] \.reveal { background: \#f8f7f3; color: \#182c34; font-family: "Aptos", "Segoe UI", sans-serif; } \.reveal h2 { color: \#182c34; font-size: 1.28em; letter-spacing: -0.035em; line-height: 1.13; margin: \.16em 0 \.45em; text-transform: none; font-weight: 750; } …

== 18225037 --- Ragawa Bhramastya Aquila S
<ragawa-bhramastya-aquila-s>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-11>
#link("https://github.com/aduadu17/kipp-students/blob/30bf04c731172cda5a21ee9ce0b834d21d13bb81/portfolio/UAS/paper-taida.qmd")[Sumber paper-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] TAIDA peta kesiapan, hook31%hilang dan3titikperiksa; manfaat/batas dan aksi menyambung workflow.

#strong[Lokasi pemeriksaan:] L14: \#\# Abstrak {.unnumbered}; L22: \#\# 1. Pendahuluan; L36: \#\# 2. Kerangka TAIDA; L50: \#\# 3. Target; L64: \#\# 4. Attention; L88: \#\# 5. Interest; L105: \#\# 6. Desire; L123: \#\# 7. Action; L138: \#\# 8. Keberatan, keterbatasan, dan risiko; L158: \#\# 9. Penutup; L166: \#\# Referensi {.unnumbered}; L174: \#\# Catatan penggunaan AI {.unnumbered}.

#strong[Cuplikan orientasi:] \#\# Abstrak {.unnumbered} Mahasiswa makin sering meminta kode analisis data kepada AI, menjalankannya, lalu menganggap hasilnya benar karena tidak muncul error. Paper ini mengangkat problem akademik tersebut: kode yang lolos secara sintaksis bisa diam-diam meru …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100-4>
#link("https://github.com/aduadu17/kipp-students/blob/main/portfolio/UAS/bukti/slide-taida.pdf")[Sumber slide-taida.pdf] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] PDFtambahan: kondisi sasaran/risiko,31%datahilang,3titikperiksa danharga median; aksi2assert serta catatbaris, keberatan/batas eksplisit.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L10: PAGE 2; L30: PAGE 3; L48: PAGE 4; L64: PAGE 5; L77: PAGE 6; L99: PAGE 7; L112: PAGE 8; L126: PAGE 9; L150: PAGE 10; L165: PAGE 11.

#strong[Cuplikan orientasi:] PAGE 1 Paper TAIDA · Problem akademik Kode yang lolos tanpa error, data yang diam-diam rusak Mengapa "tidak ada error" bukan bukti analisis data berbantuan AI sudah benar, dan kebiasaan kecil yang menutup celahnya. Ragawa Bhramastya Aquila S · 18225037 · Tim 0 …

== 18225045 --- Tristan Anthony Wijaya
<tristan-anthony-wijaya>
Skor kontribusi TAIDA CPMK 4: #strong[3.30/4; 82.50/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-8>
#link("https://github.com/tristanaw1/kipp-students/blob/6d4e5e756f0e1f7c8afa7a1114faef5ecf5c7b0e/portfolio/UAS/bukti/paper/paper-pesan-taida.qmd")[Sumber paper-pesan-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Perancangan pesan akademik, teori lalu kasus sintesis/atensi; bukti terbatas dinyatakan dan CTA kecil yang dapat diperiksa.

#strong[Lokasi pemeriksaan:] L26: \#\# Abstrak; L34: \#\# 1. Pendahuluan; L49: \#\# 2. Landasan Konseptual; L51: \#\#\# 2.1 TAIDA dalam konteks proyek; L55: \#\#\# 2.2 Akar teoretis; L63: \#\# 3. Metode Perancangan; L76: \#\# 4. Hasil Perancangan; L78: \#\#\# 4.1 Pemetaan masalah ke TAIDA; L88: \#\#\# 4.2 Contoh pesan TAIDA; L96: \#\#\# 4.3 Daftar periksa evaluasi pesan; L109: \#\# 5. Pembahasan; L117: \#\# 6. Keterbatasan; L127: \#\# 7. Kesimpulan dan Langkah Lanjut; L133: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] #link("../../index.qmd")[Indeks UAS] · #link("../../03-showcase.qmd")[Showcase] · #link("Paper_Pesan_TAIDA_Masalah_Akademik.docx")[Unduh versi Word (.docx)] #strong[Penulis:] Tristan Anthony Wijaya (18225045) #strong[Program Studi:] Sistem dan Teknologi Informasi, Institut Teknologi Bandung …

=== Slide: 3.00/4 = 75.00/100
<slide-3.004-75.00100-1>
#link("https://github.com/tristanaw1/kipp-students/blob/6d4e5e756f0e1f7c8afa7a1114faef5ecf5c7b0e/portfolio/UAS/bukti/slide/slide-pesan-taida.qmd")[Sumber slide-pesan-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [3],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [3],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Deck pesan menguraikan tiga problem dan teoriTAIDA sebelum kasus; pesan inti kurang ringkas untuk5menit.

#strong[Lokasi pemeriksaan:] L7: \#\# Pesan TAIDA untuk Masalah Akademik {.center}; L17: \#\# Gambaran Besar: Tiga Problem, Satu Strategi Pesan; L21: \#\#\# A. Problem Penting; L25: \#\#\# B. Problem Akademik; L29: \#\#\# C. Problem Kontribusi; L38: \#\# A. Problem yang Penting: AI Tanpa Verifikasi; L57: \#\# B. Problem Akademik: Sintesis, Atensi, Prokrastinasi; L71: \#\# C. Problem Kontribusi: Artefak Ada, Keterlibatan Belum; L83: \#\# Apa Itu TAIDA?; L97: \#\# Dari Masalah ke Pesan: Pemetaan #NormalTok("P-R02");\; L109: \#\# Contoh Pesan TAIDA (Luar Tim Pembuat); L117: \#\# Pesan Informatif vs Pesan TAIDA; L121: \#\#\# Sebelum (Informatif Saja); L128: \#\#\# Sesudah (Berbasis TAIDA); L137: \#\# Landasan Konseptual; L149: \#\# Daftar Periksa Evaluasi Pesan (6 Kriteria); L160: \#\# Arsitektur TAIDA, #NormalTok("P-R02 v0.3");, dan Peran AI; L169: \#\# Keterbatasan dan Langkah Lanjut; L173: \#\#\# Keterbatasan; L180: \#\#\# Langkah Lanjut; L189: \#\# Kesimpulan; L199: \#\# Referensi.

#strong[Cuplikan orientasi:] \#\# Pesan TAIDA untuk Masalah Akademik {.center} #strong[Dari masalah mahasiswa ke tindakan kecil yang jujur terhadap bukti] - #strong[Penyusun:] Tristan Anthony Wijaya (18225045) --- Sistem dan Teknologi Informasi ITB - #strong[Mata Kuliah:] II2100 Komunikasi Interpersonal dan …

#strong[Versi/artefak tidak diagregasikan:] slide varian 2: Deck laporan tim banyak strukturrepo/tema; manfaatPR02 dan batasdraft, aksi masih perlu fokus satu langkah pengguna.. Tidak diberi bonus jumlah dokumen.

== 18225073 --- Sabrina Aurelyn Sibarani
<sabrina-aurelyn-sibarani>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-10>
#link("https://github.com/sabsibb/kipp-students/blob/3fa57c5314f11116517160a688ccbce7bd56772c/portfolio/UAS/05-paper.qmd")[Sumber 05-paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Target2--3hipotesis, tiga keluhan nyata,5Whys/Ishikawa/Pareto; batas efektivitas; catat2minggu20catatan.

#strong[Lokasi pemeriksaan:] L8: \# Abstrak; L12: \# Target; L16: \# Attention; L22: \# Interest; L30: \# Desire; L38: \# Action; L42: \# Catatan penggunaan AI; L46: \# Daftar pustaka.

#strong[Cuplikan orientasi:] \# Abstrak Tiga mahasiswa STI tingkat 2 sama-sama bilang kewalahan. Setelah diwawancarai, sumber beratnya ternyata berbeda: tidak paham materi, tenggat yang berdekatan, dan tugas rumit yang dikerjakan sekaligus. Paper ini mengajak pembaca mencoba S-P01, tutoria …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-13>
#link("https://github.com/sabsibb/kipp-students/blob/3fa57c5314f11116517160a688ccbce7bd56772c/portfolio/UAS/06-slide.qmd")[Sumber 06-slide.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Lima slide dan metafora navigator menjaga peran; CTAwaktu/pencatatan danPR31.

#strong[Lokasi pemeriksaan:] L74: \#\# {\#t-target}; L97: \#\# {\#a-attention}; L120: \#\# {\#i-interest}; L153: \#\# {\#d-desire}; L172: \#\# {\#a-action}.

#strong[Cuplikan orientasi:] \#\# {\#t-target}
#block[
#block[
#block[
T / TARGET
]
#block[
"Tugasnya numpuk."Itu gejala, bukan diagnosisnya.
]
Setelah ini, satu keluhan akademik bisa di …

== 18225079 --- Grasella
<grasella>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-11>
#link("https://github.com/grasella07/kipp-students/blob/de2785d55c84a6a94b3a5e1bbe3052339f015b6f/portfolio/UAS/paper-taida-kontribusi.qmd")[Sumber paper-taida-kontribusi.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target asesor/LCberikut, empat risiko dan keputusan konkret, hasil serta revisi; aksi perlu menajamkan satu keluaran pembaca.

#strong[Lokasi pemeriksaan:] L13: \#\# Target {.unnumbered}; L19: \#\# Attention: masalah yang saya hadapi; L30: \#\# Interest: apa yang saya lakukan; L34: \#\#\# Perceive dan Understand: mulai dari pengguna; L42: \#\#\# Decide: tiga keputusan koordinasi; L50: \#\#\# Act: yang saya bangun; L58: \#\# Desire: hasil dan bukti; L74: \#\# Action: pelajaran untuk L/C berikutnya; L86: \#\# Keterbatasan; L92: \#\# Pernyataan penggunaan AI {.unnumbered}; L96: \#\# Tautan bukti {.unnumbered}.

#strong[Cuplikan orientasi:] \#\# Target {.unnumbered} Tulisan ini ditujukan untuk asesor UAS dan mahasiswa yang akan menjadi L/C (#emph[leader/coordinator]) di proyek kolaboratif berikutnya. Setelah membacanya, pembaca diharapkan tahu bagaimana tujuh artefak dari dua tim menjadi satu agen yang …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-14>
#link("https://github.com/grasella07/kipp-students/blob/de2785d55c84a6a94b3a5e1bbe3052339f015b6f/portfolio/UAS/slides-taida-kontribusi.qmd")[Sumber slides-taida-kontribusi.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Koordinasi dua tim, data dan kritik yangubah karya, batas bukti; aksi tiga pelajaran perlu prioritas.

#strong[Lokasi pemeriksaan:] L13: \#\# T -- Target {.smaller}; L26: \#\# A -- Attention: empat risiko di awal {.smaller}; L39: \#\# I -- Interest: mulai dari pengguna {.smaller}; L64: \#\# I -- Interest: tiga keputusan koordinasi {.smaller}; L78: \#\# D -- Desire: hasilnya {.smaller}; L89: \#\# D -- Desire: kritik yang mengubah karya {.smaller}; L103: \#\# A -- Action: pelajaran untuk L/C berikutnya {.smaller}; L113: \#\# Keterbatasan dan deklarasi AI {.smaller}.

#strong[Cuplikan orientasi:] \#\# T -- Target {.smaller} #strong[Tujuan:] setelah membaca slide ini, pembaca tahu bagaimana tujuh artefak dari dua tim menjadi satu agen yang teruji, apa peran saya di dalamnya, dan tiga pelajaran untuk L/C berikutnya. - Ringkasan visual dari paper \*Dari Dua Tim Me …

== 18225083 --- Rosianna Maria Aviv Silalahi
<rosianna-maria-aviv-silalahi>
Skor kontribusi TAIDA CPMK 4: #strong[4.00/4; 100.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 4.00/4 = 100.00/100
<paper-4.004-100.00100-12>
#link("https://github.com/rosianna-maria/kipp-students/blob/69e9240f0480b3b9777b8440d1bdc54ff9ec2677/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] Person/character/situation, Bayes22%, hasil S4takcapai jujur; hambatanwaktu/usaha/risiko dijawab aksi15menit.

#strong[Lokasi pemeriksaan:] L17: \# Target: siapa yang mengalami dan bisa bertindak; L25: \# Attention: masalah yang relevan bagi pembaca; L35: \# Interest: mekanisme solusi dan buktinya; L49: \# Desire: dari keadaan sekarang ke keadaan yang dituju; L70: \# Action: hambatan, kesepakatan, dan langkah; L90: \# Pemetaan TAIDA {.unnumbered}; L100: \# Referensi {.unnumbered}.

#strong[Cuplikan orientasi:] #strong[Abstrak.] Paper ini adalah pesan TAIDA (#emph[Target → Attention → Interest → Desire → Action]) tentang satu problem akademik: mahasiswa menerima jawaban chatbot tanpa mampu memeriksanya, sehingga merasa paham padahal belum. Target pesan adalah mahasiswa tingkat …

=== Slide: 4.00/4 = 100.00/100
<slide-4.004-100.00100-5>
#link("https://github.com/rosianna-maria/kipp-students/blob/69e9240f0480b3b9777b8440d1bdc54ff9ec2677/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [4],
)
#strong[Alasan dan prioritas perbaikan:] TAIDA fungsional, hasil vs targetterpisah danbatas4peserta; tiga langkah berhambatan/output.

#strong[Lokasi pemeriksaan:] L30: \#\# T --- Target: siapa yang mengalami dan bisa bertindak; L59: \#\# A --- Attention: berapa peluang Andi sakit?; L92: \#\# I --- Interest: AI sebagai penanya, bukan pemberi jawaban; L122: \#\# D --- Desire: dari keadaan sekarang ke yang dituju; L155: \#\# A --- Action: hambatan dan tiga langkah.

#strong[Cuplikan orientasi:] \#\# T --- Target: siapa yang mengalami dan bisa bertindak :::: {.columns} ::: {.column width="50%"} | | | |---|---| | #strong[Person] | Mahasiswa tingkat 1--2 yang belum belajar probstat | | #strong[Character] | Pembelajar mandiri yang memakai chatbot karena cepat | | \*\*Sit …

== 18225089 --- Ariya Nanda Harimawan
<ariya-nanda-harimawan>
Skor kontribusi TAIDA CPMK 4: #strong[3.40/4; 85.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.40/4 = 85.00/100
<paper-3.404-85.00100-4>
#link("https://github.com/SG22Ariya/kipp-students/blob/main/portfolio/UAS/paper-taida-reproducibilitas-colab.docx")[Sumber paper-taida-reproducibilitas-colab.docx] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] MemakaiTAIDA foresight Tracking--Analysing--Imaging--Deciding--Acting; fungsi pesan masalahCSV dan solusi jelas; paket belum diimplementasi, aksi ditujukan pemilik.

#strong[Lokasi pemeriksaan:] L1: PAGE 1.

#strong[Cuplikan orientasi:] PAGE 1 MEMBUAT ANALISIS AKADEMIK DAPAT DIULANG: PERANCANGAN PANDUAN NOTEBOOK DAN DATASET UNTUK GOOGLE COLAB Paper problem akademik dengan kerangka TAIDA Ariya Nanda Harimawan (18225089) - Tim 08 7 Desember 2026 Daftar Isi Abstrak 2 1. Pendahuluan 2 2. Metode 3 …

=== Slide: 3.40/4 = 85.00/100
<slide-3.404-85.00100-6>
#link("https://github.com/SG22Ariya/kipp-students/blob/main/portfolio/UAS/slide-deck-taida-reproducibilitas-colab-scrapbook.pptx")[Sumber slide-deck-taida-reproducibilitas-colab-scrapbook.pptx] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [3],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] 11slide foresight bukanTAIDAkelas; hookRunall dan bukti2penguji gagal jelas; rencana pemilik dengan indikator, belum quickstart audiens.

#strong[Lokasi pemeriksaan:] L1: PAGE 1; L15: PAGE 2; L29: PAGE 3; L44: PAGE 4; L56: PAGE 5; L71: PAGE 6; L90: PAGE 7; L108: PAGE 8; L128: PAGE 9; L143: PAGE 10; L161: PAGE 11.

#strong[Cuplikan orientasi:] PAGE 1 TAIDA / PROBLEM AKADEMIK Notebook Bisa Jalan di Laptop Penulis--- Bisakah Mahasiswa Lain Mengulanginya? Masalah reproduksibilitas analisis akademik di Google Colab · TAIDA Ariya Nanda Harimawan (18225089) · Tim 08 7 Desember 2026 CSV FILE + DATA + LANGKAH …

== 18225105 --- Athaillah Akmalu Ramadhan
<athaillah-akmalu-ramadhan>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225109 --- Banu Agil Triyanto
<banu-agil-triyanto>
Skor kontribusi TAIDA CPMK 4: #strong[3.60/4; 90.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.60/4 = 90.00/100
<paper-3.604-90.00100-9>
#link("https://github.com/justbanu/kipp-students/blob/91b98b2fd894e23b4f864e2e7a0b1a31808825c6/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Contohpeluang80% dan tutor,4/4vs0/4 dengan batas satu giliran; cara coba dan tindaklanjut tanpa waktu.

#strong[Lokasi pemeriksaan:] L15: \#\# Masalah yang dihadapi mahasiswa; L21: \#\# Kontribusi saya di Academic Commons; L29: \#\# Hasil uji dan batasnya; L35: \#\# Cara mencoba dan tindak lanjut.

#strong[Cuplikan orientasi:] \#\# Masalah yang dihadapi mahasiswa "Kalau tesnya positif, berarti peluang orang itu punya kondisi X 80%." Jawaban ini terdengar masuk akal ketika soal menyebut bahwa 80% orang dengan kondisi X mendapat hasil positif. Angka 80% menjelaskan peluang tes positif p …

=== Slide: 3.60/4 = 90.00/100
<slide-3.604-90.00100-9>
#link("https://github.com/justbanu/kipp-students/blob/91b98b2fd894e23b4f864e2e7a0b1a31808825c6/portfolio/UAS/slides.qmd")[Sumber slides.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [3],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Audiens diajak menentukanpenyebut,80/260 dan bukti4skenario; aksi v06 perlu waktu/hasil awal lebih terukur.

#strong[Lokasi pemeriksaan:] L18: \#\# Jika tesnya positif, apakah peluangnya 80%?; L33: \#\# Tutor meminta mahasiswa menentukan penyebut; L49: \#\# Penyebutnya semua hasil positif; L63: \#\# Kontribusi saya pada P-L01; L79: \#\# Tes skenario dan uji pengguna; L83: \#\#\# Tes skenario tutor; L89: \#\#\# Sesi belajar C-L01; L103: \#\# Peran II, CI, dan AI; L115: \#\# Coba satu soal dengan angka berbeda.

#strong[Cuplikan orientasi:] \#\# Jika tesnya positif, apakah peluangnya 80%? Dari #strong[1.000 orang], 100 memiliki kondisi X. | Kelompok | Peluang hasil tes positif | |---|---:| | Memiliki X | 80% | | Tidak memiliki X | 20% | #strong[Pertanyaan untuk audiens:] Jika seseorang mendapat hasil positif …

== 18225115 --- Muhammad Rafi Fadillah
<muhammad-rafi-fadillah>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-12>
#link("https://github.com/Muhrafifad/kipp-students/blob/e3b9a664733e56e1b448ef44e4045a03ca858c36/portfolio/UAS/paper.qmd")[Sumber paper.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Target notebook/verifikasi, hook4dari5imputasi, five stages dan batas; instal+rerun10menit bergantung kesiapan.

#strong[Lokasi pemeriksaan:] L14: \#\# Abstrak; L20: \#\# 1. Target dan Audience; L24: \#\# 2. Intent: Mengapa Verifikasi Perlu Dibiasakan; L30: \#\# 3. Design: Rancangan dan Pengujian S-C02; L36: \#\# 4. Action: Cara Mencoba dan Batasan; L44: \#\# Daftar Pustaka.

#strong[Cuplikan orientasi:] \#\# Abstrak Dalam satu dataset survei, empat dari lima mahasiswa yang tampak janggal ternyata hanya jejak dari cara data kosong diisi. Kesalahan seperti ini mudah luput karena banyak mahasiswa menganggap hasil analisis sudah benar begitu kodenya berjalan tanpa …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-15>
#link("https://github.com/Muhrafifad/kipp-students/blob/e3b9a664733e56e1b448ef44e4045a03ca858c36/portfolio/UAS/slide-taida.qmd")[Sumber slide-taida.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Hookresidu/imputasi danmekanismeassert jelas; aksi10menit termasukinstal perlu prasyarat eksplisit.

#strong[Lokasi pemeriksaan:] L24: \#\# S-C02 melatih mahasiswa memeriksa hasil analisis data sebelum memercayainya; L38: \#\# Notebook yang berjalan tanpa error tetap bisa menghasilkan kesimpulan yang salah; L61: \#\# Masalah ini nyata di dunia akademik: hasil analisis sering tidak bisa diulang dan korelasi dibaca sebagai sebab; L86: \#\# Kontribusi saya: notebook lima tahap yang setiap langkahnya bisa diperiksa dan diulang orang lain; L107: \#\# Sepuluh menit cukup untuk mencoba S-C02 dan membuktikan hasilnya sama di komputer Anda.

#strong[Cuplikan orientasi:] \#\# S-C02 melatih mahasiswa memeriksa hasil analisis data sebelum memercayainya Muhammad Rafi Fadillah (18225115) · Tim 08 · pemilik Skill S-C02 (04.02.02) Skill ini ditujukan untuk mahasiswa yang sudah bisa dasar Python dan #NormalTok("pandas");, lalu mengolah data survei …

== 18225119 --- Mouristio R. A. K. L. Praing
<mouristio-r.-a.-k.-l.-praing>
Skor kontribusi TAIDA CPMK 4: #strong[3.80/4; 95.00/100]. Tercapai pada aspek TAIDA. Kelengkapan: 2/2 jenis artefak.

=== Paper: 3.80/4 = 95.00/100
<paper-3.804-95.00100-13>
#link("https://github.com/csd-hub/kipp-students/blob/f426e11e65d449bf1f09c29d67645951e1f13868/portfolio/UAS/paper-k-p01.qmd")[Sumber paper-k-p01.qmd] --- mengikuti versi tautan CSV.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Targetproblemstatement5kriteria,3keluhan, uji3pengguna dengan kelemahan Soal2/3; aksi7langkah15--30menit perlu prioritas.

#strong[Lokasi pemeriksaan:] L8: \# Abstrak; L14: \# 1. Pendahuluan: kewalahan belum berarti masalahnya jelas {\#pendahuluan}; L20: \# 2. Konteks masalah: tiga responden, tiga cara menyebut masalah {\#konteks}; L28: \# 3. Artefak sebagai solusi: K-P01 {\#artefak}; L38: \# 4. Panduan mulai menggunakan artefak {\#aksi}; L42: \# 5. Penutup: manfaat dan batasnya; L46: \# Daftar pustaka; L56: \# Catatan atribusi AI; L60: \# Pemetaan TAIDA.

#strong[Cuplikan orientasi:] \# Abstrak Mahasiswa yang kewalahan dengan tugas sering langsung mencari solusi, misalnya jadwal baru atau bantuan AI, sebelum masalahnya jelas. Paper ini membahas artefak K-P01, materi yang melatih mahasiswa membedakan gejala, masalah, akar penyebab, dan kenda …

=== Slide: 3.80/4 = 95.00/100
<slide-3.804-95.00100-16>
#link("https://github.com/csd-hub/kipp-students/blob/main/portfolio/UAS/showcase-k-p01.qmd")[Sumber showcase-k-p01.qmd] --- ditemukan melalui repo, kolom CSV kosong.

#table(
  columns: 3,
  align: (auto,auto,right,),
  table.header([Tahap], [Fokus bukti], [Skor /4],),
  table.hline(),
  [Target], [audiens, kondisi dan perubahan yang dituju], [4],
  [Attention], [pembuka/masalah yang relevan], [4],
  [Interest], [hubungan masalah, mekanisme dan alasan menyimak], [4],
  [Desire], [manfaat realistis, bukti dan batas], [4],
  [Action], [langkah awal, kelayakan, hasil dan tindak lanjut], [3],
)
#strong[Alasan dan prioritas perbaikan:] Ditemukan showcase-k-p01.qmd; target5kriteria, uji3orang dengan kegagalan dicatat, aksi15--30menit perlu prioritas.

#strong[Lokasi pemeriksaan:] L129: \#\# 01 · Attention + Target; L167: \#\# 02 · Interest; L202: \#\# 03 · Desire --- Mekanisme; L237: \#\# 04 · Desire --- Bukti, Batasan, Etika; L271: \#\# 05 · Action.

#strong[Cuplikan orientasi:] \#\# 01 · Attention + Target
#block[
K-P01 · Problem framing dan identifikasi kebutuhan
]
#block[
Satu keluhan, tiga cara menyebut masalah
]
#block[
"Kewalahan" belum menjelaskan masalahnya. Cara kita merumuskannya m …

== 18225123 --- Leroy Keane Muhammad Del Oro A
<leroy-keane-muhammad-del-oro-a>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225121 --- Farrel Garuda Haryono
<farrel-garuda-haryono>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

== 18225111 --- Putu Nasya Adfarizka Winarta
<putu-nasya-adfarizka-winarta>
Skor kontribusi TAIDA CPMK 4: #strong[BT/4; BT/100]. BT. Kelengkapan: 0/2 jenis artefak.

Paper/slide belum dapat dinilai dari tautan yang tersedia dan pemeriksaan terbatas #NormalTok("portfolio/UAS"); serta #NormalTok("bukti");. Tidak diberi nol. Repo yang tidak dapat dibuka tidak membuktikan bahwa mahasiswa tidak mengumpulkan tugas.

]
]
]



