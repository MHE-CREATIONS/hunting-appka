import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/formaty.dart';
import '../../data/mesicni_hlaseni.dart';

const _pismo = 8.0;
const _vyskaRadku = 21.0;

/// Názvy sloupců mají dva řádky textu.
const _vyskaSloupcu = 28.0;

/// PDF s údaji a členěním formuláře Mysl 8: strana 1 spárkatá zvěř, strana 2
/// drobná zvěř.
Future<Uint8List> vytvorPdfHlaseni(MesicniHlaseni h, {required String urad, required String drzitel}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
  final tucne = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: font, bold: tucne),
  );
  final b = h.honitba;

  // Tabulka se skládá z řádků buněk, protože pw.Table neumí sloučené záhlaví.
  pw.Widget bunka(String text, {int flex = 2, bool nadpis = false, bool vlevo = false, double vyska = _vyskaRadku}) =>
      pw.Expanded(
        flex: flex,
        child: pw.Container(
          height: vyska,
          alignment: vlevo ? pw.Alignment.centerLeft : pw.Alignment.center,
          padding: const pw.EdgeInsets.symmetric(horizontal: 2),
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.4), color: nadpis ? PdfColors.grey200 : null),
          child: pw.Text(
            text,
            textAlign: vlevo ? pw.TextAlign.left : pw.TextAlign.center,
            style: pw.TextStyle(fontSize: _pismo, fontWeight: nadpis ? pw.FontWeight.bold : null),
          ),
        ),
      );
  pw.Widget hlava(String text, int flex, {double vyska = _vyskaRadku}) =>
      bunka(text, flex: flex, nadpis: true, vyska: vyska);
  const mesicNadpis = 've vykazovaném měsíci (ks)';
  const kumulativneNadpis = 'kumulativně od počátku doby lovu (ks)';

  List<pw.Widget> pocty(PoctyHlaseni p) => [
    for (final n in [...p.samciTridy, p.samci, p.samice, p.mladata]) bunka('$n'),
    bunka('${p.celkem}', nadpis: true),
  ];

  /// Drobná zvěř: samec, samice a celkem, vždy divoká populace a voliérový
  /// chov. Původ aplikace nesleduje, kusy píše k divoké populaci.
  List<pw.Widget> drobne(PoctyHlaseni p, {required bool clenit}) => [
    for (final n in [p.samci, p.samice]) ...[bunka(clenit ? '$n' : 'x'), bunka(clenit ? '' : 'x')],
    bunka('${p.celkem}', nadpis: true),
    bunka(''),
  ];

  pw.Widget pole(String popis, String? hodnota) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      children: [
        pw.SizedBox(width: 215, child: pw.Text(popis, style: const pw.TextStyle(fontSize: 9))),
        pw.Expanded(
          child: pw.Container(
            decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 0.4))),
            child: pw.Text(hodnota ?? '', style: const pw.TextStyle(fontSize: 10)),
          ),
        ),
      ],
    ),
  );

  pw.Widget podpis() => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 34),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        for (final t in [
          'V .............................. dne ....................',
          'razítko a podpis uživatele honitby',
        ])
          pw.Text(t, style: const pw.TextStyle(fontSize: 9)),
      ],
    ),
  );

  pw.Widget poznamka(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 6),
    child: pw.Text(t, style: const pw.TextStyle(fontSize: _pismo)),
  );

  pw.Page strana(int cislo, List<pw.Widget> obsah) => pw.Page(
    pageFormat: PdfPageFormat.a4.landscape,
    margin: const pw.EdgeInsets.all(28),
    build: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Mysl 8 / str. $cislo', style: const pw.TextStyle(fontSize: 9)),
        ),
        ...obsah,
        podpis(),
      ],
    ),
  );

  final adresa = [b.uzivatelAdresa, b.uzivatelPsc].whereType<String>().join(', ');
  doc
    ..addPage(
      strana(1, [
        pole('Obecní úřad obce s rozšířenou působností', urad),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 6),
          child: pw.Text(
            'Měsíční hlášení o plnění plánu na měsíc ${nazvyMesicu[h.mesic - 1]} roku ${h.rok}',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Text('podle § 36 odst. 2 a 4 zákona č. 449/2001 Sb., o myslivosti', style: const pw.TextStyle(fontSize: 8)),
        pole('Název honitby', b.nazev),
        pole('Evidenční číslo honitby', b.kod),
        pole('Držitel honitby', drzitel),
        pole('Uživatel honitby', [b.uzivatelNazev, if (adresa.isNotEmpty) adresa].whereType<String>().join(', ')),
        pw.SizedBox(height: 8),
        pw.Row(children: [hlava('', 7), hlava(mesicNadpis, 14), hlava(kumulativneNadpis, 14)]),
        pw.Row(
          children: [
            hlava('druh zvěře', 7, vyska: _vyskaSloupcu),
            for (var i = 0; i < 2; i++) ...[
              for (final s in ['samci I. tř.', 'samci II. tř.', 'samci III. tř.', 'samci celkem'])
                hlava(s, 2, vyska: _vyskaSloupcu),
              for (final s in ['samice', 'mláďata', 'celkem']) hlava(s, 2, vyska: _vyskaSloupcu),
            ],
          ],
        ),
        for (final r in h.sparkata)
          pw.Row(children: [bunka(r.radek.nazev, flex: 7, vlevo: true), ...pocty(r.mesic), ...pocty(r.kumulativne)]),
        if (h.nezarazeno.isNotEmpty)
          poznamka('Kusy bez určeného pohlaví nebo věkové třídy (${h.nezarazeno.length}) jsou jen ve sloupci celkem.'),
        if (h.zMinulehoPlanu > 0)
          poznamka(
            'Selata, lončáci a krocani divocí ulovení do 24. 4. patří do plánu předchozího období (§ 2 vyhlášky '
            'č. 553/2004 Sb.), proto nejsou v kumulativních počtech: ${h.zMinulehoPlanu} ks.',
          ),
      ]),
    )
    ..addPage(
      strana(2, [
        pole('Honitba', [b.nazev, ?b.kod].join(', ')),
        pole('Měsíc a rok', '${nazvyMesicu[h.mesic - 1]} ${h.rok}'),
        pw.SizedBox(height: 8),
        pw.Row(children: [hlava('', 7), hlava(mesicNadpis, 12), hlava(kumulativneNadpis, 12)]),
        pw.Row(
          children: [
            hlava('', 7),
            for (var i = 0; i < 2; i++)
              for (final s in ['samec', 'samice', 'celkem']) hlava(s, 4),
          ],
        ),
        pw.Row(
          children: [
            hlava('druh zvěře', 7, vyska: _vyskaSloupcu),
            for (var i = 0; i < 6; i++) ...[
              hlava('divoká populace', 2, vyska: _vyskaSloupcu),
              hlava('voliérový chov', 2, vyska: _vyskaSloupcu),
            ],
          ],
        ),
        for (final r in h.drobna)
          pw.Row(
            children: [
              bunka(r.radek.nazev, flex: 7, vlevo: true),
              ...drobne(r.mesic, clenit: druhySPuvodem.contains(r.radek.druh)),
              ...drobne(r.kumulativne, clenit: druhySPuvodem.contains(r.radek.druh)),
            ],
          ),
      ]),
    );
  return doc.save();
}

/// Název souboru, ze kterého je poznat honitba i měsíc.
String nazevSouboruHlaseni(MesicniHlaseni h) =>
    'mysl8_${h.honitba.kod ?? h.honitba.id}_${h.rok}-${h.mesic.toString().padLeft(2, '0')}.pdf';

/// 5. 1. 2027
String textTerminu(MesicniHlaseni h) => formatDatum(h.termin);
