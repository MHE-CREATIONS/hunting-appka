/// Zvolený motiv (tmavý, noční, denní) a úložiště drobných nastavení.
///
/// Do nastavení (SharedPreferences) patří jen malé hodnoty, celé se načítá
/// při startu. Záznamy patří do databáze.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'motivy.dart';

/// Úložiště nastavení. V `main()` se přepíše skutečnou instancí.
final nastaveniProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('nastaveniProvider se nastavuje v main()'),
);

final motivProvider = NotifierProvider<MotivController, Motiv>(MotivController.new);

class MotivController extends Notifier<Motiv> {
  static const _klic = 'motiv';

  @override
  Motiv build() {
    final ulozeny = ref.read(nastaveniProvider).getString(_klic);
    return Motiv.values.where((m) => m.name == ulozeny).firstOrNull ?? Motiv.tmavy;
  }

  void nastav(Motiv motiv) {
    state = motiv;
    ref.read(nastaveniProvider).setString(_klic, motiv.name);
  }

  /// Rychlé přepnutí z mapy: noční červený tam a zpět na tmavý.
  void prepniNocni() => nastav(state == Motiv.nocni ? Motiv.tmavy : Motiv.nocni);
}
