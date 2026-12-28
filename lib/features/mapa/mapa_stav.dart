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
    this.teritoria = true,
    this.skryteDruhy = const {},
    this.vyskytDruhu,
    this.vitr = false,
  });

  final Podklad podklad;
  final bool hraniceHoniteb;
  final bool zarizeni;

  /// Hranice parcel z katastrální mapy ČÚZK (honitby vedou po parcelách).
  final bool katastr;

  /// Teritoria spárkaté zvěře a místa, kde se ulovila.
  final bool teritoria;

  /// Druhy, jejichž teritoria se právě nekreslí. Ukládají se skryté, ne
  /// zapnuté, aby se nově zakreslený druh ukázal sám.
  final Set<String> skryteDruhy;

  /// Druh, jehož orientační výskyt je na mapě. Vždy nejvýš jeden, oblasti se
  /// překrývají přes půl republiky.
  final String? vyskytDruhu;

  /// Animace místního větru. Po spuštění aplikace je vždy vypnutá, protože
  /// kreslí bez přestání a stahuje předpověď.
  final bool vitr;

  bool ukazujeDruh(String druh) => teritoria && !skryteDruhy.contains(druh);

  NastaveniMapy copyWith({
    Podklad? podklad,
    bool? hraniceHoniteb,
    bool? zarizeni,
    bool? katastr,
    bool? teritoria,
    Set<String>? skryteDruhy,
    // Funkce, aby šla hodnota nastavit i na null.
    String? Function()? vyskytDruhu,
    bool? vitr,
  }) => NastaveniMapy(
    podklad: podklad ?? this.podklad,
    hraniceHoniteb: hraniceHoniteb ?? this.hraniceHoniteb,
    zarizeni: zarizeni ?? this.zarizeni,
    katastr: katastr ?? this.katastr,
    teritoria: teritoria ?? this.teritoria,
    skryteDruhy: skryteDruhy ?? this.skryteDruhy,
    vyskytDruhu: vyskytDruhu == null ? this.vyskytDruhu : vyskytDruhu(),
    vitr: vitr ?? this.vitr,
  );
}

final nastaveniMapyProvider = NotifierProvider<NastaveniMapyController, NastaveniMapy>(NastaveniMapyController.new);

class NastaveniMapyController extends Notifier<NastaveniMapy> {
  static const _klicPodklad = 'mapa.podklad';
  static const _klicHranice = 'mapa.hranice';
  static const _klicKatastr = 'mapa.katastr';
  static const _klicTeritoria = 'mapa.teritoria';
  static const _klicSkryteDruhy = 'mapa.teritoria.skryte';

  @override
  NastaveniMapy build() {
    final p = ref.read(nastaveniProvider);
    return NastaveniMapy(
      podklad: Podklad.values.where((v) => v.name == p.getString(_klicPodklad)).firstOrNull ?? Podklad.turisticka,
      hraniceHoniteb: p.getBool(_klicHranice) ?? true,
      katastr: p.getBool(_klicKatastr) ?? false,
      teritoria: p.getBool(_klicTeritoria) ?? true,
      skryteDruhy: {...?p.getStringList(_klicSkryteDruhy)},
    );
  }

  void nastav(NastaveniMapy n) {
    state = n;
    final p = ref.read(nastaveniProvider);
    p.setString(_klicPodklad, n.podklad.name);
    p.setBool(_klicHranice, n.hraniceHoniteb);
    p.setBool(_klicKatastr, n.katastr);
    p.setBool(_klicTeritoria, n.teritoria);
    p.setStringList(_klicSkryteDruhy, n.skryteDruhy.toList());
  }
}

/// Rozkreslené teritorium: body obvodu v pořadí, jak je uživatel klepl.
class Kresleni {
  const Kresleni({this.body = const [], this.teritoriumId});

  final List<Souradnice> body;

  /// Teritorium, kterému se kreslí nový obvod. Null = vzniká nové.
  final int? teritoriumId;
}

/// Null = nekreslí se. Dokud se kreslí, klepnutí do mapy přidává body.
final kresleniProvider = NotifierProvider<KresleniController, Kresleni?>(KresleniController.new);

class KresleniController extends Notifier<Kresleni?> {
  @override
  Kresleni? build() => null;

  void zacni({Souradnice? prvniBod, int? teritoriumId}) =>
      state = Kresleni(body: [?prvniBod], teritoriumId: teritoriumId);

  void pridej(Souradnice bod) => _nastavBody((b) => [...b, bod]);
  void zpet() => _nastavBody((b) => b.isEmpty ? b : b.sublist(0, b.length - 1));
  void konec() => state = null;

  void _nastavBody(List<Souradnice> Function(List<Souradnice>) zmena) {
    final k = state;
    if (k != null) state = Kresleni(body: zmena(k.body), teritoriumId: k.teritoriumId);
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
