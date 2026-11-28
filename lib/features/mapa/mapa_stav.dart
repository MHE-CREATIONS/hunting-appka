import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

enum Podklad { mapa, ortofoto }

/// Co je na mapě zapnuté. Drží se mimo obrazovku, aby přežilo přepnutí záložek.
class NastaveniMapy {
  const NastaveniMapy({this.podklad = Podklad.mapa, this.hraniceHoniteb = true, this.zarizeni = true});

  final Podklad podklad;
  final bool hraniceHoniteb;
  final bool zarizeni;

  NastaveniMapy copyWith({Podklad? podklad, bool? hraniceHoniteb, bool? zarizeni}) => NastaveniMapy(
    podklad: podklad ?? this.podklad,
    hraniceHoniteb: hraniceHoniteb ?? this.hraniceHoniteb,
    zarizeni: zarizeni ?? this.zarizeni,
  );
}

final nastaveniMapyProvider = NotifierProvider<NastaveniMapyController, NastaveniMapy>(NastaveniMapyController.new);

class NastaveniMapyController extends Notifier<NastaveniMapy> {
  @override
  NastaveniMapy build() => const NastaveniMapy();

  void nastav(NastaveniMapy n) => state = n;
}

/// Naposledy viditelný výřez mapy. Používá ho stažení offline mapy.
final vyrezMapyProvider = NotifierProvider<VyrezMapyController, LatLngBounds?>(VyrezMapyController.new);

class VyrezMapyController extends Notifier<LatLngBounds?> {
  @override
  LatLngBounds? build() => null;

  void nastav(LatLngBounds vyrez) => state = vyrez;
}
