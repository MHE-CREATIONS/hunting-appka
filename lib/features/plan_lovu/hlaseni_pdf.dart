import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/formaty.dart';
import '../../data/mesicni_hlaseni.dart';

const _pismo = 8.0;
const _vyskaRadku = 21.0;
const _vyskaZahlavi = 24.0;

/// PDF rozvržené jako formulář Mysl 8 ministerstva zemědělství: A4 na výšku,
/// strana 1 hlavička a spárkatá zvěř, strana 2 drobná zvěř a podpis.
Future<Uint8List> vytvorPdfHlaseni(MesicniHlaseni h, {required String urad, required String drzitel}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
  final tucne = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: font, bold: tucne),
  );
  final b = h.honitba;
  const popisek = pw.TextStyle(fontSize: 9);

  /// Buňka tabulky. Šířky sloupců jsou v dílech, aby seděly i přes sloučené
  /// záhlaví, které pw.Table neumí.
  pw.Widget bunka(String text, {int flex = 5, bool zahlavi = false, bool vlevo = false, double vyska = _vyskaRadku}) =>
      pw.Expanded(
        flex: flex,
        child: pw.Container(
          height: vyska,
          alignment: vlevo ? pw.Alignment.centerLeft : pw.Alignment.center,
          padding: const pw.EdgeInsets.symmetric(horizontal: 2),
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.4), color: zahlavi ? PdfColors.grey200 : null),
          child: pw.Text(text, style: const pw.TextStyle(fontSize: _pismo)),
        ),
      );
  pw.Widget hlava(String text, {int flex = 5, int radku = 1}) =>
      bunka(text, flex: flex, zahlavi: true, vlevo: true, vyska: _vyskaZahlavi * radku);
  pw.Widget sloupec(int flex, List<pw.Widget> radky) => pw.Expanded(
    flex: flex,
    child: pw.Column(
      children: [
        for (final r in radky) pw.Row(children: [r]),
      ],
    ),
  );
  pw.Widget radek(List<pw.Widget> bunky) => pw.Row(children: bunky);
  String cislo(int? n) => n == null ? '' : '$n';

  pw.Widget ramecek(String popis, String text, {double vyska = 34}) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(height: 8),
      pw.Text(popis, style: popisek),
      pw.SizedBox(height: 3),
      pw.Container(
        width: double.infinity,
        height: vyska,
        padding: const pw.EdgeInsets.all(4),
        alignment: pw.Alignment.centerLeft,
        decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.6)),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 10)),
      ),
    ],
  );

  pw.Widget poznamka(String t) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 5),
    child: pw.Text(t, style: const pw.TextStyle(fontSize: 7.5)),
  );

  pw.Page strana(int cisloStrany, List<pw.Widget> obsah) => pw.Page(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 22),
    build: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        ...obsah,
        pw.Spacer(),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Mysl 8 / str. $cisloStrany', style: popisek),
        ),
      ],
    ),
  );

  const adresaPopis = '(jméno, popř. jména, obchodní firma nebo název / adresa trvalého pobytu / sídlo)';
  final uzivatel = [b.uzivatelNazev, b.uzivatelAdresa, b.uzivatelPsc].whereType<String>().join(', ');
  final prazdneSparkate = radkySparkate.length + volneRadkySparkate - h.sparkata.length;
  final prazdneDrobne = radkyDrobne.length + volneRadkyDrobne - h.drobna.length;

  doc
    ..addPage(
      strana(1, [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(flex: 3, child: ramecek('Obecní úřad obce s rozšířenou působností', urad, vyska: 60)),
            pw.SizedBox(width: 60),
            pw.Expanded(
              flex: 2,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Mysl 8', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ramecek('Evidenční číslo honitby', b.kod ?? '', vyska: 22),
                  ramecek('Počet příloh', '', vyska: 18),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text(
                'MĚSIČNÍ HLÁŠENÍ O PLNĚNÍ PLÁNU\n'
                'NA MĚSÍC ${nazvyMesicu[h.mesic - 1].toUpperCase()} ROKU ${h.rok}',
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                '(§ 36 odst. 2 a 4 zákona č. 449/2001 Sb., o myslivosti, ve znění pozdějších předpisů)',
                style: popisek,
              ),
            ],
          ),
        ),
        ramecek('Honitba (název)', b.nazev, vyska: 28),
        ramecek('Držitel honitby $adresaPopis', drzitel),
        ramecek('Uživatel honitby $adresaPopis', uzivatel),
        pw.SizedBox(height: 12),
        radek([
          hlava('druh zvěře', flex: 11, radku: 3),
          sloupec(35, [
            hlava('ve vykazovaném měsíci (v ks)', flex: 35),
            pw.Expanded(
              child: radek([
                sloupec(20, [
                  hlava('samci', flex: 20),
                  pw.Expanded(
                    child: radek([
                      hlava('I. věk. třída'),
                      hlava('II. věk. třída'),
                      hlava('III. věk. třída'),
                      hlava('celkem'),
                    ]),
                  ),
                ]),
                hlava('samice', radku: 2),
                hlava('mláďata', radku: 2),
                hlava('celkem', radku: 2),
              ]),
            ),
          ]),
          sloupec(20, [
            hlava('kumulativně od počátku doby lovu (v ks)', radku: 2),
            pw.Expanded(child: radek([hlava('samci celkem'), hlava('samice'), hlava('mláďata'), hlava('celkem')])),
          ]),
        ]),
        for (final r in h.sparkata)
          radek([
            bunka(r.nazev, flex: 11, vlevo: true),
            for (var t = 0; t < 3; t++) bunka(cislo(r.mesic?.samciTridy[t])),
            for (final p in [r.mesic, r.kumulativne])
              for (final n in [p?.samci, p?.samice, p?.mladata, p?.celkem]) bunka(cislo(n)),
          ]),
        for (var i = 0; i < prazdneSparkate; i++) radek([bunka('', flex: 11), for (var s = 0; s < 11; s++) bunka('')]),
        if (h.nezarazeno.isNotEmpty)
          poznamka(
            'Kusy bez určeného pohlaví nebo věkové třídy (${h.nezarazeno.length}) nejsou ve všech sloupcích, jen v součtech.',
          ),
        if (h.zMinulehoPlanu > 0)
          poznamka(
            'Selata, lončáci a krocani divocí ulovení do 24. 4. patří do plánu předchozího období (§ 2 vyhlášky '
            'č. 553/2004 Sb.), proto nejsou v kumulativních počtech: ${h.zMinulehoPlanu} ks.',
          ),
      ]),
    )
    ..addPage(
      strana(2, [
        radek([
          hlava('druh zvěře', flex: 9, radku: 3),
          for (final nadpis in ['ve vykazovaném měsíci (v ks)', 'kumulativně od počátku doby lovu (v ks)'])
            sloupec(25, [
              hlava(nadpis, flex: 25),
              pw.Expanded(
                child: radek([
                  for (final pohlavi in ['samec', 'samice'])
                    sloupec(10, [
                      hlava(pohlavi, flex: 10),
                      pw.Expanded(child: radek([hlava('z divoké populace'), hlava('z voliér. chovu')])),
                    ]),
                  hlava('celkem', radku: 2),
                ]),
              ),
            ]),
        ]),
        for (final r in h.drobna)
          radek([
            bunka(r.nazev, flex: 9, vlevo: true),
            for (final p in [r.mesic, r.kumulativne]) ...[
              // Původ aplikace nesleduje, kusy píše k divoké populaci.
              for (final n in [p?.samci, p?.samice]) ...[
                bunka(druhySPuvodem.contains(r.druh) ? cislo(n) : 'x'),
                bunka(druhySPuvodem.contains(r.druh) ? '' : 'x'),
              ],
              bunka(cislo(p?.celkem)),
            ],
          ]),
        for (var i = 0; i < prazdneDrobne; i++) radek([bunka('', flex: 9), for (var s = 0; s < 10; s++) bunka('')]),
        pw.SizedBox(height: 44),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('V ........................................ dne: ....................', style: popisek),
            pw.Text('Razítko a podpis uživatele honitby', style: popisek),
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
