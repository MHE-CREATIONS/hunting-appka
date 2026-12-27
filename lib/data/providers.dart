/// Propojení databáze a služeb s obrazovkami (Riverpod).
///
/// Obrazovka si data vyžádá přes `ref.watch(ulovkyProvider)` a po každé změně
/// v databázi se překreslí sama. Dokud se data načítají, `.value` je null:
/// nezaměňovat s prázdným seznamem, jinak problikne „Zatím nic“.
/// Databáze se otevře až při prvním použití.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'databaze.dart';
import 'nli/nli_klient.dart';
import 'nli/nli_mezipamet.dart';

final databazeProvider = Provider<Databaze>((ref) {
  final db = Databaze();
  ref.onDispose(db.close);
  return db;
});

// Seznamy z databáze

final zarizeniProvider = StreamProvider<List<Zarizeni>>((ref) => ref.watch(databazeProvider).sledujZarizeni());

final honitbyProvider = StreamProvider<List<Honitba>>((ref) => ref.watch(databazeProvider).sledujHonitby());

final teritoriaProvider = StreamProvider<List<Teritorium>>((ref) => ref.watch(databazeProvider).sledujTeritoria());

final kontaktyProvider = StreamProvider<List<KontaktHonitby>>((ref) => ref.watch(databazeProvider).sledujKontakty());

final plombyProvider = StreamProvider<List<Plomba>>((ref) => ref.watch(databazeProvider).sledujPlomby());

final ulovkyProvider = StreamProvider<List<Ulovek>>((ref) => ref.watch(databazeProvider).sledujUlovky());

final vysetreniProvider = StreamProvider<List<Vysetreni>>((ref) => ref.watch(databazeProvider).sledujVysetreni());

final nalozeniProvider = StreamProvider<List<Nalozeni>>((ref) => ref.watch(databazeProvider).sledujNalozeni());

final doplneniProvider = StreamProvider<List<Doplneni>>((ref) => ref.watch(databazeProvider).sledujDoplneni());

final dokladyProvider = StreamProvider<List<Doklad>>((ref) => ref.watch(databazeProvider).sledujDoklady());

final planLovuProvider = StreamProvider<List<PolozkaPlanuLovu>>((ref) => ref.watch(databazeProvider).sledujPlanLovu());

// Tytéž záznamy seskupené podle toho, k čemu patří. Seznamy v Deníku by jinak
// pro každý řádek procházely celou tabulku. Null = ještě se načítá.

final vysetreniPodleUlovkuProvider = Provider<Map<int, List<Vysetreni>>?>(
  (ref) => _podle(ref.watch(vysetreniProvider).value, (v) => v.ulovekId),
);

final doplneniPodleZarizeniProvider = Provider<Map<int, List<Doplneni>>?>(
  (ref) => _podle(ref.watch(doplneniProvider).value, (d) => d.zarizeniId),
);

Map<int, List<T>>? _podle<T>(List<T>? seznam, int Function(T) klic) {
  if (seznam == null) return null;
  final mapa = <int, List<T>>{};
  for (final x in seznam) {
    (mapa[klic(x)] ??= []).add(x);
  }
  return mapa;
}

// Služby NLI (hranice honiteb)

final nliKlientProvider = Provider<NliKlient>((ref) => NliKlient());

final nliMezipametProvider = Provider<NliMezipamet>((ref) => NliMezipamet());
