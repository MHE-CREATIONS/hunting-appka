import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lovecka_appka/core/astro/slunce.dart';
import 'package:lovecka_appka/core/fourier.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/vitr/oblast.dart';
import 'package:lovecka_appka/data/vitr/predpoved_vetru.dart';
import 'package:lovecka_appka/data/vitr/proudeni.dart';
import 'package:lovecka_appka/data/vitr/vitr_mezipamet.dart';
import 'package:lovecka_appka/data/vitr/vyskopis.dart';
import 'package:lovecka_appka/features/mapa/vitr_stav.dart';
import 'package:lovecka_appka/features/mapa/vitr_vrstva.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show CameraPosition, LatLng;
import 'package:material_ui/material_ui.dart' show Size;

const n = OblastVetru.bodu;
const dobren = (lat: 50.497, lon: 14.54);
final vyrezDobren = Vyrez.kolem(dobren, km: 2);
final oblast = OblastVetru.pro(vyrezDobren)!;

/// Terén daný funkcí vzdálenosti v metrech od středu území (x na východ, y na jih).
TerenVetru teren(double Function(double x, double y) vyska, {double Function(double x, double y)? les}) {
  final b = oblast.bunkaM;
  Float32List mrizka(double Function(double, double) f) => Float32List.fromList([
    for (var y = 0; y < n; y++)
      for (var x = 0; x < n; x++) f((x + 0.5 - n / 2) * b, (y + 0.5 - n / 2) * b),
  ]);
  return pripravTeren((vyska: mrizka(vyska), porost: mrizka(les ?? (_, _) => 0), bunkaM: b));
}

/// Zatažené poledne: žádné proudění po svahu.
PodminkyVetru zatazeno(double ms, double smer) => PodminkyVetru(
  cas: DateTime.utc(2026, 12, 28, 6, 30),
  rychlost: List.filled(9, ms),
  smer: List.filled(9, smer),
  oblacnost: 1,
);

PodminkyVetru jasnaNoc(double ms) => PodminkyVetru(
  cas: DateTime.utc(2026, 12, 28, 21),
  rychlost: List.filled(9, ms),
  smer: List.filled(9, 270),
  oblacnost: 0,
);

/// Vítr [x], [y] metrů od středu území.
({double x, double y, double ms}) v(PoleVetru p, double x, double y) {
  final w = p.vMrizce(n / 2 + x / oblast.bunkaM, n / 2 + y / oblast.bunkaM)!;
  return (x: w.x, y: w.y, ms: math.sqrt(w.x * w.x + w.y * w.y));
}

/// TIFF ve tvaru, v jakém ho posílá ČÚZK: dlaždice 128 × 128 bez komprese.
Uint8List tiff(Float32List data) {
  const dlazdic = 4, bajtu = 128 * 128 * 4;
  final znacky = <(int, int, List<int>)>[
    (256, 3, [n]),
    (257, 3, [n]),
    (258, 3, [32]),
    (259, 3, [1]),
    (277, 3, [1]),
    (322, 3, [128]),
    (323, 3, [128]),
    (324, 4, []),
    (339, 3, [3]),
  ];
  final poAdresari = 8 + 2 + znacky.length * 12 + 4;
  final zacatekDat = poAdresari + dlazdic * 4;
  final b = ByteData(zacatekDat + dlazdic * bajtu);
  b.setUint16(0, 0x4949);
  b.setUint16(2, 42, Endian.little);
  b.setUint32(4, 8, Endian.little);
  b.setUint16(8, znacky.length, Endian.little);
  for (final (i, (znacka, typ, hodnoty)) in znacky.indexed) {
    final p = 10 + i * 12;
    b.setUint16(p, znacka, Endian.little);
    b.setUint16(p + 2, typ, Endian.little);
    b.setUint32(p + 4, hodnoty.isEmpty ? dlazdic : 1, Endian.little);
    if (hodnoty.isEmpty) {
      b.setUint32(p + 8, poAdresari, Endian.little);
    } else {
      b.setUint16(p + 8, hodnoty.first, Endian.little);
    }
  }
  for (var d = 0; d < dlazdic; d++) {
    b.setUint32(poAdresari + d * 4, zacatekDat + d * bajtu, Endian.little);
    for (var i = 0; i < 128 * 128; i++) {
      final x = d % 2 * 128 + i % 128, y = d ~/ 2 * 128 + i ~/ 128;
      b.setFloat32(zacatekDat + d * bajtu + i * 4, data[y * n + x], Endian.little);
    }
  }
  return b.buffer.asUint8List();
}

/// Odpověď Open-Meteo pro devět míst, vítr zesiluje o 0,1 m/s za hodinu.
String odpoved(DateTime od, {int hodin = 48}) {
  final zacatek = DateTime.utc(od.toUtc().year, od.toUtc().month, od.toUtc().day, od.toUtc().hour);
  return jsonEncode([
    for (var m = 0; m < 9; m++)
      {
        'hourly': {
          'time': [for (var h = 0; h < hodin; h++) zacatek.millisecondsSinceEpoch ~/ 1000 + h * 3600],
          'wind_speed_10m': [for (var h = 0; h < hodin; h++) 3 + h / 10],
          'wind_direction_10m': List.filled(hodin, 270),
          'cloud_cover': List.filled(hodin, 100),
        },
      },
  ]);
}

void main() {
  group('Fourierova transformace', () {
    test('tam a zpět vrátí původní data', () {
      final r = math.Random(1);
      final re = Float64List.fromList([for (var i = 0; i < 256; i++) r.nextDouble()]);
      final im = Float64List(256), puvodni = Float64List.fromList(re);
      fourier2d(re, im, 16);
      expect(re[0], closeTo(puvodni.reduce((a, b) => a + b), 1e-9));
      fourier2d(re, im, 16, zpet: true);
      for (var i = 0; i < 256; i++) {
        expect(re[i], closeTo(puvodni[i], 1e-12));
        expect(im[i], closeTo(0, 1e-12));
      }
    });
  });

  group('území', () {
    test('mřížka a souřadnice jsou navzájem inverzní, buňka má asi 25 m', () {
      final g = oblast.mrizka(dobren);
      final s = oblast.souradnice(g.x, g.y);
      expect(s.lat, closeTo(dobren.lat, 1e-9));
      expect(s.lon, closeTo(dobren.lon, 1e-9));
      expect(oblast.bunkaM, closeTo(25, 0.5));
      expect(oblast.pokryva(vyrezDobren), isTrue);
      expect(OblastVetru.zKlice(oblast.klic), oblast);
    });

    test('větší výřez dostane hrubší území, příliš oddálená mapa žádné', () {
      expect(OblastVetru.pro(Vyrez.kolem(dobren, km: 4))!.uroven, 1);
      expect(OblastVetru.pro(Vyrez.kolem(dobren, km: 8))!.uroven, 2);
      expect(OblastVetru.pro(Vyrez.kolem(dobren, km: 40)), isNull);
    });
  });

  test('poloha slunce: poledne na jihu, večer pod obzorem na západě', () {
    final den = DateTime.utc(2026, 6, 21);
    final casy = vypoctiSlunce(den, dobren.lat, dobren.lon);
    final poledne = polohaSlunce(casy.poledne, dobren.lat, dobren.lon);
    expect(poledne.azimut, closeTo(180, 1));
    expect(poledne.vyska, closeTo(90 - dobren.lat + 23.44, 0.5));
    final zapad = polohaSlunce(casy.zapad!, dobren.lat, dobren.lon);
    expect(zapad.vyska, closeTo(-0.8, 0.5));
    expect(zapad.azimut, inInclusiveRange(300, 320));
  });

  group('proudění', () {
    test('na rovině zůstane vítr z předpovědi, i mezi 350° a 10°', () {
      final rovina = teren((_, _) => 300);
      final p = spoctiVitr(oblast, rovina, zatazeno(4, 270));
      expect(v(p, 0, 0).x, closeTo(4, 0.01));
      expect(v(p, 500, -800).y, closeTo(0, 0.01));
      final sever = PodminkyVetru(
        cas: DateTime.utc(2026, 12, 28, 6, 30),
        rychlost: List.filled(9, 3),
        smer: const [350, 10, 350, 10, 0, 10, 350, 10, 350],
        oblacnost: 1,
      );
      final w = v(spoctiVitr(oblast, rovina, sever), 700, 700);
      expect(w.y, greaterThan(2.8));
      expect(odkud(w.x, w.y), anyOf(lessThan(12), greaterThan(348)));
    });

    test('změna nad zvlněným terénem odpovídá teorii (k · h)', () {
      // Hřbety po 1590 m napříč větru, amplituda 10 m, vejdou se 4 vlny.
      final k = 2 * math.pi / (n * oblast.bunkaM / 4);
      final t = teren((x, _) => 300 + 10 * math.cos(k * x));
      final gxx = t.gxx[(n ~/ 2) * n + n ~/ 2];
      expect(gxx, closeTo(k * 10 * math.exp(-k * 10), 0.004));
    });

    test('hřeben vítr zrychlí, v závětří zeslábne', () {
      // Hřeben sever–jih, 60 m vysoký, vítr od západu.
      final t = teren((x, _) => 300 + 60 * math.exp(-x * x / (2 * 200 * 200)));
      final p = spoctiVitr(oblast, t, zatazeno(5, 270));
      expect(v(p, 0, 0).ms, greaterThan(6));
      expect(v(p, 350, 0).ms, lessThan(3.5));
      expect(v(p, 350, 0).ms, lessThan(v(p, -350, 0).ms));
    });

    test('kopec vítr rozdělí do stran', () {
      final t = teren((x, y) => 300 + 80 * math.exp(-(x * x + y * y) / (2 * 300 * 300)));
      final p = spoctiVitr(oblast, t, zatazeno(5, 270));
      // Na návětrné straně severně od osy se stáčí k severu (y roste na jih).
      expect(v(p, -300, -300).y, lessThan(-0.1));
      expect(v(p, -300, 300).y, greaterThan(0.1));
    });

    test('údolí šikmo k větru ho stočí podél sebe', () {
      // Údolí od jihozápadu k severovýchodu, vítr od západu.
      final t = teren((x, y) {
        final napric = (x + y) / math.sqrt2;
        return 300 - 80 * math.exp(-napric * napric / (2 * 150 * 150));
      });
      final w = v(spoctiVitr(oblast, t, zatazeno(5, 270)), 0, 0);
      expect(w.x, greaterThan(0));
      expect(w.y, lessThan(-0.3));
    });

    test('v lese je vítr slabý, za lesem se postupně vrací', () {
      final t = teren((_, _) => 300, les: (x, _) => x < 0 ? 25 : 0);
      final p = spoctiVitr(oblast, t, zatazeno(5, 270));
      expect(v(p, -500, 0).ms, lessThan(1));
      expect(v(p, 125, 0).ms, inInclusiveRange(1.5, 3.2));
      expect(v(p, 300, 0).ms, inInclusiveRange(2.7, 4));
      expect(v(p, 900, 0).ms, greaterThan(4.5));
      // Opačný vítr louku před lesem nezacloní.
      expect(v(spoctiVitr(oblast, t, zatazeno(5, 90)), 300, 0).ms, greaterThan(4.5));
    });

    test('v klidné jasné noci stéká vzduch po svahu, ve dne na slunci stoupá', () {
      // Svah k jihu, sklon 10 %.
      final t = teren((_, y) => 600 - 0.1 * y);
      final noc = v(spoctiVitr(oblast, t, jasnaNoc(0)), 0, 0);
      expect(noc.y, inInclusiveRange(0.4, 2));
      final den = PodminkyVetru(
        cas: DateTime.utc(2026, 6, 21, 11),
        rychlost: List.filled(9, 0),
        smer: List.filled(9, 0),
        oblacnost: 0,
      );
      expect(v(spoctiVitr(oblast, t, den), 0, 0).y, inInclusiveRange(-2, -0.3));
      // Silný vítr stékání přebije.
      final silny = v(spoctiVitr(oblast, t, jasnaNoc(10)), 0, 0);
      expect(silny.y.abs(), lessThan(0.15 * silny.x));
    });

    test('studený vzduch teče i po dně údolí směrem dolů', () {
      // Údolí klesá k východu o 3 %.
      final t = teren((x, y) => 400 - 0.03 * x + 60 * (1 - math.exp(-y * y / (2 * 200 * 200))));
      final w = v(spoctiVitr(oblast, t, jasnaNoc(0)), 0, 0);
      expect(w.x, greaterThan(0.4));
      expect(w.y.abs(), lessThan(0.1));
    });
  });

  group('výškopis', () {
    test('přečte dlaždicový TIFF a rozdíl povrchu a terénu je porost', () async {
      final dmr = Float32List.fromList([for (var i = 0; i < n * n; i++) 300 + i % n / 10]);
      final dmp = Float32List.fromList([for (var i = 0; i < n * n; i++) dmr[i] + (i ~/ n < 100 ? 20 : -0.3)]);
      final klient = VyskopisKlient(
        klient: MockClient((r) async => http.Response.bytes(tiff(r.url.path.contains('dmr5g') ? dmr : dmp), 200)),
      );
      final v = (await klient.stahni(oblast))!;
      expect(v.teren[200 * n + 133], closeTo(313.3, 0.01));
      expect(v.porost[50 * n + 7], closeTo(20, 0.01));
      expect(v.porost[200 * n + 7], 0);

      final zpet = Vyskopis.zBajtu(v.doBajtu())!;
      expect(zpet.teren[200 * n + 133], closeTo(313.3, 0.051));
      expect(zpet.porost[50 * n + 7], 20);
    });

    test('chybová odpověď místo obrázku je výjimka', () {
      expect(() => ctiTiff(utf8.encode('{"error":{"code":500}}')), throwsFormatException);
    });

    test('za hranicí doplní sousední výšku, mimo ČR vrátí null', () {
      final zcasti = Float32List.fromList([for (var i = 0; i < n * n; i++) i % n < 60 ? 0 : 700]);
      final v = VyskopisKlient.zModelu(zcasti, zcasti)!;
      expect(v.teren.every((h) => (h - 700).abs() < 0.01), isTrue);
      expect(v.porost.every((h) => h == 0), isTrue);
      expect(VyskopisKlient.zModelu(Float32List(n * n), Float32List(n * n)), isNull);
    });
  });

  test('předpověď: devět míst v jednom dotazu, od právě běžící hodiny', () {
    final u = PredpovedVetruKlient.adresa(oblast);
    expect(u.queryParameters['latitude']!.split(','), hasLength(9));
    expect(u.queryParameters['models'], 'dwd_icon_seamless');
    final ted = DateTime.utc(2026, 12, 28, 10, 40);
    final p = PredpovedVetru.zOpenMeteo(odpoved(DateTime.utc(2026, 12, 28, 8)), ted);
    expect(p.od(ted).first.cas, DateTime.utc(2026, 12, 28, 10));
    expect(p.od(ted).first.rychlost.first, closeTo(3.2, 1e-9));
    expect(p.od(ted).first.oblacnost, closeTo(1, 1e-9));
    expect(p.od(DateTime.utc(2027)), isEmpty);
  });

  group('stav vrstvy', () {
    late Directory slozka;
    setUp(() async => slozka = await Directory.systemTemp.createTemp('vitr'));
    tearDown(() => slozka.delete(recursive: true));

    ProviderContainer kontejner({required bool signal, List<Uri>? dotazy, double vyska = 300}) {
      final klient = MockClient((r) async {
        dotazy?.add(r.url);
        if (!signal) throw http.ClientException('bez signálu');
        return r.url.host.contains('cuzk')
            ? http.Response.bytes(tiff(Float32List(n * n)..fillRange(0, n * n, vyska)), 200)
            : http.Response(odpoved(DateTime.now()), 200);
      });
      final c = ProviderContainer(
        overrides: [
          vyskopisKlientProvider.overrideWithValue(VyskopisKlient(klient: klient)),
          predpovedVetruKlientProvider.overrideWithValue(PredpovedVetruKlient(klient: klient)),
          vitrMezipametProvider.overrideWithValue(VitrMezipamet(koren: () async => slozka)),
        ],
      );
      addTearDown(c.dispose);
      c.listen(vitrProvider, (_, _) {});
      return c;
    }

    test('načte, při malém posunu nic nestahuje, další hodina se jen dopočítá', () async {
      final dotazy = <Uri>[];
      final c = kontejner(signal: true, dotazy: dotazy);
      final o = c.read(vitrProvider.notifier);
      await o.ukaz(vyrezDobren);
      expect(c.read(vitrProvider).faze, FazeVetru.hotovo);
      expect(c.read(vitrProvider).sTerenem, isTrue);
      expect(dotazy, hasLength(3));
      await o.ukaz(Vyrez.kolem((lat: 50.499, lon: 14.542), km: 2));
      expect(dotazy, hasLength(3));

      final predtim = v(c.read(vitrProvider).pole!, 0, 0).ms;
      o.vyberHodinu(20);
      expect(v(c.read(vitrProvider).pole!, 0, 0).ms, closeTo(predtim + 2, 0.05));
      expect(dotazy, hasLength(3));

      await o.ukaz(Vyrez.kolem(dobren, km: 60));
      expect(c.read(vitrProvider).faze, FazeVetru.oddaleno);
      expect(c.read(vitrProvider).pole, isNull);
      // Po návratu zůstane vybraná hodina a vše je z telefonu.
      await o.ukaz(vyrezDobren);
      expect(c.read(vitrProvider).hodina, 20);
      expect(dotazy, hasLength(3));
    });

    test('bez signálu ukáže uloženou předpověď, bez uložené to přizná', () async {
      final prazdny = kontejner(signal: false);
      await prazdny.read(vitrProvider.notifier).ukaz(vyrezDobren);
      expect(prazdny.read(vitrProvider).faze, FazeVetru.bezSpojeni);
      expect(prazdny.read(vitrProvider).pole, isNull);

      await kontejner(signal: true).read(vitrProvider.notifier).ukaz(vyrezDobren);
      final soubor = File('${slozka.path}/vitr/${oblast.klic}.json');
      await soubor.setLastModified(DateTime.now().subtract(const Duration(hours: 5)));
      final c = kontejner(signal: false);
      await c.read(vitrProvider.notifier).ukaz(vyrezDobren);
      expect(c.read(vitrProvider).faze, FazeVetru.bezSpojeni);
      expect(c.read(vitrProvider).pole, isNotNull);
    });

    test('mimo ČR zůstane jen předpověď a stav to řekne', () async {
      final c = kontejner(signal: true, vyska: 0);
      await c.read(vitrProvider.notifier).ukaz(vyrezDobren);
      expect(c.read(vitrProvider).sTerenem, isFalse);
      expect(v(c.read(vitrProvider).pole!, 0, 0).x, closeTo(3, 0.01));
    });

    test('v telefonu zůstane jen omezený počet území', () async {
      final m = VitrMezipamet(koren: () async => slozka);
      for (var i = 0; i < VitrMezipamet.nejvic + 3; i++) {
        await m.ulozPredpoved(OblastVetru(0, i, 0), '[]');
      }
      expect(Directory('${slozka.path}/vitr').listSync(), hasLength(VitrMezipamet.nejvic));
    });
  });

  group('kreslení', () {
    const obrazovka = Size(400, 800);
    CameraPosition kamera({double otoceni = 0}) =>
        CameraPosition(target: LatLng(dobren.lat, dobren.lon), zoom: 14, bearing: otoceni);

    test('převod na obrazovku: střed, sever nahoře, otočení a zpět', () {
      final g = oblast.mrizka(dobren);
      final p = PrevodNaObrazovku(oblast, kamera(), obrazovka);
      expect(p.x(g.x, g.y), closeTo(200, 1e-6));
      expect(p.y(g.x, g.y), closeTo(400, 1e-6));
      // Buňka 25 m má při přiblížení 14 asi 8 bodů (3 m na bod).
      expect(p.bunka, closeTo(8.2, 0.1));
      expect(p.x(g.x + 1, g.y), closeTo(200 + p.bunka, 1e-6));
      expect(p.y(g.x, g.y - 1), closeTo(400 - p.bunka, 1e-6));
      // Mapa otočená východem nahoru.
      final q = PrevodNaObrazovku(oblast, kamera(otoceni: 90), obrazovka);
      expect(q.y(g.x + 1, g.y), closeTo(400 - q.bunka, 1e-6));
      final zpet = q.zpet(q.x(50, 70), q.y(50, 70));
      expect(zpet.x, closeTo(50, 1e-6));
      expect(zpet.y, closeTo(70, 1e-6));
    });
  });
}
