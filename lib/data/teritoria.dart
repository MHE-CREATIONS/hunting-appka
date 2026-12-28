/// Teritoria spárkaté zvěře: druhy, barvy na mapě a tvar.
///
/// Teritoria zakresluje uživatel. Veřejná data o výskytu zvěře v podrobnosti
/// honitby jsme nenašli (ověřeno 27. 12. 2026: služba NLI má jen hranice
/// honiteb, statistiky jsou za okresy a obce s rozšířenou působností).
library;

import 'dart:ui' show Color;

import '../core/geo.dart';
import 'databaze.dart';
import 'doby_lovu.dart';

/// Druhy spárkaté zvěře ve stejném pořadí jako v dobách lovu.
final druhySparkate = <String>{
  for (final d in dobyLovu)
    if (d.skupina == SkupinaZvere.sparkata) d.druh,
}.toList();

/// Barvy jdou proti zelené a hnědé: na nich by se teritorium v lese ztratilo.
const _barvy = <String, Color>{
  'Jelen evropský': Color(0xFFD32F2F), // červená
  'Daněk skvrnitý': Color(0xFFFDD835), // žlutá
  'Sika japonský a Dybowského': Color(0xFF8E24AA), // fialová
  'Muflon': Color(0xFF1E88E5), // modrá
  'Srnec obecný': Color(0xFFFB8C00), // oranžová
  'Jelenec běloocasý': Color(0xFF00BCD4), // tyrkysová
  'Kamzík horský': Color(0xFFF5F5F5), // bílá
  'Koza bezoárová': Color(0xFF90A4AE), // šedomodrá
  'Prase divoké': Color(0xFFEC407A), // růžová
};

Color barvaDruhu(String druh) => _barvy[druh] ?? const Color(0xFF9E9E9E);

/// Krátký název na mapu a filtry: „Srnec“ místo „Srnec obecný“.
String kratkyDruh(String druh) => druh == 'Koza bezoárová' ? druh : druh.split(' ').first;

final _tvary = Expando<Polygon>();

extension TvarTeritoria on Teritorium {
  /// Z textu se tvar rozebere jen jednou a drží se, dokud žije záznam.
  Polygon get tvar => _tvary[this] ??= Polygon.zGeojson(polygonGeojson);
}

/// Úlovky, které patří do mapy teritorií: spárkatá zvěř s uloženou polohou.
Iterable<Ulovek> ulovkySPolohou(List<Ulovek> ulovky) =>
    ulovky.where((u) => u.lat != null && u.lon != null && druhySparkate.contains(u.druh));

/// Kolik kusů stejného druhu se v teritoriu ulovilo (jen úlovky s polohou).
int ulovenoVTeritoriu(Teritorium t, List<Ulovek> ulovky) =>
    ulovkySPolohou(ulovky).where((u) => u.druh == t.druh && t.tvar.obsahuje((lat: u.lat!, lon: u.lon!))).length;
