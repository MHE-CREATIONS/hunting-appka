/// Jednorázová oprava hranic uložených staršími verzemi aplikace.
///
/// Do verze 51 (kromě 33 až 36) vycházel obrys z mapy NLI svisle zkreslený
/// a mohla se k němu přidat část sousední honitby. Týká se to uložených
/// honiteb i obrysů u offline map, pokud v tu chvíli nešla přesná služba.
/// Spouští se, až když NLI odpovídá, a při neúspěchu se příště zopakuje.
library;

import 'package:drift/drift.dart' show Value;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/krovak.dart';
import '../barvy_honiteb.dart';
import '../databaze.dart';
import 'nli_klient.dart';
import 'nli_mezipamet.dart';

const _klicHotovo = 'nli_hranice_opraveny';
bool _bezi = false;

Future<void> opravHranice(Databaze db, NliKlient nli, NliMezipamet mezipamet) async {
  if (_bezi) return;
  _bezi = true;
  try {
    final nastaveni = await SharedPreferences.getInstance();
    if (nastaveni.getBool(_klicHotovo) ?? false) return;
    var vseHotovo = await mezipamet.obnovStare(nli.obrysyProOffline);
    for (final h in await db.select(db.honitby).get()) {
      try {
        await _opravHonitbu(db, nli, h);
      } on Exception {
        vseHotovo = false;
      }
    }
    if (vseHotovo) await nastaveni.setBool(_klicHotovo, true);
  } finally {
    _bezi = false;
  }
}

/// Správná hranice sedí na metry do obdélníku, který NLI k honitbě uvádí.
/// Mění se jen hranice, název a ostatní údaje mohl uživatel upravit.
Future<void> _opravHonitbu(Databaze db, NliKlient nli, Honitba h) async {
  final kod = h.kod, tvar = h.tvar;
  if (kod == null || tvar == null) return;
  final navrh = (await nli.hledej(kod)).where((n) => n.kod == kod).firstOrNull;
  final obdelnik = navrh?.obdelnik;
  if (obdelnik == null || ObdelnikKrovak.kolem(tvar).shodny(obdelnik, 100)) return;
  final d = await nli.stahniHonitbu(kod);
  await db.upravHonitbu(h.id, HonitbyCompanion(hraniceGeojson: Value(d.tvar.toGeojson())));
}
