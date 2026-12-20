// Export náhledů všech obrazovek pro připomínkování designu.
// Spuštění: flutter test tool/export_ui/export_test.dart
// Výstup: build/export_ui/<motiv>/<nn>-<nazev>.png + manifest.json
// (Není v test/, aby se nespouštěl v CI.)
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:lovecka_appka/core/poloha.dart';
import 'package:lovecka_appka/app/router.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/meteo/meteo.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/features/denik/denik_screen.dart';
import 'package:lovecka_appka/features/dnes/dnes_screen.dart';
import 'package:lovecka_appka/features/doklady/doklady_screen.dart';
import 'package:lovecka_appka/features/honitby/hledat_honitbu.dart';
import 'package:lovecka_appka/features/honitby/honitby_screen.dart';
import 'package:lovecka_appka/features/mapa/detail_zarizeni_sheet.dart';
import 'package:lovecka_appka/features/mapa/honitba_sheet.dart';
import 'package:lovecka_appka/features/mapa/mapa_screen.dart';
import 'package:lovecka_appka/features/mapa/novy_bod_sheet.dart';
import 'package:lovecka_appka/features/mapa/vrstvy_sheet.dart';
import 'package:lovecka_appka/features/plomby/plomby_screen.dart';
import 'package:lovecka_appka/features/ulovky/nalozeni_sheet.dart';
import 'package:lovecka_appka/features/ulovky/ulovek_detail.dart';
import 'package:lovecka_appka/features/ulovky/vysetreni_sheet.dart';
import 'package:lovecka_appka/features/zarizeni/doplneni.dart';
import 'package:lovecka_appka/features/zaznam/zaznam_sheet.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sirka = 1080.0; // Samsung S25: 1080 × 2340 px, 3× → 360 × 780 dp
const _vyska = 2340.0;
const _pomer = 3.0;
final _vystup = Directory('build/export_ui');

Future<void> _pismo(String rodina, List<String> soubory) async {
  final l = FontLoader(rodina);
  for (final s in soubory) {
    l.addFont(Future.value(ByteData.sublistView(File(s).readAsBytesSync())));
  }
  await l.load();
}

/// Realistická prosincová předpověď ve tvaru Open-Meteo.
String _meteo(DateTime ted) {
  final h0 = DateTime.utc(ted.year, ted.month, ted.day, ted.hour);
  final casy = [for (var i = -3; i < 49; i++) h0.add(Duration(hours: i)).millisecondsSinceEpoch ~/ 1000];
  double tep(int i) {
    final hod = (h0.hour + i - 3 + 1) % 24; // místní čas zhruba UTC+1
    return 1.5 + 3.2 * math.sin((hod - 9) / 24 * 2 * math.pi) - i * 0.03;
  }

  return jsonEncode({
    'latitude': 49.62,
    'longitude': 15.80,
    'current': {
      'time': ted.millisecondsSinceEpoch ~/ 1000,
      'temperature_2m': 2.4,
      'apparent_temperature': -1.3,
      'relative_humidity_2m': 86,
      'wind_speed_10m': 3.4,
      'wind_gusts_10m': 7.8,
      'wind_direction_10m': 238,
      'pressure_msl': 1016.4,
      'precipitation': 0.0,
      'cloud_cover': 62,
      'weather_code': 2,
    },
    'hourly': {
      'time': casy,
      'temperature_2m': [for (var i = 0; i < casy.length; i++) double.parse(tep(i).toStringAsFixed(1))],
      'wind_speed_10m': [for (var i = 0; i < casy.length; i++) 2.2 + 1.6 * math.sin(i / 5)],
      'wind_gusts_10m': [for (var i = 0; i < casy.length; i++) 5.5 + 2.5 * math.sin(i / 5)],
      'wind_direction_10m': [for (var i = 0; i < casy.length; i++) 220 + i * 2],
      'pressure_msl': [for (var i = 0; i < casy.length; i++) 1013.8 + i * 0.25],
      'precipitation': [for (var i = 0; i < casy.length; i++) i > 20 && i < 25 ? 0.3 : 0.0],
      'precipitation_probability': [for (var i = 0; i < casy.length; i++) i > 18 && i < 27 ? 45 : 5],
      'cloud_cover': [for (var i = 0; i < casy.length; i++) i < 10 ? 60 : 85],
      'weather_code': [for (var i = 0; i < casy.length; i++) i > 20 && i < 25 ? 61 : (i < 10 ? 2 : 3)],
    },
  });
}

const _honitbaGeojson =
    '{"type":"Polygon","coordinates":[[[15.770,49.610],[15.792,49.604],[15.818,49.607],[15.834,49.618],'
    '[15.829,49.634],[15.806,49.641],[15.781,49.637],[15.768,49.624],[15.770,49.610]]]}';

Future<Map<String, int>> _naplnDatabazi(Databaze db) async {
  final ted = DateTime.now();
  final den = DateTime(ted.year, ted.month, ted.day);
  final h = await db.ulozHonitbu(
    nazev: 'Bukový vrch',
    kod: '6107310021',
    hraniceGeojson: _honitbaGeojson,
    vymeraHa: 1184,
    uzivatelNazev: 'Myslivecký spolek Bukový vrch, z. s.',
    uzivatelAdresa: 'Lesní 12, Bukovina',
    uzivatelPsc: '588 01',
    uzivatelIc: '12345678',
  );
  await db.upravHonitbu(h, const HonitbyCompanion(okres: Value('Jihlava'), barva: Value(0xFFCE9240)));

  final posed = await db.pridejZarizeni(typ: TypZarizeni.posed, nazev: 'Posed U Buku', lat: 49.62, lon: 15.80);
  final vnad = await db.pridejZarizeni(
    typ: TypZarizeni.vnadiste,
    nazev: 'Vnadiště Pasečná',
    lat: 49.625,
    lon: 15.81,
    poznamka: 'Přístup od lesní cesty, auto nechat u závory.',
  );
  await db.upravZarizeni(
    vnad,
    const ZarizeniTabulkaCompanion(denniSpotreba: Value(2.5), jednotka: Value('kg'), honitbaId: Value(1)),
  );
  final krm = await db.pridejZarizeni(typ: TypZarizeni.krmelec, nazev: 'Krmelec Pod Skalou', lat: 49.615, lon: 15.79);
  await db.upravZarizeni(krm, const ZarizeniTabulkaCompanion(denniSpotreba: Value(4), jednotka: Value('kg')));
  final sl = await db.pridejZarizeni(typ: TypZarizeni.slanisko, nazev: 'Slanisko Na Pasece', lat: 49.63, lon: 15.82);
  await db.pridejZarizeni(typ: TypZarizeni.kaliste, nazev: 'Kaliště u potoka', lat: 49.612, lon: 15.815);
  await db.pridejZarizeni(typ: TypZarizeni.fotopast, nazev: 'Fotopast Pasečná', lat: 49.626, lon: 15.808);
  await db.pridejZarizeni(typ: TypZarizeni.napajedlo, nazev: 'Studánka', lat: 49.633, lon: 15.795);

  Future<void> dopln(int z, int dnyZpet, String mat, double mn, [double? zbytek]) => db.ulozDoplneni(
    DoplneniTabulkaCompanion.insert(
      zarizeniId: z,
      datum: den.subtract(Duration(days: dnyZpet)),
      material: mat,
      mnozstvi: mn,
      zbytek: Value(zbytek),
    ),
  );
  await dopln(vnad, 6, 'Kukuřice', 20, 3);
  await dopln(vnad, 14, 'Kukuřice', 25);
  await dopln(krm, 2, 'Seno', 30);
  await dopln(krm, 9, 'Jadrné krmivo', 15, 2);
  await dopln(sl, 40, 'Sůl', 5);

  await db.pridejPlomby(serie: 'JI', od: '0412', doCisla: '0421', rok: ted.year, druh: 'Prase divoké');
  await db.pridejPlomby(serie: 'JI', od: '1180', doCisla: '1183', rok: ted.year, druh: 'Srnec obecný');

  final u1 = await db.ulozUlovek(
    UlovkyCompanion.insert(
      honitbaId: Value(h),
      datum: den.subtract(const Duration(days: 1)).add(const Duration(hours: 17, minutes: 42)),
      druh: 'Prase divoké',
      kategorie: const Value('lončák'),
      pohlavi: const Value(Pohlavi.samec),
      hmotnostKg: const Value(46),
      lat: const Value(49.625),
      lon: const Value(15.81),
      plombaId: const Value(1),
      lovec: const Value('Matúš'),
      prohlidkaDatum: Value(den.subtract(const Duration(days: 1)).add(const Duration(hours: 19))),
      proskolenaOsoba: const Value('Jan Novák'),
      proskolenaOsobaCislo: const Value('PO 2214'),
    ),
  );
  await db.ulozVysetreni(
    VysetreniTabulkaCompanion.insert(
      ulovekId: u1,
      odebrano: den.subtract(const Duration(days: 1)).add(const Duration(hours: 19)),
      laborator: const Value('SVÚ Jihlava'),
    ),
  );
  await db.ulozNalozeni(
    NalozeniTabulkaCompanion.insert(
      ulovekId: u1,
      typ: TypNalozeni.vlastniSpotreba,
      datum: den,
      mnozstviKg: const Value(46),
    ),
  );
  final u2 = await db.ulozUlovek(
    UlovkyCompanion.insert(
      honitbaId: Value(h),
      datum: den.subtract(const Duration(days: 12)).add(const Duration(hours: 7, minutes: 15)),
      druh: 'Srnec obecný',
      kategorie: const Value('srna'),
      pohlavi: const Value(Pohlavi.samice),
      hmotnostKg: const Value(17.5),
      plombaId: const Value(11),
      lovec: const Value('Matúš'),
    ),
  );
  await db.ulozNalozeni(
    NalozeniTabulkaCompanion.insert(
      ulovekId: u2,
      typ: TypNalozeni.vykup,
      datum: den.subtract(const Duration(days: 11)),
      odberatel: const Value('Zvěřina Vysočina s. r. o.'),
      mnozstviKg: const Value(17.5),
      cenaKc: const Value(1225),
    ),
  );
  await db.ulozUlovek(
    UlovkyCompanion.insert(
      honitbaId: Value(h),
      datum: den.subtract(const Duration(days: 20)).add(const Duration(hours: 21, minutes: 5)),
      druh: 'Liška obecná',
      pohlavi: const Value(Pohlavi.samec),
      lovec: const Value('Matúš'),
    ),
  );

  Future<void> doklad(TypDokladu t, String? cislo, String? vydal, DateTime? od, DateTime? konec) => db.ulozDoklad(
    DokladyCompanion.insert(
      typ: t,
      cislo: Value(cislo),
      vydal: Value(vydal),
      platnostOd: Value(od),
      platnostDo: Value(konec),
    ),
  );
  await doklad(
    TypDokladu.pojisteni,
    'POJ-8812044',
    'Kooperativa',
    DateTime(ted.year, 1, 15),
    DateTime(ted.year + 1, 1, 14),
  );
  await doklad(TypDokladu.loveckyListek, 'LL 004512', 'MěÚ Jihlava', DateTime(2022, 3, 1), DateTime(2032, 2, 28));
  await doklad(TypDokladu.zbrojniPrukaz, 'ZP AB 123456', 'Policie ČR', DateTime(2021, 6, 1), DateTime(2031, 5, 31));
  await doklad(
    TypDokladu.povolenka,
    '17/2026',
    'MS Bukový vrch',
    DateTime(ted.year, 4, 1),
    den.add(const Duration(days: 9)),
  );
  await doklad(TypDokladu.vypisZo, null, 'Policie ČR (CRZ)', den.subtract(const Duration(days: 30)), null);
  return {'ulovek': u1, 'vnadiste': vnad, 'honitba': h};
}

/// Schéma krajiny místo skutečné mapy (MapLibre v testu nevykreslí dlaždice).
class _SchemaMapy extends StatelessWidget {
  const _SchemaMapy({required this.svetla});
  final bool svetla;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _MapaMalir(svetla), size: Size.infinite);
}

class _MapaMalir extends CustomPainter {
  _MapaMalir(this.svetla);
  final bool svetla;

  @override
  void paint(Canvas c, Size s) {
    Color b(int argb) {
      final x = Color(argb);
      return svetla ? x : Color.lerp(x, const Color(0xFF000000), 0.18)!;
    }

    c.drawRect(Offset.zero & s, Paint()..color = b(0xFFF2EFE4));
    final les = Paint()..color = b(0xFFCFE0BC);
    final pole = Paint()..color = b(0xFFF6F1D6);
    Path tvar(List<Offset> body) {
      final p = Path()..moveTo(body.first.dx * s.width, body.first.dy * s.height);
      for (final o in body.skip(1)) {
        p.lineTo(o.dx * s.width, o.dy * s.height);
      }
      return p..close();
    }

    c.drawPath(tvar(const [Offset(0, 0.05), Offset(.55, 0), Offset(.7, .22), Offset(.45, .42), Offset(0, .38)]), les);
    c.drawPath(tvar(const [Offset(.6, .5), Offset(1, .45), Offset(1, .9), Offset(.7, .85), Offset(.55, .7)]), les);
    c.drawPath(tvar(const [Offset(.05, .5), Offset(.45, .48), Offset(.5, .75), Offset(.1, .8)]), pole);
    // vrstevnice
    final vrst = Paint()
      ..color = b(0xFFD9B98A).withValues(alpha: .7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 6; i++) {
      c.drawOval(
        Rect.fromCenter(center: Offset(s.width * .3, s.height * .2), width: 90.0 + i * 46, height: 60.0 + i * 34),
        vrst,
      );
    }
    // potok
    final voda = Paint()
      ..color = b(0xFF7FB2DD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    c.drawPath(
      Path()
        ..moveTo(0, s.height * .62)
        ..cubicTo(s.width * .3, s.height * .55, s.width * .5, s.height * .8, s.width, s.height * .72),
      voda,
    );
    // cesty
    final cesta = Paint()
      ..color = b(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final okraj = Paint()
      ..color = b(0xFFBDB6A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    final silnice = Path()
      ..moveTo(s.width * .15, s.height)
      ..cubicTo(s.width * .3, s.height * .6, s.width * .7, s.height * .4, s.width * .85, 0);
    c
      ..drawPath(silnice, okraj)
      ..drawPath(silnice, cesta);
    final lesni = Paint()
      ..color = b(0xFF9A8A6A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    c.drawPath(
      Path()
        ..moveTo(0, s.height * .3)
        ..quadraticBezierTo(s.width * .4, s.height * .25, s.width * .62, s.height * .5),
      lesni,
    );
    // hranice honitby
    final hranice = tvar(const [
      Offset(.1, .18),
      Offset(.55, .1),
      Offset(.9, .2),
      Offset(.92, .55),
      Offset(.7, .72),
      Offset(.3, .7),
      Offset(.08, .5),
    ]);
    c
      ..drawPath(hranice, Paint()..color = const Color(0xFFCE9240).withValues(alpha: .12))
      ..drawPath(
        hranice,
        Paint()
          ..color = const Color(0xFFCE9240)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    // body zařízení (kruh v barvě typu s bílým okrajem, jako vrstva v MapLibre)
    for (final (t, x, y) in [
      (TypZarizeni.posed, .42, .36),
      (TypZarizeni.vnadiste, .6, .3),
      (TypZarizeni.krmelec, .3, .55),
      (TypZarizeni.slanisko, .75, .42),
      (TypZarizeni.kaliste, .5, .6),
      (TypZarizeni.fotopast, .64, .34),
      (TypZarizeni.napajedlo, .22, .3),
    ]) {
      final o = Offset(s.width * x, s.height * y);
      c
        ..drawCircle(o, 9, Paint()..color = const Color(0xFFFFFFFF))
        ..drawCircle(o, 7, Paint()..color = t.barva);
    }
    // moje poloha
    final ja = Offset(s.width * .48, s.height * .46);
    c
      ..drawCircle(ja, 22, Paint()..color = const Color(0xFF2F80ED).withValues(alpha: .18))
      ..drawCircle(ja, 9, Paint()..color = const Color(0xFFFFFFFF))
      ..drawCircle(ja, 7, Paint()..color = const Color(0xFF2F80ED));
  }

  @override
  bool shouldRepaint(_MapaMalir o) => o.svetla != svetla;
}

/// Stavový řádek Androidu (jen pro realistický náhled).
class _StavovyRadek extends StatelessWidget {
  const _StavovyRadek({required this.svetly});
  final bool svetly;

  @override
  Widget build(BuildContext context) {
    final barva = svetly ? const Color(0xFF1A1A1A) : const Color(0xFFF0F0F0);
    final styl = TextStyle(fontFamily: 'NotoSans', fontSize: 13, fontWeight: FontWeight.w500, color: barva);
    return IgnorePointer(
      child: SizedBox(
        height: 33,
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Text(DateFormat.Hm('cs').format(DateTime.now()), style: styl),
                const Spacer(),
                Icon(Icons.signal_cellular_alt, size: 15, color: barva),
                const SizedBox(width: 4),
                Icon(Icons.wifi, size: 15, color: barva),
                const SizedBox(width: 4),
                Icon(Icons.battery_5_bar, size: 15, color: barva),
                Text(' 78 %', style: styl.copyWith(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Scena {
  const _Scena(this.id, this.nazev, this.popis, this.priprav, {this.celaDelka = true, this.obrazovka});
  final String id;
  final String nazev;
  final String popis;
  final Future<void> Function(WidgetTester t, GoRouter r, Map<String, int> ids) priprav;
  final bool celaDelka;

  /// Typ obrazovky, ve které se hledá hlavní posuvný seznam.
  final Type? obrazovka;
}

Future<void> _usadit(WidgetTester t, {int kola = 8}) async {
  for (var i = 0; i < kola; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 120));
  }
}

BuildContext _ctx(WidgetTester t, Type typ) => t.element(find.byType(typ).last);

Future<void> _jdi(WidgetTester t, GoRouter r, String cesta) async {
  r.go(cesta);
  await _usadit(t);
}

Future<void> _tapText(WidgetTester t, String text) async {
  await t.tap(find.text(text).last, warnIfMissed: false);
  await _usadit(t);
}

ThemeData _tema(ThemeData t, {required bool mapa}) => t.copyWith(
  scaffoldBackgroundColor: mapa ? Colors.transparent : null,
  textTheme: t.textTheme.apply(fontFamilyFallback: const ['NotoColorEmoji']),
);

class _Poloha extends StavPolohyController {
  @override
  StavPolohy build() => StavPolohy.povoleno;
  @override
  Future<bool> pozadej() async => true;
}

final _sceny = <_Scena>[
  _Scena(
    '01-mapa',
    'Mapa',
    'Hlavní obrazovka. Mapový podklad je v náhledu nahrazen schématem (skutečně: turistická mapa, ZTM ČÚZK nebo ortofoto). Hranice honitby v barvě honitby, body zařízení jako barevné kruhy.',
    (t, r, _) => _jdi(t, r, '/mapa'),
    celaDelka: false,
  ),
  _Scena('02-mapa-vrstvy', 'Mapa · Vrstvy', 'Volba mapového podkladu a vrstev.', (t, r, _) async {
    await _jdi(t, r, '/mapa');
    ukazVrstvy(_ctx(t, MapaScreen));
    await _usadit(t);
  }, celaDelka: false),
  _Scena('03-mapa-novy-bod', 'Mapa · Nové místo', 'Dlouhý stisk na mapě: přidání posedu, vnadiště a dalších míst.', (
    t,
    r,
    _,
  ) async {
    await _jdi(t, r, '/mapa');
    ukazNovyBod(_ctx(t, MapaScreen), lat: 49.621, lon: 15.803);
    await _usadit(t);
  }, celaDelka: false),
  _Scena(
    '04-mapa-detail-zarizeni',
    'Mapa · Detail zařízení',
    'Klepnutí na bod: vnadiště s historií doplnění a odhadem dalšího doplnění.',
    (t, r, ids) async {
      await _jdi(t, r, '/mapa');
      final db = ProviderScope.containerOf(_ctx(t, MapaScreen)).read(databazeProvider);
      final z = (await t.runAsync(() => db.select(db.zarizeniTabulka).get()))!
          .firstWhere((z) => z.id == ids['vnadiste']);
      ukazDetailZarizeni(_ctx(t, MapaScreen), z);
      await _usadit(t);
    },
    celaDelka: false,
  ),
  _Scena('05-mapa-honitba', 'Mapa · Honitba', 'Klepnutí do uložené honitby.', (t, r, ids) async {
    await _jdi(t, r, '/mapa');
    final db = ProviderScope.containerOf(_ctx(t, MapaScreen)).read(databazeProvider);
    final h = (await t.runAsync(() => db.select(db.honitby).get()))!.first;
    ukazUlozenouHonitbu(_ctx(t, MapaScreen), h);
    await _usadit(t);
  }, celaDelka: false),
  _Scena(
    '06-dnes',
    'Dnes',
    'Přehled dne v blocích: počasí, vítr, slunce, měsíc, co lze dnes lovit, doplňování.',
    (t, r, _) => _jdi(t, r, '/dnes'),
    obrazovka: DnesScreen,
  ),
  _Scena('07-zaznam', 'Záznam (+)', 'Prostřední tlačítko spodní lišty: rychlý záznam.', (t, r, _) async {
    await _jdi(t, r, '/dnes');
    ukazZaznam(_ctx(t, DnesScreen));
    await _usadit(t);
  }, celaDelka: false),
  _Scena('08-doplneni-vyber', 'Záznam · Doplnění – výběr místa', 'Výběr zařízení, které se doplňuje.', (t, r, _) async {
    await _jdi(t, r, '/dnes');
    vyberZarizeniKDoplneni(_ctx(t, DnesScreen));
    await _usadit(t);
  }, celaDelka: false),
  _Scena('09-doplneni-formular', 'Záznam · Doplnění – zápis', 'Zápis doplnění vnadiště.', (t, r, ids) async {
    await _jdi(t, r, '/dnes');
    final db = ProviderScope.containerOf(_ctx(t, DnesScreen)).read(databazeProvider);
    final z = (await t.runAsync(() => db.select(db.zarizeniTabulka).get()))!.firstWhere((z) => z.id == ids['vnadiste']);
    zapisDoplneni(_ctx(t, DnesScreen), z);
    await _usadit(t);
  }, celaDelka: false),
  _Scena('10-denik', 'Deník', 'Úlovky a stav zařízení.', (t, r, _) => _jdi(t, r, '/denik'), obrazovka: DenikScreen),
  _Scena(
    '11-ulovek-novy',
    'Deník · Nový úlovek',
    'Formulář úlovku (druh, kategorie, plomba, prohlídka).',
    (t, r, _) => _jdi(t, r, '/denik/ulovek/novy'),
  ),
  _Scena(
    '12-ulovek-detail',
    'Deník · Detail úlovku',
    'Úlovek s plombou, vyšetřením na trichinely a naložením.',
    (t, r, ids) => _jdi(t, r, '/denik/ulovek/${ids['ulovek']}'),
    obrazovka: UlovekDetail,
  ),
  _Scena('13-ulovek-vysetreni', 'Úlovek · Vyšetření', 'Zápis vyšetření na trichinely a protokolu.', (t, r, ids) async {
    await _jdi(t, r, '/denik/ulovek/${ids['ulovek']}');
    ukazVysetreni(_ctx(t, UlovekDetail), ulovekId: ids['ulovek']!);
    await _usadit(t);
  }, celaDelka: false),
  _Scena('14-ulovek-nalozeni', 'Úlovek · Naložení', 'Vlastní spotřeba, prodej v kůži, výkup, likvidace.', (
    t,
    r,
    ids,
  ) async {
    await _jdi(t, r, '/denik/ulovek/${ids['ulovek']}');
    final db = ProviderScope.containerOf(_ctx(t, UlovekDetail)).read(databazeProvider);
    final u = (await t.runAsync(() => db.select(db.ulovky).get()))!.firstWhere((u) => u.id == ids['ulovek']);
    ukazNalozeni(_ctx(t, UlovekDetail), ulovek: u);
    await _usadit(t);
  }, celaDelka: false),
  _Scena(
    '15-svu',
    'Deník · Objednávka vyšetření SVÚ',
    'Generování žádosti o vyšetření pro Státní veterinární ústav.',
    (t, r, ids) => _jdi(t, r, '/denik/svu?ulovek=${ids['ulovek']}'),
  ),
  _Scena('16-vice', 'Více', 'Rozcestník dalších funkcí a nastavení.', (t, r, _) => _jdi(t, r, '/vice')),
  _Scena(
    '17-honitby',
    'Více · Honitby',
    'Uložené honitby z NLI s údaji uživatele honitby.',
    (t, r, _) => _jdi(t, r, '/vice/honitby'),
    obrazovka: HonitbyScreen,
  ),
  _Scena('18-hledat-honitbu', 'Honitby · Hledat honitbu', 'Vyhledání honitby v registru NLI.', (t, r, _) async {
    await _jdi(t, r, '/vice/honitby');
    hledatHonitbu(_ctx(t, HonitbyScreen));
    await _usadit(t);
  }, celaDelka: false),
  _Scena(
    '19-doklady',
    'Více · Doklady',
    'Lovecký lístek, povolenka, pojištění, zbrojní průkaz, výpis ZO s hlídáním platnosti.',
    (t, r, _) => _jdi(t, r, '/vice/doklady'),
    obrazovka: DokladyScreen,
  ),
  _Scena('20-doklad-novy', 'Doklady · Nový doklad', 'Formulář dokladu.', (t, r, _) async {
    await _jdi(t, r, '/vice/doklady');
    upravDoklad(_ctx(t, DokladyScreen));
    await _usadit(t);
  }, celaDelka: false),
  _Scena(
    '21-plomby',
    'Více · Plomby',
    'Evidence plomb a jejich přiřazení k úlovkům.',
    (t, r, _) => _jdi(t, r, '/vice/plomby'),
    obrazovka: PlombyScreen,
  ),
  _Scena(
    '22-doby-lovu',
    'Více · Doby lovu',
    'Co lze dnes lovit podle vyhlášky 245/2002 Sb.',
    (t, r, _) => _jdi(t, r, '/vice/doby-lovu'),
  ),
  _Scena(
    '23-offline',
    'Více · Offline mapy',
    'Stažení mapy pro práci bez signálu.',
    (t, r, _) => _jdi(t, r, '/vice/offline'),
  ),
  _Scena(
    '24-vzhled',
    'Více · Vzhled',
    'Volba motivu: tmavý, noční červený, denní.',
    (t, r, _) => _jdi(t, r, '/vice/vzhled'),
  ),
  _Scena(
    '25-o-aplikaci',
    'Více · O aplikaci',
    'Informace o aplikaci a zdrojích dat.',
    (t, r, _) => _jdi(t, r, '/vice/o-aplikaci'),
  ),
];

double _rozsah(WidgetTester t, Type? obrazovka) {
  var nejvic = 0.0;
  final kde = obrazovka == null
      ? find.byType(Scrollable)
      : find.descendant(of: find.byType(obrazovka).last, matching: find.byType(Scrollable));
  for (final e in kde.evaluate()) {
    final s = (e as StatefulElement).state as ScrollableState;
    if (s.position.axis != Axis.vertical || !s.position.hasContentDimensions) continue;
    // jen viditelné (aktuální větev shellu)
    final ro = e.renderObject as RenderBox?;
    if (ro == null || !ro.attached || !ro.hasSize) continue;
    if (!t.any(find.byElementPredicate((x) => x == e).hitTestable())) continue;
    nejvic = math.max(nejvic, s.position.maxScrollExtent);
  }
  return nejvic;
}

void main() {
  testWidgets('export UI', (tester) async {
    final puvodniChyba = FlutterError.onError;
    final puvodniWidget = ErrorWidget.builder;
    await initializeDateFormatting('cs');
    await _pismo('NotoSans', [
      'assets/fonts/NotoSans-Regular.ttf',
      'assets/fonts/NotoSans-Medium.ttf',
      'assets/fonts/NotoSans-Bold.ttf',
    ]);
    await _pismo('NotoSerifDisplay', ['assets/fonts/NotoSerifDisplay-SemiBold.ttf']);
    await _pismo('NotoColorEmoji', ['/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf']);
    await _pismo('InterThin', ['assets/fonts/Inter-Thin.ttf']);
    await _pismo('MaterialIcons', ['/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);

    // Offline mapy: prázdný seznam stažených oblastí místo chyby kanálu.
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.maplibre_gl.MapLibreGlobalHostApi.getListOfRegions',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[<Object?>[]]),
    );
    // Platformní pohled mapy (AndroidView) v testu jen předstíráme.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform_views, (c) async {
      final a = c.arguments;
      return switch (c.method) {
        'create' => 1,
        'resize' => {'width': (a as Map)['width'], 'height': a['height']},
        _ => null,
      };
    });
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('huntxp/okno'),
      (_) async => 0.0,
    );
    final filtr = Platform.environment['SCENY'];
    final motivy = (Platform.environment['MOTIVY'] ?? 'tmavy,denni,nocni').split(',');
    final manifest = <String, dynamic>{
      'zarizeni': 'Samsung Galaxy S25, 1080 × 2340 px (360 × 780 dp, 3×)',
      'vytvoreno': DateTime.now().toIso8601String(),
      'sceny': [
        for (final s in _sceny) {'id': s.id, 'nazev': s.nazev, 'popis': s.popis},
      ],
      'soubory': <String, dynamic>{},
    };

    for (final motivNazev in motivy) {
      final motiv = Motiv.values.byName(motivNazev);
      for (final sc in _sceny) {
        if (filtr != null && !filtr.split(',').any(sc.id.startsWith)) continue;
        SharedPreferences.setMockInitialValues({'motiv': motiv.name});
        final prefs = await SharedPreferences.getInstance();
        final db = Databaze(NativeDatabase.memory());
        final ids = (await tester.runAsync(() => _naplnDatabazi(db)))!;
        final router = vytvorRouter();
        final klic = GlobalKey();
        final svetly = motiv == Motiv.denni;

        // Mapa v testu nevykreslí dlaždice: chybový widget nahradíme schématem.
        FlutterError.onError = (d) {
          if (Platform.environment['LADIT'] != null)
            print(d.toString().substring(0, math.min(1500, d.toString().length)));
          if (!d.toString().contains('maplibre') &&
              !d.toString().contains('MapLibre') &&
              !d.toString().contains('MissingPlugin')) {
            // ignore: avoid_print
            print('[${sc.id}/${motiv.name}] ${d.exceptionAsString().split('\n').first}');
          }
        };

        Future<void> nastavVysku(double px) async {
          tester.view.physicalSize = Size(_sirka, px);
          tester.view.devicePixelRatio = _pomer;
          tester.view.padding = const FakeViewPadding(top: 99, bottom: 48);
          tester.view.viewPadding = const FakeViewPadding(top: 99, bottom: 48);
        }

        await nastavVysku(_vyska);
        await tester.pumpWidget(
          RepaintBoundary(
            key: klic,
            child: ProviderScope(
              overrides: [
                nastaveniProvider.overrideWithValue(prefs),
                stavPolohyProvider.overrideWith(_Poloha.new),
                posledniPolohaProvider.overrideWith((ref) async => (lat: 49.62, lon: 15.80)),
                databazeProvider.overrideWithValue(db),
                meteoKlientProvider.overrideWithValue(
                  MeteoKlient(klient: MockClient((_) async => http.Response(_meteo(DateTime.now().toUtc()), 200))),
                ),
                nliKlientProvider.overrideWithValue(NliKlient(klient: MockClient((_) async => http.Response('', 503)))),
              ],
              child: Consumer(
                builder: (context, ref, _) => MaterialApp.router(
                  debugShowCheckedModeBanner: false,
                  theme: _tema(
                    motivPro(ref.watch(motivProvider)),
                    mapa: sc.id.startsWith('0') && int.parse(sc.id.substring(0, 2)) <= 5,
                  ),
                  routerConfig: router,
                  locale: const Locale('cs'),
                  supportedLocales: const [Locale('cs')],
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  builder: (c, child) => Stack(
                    children: [
                      if (sc.id.startsWith('0') && int.parse(sc.id.substring(0, 2)) <= 5) ...[
                        Positioned.fill(child: _SchemaMapy(svetla: svetly)),
                        if (motiv == Motiv.nocni) const Positioned.fill(child: ColoredBox(color: Color(0xA6300000))),
                      ],
                      child!,
                      Positioned(top: 0, left: 0, right: 0, child: _StavovyRadek(svetly: svetly)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await _usadit(tester);
        await sc.priprav(tester, router, ids);
        await _usadit(tester, kola: 6);

        if (sc.celaDelka) {
          for (var i = 0; i < 3; i++) {
            final r = _rozsah(tester, sc.obrazovka);
            if (r < 1) break;
            await nastavVysku(tester.view.physicalSize.height + r * _pomer);
            await _usadit(tester, kola: 4);
          }
        }

        final ro = klic.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final obr = (await tester.runAsync(() => ro.toImage(pixelRatio: _pomer)))!;
        final data = (await tester.runAsync(() => obr.toByteData(format: ui.ImageByteFormat.png)))!;
        final soubor = File('${_vystup.path}/${motiv.name}/${sc.id}.png')..createSync(recursive: true);
        soubor.writeAsBytesSync(data.buffer.asUint8List());
        (manifest['soubory'] as Map<String, dynamic>)['${motiv.name}/${sc.id}'] = {
          'sirka': obr.width,
          'vyska': obr.height,
        };
        // ignore: avoid_print
        print('ulozeno ${soubor.path} ${obr.width}×${obr.height}');

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
        router.dispose();
        FlutterError.onError = puvodniChyba;
        ErrorWidget.builder = puvodniWidget;
        tester.takeException();
      }
    }
    File('${_vystup.path}/manifest.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
    tester.view.reset();
  }, timeout: const Timeout(Duration(minutes: 20)));
}
