import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/features/mapa/mapove_zdroje.dart';
import 'package:lovecka_appka/theme/motivy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final motiv in [Motiv.denni, Motiv.tmavy, Motiv.nocni]) {
    test('turistická mapa má v aplikaci všechno, co potřebuje bez signálu (${motiv.name})', () async {
      final text = await MapoveZdroje.nactiVlastniStyl(rootBundle, Podklad.turisticka.styl(motiv));
      expect(text, isNot(contains('{aktiva}')));

      final styl = jsonDecode(text) as Map<String, dynamic>;
      final predpona = MapoveZdroje.assetUrl('assets/');
      Future<void> jeVBalicku(String url) async {
        expect(url, startsWith(predpona));
        await rootBundle.load('assets/${url.substring(predpona.length)}');
      }

      // Data, stín a ikony
      for (final zdroj in (styl['sources'] as Map).values.cast<Map>()) {
        final url = '${zdroj['data'] ?? zdroj['url']}';
        if (!url.startsWith('https://')) await jeVBalicku(url);
      }
      for (final pripona in ['.json', '.png', '@2x.json', '@2x.png']) {
        await jeVBalicku('${styl['sprite']}$pripona');
      }

      // Písma mapy i popisků, které přes ni kreslí aplikace
      final pisma = {
        Podklad.turisticka.pismo,
        for (final v in (styl['layers'] as List).cast<Map>()) ...?((v['layout'] as Map?)?['text-font'] as List?),
      };
      for (final pismo in pisma) {
        for (final rozsah in ['0-255', '256-511']) {
          await jeVBalicku('${styl['glyphs']}'.replaceAll('{fontstack}', '$pismo').replaceAll('{range}', rozsah));
        }
      }
    });
  }

  test('přibalené území zahrnuje obě honitby', () {
    final uzemi = jsonDecode(File('assets/mapy/turisticka/uzemi.json').readAsStringSync()) as List;
    final kody = [
      for (final u in uzemi.cast<Map>())
        for (final h in (u['honitby'] as List).cast<Map>()) h['kod'],
    ];
    expect(kody, containsAll(['CZ2114206027', 'CZ5101209115']));
  });
}
