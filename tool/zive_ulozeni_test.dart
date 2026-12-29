// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lovecka_appka/data/nli/nli_klient.dart';

/// Vypíše každý dotaz a začátek odpovědi, když služba nepošle data.
class _VypisujiciKlient extends http.BaseClient {
  final _vnitrni = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest dotaz) async {
    final hodiny = Stopwatch()..start();
    final o = await http.Response.fromStream(await _vnitrni.send(dotaz));
    final text = o.body;
    final data = text.contains('<svg') || text.contains('"features"') || text.contains('"Navrh"');
    print('${o.statusCode} ${o.bodyBytes.length} B ${hodiny.elapsedMilliseconds} ms ${dotaz.url}');
    if (!data) print('   ${text.replaceAll(RegExp(r'\s+'), ' ').substring(0, text.length.clamp(0, 600) ~/ 2)}');
    return http.StreamedResponse(Stream.value(o.bodyBytes), o.statusCode, headers: o.headers, request: dotaz);
  }
}

/// Stáhne skutečnou honitbu ze serverů NLI stejným kódem jako aplikace.
/// Není mezi běžnými testy, protože závisí na cizí službě. Spouští ho workflow
/// „Kontrola mapových zdrojů“.
void main() {
  // Testovací prostředí Flutteru síť blokuje, tady ji potřebujeme.
  setUpAll(() => HttpOverrides.global = null);

  final nli = NliKlient(klient: _VypisujiciKlient());

  for (final kod in ['CZ5101110111', 'CZ2115206054', 'CZ5105106502']) {
    test('uložení honitby $kod', () async {
      final d = await nli.stahniHonitbu(kod);
      print('${d.nazev}: ${d.tvar.plochaHa.round()} z ${d.vymeraHa} ha, z mapy: ${d.zMapy}');
      // Evidovaná výměra se od zakreslené plochy liší i u správné honitby (Bílý
      // Kostel: 1 690 a 1 878 ha), jde jen o hrubou pojistku. Správnost tvaru
      // hlídá shoda s obdélníkem z vyhledávání na 30 m.
      expect(d.tvar.plochaHa, closeTo(d.vymeraHa!, d.vymeraHa! * 0.2));

      // Obrys z mapy musí fungovat, i když zrovna přesná služba odpovídá.
      final navrh = (await nli.hledej(kod)).firstWhere((n) => n.kod == kod);
      final zMapy = (await nli.tvarZMapy(kod, navrh.obdelnik!))!;
      print('  obrys z mapy: ${zMapy.tvar.plochaHa.round()} z ${zMapy.vymeraHa} ha, ${zMapy.tvar.obalka}');
      expect(zMapy.tvar.plochaHa, closeTo(d.tvar.plochaHa, d.tvar.plochaHa * 0.02));

      // Klepnutí dovnitř honitby najde právě ji, ne sousední.
      final o = zMapy.tvar.obalka;
      var uvnitr = 0;
      for (final podil in [0.35, 0.5, 0.65]) {
        final bod = (lat: o.jih + (o.sever - o.jih) * podil, lon: (o.zapad + o.vychod) / 2);
        if (!zMapy.tvar.obsahuje(bod)) continue;
        uvnitr++;
        expect((await nli.honitbaVBode(bod))?.kod, kod);
      }
      expect(uvnitr, isPositive);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
