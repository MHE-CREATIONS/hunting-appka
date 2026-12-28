/// Předpověď větru z Open-Meteo pro devět míst rozložených po území. Model ICON-D2
/// má buňky asi 2 km, jemnější proudění dopočítá `proudeni.dart`.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/geo.dart';
import '../meteo/meteo.dart' show MeteoChyba;
import 'oblast.dart';
import 'proudeni.dart';

class PredpovedVetru {
  const PredpovedVetru({required this.stazeno, required this.hodiny});

  final DateTime stazeno;

  /// Po hodinách, nejvýš dva dny dopředu. Časy jsou v UTC.
  final List<PodminkyVetru> hodiny;

  /// Hodiny od té právě běžící. Prázdné = předpověď už celá uplynula.
  List<PodminkyVetru> od(DateTime ted) => [
    for (final h in hodiny)
      if (h.cas.isAfter(ted.toUtc().subtract(const Duration(hours: 1)))) h,
  ];

  /// Rozbor odpovědi: pro víc míst posílá Open-Meteo seznam, jedno místo = jeden prvek.
  factory PredpovedVetru.zOpenMeteo(String telo, DateTime stazeno) {
    final mista = jsonDecode(telo);
    if (mista is! List || mista.length != 9) throw const FormatException('Nečekaná odpověď Open-Meteo.');
    final h = [for (final m in mista) (m as Map)['hourly'] as Map];
    List<num?> rada(Map m, String klic) => (m[klic] as List).cast<num?>();
    final rychlost = [for (final m in h) rada(m, 'wind_speed_10m')];
    final smer = [for (final m in h) rada(m, 'wind_direction_10m')];
    final oblacnost = [for (final m in h) rada(m, 'cloud_cover')];
    final casy = rada(h.first, 'time');
    return PredpovedVetru(
      stazeno: stazeno,
      hodiny: [
        for (var i = 0; i < casy.length; i++)
          // Hodinu, ve které některému místu vítr chybí, vynecháme.
          if (casy[i] != null && rychlost.every((r) => r[i] != null) && smer.every((r) => r[i] != null))
            PodminkyVetru(
              cas: DateTime.fromMillisecondsSinceEpoch(casy[i]!.toInt() * 1000, isUtc: true),
              rychlost: [for (final r in rychlost) r[i]!.toDouble()],
              smer: [for (final r in smer) r[i]!.toDouble()],
              oblacnost: [for (final r in oblacnost) (r[i] ?? 50).toDouble()].reduce((a, b) => a + b) / 9 / 100,
            ),
      ],
    );
  }
}

class PredpovedVetruKlient {
  PredpovedVetruKlient({http.Client? klient}) : _http = klient ?? http.Client();

  final http.Client _http;

  /// Síť 3 × 3 místa po řádcích od severu, krajní leží na okraji území.
  static List<Souradnice> mista(OblastVetru o) => [
    for (final y in [0, 1, 2])
      for (final x in [0, 1, 2]) o.souradnice(x * OblastVetru.bodu / 2, y * OblastVetru.bodu / 2),
  ];

  static Uri adresa(OblastVetru o) => Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': [for (final m in mista(o)) m.lat.toStringAsFixed(3)].join(','),
    'longitude': [for (final m in mista(o)) m.lon.toStringAsFixed(3)].join(','),
    'hourly': 'wind_speed_10m,wind_direction_10m,cloud_cover',
    'models': 'dwd_icon_seamless',
    'wind_speed_unit': 'ms',
    'timeformat': 'unixtime',
    'forecast_hours': '48',
  });

  /// Vrací surové tělo odpovědi.
  Future<String> stahni(OblastVetru o) async {
    final r = await _http.get(adresa(o)).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw MeteoChyba('HTTP ${r.statusCode}');
    return r.body;
  }
}
