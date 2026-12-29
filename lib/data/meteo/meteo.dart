/// Předpověď počasí z Open-Meteo: stažení, rozbor a uložení pro použití bez
/// signálu. Slovní popisy jsou v `meteo_popisy.dart`, uložená místa
/// v `meteo_mista.dart`.
///
/// Průběh načtení řídí [meteoProvider]: nejdřív hned ukáže uloženou předpověď
/// a novou stáhne na pozadí.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/cas.dart';
import '../../core/poloha.dart';
import '../../theme/motiv_controller.dart';
import 'meteo_mista.dart';

/// Počasí v jedné hodině (nebo aktuální stav). Vítr v m/s, směr odkud fouká ve stupních.
class MeteoHodina {
  const MeteoHodina({
    required this.cas,
    required this.teplota,
    this.pocitova,
    this.vlhkost,
    required this.vitr,
    required this.narazy,
    this.smer,
    this.tlak,
    this.srazky = 0,
    this.pravdepodobnost,
    this.oblacnost,
    this.kod,
  });

  final DateTime cas;
  final double teplota;
  final double? pocitova;
  final double? vlhkost;

  /// Rychlost a nárazy, NaN = předpověď je neuvádí.
  final double vitr;
  final double narazy;

  /// Odkud fouká, null = neznámý směr.
  final double? smer;
  final double? tlak;
  final double srazky;
  final double? pravdepodobnost;
  final double? oblacnost;
  final int? kod;
}

/// Odkud předpověď je a co se s ní děje.
enum StavPredpovedi {
  /// Stažená před chvílí.
  aktualni,

  /// Uložená z dřívějška, nová se právě stahuje.
  obnovujeSe,

  /// Uložená z dřívějška, novou se stáhnout nepodařilo.
  bezSpojeni,
}

/// Předpověď pro jedno místo.
class MeteoPredpoved {
  const MeteoPredpoved({
    required this.stazeno,
    required this.lat,
    required this.lon,
    required this.aktualni,
    required this.hodiny,
    this.tlakPred3h,
    this.stav = StavPredpovedi.aktualni,
  });

  final DateTime stazeno;
  final double lat;
  final double lon;
  final MeteoHodina aktualni;

  /// Hodiny od aktuální hodiny dál (nejvýš 48).
  final List<MeteoHodina> hodiny;

  /// Tlak před třemi hodinami, pro tendenci.
  final double? tlakPred3h;

  final StavPredpovedi stav;

  /// Změna tlaku za 3 h v hPa (kladná = roste).
  double? get tendenceTlaku => aktualni.tlak == null || tlakPred3h == null ? null : aktualni.tlak! - tlakPred3h!;

  MeteoPredpoved seStavem(StavPredpovedi stav) => MeteoPredpoved(
    stazeno: stazeno,
    lat: lat,
    lon: lon,
    aktualni: aktualni,
    hodiny: hodiny,
    tlakPred3h: tlakPred3h,
    stav: stav,
  );

  /// Rozbor odpovědi Open-Meteo (timeformat=unixtime).
  factory MeteoPredpoved.zOpenMeteo(Map<String, dynamic> j, {required DateTime stazeno, DateTime? ted}) {
    if (j['error'] == true) throw FormatException('Open-Meteo: ${j['reason']}');
    double? d(Object? v) => v is num ? v.toDouble() : null;
    DateTime t(Object? v) => DateTime.fromMillisecondsSinceEpoch((v as num).toInt() * 1000, isUtc: true);

    final c = j['current'] as Map<String, dynamic>;
    final aktualni = MeteoHodina(
      cas: t(c['time']),
      teplota: d(c['temperature_2m']) ?? double.nan,
      pocitova: d(c['apparent_temperature']),
      vlhkost: d(c['relative_humidity_2m']),
      vitr: d(c['wind_speed_10m']) ?? double.nan,
      narazy: d(c['wind_gusts_10m']) ?? double.nan,
      smer: d(c['wind_direction_10m']),
      tlak: d(c['pressure_msl']),
      srazky: d(c['precipitation']) ?? 0,
      oblacnost: d(c['cloud_cover']),
      kod: d(c['weather_code'])?.toInt(),
    );

    final h = j['hourly'] as Map<String, dynamic>;
    final casy = (h['time'] as List).map(t).toList();
    List<Object?> sl(String k) => (h[k] as List?) ?? List.filled(casy.length, null);
    final tep = sl('temperature_2m'),
        vit = sl('wind_speed_10m'),
        nar = sl('wind_gusts_10m'),
        sme = sl('wind_direction_10m'),
        tla = sl('pressure_msl'),
        sra = sl('precipitation'),
        pra = sl('precipitation_probability'),
        obl = sl('cloud_cover'),
        kod = sl('weather_code');

    final vse = <MeteoHodina>[
      for (var i = 0; i < casy.length; i++)
        if (d(tep[i]) != null)
          MeteoHodina(
            cas: casy[i],
            teplota: d(tep[i])!,
            vitr: d(vit[i]) ?? double.nan,
            narazy: d(nar[i]) ?? double.nan,
            smer: d(sme[i]),
            tlak: d(tla[i]),
            srazky: d(sra[i]) ?? 0,
            pravdepodobnost: d(pra[i]),
            oblacnost: d(obl[i]),
            kod: d(kod[i])?.toInt(),
          ),
    ];

    final hodinaTed = (ted ?? aktualni.cas).toUtc();
    final zacatek = DateTime.utc(hodinaTed.year, hodinaTed.month, hodinaTed.day, hodinaTed.hour);
    final pred3h = zacatek.subtract(const Duration(hours: 3));
    double? tlak3h;
    for (final x in vse) {
      if (x.cas == pred3h) tlak3h = x.tlak;
    }
    // Aktuální tlak srovnáme s hodinovou řadou ve stejný čas, aby tendence nebyla zkreslená.
    double? tlakTed;
    for (final x in vse) {
      if (x.cas == zacatek) tlakTed = x.tlak;
    }
    final aktualniSTlakem = aktualni.tlak == null && tlakTed != null
        ? MeteoHodina(
            cas: aktualni.cas,
            teplota: aktualni.teplota,
            pocitova: aktualni.pocitova,
            vlhkost: aktualni.vlhkost,
            vitr: aktualni.vitr,
            narazy: aktualni.narazy,
            smer: aktualni.smer,
            tlak: tlakTed,
            srazky: aktualni.srazky,
            oblacnost: aktualni.oblacnost,
            kod: aktualni.kod,
          )
        : aktualni;

    return MeteoPredpoved(
      stazeno: stazeno,
      lat: d(j['latitude']) ?? 0,
      lon: d(j['longitude']) ?? 0,
      aktualni: aktualniSTlakem,
      hodiny: vse.where((x) => !x.cas.isBefore(zacatek)).take(48).toList(),
      tlakPred3h: tlak3h,
    );
  }
}

/// Stahování předpovědi z Open-Meteo (model ICON od DWD: ICON-D2 2 km na 48 h, dál ICON-EU).
class MeteoKlient {
  MeteoKlient({http.Client? klient}) : _http = klient ?? http.Client();

  final http.Client _http;

  static const _promenne =
      'temperature_2m,wind_speed_10m,wind_gusts_10m,wind_direction_10m,pressure_msl,precipitation,cloud_cover,weather_code';

  static Uri adresa(double lat, double lon) => Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': lat.toStringAsFixed(3),
    'longitude': lon.toStringAsFixed(3),
    'current': '$_promenne,apparent_temperature,relative_humidity_2m',
    'hourly': '$_promenne,precipitation_probability',
    'models': 'dwd_icon_seamless',
    'wind_speed_unit': 'ms',
    'timeformat': 'unixtime',
    'timezone': 'auto',
    'past_hours': '3',
    'forecast_hours': '49',
  });

  /// Vrací surové JSON tělo odpovědi.
  Future<String> stahni(double lat, double lon) async {
    final r = await _http.get(adresa(lat, lon)).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      String duvod = 'HTTP ${r.statusCode}';
      try {
        duvod = (jsonDecode(r.body) as Map)['reason']?.toString() ?? duvod;
      } on Object {
        // Tělo není JSON.
      }
      throw MeteoChyba(duvod);
    }
    return r.body;
  }
}

class MeteoChyba implements Exception {
  const MeteoChyba(this.zprava);
  final String zprava;
  @override
  String toString() => zprava;
}

/// Poslední stažená předpověď v nastavení, aby bylo co ukázat bez signálu.
class MeteoMezipamet {
  /// [misto] je id uloženého místa, null = aktuální poloha.
  MeteoMezipamet(this._nastaveni, {String? misto}) : _klic = klic(misto);

  /// Pro údržbu, která prochází všechny uložené klíče.
  MeteoMezipamet.zKlice(this._nastaveni, this._klic);

  /// Klíč v nastavení. Klíče všech míst začínají stejně jako klíč aktuální polohy.
  static String klic(String? misto) => misto == null ? 'meteo_posledni' : 'meteo_posledni_$misto';

  final SharedPreferences _nastaveni;
  final String _klic;

  Future<void> uloz(String telo, DateTime stazeno) =>
      _nastaveni.setString(_klic, jsonEncode({'stazeno': stazeno.toUtc().toIso8601String(), 'telo': telo}));

  MeteoPredpoved? nacti({DateTime? ted}) {
    final s = _nastaveni.getString(_klic);
    if (s == null) return null;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return MeteoPredpoved.zOpenMeteo(
        jsonDecode(m['telo'] as String) as Map<String, dynamic>,
        stazeno: DateTime.parse(m['stazeno'] as String),
        ted: ted ?? DateTime.now(),
      );
    } on Object {
      return null;
    }
  }
}

final meteoKlientProvider = Provider<MeteoKlient>((ref) => MeteoKlient());

/// Příznak ručního obnovení: příští načtení obejde čerstvou mezipaměť.
class MeteoVynutit {
  bool _vynutit = false;
  void vynutit() => _vynutit = true;
  bool vezmi() {
    final v = _vynutit;
    _vynutit = false;
    return v;
  }
}

final meteoVynutitProvider = Provider<MeteoVynutit>((ref) => MeteoVynutit());

/// Předpověď pro vybrané uložené místo, jinak pro polohu telefonu (nebo střed ČR).
///
/// Posílá postupně:
///  1. uloženou předpověď hned, ještě než telefon zjistí polohu (to může trvat
///     i 15 s), se stavem [StavPredpovedi.obnovujeSe],
///  2. čerstvou ze sítě, nebo bez signálu tutéž uloženou se stavem
///     [StavPredpovedi.bezSpojeni].
///
/// Při ručním obnovení se krok 1 přeskočí, na obrazovce už předpověď je.
final meteoProvider = StreamProvider<MeteoPredpoved>(retry: (_, _) => null, (ref) async* {
  final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
  final poloha = vybrane == null ? ref.watch(posledniPolohaProvider.future) : null;
  final klient = ref.watch(meteoKlientProvider);
  final mezipamet = MeteoMezipamet(ref.watch(nastaveniProvider), misto: vybrane?.id);
  final vynuceno = ref.read(meteoVynutitProvider).vezmi();

  final ted = ref.watch(hodinyProvider)();
  var ulozena = mezipamet.nacti(ted: ted);
  // Předpověď, která už celá uplynula, nemá co ukázat.
  if (ulozena != null && ulozena.hodiny.isEmpty) ulozena = null;
  if (ulozena != null && !vynuceno) yield ulozena.seStavem(StavPredpovedi.obnovujeSe);

  final Souradnice misto = vybrane != null ? (lat: vybrane.lat, lon: vybrane.lon) : await poloha ?? stredCR;

  // Uložená předpověď pro totéž místo (do 20 min a 3 km) ještě stačí.
  if (!vynuceno &&
      ulozena != null &&
      ted.difference(ulozena.stazeno).inMinutes < 20 &&
      vzdalenostKm(ulozena.lat, ulozena.lon, misto.lat, misto.lon) < 3) {
    yield ulozena;
    return;
  }
  final MeteoPredpoved nova;
  try {
    final telo = await klient.stahni(misto.lat, misto.lon);
    nova = MeteoPredpoved.zOpenMeteo(jsonDecode(telo) as Map<String, dynamic>, stazeno: ted, ted: ted);
    // Místo mohl uživatel mezitím smazat, pak už nic neukládáme.
    if (!ref.mounted) return;
    await mezipamet.uloz(telo, ted);
  } on Object {
    if (ulozena == null) rethrow;
    yield ulozena.seStavem(StavPredpovedi.bezSpojeni);
    return;
  }
  yield nova;
});

/// Vzdálenost dvou míst po povrchu Země (haversinův vzorec).
double vzdalenostKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double x) => x * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}
