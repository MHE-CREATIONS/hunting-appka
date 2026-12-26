import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lovecka_appka/features/mapa/mapove_zdroje.dart';
import 'package:lovecka_appka/features/mapa/styl_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Testovací prostředí Flutteru síť blokuje, tady jde o spojení v rámci počítače.
  setUp(() => HttpOverrides.global = null);

  test('každý podklad jde stáhnout: styl má adresu http a dá se přečíst', () async {
    final server = await StylServer.spust();
    addTearDown(server.zavri);
    for (final podklad in Podklad.values) {
      for (final styl in podklad.stylyOffline) {
        if (styl.startsWith('https://')) continue;
        final odpoved = await http.get(Uri.parse(server.adresa(styl)));
        expect(odpoved.statusCode, 200, reason: styl);
        final obsah = jsonDecode(utf8.decode(odpoved.bodyBytes)) as Map;
        // Zdroje samotné musí být na internetu, jinak by se nestáhly.
        expect(jsonEncode(obsah['sources']), allOf(contains('https://'), isNot(contains('asset://'))));
      }
    }
  });

  test('nic jiného než styly map server nevydá', () async {
    final server = await StylServer.spust();
    addTearDown(server.zavri);
    for (final cesta in ['assets/brand/symbol.png', 'assets/mapy/../brand/symbol.png', 'assets/mapy/neni.json']) {
      expect((await http.get(Uri.parse(server.adresa(cesta)))).statusCode, 404, reason: cesta);
    }
  });
}
