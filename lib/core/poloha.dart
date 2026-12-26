/// Poloha telefonu: oprávnění a poslední známé místo.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Bod v souřadnicích WGS 84.
typedef Souradnice = ({double lat, double lon});

/// Přibližný střed České republiky, když poloha ještě není známá.
const Souradnice stredCR = (lat: 49.80, lon: 15.47);

enum StavPolohy { neznamy, povoleno, zamitnuto, vypnuto }

final stavPolohyProvider = NotifierProvider<StavPolohyController, StavPolohy>(StavPolohyController.new);

class StavPolohyController extends Notifier<StavPolohy> {
  @override
  StavPolohy build() => StavPolohy.neznamy;

  /// Požádá o oprávnění k poloze. Vrací true, když lze polohu použít.
  Future<bool> pozadej() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      state = StavPolohy.vypnuto;
      return false;
    }
    var opravneni = await Geolocator.checkPermission();
    if (opravneni == LocationPermission.denied) {
      opravneni = await Geolocator.requestPermission();
    }
    final ok = opravneni == LocationPermission.always || opravneni == LocationPermission.whileInUse;
    state = ok ? StavPolohy.povoleno : StavPolohy.zamitnuto;
    return ok;
  }
}

/// Poslední známá poloha (nebo null, když ji zatím nemáme).
final posledniPolohaProvider = FutureProvider<Souradnice?>((ref) async {
  final stav = ref.watch(stavPolohyProvider);
  if (stav != StavPolohy.povoleno) return null;
  try {
    final p =
        await Geolocator.getLastKnownPosition() ??
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 15)),
        );
    return (lat: p.latitude, lon: p.longitude);
  } on Exception {
    return null;
  }
});
