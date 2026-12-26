/// Pravidelný úklid, aby aplikace v telefonu zbytečně nerostla.
///
/// Maže jen to, k čemu se z aplikace už nejde dostat nebo co jde znovu
/// stáhnout. Záznamy v databázi (úlovky, plomby, doklady…) nemaže nikdy.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/motiv_controller.dart';
import 'databaze.dart';
import 'meteo/meteo.dart';
import 'meteo/meteo_mista.dart';
import 'providers.dart';
import 'soubory.dart';

final udrzbaProvider = Provider<Udrzba>(
  (ref) => Udrzba(
    db: ref.watch(databazeProvider),
    nastaveni: ref.watch(nastaveniProvider),
    mista: () => {for (final m in ref.read(meteoMistaProvider).mista) m.id},
  ),
);

class Udrzba {
  Udrzba({required this.db, required this.nastaveni, required this.mista, Future<Directory> Function()? dokumenty})
    : _dokumenty = dokumenty ?? getApplicationDocumentsDirectory;

  final Databaze db;
  final SharedPreferences nastaveni;

  /// Id míst uložených pro počasí.
  final Set<String> Function() mista;
  final Future<Directory> Function() _dokumenty;

  static const _klicNaposledy = 'udrzba_naposledy';

  /// Mladší soubory necháváme být: mohou patřit k rozepsanému formuláři.
  static const _ochrana = Duration(days: 1);

  /// Spustí úklid, nejvýš jednou denně. Když jeden krok selže, ostatní
  /// proběhnou a zkusí se to zase zítra.
  Future<void> spustJednouDenne({DateTime? ted}) async {
    final nyni = ted ?? DateTime.now();
    final naposledy = DateTime.tryParse(nastaveni.getString(_klicNaposledy) ?? '');
    if (naposledy != null && nyni.difference(naposledy).abs() < const Duration(days: 1)) return;
    await nastaveni.setString(_klicNaposledy, nyni.toIso8601String());
    for (final krok in [() => uklidPrilohy(nyni), () => uklidPocasi(nyni), db.zmensiSoubor]) {
      try {
        await krok();
      } on Object catch (e) {
        debugPrint('Údržba: krok se nepovedl: $e');
      }
    }
  }

  /// Smaže přílohy, na které neodkazuje žádný záznam (smazaný doklad, vyměněný
  /// protokol, zrušený formulář). Vrací počet smazaných souborů.
  Future<int> uklidPrilohy(DateTime ted) async {
    // Nejdřív databáze: když se nepodaří přečíst, výjimka úklid zastaví
    // a nesmaže se nic.
    final pouzite = await db.pouzitePrilohy();
    final koren = (await _dokumenty()).path;
    var smazano = 0;
    for (final slozka in [
      Dokumenty.slozkaDoklady,
      Dokumenty.slozkaProtokoly,
      // Objednávky pro SVÚ se sem ukládaly do 12/2026, dnes jdou jen do
      // dočasné složky. Aplikace je nikde neukazuje.
      'objednavky',
    ]) {
      final d = Directory('$koren/$slozka');
      if (!await d.exists()) continue;
      await for (final f in d.list()) {
        if (f is! File || pouzite.contains(f.uri.pathSegments.last)) continue;
        if (ted.difference(await f.lastModified()) < _ochrana) continue;
        await f.delete();
        smazano++;
      }
    }
    return smazano;
  }

  /// Smaže předpovědi smazaných míst a ty, které už celé uplynuly.
  Future<void> uklidPocasi(DateTime ted) async {
    final znama = {MeteoMezipamet.klic(null), for (final id in mista()) MeteoMezipamet.klic(id)};
    for (final k in nastaveni.getKeys().where((k) => k.startsWith(MeteoMezipamet.klic(null))).toList()) {
      final predpoved = znama.contains(k) ? MeteoMezipamet.zKlice(nastaveni, k).nacti(ted: ted) : null;
      if (predpoved == null || predpoved.hodiny.isEmpty) await nastaveni.remove(k);
    }
  }
}
