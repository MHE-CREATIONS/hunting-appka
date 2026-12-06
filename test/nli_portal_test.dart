import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';
import 'package:lovecka_appka/data/nli/nli_mezipamet.dart';

/// Zkrácená skutečná odpověď vyhledávání NLI (ServiceMap SuggestHoni, 6. 12. 2026).
const _navrhy = '''{"Chyba":null,"DobaZpracovani":0,"Dokonceno":true,"Navrh":[
{"category":"forestry_mysl","userData":{"bbox":{"EpsgCode":5514,"Xmax":-613223.4,"Xmin":-617917.5,"Ymax":-1165600.9,"Ymin":-1170346.3},"latitude":0,"longitude":0,"source":"uhul_ds","suggestFirstRow":"CZ6208110007","suggestSecondRow":"Ivančice"}},
{"category":"forestry_mysl","userData":{"suggestFirstRow":"CZ6208110001","suggestSecondRow":"Ivančice-Letkovice"}}]}''';

/// Zkrácená skutečná odpověď WFS NLI (gmgml:mysl_honi, GeoJSON v EPSG:3857, 6. 12. 2026).
const _wfs = '''{"type": "FeatureCollection", "crs": "EPSG:3857", "features": [ {"type": "Feature", "id": "mysl_honi.CZ6208110007",
"properties" : {"DRUH_MAJITELE": "Honební spolecenstva", "DRZITELHONITBY": "HS Ivancice", "HONITBA": "CZ6208110007",
"NAZEVHONITBY": "Ivancice", "UZIVATELHONITBY": "Myslivecký spolek Ivancice,  1233, Ivancice, 66491 Ivancice",
"UZIVATEL_IC": "48480801", "VYMERA_SA": 1104},
"geometry": { "type": "Polygon", "coordinates": [[[1825783.85, 6290737.26], [1826783.85, 6290737.26], [1826783.85, 6291737.26], [1825783.85, 6291737.26], [1825783.85, 6290737.26]]]}}]}''';

void main() {
  test('vyhledávání NLI: kód a název s diakritikou', () {
    final n = NliHonitby.parsujNavrhy(_navrhy);
    expect(n, hasLength(2));
    expect(n.first.kod, 'CZ6208110007');
    expect(n.first.nazev, 'Ivančice');
  });

  test('WFS NLI: tvar z Web Mercatoru do WGS 84 a údaje uživatele', () {
    final d = NliHonitby.parsujDetail(_wfs)!;
    expect(d.kod, 'CZ6208110007');
    expect(d.vymeraHa, 1104);
    expect(d.drzitel, 'HS Ivancice');
    final prsten = d.tvar.prstence.single;
    expect(prsten, hasLength(4)); // opakovaný poslední bod se vynechá
    expect(prsten.first.lon, closeTo(16.4016, 1e-3));
    expect(prsten.first.lat, closeTo(49.0935, 1e-3)); // Ivančice leží na 49,10° s. š.
    expect(d.tvar.obsahuje((lat: 49.097, lon: 16.406)), isTrue);
    expect(d.uzivatel!.nazev, 'Myslivecký spolek Ivancice');
    expect(d.uzivatel!.adresa, '1233, Ivancice');
    expect(d.uzivatel!.psc, '664 91');
    expect(d.uzivatel!.ic, '48480801');
  });

  test('WFS bez honitby vrátí null', () {
    expect(NliHonitby.parsujDetail('{"type":"FeatureCollection","features":[]}'), isNull);
  });

  test('mezipaměť obrysů pro offline oblasti', () async {
    final adresar = await Directory.systemTemp.createTemp('nli');
    addTearDown(() => adresar.delete(recursive: true));
    final m = NliMezipamet(adresar: () async => adresar);
    const oblast = Vyrez(jih: 49.0, zapad: 16.0, sever: 49.2, vychod: 16.4);
    final ctverec = Polygon([
      [(lat: 49.1, lon: 16.1), (lat: 49.1, lon: 16.2), (lat: 49.15, lon: 16.2), (lat: 49.15, lon: 16.1)],
    ]);
    await m.uloz('Doma|turisticka', oblast, [ctverec]);

    final znovu = NliMezipamet(adresar: () async => adresar);
    expect(await znovu.obrysy(const Vyrez(jih: 49.12, zapad: 16.15, sever: 49.13, vychod: 16.16)), hasLength(1));
    expect(await znovu.obrysy(const Vyrez(jih: 50, zapad: 14, sever: 50.1, vychod: 14.1)), isEmpty);
    await znovu.smaz('Doma|turisticka');
    expect(await NliMezipamet(adresar: () async => adresar).obrysy(oblast), isEmpty);
  });
}
