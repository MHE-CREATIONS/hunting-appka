/// Živá zkouška místního větru kódem aplikace: stáhne předpověď i výškopis
/// a spočítá vítr v Dobřeni. Běží ve workflow „Kontrola mapových zdrojů“,
/// ne při běžných testech, protože potřebuje internet.
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/vitr/oblast.dart';
import 'package:lovecka_appka/data/vitr/predpoved_vetru.dart';
import 'package:lovecka_appka/data/vitr/proudeni.dart';
import 'package:lovecka_appka/data/vitr/vyskopis.dart';

void main() {
  test('místní vítr v Dobřeni', () async {
    // Testy ve Flutteru internet běžně blokují.
    HttpOverrides.global = null;
    const misto = (lat: 50.497, lon: 14.54);
    final oblast = OblastVetru.pro(Vyrez.kolem(misto, km: 2))!;

    final vyskopis = (await VyskopisKlient().stahni(oblast))!;
    expect(vyskopis.teren.every((h) => h > 150 && h < 700), isTrue);

    final telo = await PredpovedVetruKlient().stahni(oblast);
    final hodiny = PredpovedVetru.zOpenMeteo(telo, DateTime.now()).od(DateTime.now());
    expect(hodiny.length, greaterThan(24));

    final teren = pripravTeren((vyska: vyskopis.teren, porost: vyskopis.porost, bunkaM: oblast.bunkaM));
    final g = oblast.mrizka(misto);
    for (final h in hodiny.take(12)) {
      final v = spoctiVitr(oblast, teren, h).vMrizce(g.x, g.y)!;
      // ignore: avoid_print
      print(
        '${h.cas}: předpověď ${h.rychlost[4]} m/s od ${h.smer[4]}°, oblačnost ${(h.oblacnost * 100).round()} %, '
        'místně ${math.sqrt(v.x * v.x + v.y * v.y).toStringAsFixed(1)} m/s od ${odkud(v.x, v.y).round()}°',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
