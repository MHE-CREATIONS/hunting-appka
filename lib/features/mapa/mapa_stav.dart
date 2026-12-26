/// Stav mapy sdílený mezi obrazovkami: zapnuté vrstvy, viditelný výřez a cíl,
/// na který se má mapa posunout.
library;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo.dart';
import '../../theme/motiv_controller.dart';
import 'mapove_zdroje.dart';

export 'mapove_zdroje.dart' show Podklad;

/// Co je na mapě zapnuté. Podklad se pamatuje i po zavření aplikace.
class NastaveniMapy {
  const NastaveniMapy({
    this.podklad = Podklad.turisticka,
    this.hraniceHoniteb = true,
    this.zarizeni = true,
    this.katastr = false,
  });

  final Podklad podklad;
  final bool hraniceHoniteb;
  final bool zarizeni;

  /// Hranice parcel z katastrální mapy ČÚZK (honitby vedou po parcelách).
  final bool katastr;

  NastaveniMapy copyWith({Podklad? podklad, bool? hraniceHoniteb, bool? zarizeni, bool? katastr}) => NastaveniMapy(
    podklad: podklad ?? this.podklad,
    hraniceHoniteb: hraniceHoniteb ?? this.hraniceHoniteb,
    zarizeni: zarizeni ?? this.zarizeni,
    katastr: katastr ?? this.katastr,
  );
}

final nastaveniMapyProvider = NotifierProvider<NastaveniMapyController, NastaveniMapy>(NastaveniMapyController.new);

class NastaveniMapyController extends Notifier<NastaveniMapy> {
  static const _klicPodklad = 'mapa.podklad';
  static const _klicHranice = 'mapa.hranice';
  static const _klicKatastr = 'mapa.katastr';

  @override
  NastaveniMapy build() {
    final p = ref.read(nastaveniProvider);
    return NastaveniMapy(
      podklad: Podklad.values.where((v) => v.name == p.getString(_klicPodklad)).firstOrNull ?? Podklad.turisticka,
      hraniceHoniteb: p.getBool(_klicHranice) ?? true,
      katastr: p.getBool(_klicKatastr) ?? false,
    );
  }

  void nastav(NastaveniMapy n) {
    state = n;
    final p = ref.read(nastaveniProvider);
    p.setString(_klicPodklad, n.podklad.name);
    p.setBool(_klicHranice, n.hraniceHoniteb);
    p.setBool(_klicKatastr, n.katastr);
  }
}

/// Styl mapy s doplněnými adresami přibalených souborů, podle cesty v assets.
final vlastniStylProvider = FutureProvider.family<String, String>(
  (ref, cesta) => MapoveZdroje.nactiVlastniStyl(rootBundle, cesta),
);

/// Naposledy viditelný výřez mapy. Používá ho stažení offline mapy.
final vyrezMapyProvider = NotifierProvider<VyrezMapyController, Vyrez?>(VyrezMapyController.new);

class VyrezMapyController extends Notifier<Vyrez?> {
  @override
  Vyrez? build() => null;

  void nastav(Vyrez vyrez) => state = vyrez;
}

/// Požadavek jiné obrazovky, aby mapa ukázala daný výřez (např. honitbu).
final cilMapyProvider = NotifierProvider<CilMapyController, Vyrez?>(CilMapyController.new);

class CilMapyController extends Notifier<Vyrez?> {
  @override
  Vyrez? build() => null;

  void ukaz(Vyrez vyrez) => state = vyrez;
  void hotovo() => state = null;
}
