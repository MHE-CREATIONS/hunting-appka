import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'databaze.dart';
import 'nli/nli_klient.dart';
import 'nli/nli_mezipamet.dart';

final databazeProvider = Provider<Databaze>((ref) {
  final db = Databaze();
  ref.onDispose(db.close);
  return db;
});

final zarizeniProvider = StreamProvider<List<Zarizeni>>((ref) => ref.watch(databazeProvider).sledujZarizeni());

final honitbyProvider = StreamProvider<List<Honitba>>((ref) => ref.watch(databazeProvider).sledujHonitby());

final nliKlientProvider = Provider<NliKlient>((ref) => NliKlient());

final nliMezipametProvider = Provider<NliMezipamet>((ref) => NliMezipamet());

final plombyProvider = StreamProvider<List<Plomba>>((ref) => ref.watch(databazeProvider).sledujPlomby());

final ulovkyProvider = StreamProvider<List<Ulovek>>((ref) => ref.watch(databazeProvider).sledujUlovky());

final vysetreniProvider = StreamProvider<List<Vysetreni>>((ref) => ref.watch(databazeProvider).sledujVysetreni());

final nalozeniProvider = StreamProvider<List<Nalozeni>>((ref) => ref.watch(databazeProvider).sledujNalozeni());

final doplneniProvider = StreamProvider<List<Doplneni>>((ref) => ref.watch(databazeProvider).sledujDoplneni());

final dokladyProvider = StreamProvider<List<Doklad>>((ref) => ref.watch(databazeProvider).sledujDoklady());

final planLovuProvider = StreamProvider<List<PolozkaPlanuLovu>>((ref) => ref.watch(databazeProvider).sledujPlanLovu());
