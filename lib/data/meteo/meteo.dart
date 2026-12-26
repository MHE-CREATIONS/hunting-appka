import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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
    required this.smer,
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
  final double vitr;
  final double narazy;
  final double smer;
  final double? tlak;
  final double srazky;
  final double? pravdepodobnost;
  final double? oblacnost;
  final int? kod;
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
    this.zMezipameti = false,
  });

  final DateTime stazeno;
  final double lat;
  final double lon;
  final MeteoHodina aktualni;

  /// Hodiny od aktuální hodiny dál (nejvýš 48).
  final List<MeteoHodina> hodiny;

  /// Tlak před třemi hodinami, pro tendenci.
  final double? tlakPred3h;

  /// True, když se nepodařilo stáhnout novou a zobrazujeme uloženou.
  final bool zMezipameti;

  /// Změna tlaku za 3 h v hPa (kladná = roste).
  double? get tendenceTlaku => aktualni.tlak == null || tlakPred3h == null ? null : aktualni.tlak! - tlakPred3h!;

  MeteoPredpoved jakoZMezipameti() => MeteoPredpoved(
    stazeno: stazeno,
    lat: lat,
    lon: lon,
    aktualni: aktualni,
    hodiny: hodiny,
    tlakPred3h: tlakPred3h,
    zMezipameti: true,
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
      vitr: d(c['wind_speed_10m']) ?? 0,
      narazy: d(c['wind_gusts_10m']) ?? 0,
      smer: d(c['wind_direction_10m']) ?? 0,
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
            vitr: d(vit[i]) ?? 0,
            narazy: d(nar[i]) ?? 0,
            smer: d(sme[i]) ?? 0,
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
  MeteoMezipamet(this._nastaveni, {String? misto}) : _klic = misto == null ? 'meteo_posledni' : 'meteo_posledni_$misto';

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
/// Bez signálu vrací uloženou.
final meteoProvider = FutureProvider<MeteoPredpoved?>(retry: (_, _) => null, (ref) async {
  final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
  final Souradnice misto;
  if (vybrane != null) {
    misto = (lat: vybrane.lat, lon: vybrane.lon);
  } else {
    misto = await ref.watch(posledniPolohaProvider.future) ?? stredCR;
  }
  final mezipamet = MeteoMezipamet(ref.read(nastaveniProvider), misto: vybrane?.id);
  final ted = DateTime.now();

  final ulozena = mezipamet.nacti(ted: ted);
  final vynuceno = ref.read(meteoVynutitProvider).vezmi();
  // Čerstvá uložená předpověď pro totéž místo (do 20 min a 3 km) stačí.
  if (!vynuceno &&
      ulozena != null &&
      ted.difference(ulozena.stazeno).inMinutes < 20 &&
      vzdalenostKm(ulozena.lat, ulozena.lon, misto.lat, misto.lon) < 3) {
    return ulozena;
  }
  try {
    final telo = await ref.read(meteoKlientProvider).stahni(misto.lat, misto.lon);
    final p = MeteoPredpoved.zOpenMeteo(jsonDecode(telo) as Map<String, dynamic>, stazeno: ted, ted: ted);
    await mezipamet.uloz(telo, ted);
    return p;
  } on Object {
    // Uloženou ukážeme, jen když ještě obsahuje budoucí hodiny.
    if (ulozena != null && ulozena.hodiny.isNotEmpty) return ulozena.jakoZMezipameti();
    rethrow;
  }
});

double vzdalenostKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double x) => x * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// Světová strana, odkud vítr fouká (S, SV, V, …).
String svetovaStrana(double stupne) {
  const strany = ['S', 'SV', 'V', 'JV', 'J', 'JZ', 'Z', 'SZ'];
  return strany[((stupne % 360) / 45).round() % 8];
}

/// Pod touto rychlostí (m/s) je bezvětří a směr větru nic neříká.
const bezvetri = 0.3;

/// Slovní síla větru podle Beaufortovy stupnice (rychlost v m/s).
String silaVetru(double ms) => switch (ms) {
  < bezvetri => 'Bezvětří',
  < 1.6 => 'Vánek',
  < 3.4 => 'Slabý vítr',
  < 5.5 => 'Mírný vítr',
  < 8.0 => 'Dosti čerstvý vítr',
  < 10.8 => 'Čerstvý vítr',
  < 13.9 => 'Silný vítr',
  < 17.2 => 'Prudký vítr',
  < 20.8 => 'Bouřlivý vítr',
  < 24.5 => 'Vichřice',
  < 28.5 => 'Silná vichřice',
  < 32.7 => 'Mohutná vichřice',
  _ => 'Orkán',
};

int _osmina(double stupne) => ((stupne % 360) / 45).round() % 8;

/// Odkud vítr fouká, slovy.
String odkudFouka(double stupne) => const [
  'od severu',
  'od severovýchodu',
  'od východu',
  'od jihovýchodu',
  'od jihu',
  'od jihozápadu',
  'od západu',
  'od severozápadu',
][_osmina(stupne)];

/// Kam vítr nese pach, slovy (opačně, než odkud fouká).
String kamNesePach(double stupne) => const [
  'na jih',
  'na jihozápad',
  'na západ',
  'na severozápad',
  'na sever',
  'na severovýchod',
  'na východ',
  'na jihovýchod',
][_osmina(stupne)];

/// Popis počasí podle WMO kódu.
String popisPocasi(int? kod) => switch (kod) {
  0 => 'Jasno',
  1 => 'Skoro jasno',
  2 => 'Polojasno',
  3 => 'Zataženo',
  45 || 48 => 'Mlha',
  51 || 53 || 55 => 'Mrholení',
  56 || 57 => 'Mrznoucí mrholení',
  61 => 'Slabý déšť',
  63 => 'Déšť',
  65 => 'Silný déšť',
  66 || 67 => 'Mrznoucí déšť',
  71 => 'Slabé sněžení',
  73 => 'Sněžení',
  75 => 'Silné sněžení',
  77 => 'Sněhová zrna',
  80 || 81 => 'Přeháňky',
  82 => 'Silné přeháňky',
  85 || 86 => 'Sněhové přeháňky',
  95 => 'Bouřka',
  96 || 99 => 'Bouřka s kroupami',
  _ => '–',
};
