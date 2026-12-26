// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lovecka_appka/core/geo.dart';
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

  const kod = 'CZ5101110111'; // Dubá-Deštná, 1 400 ha
  final nli = NliKlient(klient: _VypisujiciKlient());

  /// Bod uvnitř honitby: projde okolí Dubé, dokud NLI nevrátí hledaný kód.
  Future<Souradnice> bodUvnitr() async {
    for (var lat = 50.51; lat < 50.57; lat += 0.01) {
      for (var lon = 14.50; lon < 14.60; lon += 0.015) {
        final bod = (lat: lat, lon: lon);
        if ((await nli.honitbyVBode(bod)).firstOrNull?.kod == kod) return bod;
      }
    }
    fail('Honitba $kod není v prohledaném okolí.');
  }

  test('uložení honitby klepnutím do mapy', () async {
    final bod = await bodUvnitr();
    final d = await nli.stahniHonitbu(kod, vymeraHa: 1400, bod: bod);
    print('bod $bod: ${d.nazev}, plocha tvaru ${d.tvar.plochaHa.round()} ha, z mapy: ${d.zMapy}');
    expect(d.nazev, 'Dubá-Deštná');
    expect(d.tvar.plochaHa, closeTo(1400, 140));

    // Záložní cesta musí fungovat, i když zrovna přesná služba odpovídá.
    final zMapy = await nli.tvarHonitby(bod, kod: kod, vymeraHa: 1400);
    print('obrys z mapy: ${zMapy?.plochaHa.round()} ha');
    expect(zMapy!.plochaHa, closeTo(1400, 140));
  }, timeout: const Timeout(Duration(minutes: 5)));

  // Uložení z vyhledávání, kde místo v mapě předem neznáme.
  for (final k in ['CZ5101110111', 'CZ2115206054', 'CZ5105106502']) {
    test('uložení honitby $k z vyhledávání', () async {
      final d = await nli.stahniHonitbu(k);
      print('${d.nazev}: ${d.tvar.plochaHa.round()} z ${d.vymeraHa} ha, z mapy: ${d.zMapy}');
      expect(d.neuplna, isFalse);

      final navrh = (await nli.hledej(k)).firstWhere((n) => n.kod == k);
      final zMapy = await nli.tvarVObdelniku(k, navrh.obdelnik!);
      print(
        '${d.nazev} z mapy: ${zMapy?.tvar.plochaHa.round()} z ${zMapy?.vymeraHa} ha, '
        'částí: ${zMapy?.tvar.prstence.length}, obdélník ${navrh.obdelnik}, tvar ${zMapy?.tvar.obalka}',
      );
      expect(zMapy!.tvar.plochaHa, closeTo(zMapy.vymeraHa!, zMapy.vymeraHa! * 0.1));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
