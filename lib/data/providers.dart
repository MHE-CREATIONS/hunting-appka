import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'databaze.dart';
import 'nli/nli_klient.dart';

final databazeProvider = Provider<Databaze>((ref) {
  final db = Databaze();
  ref.onDispose(db.close);
  return db;
});

final zarizeniProvider = StreamProvider<List<Zarizeni>>((ref) => ref.watch(databazeProvider).sledujZarizeni());

final honitbyProvider = StreamProvider<List<Honitba>>((ref) => ref.watch(databazeProvider).sledujHonitby());

final nliKlientProvider = Provider<NliKlient>((ref) => NliKlient());
