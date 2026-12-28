/// Vítr na mapě: tekoucí čárky nad mapou a panel s vybranou hodinou.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show CameraPosition, MapLibreMapController;
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../core/geo.dart';
import '../../data/meteo/meteo_popisy.dart';
import '../../data/vitr/oblast.dart';
import '../../data/vitr/proudeni.dart';
import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';
import 'mapa_stav.dart';
import 'vitr_stav.dart';

const _vysvetleni = [
  'Čárky ukazují, kam vítr fouká a nese pach. Čím delší, tím je vítr silnější. Panel dole popisuje místo pod křížkem '
      'uprostřed mapy.',
  'Základ je předpověď modelu ICON-D2 (DWD, přes Open-Meteo) s krokem asi 2 km. Aplikace ji přepočítá podle terénu '
      'a výšky lesa z výškopisu ČÚZK: hřebeny, údolí, závětří za kopcem a za lesem, slabší vítr v porostu.',
  'V klidné jasné noci studený vzduch stéká po svazích a údolím dolů, ve dne na slunci stoupá vzhůru. Výpočet to '
      'zahrnuje.',
  'Je to odhad, ne měření. Neukáže víry za hřebenem, nárazy ani proudění na malých mýtinách. Při slabém větru se '
      'směr v terénu mění každou chvíli, na místě si ho vždy ověřte.',
];

/// Hranice barev v m/s.
const _hranice = [1.0, 2.0, 4.0, 7.0];

/// Barvy od nejslabšího větru po nejsilnější. V nočním režimu jen červené.
List<Color> barvyVetru(Motiv motiv, Podklad podklad) => switch (motiv) {
  Motiv.nocni => const [Color(0xFF9E2A20), Color(0xFFBE2C22), Color(0xFFE8392C), Color(0xFFFF5A4C), Color(0xFFFF8A7E)],
  _ when podklad == Podklad.ortofoto || (motiv == Motiv.tmavy && !podklad.rastrovy) => const [
    Color(0xFFBFD4E0),
    Color(0xFF7FD3F2),
    Color(0xFFFFE27A),
    Color(0xFFFFA04D),
    Color(0xFFFF6B8B),
  ],
  // Na světlé mapě sytější a tmavší odstíny téže řady.
  _ => const [Color(0xFF50697A), Color(0xFF0B6FA8), Color(0xFF7A3FB0), Color(0xFFC2410C), Color(0xFFB0003A)],
};

int _tridaVetru(double ms) {
  var i = 0;
  while (i < _hranice.length && ms >= _hranice[i]) {
    i++;
  }
  return i;
}

/// Převod mřížky větru na body obrazovky pro danou polohu kamery (bez náklonu).
class PrevodNaObrazovku {
  PrevodNaObrazovku(OblastVetru o, CameraPosition kamera, Size obrazovka) {
    // Svět má v MapLibre 512 · 2^zoom bodů.
    final naMetr = 512 * math.pow(2, kamera.zoom) / (2 * math.pi * 6378137);
    bunka = o.strana / OblastVetru.bodu * naMetr;
    final otoceni = kamera.bearing * math.pi / 180;
    _cos = math.cos(otoceni) * bunka;
    _sin = math.sin(otoceni) * bunka;
    final s = o.mrizka((lat: kamera.target.latitude, lon: kamera.target.longitude));
    _x0 = obrazovka.width / 2 - s.x * _cos - s.y * _sin;
    _y0 = obrazovka.height / 2 + s.x * _sin - s.y * _cos;
  }

  /// Velikost buňky mřížky na obrazovce.
  late final double bunka;
  late final double _cos, _sin, _x0, _y0;

  double x(double gx, double gy) => _x0 + gx * _cos + gy * _sin;
  double y(double gx, double gy) => _y0 - gx * _sin + gy * _cos;

  /// Z obrazovky zpátky do mřížky.
  ({double x, double y}) zpet(double px, double py) {
    final dx = px - _x0, dy = py - _y0, d = bunka * bunka;
    return (x: (dx * _cos - dy * _sin) / d, y: (dx * _sin + dy * _cos) / d);
  }
}

/// Částice unášené větrem. Polohy jsou v mřížce území, takže drží na mapě.
class CasticeVetru {
  CasticeVetru({math.Random? nahoda}) : _nahoda = nahoda ?? math.Random();

  /// Kolik minulých poloh tvoří čárku.
  static const delka = 14;
  static const _nejvic = 600;

  final math.Random _nahoda;
  int pocet = 0;

  /// Polohy: pro každou částici [delka] dvojic, od nejnovější po nejstarší.
  final _x = Float32List(_nejvic * delka), _y = Float32List(_nejvic * delka);
  final _rychlost = Float32List(_nejvic);
  final _zbyva = Float32List(_nejvic);
  final _stop = Int32List(_nejvic);
  bool _lichy = false;

  /// Rozhází částice znovu po obrazovce a chvíli je nechá běžet, ať je hned
  /// vidět celý obraz.
  void rozhod(PoleVetru pole, PrevodNaObrazovku prevod, Size obrazovka) {
    pocet = (obrazovka.width * obrazovka.height / 900).round().clamp(0, _nejvic);
    for (var i = 0; i < pocet; i++) {
      _nova(i, prevod, obrazovka);
    }
    for (var k = 0; k < delka * 2; k++) {
      posun(pole, prevod, obrazovka, 1 / 30);
    }
  }

  void _nova(int i, PrevodNaObrazovku prevod, Size o) {
    final g = prevod.zpet(_nahoda.nextDouble() * o.width, _nahoda.nextDouble() * o.height);
    _x[i * delka] = g.x;
    _y[i * delka] = g.y;
    _stop[i] = 1;
    _zbyva[i] = 1.5 + 3 * _nahoda.nextDouble();
  }

  /// Posune všechny částice o [dt] sekund.
  void posun(PoleVetru pole, PrevodNaObrazovku prevod, Size o, double dt) {
    // Do stopy se zapisuje každý druhý krok, čárka je pak delší za stejnou cenu.
    _lichy = !_lichy;
    for (var i = 0; i < pocet; i++) {
      final p = i * delka;
      final gx = _x[p], gy = _y[p];
      final v = pole.vMrizce(gx, gy);
      final sx = prevod.x(gx, gy), sy = prevod.y(gx, gy);
      _zbyva[i] -= dt;
      if (v == null || _zbyva[i] <= 0 || sx < -40 || sy < -40 || sx > o.width + 40 || sy > o.height + 40) {
        _nova(i, prevod, o);
        continue;
      }
      if (_lichy) {
        for (var k = delka - 1; k > 0; k--) {
          _x[p + k] = _x[p + k - 1];
          _y[p + k] = _y[p + k - 1];
        }
        _stop[i] = math.min(_stop[i] + 1, delka);
      }
      final ms = math.sqrt(v.x * v.x + v.y * v.y);
      _rychlost[i] = ms;
      if (ms < 0.02) continue;
      // Skutečná rychlost by na mapě nebyla vidět. Rychlost na obrazovce
      // nezávisí na přiblížení a silný vítr je mírně přibrzděný.
      final krok = 23 * math.pow(ms, 0.75) * dt / prevod.bunka / ms;
      _x[p] = gx + v.x * krok;
      _y[p] = gy + v.y * krok;
    }
  }

  static const _odstinu = 4;
  final _usecky = [for (var i = 0; i < 5 * _odstinu; i++) Float32List(_nejvic * 4 * ((delka - 1) / _odstinu).ceil())];
  final _delky = Int32List(5 * _odstinu);

  void kresli(Canvas platno, PrevodNaObrazovku prevod, List<Color> barvy, Color obrys) {
    // Úsečky roztřídíme podle barvy a stáří, každá skupina se nakreslí naráz.
    _delky.fillRange(0, _delky.length, 0);
    for (var i = 0; i < pocet; i++) {
      final p = i * delka;
      final trida = _tridaVetru(_rychlost[i]);
      for (var k = 0; k + 1 < _stop[i]; k++) {
        final s = trida * _odstinu + k * _odstinu ~/ (delka - 1);
        final d = _delky[s], u = _usecky[s];
        u[d] = prevod.x(_x[p + k], _y[p + k]);
        u[d + 1] = prevod.y(_x[p + k], _y[p + k]);
        u[d + 2] = prevod.x(_x[p + k + 1], _y[p + k + 1]);
        u[d + 3] = prevod.y(_x[p + k + 1], _y[p + k + 1]);
        _delky[s] = d + 4;
      }
    }
    final stetec = Paint()..strokeCap = StrokeCap.round;
    for (final podklad in [true, false]) {
      for (var s = 0; s < _usecky.length; s++) {
        if (_delky[s] == 0) continue;
        final sila = 1 - (s % _odstinu) / _odstinu;
        stetec
          ..strokeWidth = (podklad ? 2.2 : 0) + 1.4 + 1.3 * sila
          ..color = podklad
              ? obrys.withValues(alpha: 0.16 * sila)
              : barvy[s ~/ _odstinu].withValues(alpha: 0.15 + 0.85 * sila);
        platno.drawRawPoints(PointMode.lines, Float32List.sublistView(_usecky[s], 0, _delky[s]), stetec);
      }
    }
  }
}

/// Tekoucí čárky přes celou mapu. Dotyky propouští.
class AnimaceVetru extends ConsumerStatefulWidget {
  const AnimaceVetru({super.key, required this.mapa});

  final MapLibreMapController mapa;

  @override
  ConsumerState<AnimaceVetru> createState() => _AnimaceVetruState();
}

class _AnimaceVetruState extends ConsumerState<AnimaceVetru> with SingleTickerProviderStateMixin {
  /// 30 snímků za sekundu stačí a šetří baterii.
  static const _snimek = Duration(milliseconds: 33);

  late final Ticker _hodiny = createTicker(_tik);
  final _castice = CasticeVetru();
  final _prekresli = ValueNotifier(0);
  Duration _naposledy = Duration.zero;
  Size _velikost = Size.zero;

  /// Pole a kamera, pro které jsou částice rozházené.
  PoleVetru? _pole;
  CameraPosition? _kamera;
  PrevodNaObrazovku? _prevod;

  @override
  void initState() {
    super.initState();
    _hodiny.start();
    // Výřez se mění po každém zastavení mapy, pokaždé ověříme, že vítr stačí.
    ref.listenManual(vyrezMapyProvider, fireImmediately: true, (_, v) {
      if (v != null) Future.microtask(() => mounted ? ref.read(vitrProvider.notifier).ukaz(v) : null);
    });
  }

  @override
  void dispose() {
    _hodiny.dispose();
    _prekresli.dispose();
    super.dispose();
  }

  void _tik(Duration cas) {
    if (cas - _naposledy < _snimek) return;
    final dt = math.min((cas - _naposledy).inMicroseconds / 1e6, 0.06);
    _naposledy = cas;
    final pole = ref.read(vitrProvider).pole;
    final kamera = widget.mapa.cameraPosition;
    if (pole == null || kamera == null || widget.mapa.isCameraMoving || _velikost.isEmpty) {
      // Při posunu mapy čárky schováme, jinak by za ní viditelně klouzaly.
      if (_prevod != null) {
        _prevod = null;
        _kamera = null;
        _prekresli.value++;
      }
      return;
    }
    if (kamera != _kamera || _prevod == null) {
      _prevod = PrevodNaObrazovku(pole.oblast, kamera, _velikost);
      _kamera = kamera;
      _pole = pole;
      _castice.rozhod(pole, _prevod!, _velikost);
    } else if (!identical(pole, _pole)) {
      // Jiná hodina: částice plynule navážou. Jiné území má jinou mřížku.
      if (pole.oblast != _pole?.oblast) {
        _prevod = PrevodNaObrazovku(pole.oblast, kamera, _velikost);
        _castice.rozhod(pole, _prevod!, _velikost);
      }
      _pole = pole;
    }
    _castice.posun(pole, _prevod!, _velikost, dt);
    _prekresli.value++;
  }

  @override
  Widget build(BuildContext context) {
    // Udržuje vítr v paměti, dokud je vrstva zapnutá.
    ref.watch(vitrProvider.select((s) => s.pole == null));
    final motiv = _motiv(context);
    final podklad = ref.watch(nastaveniMapyProvider.select((n) => n.podklad));
    final barvy = barvyVetru(motiv, podklad);
    // Slabý obrys drží čitelnost i tam, kde má mapa podobný odstín.
    final obrys = barvy.first.computeLuminance() > 0.3 || motiv == Motiv.nocni ? Colors.black : Colors.white;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, misto) {
          if (misto.biggest != _velikost) {
            _velikost = misto.biggest;
            _prevod = null;
          }
          return RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _KresbaVetru(_prekresli, _castice, () => _prevod, barvy, obrys),
            ),
          );
        },
      ),
    );
  }
}

/// Motiv podle barev, aby vrstva nemusela znát jeho nastavení.
Motiv _motiv(BuildContext context) {
  final barvy = Theme.of(context).colorScheme;
  return Motiv.values.firstWhere((m) => motivPro(m).colorScheme.primary == barvy.primary);
}

class _KresbaVetru extends CustomPainter {
  _KresbaVetru(Listenable kdy, this.castice, this.prevod, this.barvy, this.obrys) : super(repaint: kdy);

  final CasticeVetru castice;
  final PrevodNaObrazovku? Function() prevod;
  final List<Color> barvy;
  final Color obrys;

  @override
  void paint(Canvas platno, Size size) {
    final p = prevod();
    if (p == null) return;
    platno.clipRect(Offset.zero & size);
    castice.kresli(platno, p, barvy, obrys);
  }

  @override
  bool shouldRepaint(_KresbaVetru stara) => stara.barvy != barvy || stara.obrys != obrys;
}

/// Zaměřovač uprostřed mapy: pro tohle místo panel ukazuje vítr.
class ZamerovacVetru extends StatelessWidget {
  const ZamerovacVetru({super.key});

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Icon(
          Icons.add,
          size: 32,
          color: barvy.primary,
          shadows: [Shadow(color: barvy.surface, blurRadius: 4)],
        ),
      ),
    );
  }
}

/// Spodní panel: vítr ve středu mapy, posuvník hodin a barevná stupnice.
class PanelVetru extends ConsumerWidget {
  const PanelVetru({super.key});

  static const vyska = 168.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(vitrProvider);
    final vyrez = ref.watch(vyrezMapyProvider);
    final barvy = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final vitr = _veStredu(stav.pole, vyrez);
    final (nadpis, popis) = _popisy(stav, vitr);

    return SizedBox(
      height: vyska,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 3,
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  if (vitr != null && vitr.ms >= bezvetri)
                    Transform.rotate(
                      angle: (vitr.odkud + 180) * math.pi / 180,
                      child: Icon(Icons.navigation, size: 30, color: barvy.primary),
                    )
                  else
                    Icon(Icons.air, size: 30, color: barvy.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nadpis, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
                        Text(
                          popis,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const InfoTlacitko(nadpis: 'Místní vítr', texty: _vysvetleni),
                  IconButton(
                    tooltip: 'Vypnout vítr',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      final n = ref.read(nastaveniMapyProvider);
                      ref.read(nastaveniMapyProvider.notifier).nastav(n.copyWith(vitr: false));
                    },
                  ),
                ],
              ),
            ),
            if (stav.hodiny.length > 1)
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 92,
                      child: Text(
                        _cas(stav),
                        maxLines: 1,
                        style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: stav.hodina.toDouble(),
                        max: stav.hodiny.length - 1,
                        divisions: stav.hodiny.length - 1,
                        semanticFormatterCallback: (_) => _cas(stav),
                        onChanged: (v) => ref.read(vitrProvider.notifier).vyberHodinu(v.round()),
                      ),
                    ),
                  ],
                ),
              ),
            const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 12), child: _Stupnice()),
          ],
        ),
      ),
    );
  }

  static ({double ms, double odkud})? _veStredu(PoleVetru? pole, Vyrez? v) {
    if (pole == null || v == null) return null;
    final g = pole.oblast.mrizka((lat: (v.jih + v.sever) / 2, lon: (v.zapad + v.vychod) / 2));
    final w = pole.vMrizce(g.x, g.y);
    return w == null ? null : (ms: math.sqrt(w.x * w.x + w.y * w.y), odkud: odkud(w.x, w.y));
  }

  static (String, String) _popisy(VitrStav stav, ({double ms, double odkud})? vitr) {
    if (stav.faze == FazeVetru.oddaleno) return ('Přibližte mapu', 'Vítr je vidět až zblízka');
    if (vitr == null) {
      return stav.faze == FazeVetru.bezSpojeni
          ? ('Vítr se nenačetl', 'Zkuste posunout mapu')
          : ('Počítám vítr…', 'Terén, les a předpověď');
    }
    final fouka = vitr.ms >= bezvetri;
    final nadpis = fouka
        ? '${formatCislo((vitr.ms * 10).round() / 10)} m/s ${odkudFouka(vitr.odkud)}'
        : 'Skoro bezvětří';
    final popis = switch (stav) {
      VitrStav(sTerenem: false) => 'Mimo ČR bez terénu',
      VitrStav(faze: FazeVetru.bezSpojeni, :final stazeno?) => 'Uloženo ${formatDatumCas(stazeno)}',
      _ when fouka => 'Pach jde ${kamNesePach(vitr.odkud)}',
      _ => 'Směr je nejistý',
    };
    return (nadpis, popis);
  }

  static String _cas(VitrStav stav) {
    if (stav.hodina == 0) return 'Teď';
    final cas = stav.hodiny[stav.hodina].cas.toLocal(), dnes = DateTime.now();
    final dni = DateTime.utc(cas.year, cas.month, cas.day).difference(DateTime.utc(dnes.year, dnes.month, dnes.day));
    final den = switch (dni.inDays) {
      0 => 'Dnes',
      1 => 'Zítra',
      _ => 'Pozítří',
    };
    return '$den ${cas.hour}:00';
  }
}

/// Barvy čárek a rychlosti, od kterých platí.
class _Stupnice extends ConsumerWidget {
  const _Stupnice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podklad = ref.watch(nastaveniMapyProvider.select((n) => n.podklad));
    final barvy = barvyVetru(_motiv(context), podklad);
    final text = TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Row(
      children: [
        for (var i = 0; i < barvy.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(color: barvy[i], borderRadius: Zaobleni.drobny),
                ),
                const SizedBox(height: 2),
                Text(
                  i == 0 ? 'do 1' : 'od ${_hranice[i - 1].round()}${i == barvy.length - 1 ? ' m/s' : ''}',
                  maxLines: 1,
                  style: text,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
