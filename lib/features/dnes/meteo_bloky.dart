import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/poloha.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../data/meteo/meteo_popisy.dart';
import '../../widgets/spolecne.dart';
import 'meteo_mista_vyber.dart';

/// Vysvětlivky k počasí pro tlačítko ⓘ.
const meteoVysvetlivky = [
  'Počasí je pro aktuální polohu telefonu, nebo pro uložené místo. Místo změníte klepnutím na jeho název nahoře.',
  'Předpověď modelu ICON-D2 Německé meteorologické služby (DWD) s rozlišením 2 km, po 48 hodinách ICON-EU. Data poskytuje Open-Meteo.',
  'Vítr je ve výšce 10 m nad zemí. Šipka ukazuje, kam vítr nese pach. Písmena (např. SZ) říkají, odkud vítr fouká. Místní stáčení větru v lese a údolích model nezachytí.',
  'Tlak je přepočtený na hladinu moře, trend je změna za 3 hodiny.',
  'Poslední předpověď zůstane v telefonu, takže ji uvidíte i bez signálu. Obnovíte ji stažením obrazovky dolů.',
];

/// Předpověď k zobrazení, nebo null, když ještě není. Po přepnutí místa drží
/// Riverpod chvíli hodnotu předchozího místa (isReloading), tu ukázat nesmíme.
MeteoPredpoved? _keZobrazeni(AsyncValue<MeteoPredpoved> stav) => stav.isReloading ? null : stav.value;

/// Vynutí nové stažení, i když je uložená předpověď čerstvá.
Future<void> obnovMeteo(WidgetRef ref) async {
  ref.read(meteoVynutitProvider).vynutit();
  ref.invalidate(meteoProvider);
  try {
    await ref.read(meteoProvider.future);
  } on Object {
    // Chybu ukáže hlavička.
  }
}

/// Malý nadpis bloku: ikona a jedno slovo, tlumeně.
class NadpisBloku extends StatelessWidget {
  const NadpisBloku(this.text, this.ikona, {super.key, this.vpravo});

  final String text;
  final IconData ikona;
  final Widget? vpravo;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(ikona, size: 18, color: barvy.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 14, color: barvy.onSurfaceVariant, fontWeight: FontWeight.w500),
          ),
        ),
        ?vpravo,
      ],
    );
  }
}

/// Blok obrazovky Dnes: zaoblená karta s jednotným odsazením.
class Blok extends StatelessWidget {
  const Blok({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Hlavička obrazovky Dnes: místo, velká teplota a stav počasí (bez karty, jako v aplikacích počasí).
class MeteoHlavicka extends ConsumerWidget {
  const MeteoHlavicka({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(meteoProvider);
    final barvy = Theme.of(context).colorScheme;
    final p = _keZobrazeni(stav);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MistoTlacitko(),
          const SizedBox(height: 8),
          if (p != null)
            _Teplota(p)
          else if (stav.hasError && !stav.isLoading)
            _Chyba(onZnovu: () => obnovMeteo(ref))
          else
            const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
          if (p != null) Padding(padding: const EdgeInsets.only(top: 6), child: _Stav(p)),
          if (ref.watch(meteoMistaProvider).vybraneId == null && ref.watch(posledniPolohaProvider).value == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.location_off_outlined, size: 16, color: barvy.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text('Střed ČR, poloha není povolená', style: TextStyle(fontSize: 13, color: barvy.onSurfaceVariant)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Teplota extends StatelessWidget {
  const _Teplota(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final a = p.aktualni;
    final den = [a.teplota, ...p.hodiny.take(24).map((h) => h.teplota)];
    final tlumeny = TextStyle(fontSize: 15, color: barvy.onSurfaceVariant);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        VelkeCislo(_st(a.teplota), velikost: 96),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(ikonaPocasi(a.kod), size: 22, color: barvy.onSurface),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        popisPocasi(a.kod),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (a.pocitova != null) Text('Pocitově ${_st(a.pocitova!)}', style: tlumeny),
                Text('Max ${_st(den.reduce(math.max))}  Min ${_st(den.reduce(math.min))}', style: tlumeny),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Řádek stavu dat: kdy aktualizováno, případně offline.
class _Stav extends StatelessWidget {
  const _Stav(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final l = p.stazeno.toLocal();
    final dnes = DateTime.now();
    final kdy = l.year == dnes.year && l.month == dnes.month && l.day == dnes.day
        ? DateFormat.Hm('cs').format(l)
        : DateFormat('d. M. H:mm', 'cs').format(l);
    if (p.stav != StavPredpovedi.bezSpojeni) {
      return Text(
        p.stav == StavPredpovedi.obnovujeSe ? 'Z $kdy · načítám novou…' : 'Aktualizováno $kdy',
        style: TextStyle(fontSize: 13, color: barvy.onSurfaceVariant),
      );
    }
    return Row(
      children: [
        Icon(Icons.cloud_off, size: 16, color: barvy.error),
        const SizedBox(width: 6),
        Text('Bez spojení · uloženo $kdy', style: TextStyle(fontSize: 13, color: barvy.error)),
      ],
    );
  }
}

class _Chyba extends StatelessWidget {
  const _Chyba({required this.onZnovu});

  final VoidCallback onZnovu;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.cloud_off, color: barvy.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Předpověď se nepodařilo stáhnout.',
            style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 15),
          ),
        ),
        TextButton(onPressed: onZnovu, child: const Text('Znovu')),
      ],
    );
  }
}

/// Blok s hodinovou předpovědí: teplotní křivka, srážky a vítr.
class MeteoHodinyBlok extends ConsumerWidget {
  const MeteoHodinyBlok({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = _keZobrazeni(ref.watch(meteoProvider));
    if (p == null || p.hodiny.isEmpty) return const SizedBox.shrink();
    return Blok(
      padding: const EdgeInsets.fromLTRB(16, 14, 0, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(right: 16), child: NadpisBloku('Příštích 48 hodin', Icons.schedule)),
          const SizedBox(height: 10),
          HodinovyPruh(hodiny: p.hodiny),
        ],
      ),
    );
  }
}

/// Blok větru a dlaždice tlak, srážky, vlhkost a oblačnost ve dvou sloupcích.
class MeteoDlazdice extends ConsumerWidget {
  const MeteoDlazdice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = _keZobrazeni(ref.watch(meteoProvider));
    if (p == null) return const SizedBox.shrink();
    final a = p.aktualni;
    final tendence = p.tendenceTlaku;
    final srazky12 = p.hodiny.take(12).fold(0.0, (s, h) => s + h.srazky);
    final barvy = Theme.of(context).colorScheme;
    final tlumeny = TextStyle(fontSize: 15, color: barvy.onSurfaceVariant);
    final klid = a.vitr < bezvetri;

    Widget radek(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );

    return Column(
      children: [
        Blok(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NadpisBloku(
                'Vítr',
                Icons.air,
                vpravo: Text(silaVetru(a.vitr), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Kompas(smer: klid ? null : a.smer),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Hodnota(_ms(a.vitr), 'm/s'),
                        if (!klid) ...[
                          Text(
                            _velke(odkudFouka(a.smer)),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Pach ${kamNesePach(a.smer)}',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: barvy.primary),
                          ),
                        ],
                        Text('Nárazy ${_ms(a.narazy)} m/s', style: tlumeny),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        radek(
          _Dlazdice(
            nadpis: 'Tlak',
            ikona: Icons.speed,
            hodnota: a.tlak == null ? '–' : '${a.tlak!.round()}',
            jednotka: 'hPa',
            popis: switch (tendence) {
              null => null,
              > 1 => 'Stoupá',
              < -1 => 'Klesá',
              _ => 'Stálý',
            },
            ikonaPopisu: switch (tendence) {
              null => null,
              > 1 => Icons.trending_up,
              < -1 => Icons.trending_down,
              _ => Icons.trending_flat,
            },
          ),
          _Dlazdice(
            nadpis: 'Srážky 12 h',
            ikona: Icons.umbrella_outlined,
            hodnota: _mm(srazky12),
            jednotka: 'mm',
            popis: _kdyPrsi(p.hodiny),
          ),
        ),
        const SizedBox(height: 12),
        radek(
          _Dlazdice(
            nadpis: 'Vlhkost',
            ikona: Icons.water_drop_outlined,
            hodnota: a.vlhkost == null ? '–' : '${a.vlhkost!.round()}',
            jednotka: '%',
          ),
          _Dlazdice(
            nadpis: 'Oblačnost',
            ikona: Icons.cloud_outlined,
            hodnota: a.oblacnost == null ? '–' : '${a.oblacnost!.round()}',
            jednotka: '%',
          ),
        ),
      ],
    );
  }
}

/// Hlavní číslo bloku s menší jednotkou.
class _Hodnota extends StatelessWidget {
  const _Hodnota(this.hodnota, this.jednotka);

  final String hodnota;
  final String? jednotka;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: hodnota,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
        ),
        if (jednotka != null)
          TextSpan(
            text: ' $jednotka',
            style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
      ],
    ),
  );
}

/// Kdy nejdřív čekat srážky v předpovědi na 48 hodin.
String _kdyPrsi(List<MeteoHodina> hodiny) {
  final h = hodiny.where((h) => h.srazky >= 0.1).firstOrNull;
  if (h == null) return 'Sucho 48 hodin';
  final l = h.cas.toLocal();
  final prvni = hodiny.first.cas.toLocal();
  final dni = DateTime.utc(l.year, l.month, l.day).difference(DateTime.utc(prvni.year, prvni.month, prvni.day)).inDays;
  return switch (dni) {
    0 => 'Kolem ${l.hour} h',
    1 => 'Zítra kolem ${l.hour} h',
    _ => 'Pozítří kolem ${l.hour} h',
  };
}

class _Dlazdice extends StatelessWidget {
  const _Dlazdice({
    required this.nadpis,
    required this.ikona,
    required this.hodnota,
    this.jednotka,
    this.popis,
    this.ikonaPopisu,
  });

  final String nadpis;
  final IconData ikona;
  final String hodnota;
  final String? jednotka;
  final String? popis;
  final IconData? ikonaPopisu;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Blok(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NadpisBloku(nadpis, ikona),
          const SizedBox(height: 12),
          _Hodnota(hodnota, jednotka),
          if (popis != null)
            Row(
              children: [
                if (ikonaPopisu != null) ...[
                  Icon(ikonaPopisu, size: 18, color: barvy.onSurfaceVariant),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(popis!, style: TextStyle(fontSize: 15, color: barvy.onSurfaceVariant)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Kruh se světovými stranami a šipkou po větru.
class _Kompas extends StatelessWidget {
  const _Kompas({required this.smer});

  /// Null znamená bezvětří: místo šipky tečka.
  final double? smer;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final popis = TextStyle(fontSize: 11, color: barvy.onSurfaceVariant, fontWeight: FontWeight.w600, height: 1.2);
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: barvy.outlineVariant, width: 2),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('S', style: popis),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('J', style: popis),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 7),
              child: Text('Z', style: popis),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 7),
              child: Text('V', style: popis),
            ),
          ),
          if (smer case final s?)
            SipkaVetru(smer: s, velikost: 40)
          else
            Icon(Icons.circle, size: 12, color: barvy.onSurfaceVariant),
        ],
      ),
    );
  }
}

String _ms(double v) => v < 10 ? v.toStringAsFixed(1).replaceAll('.', ',') : v.round().toString();

String _velke(String s) => s[0].toUpperCase() + s.substring(1);

/// Teplota na celé stupně se správným minusem, nikdy „-0°“.
String _st(double v) => '${v.round()}°'.replaceFirst('-', '−');

String _mm(double v) => v < 0.05 ? '0' : v.toStringAsFixed(1).replaceAll('.', ',');

/// Šipka po větru: ukazuje, kam vítr nese pach (opačně než „odkud fouká“).
class SipkaVetru extends StatelessWidget {
  const SipkaVetru({super.key, required this.smer, this.velikost = 24, this.barva});

  final double smer;
  final double velikost;
  final Color? barva;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: (smer + 180) * math.pi / 180,
    child: Icon(
      Icons.navigation,
      size: velikost,
      color: barva ?? Theme.of(context).colorScheme.primary,
      semanticLabel: 'vítr od ${svetovaStrana(smer)}',
    ),
  );
}

/// Přehled po hodinách. Vlevo stojí popisky řádků s jednotkami, vpravo se
/// posouvají hodiny: počasí, teplotní křivka, srážky (jen když nějaké jsou) a vítr.
class HodinovyPruh extends StatelessWidget {
  const HodinovyPruh({super.key, required this.hodiny});

  final List<MeteoHodina> hodiny;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final meritko = MediaQuery.textScalerOf(context).scale(1);
    final sirka = 36 + 12 * meritko;
    final hod = DateFormat.H('cs');
    final den = DateFormat.E('cs');
    final tlumeny = TextStyle(fontSize: 13, color: barvy.onSurfaceVariant);
    final zvyrazneny = tlumeny.copyWith(color: barvy.primary, fontWeight: FontWeight.w700);
    final silny = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: barvy.onSurface);
    final prsi = hodiny.any((h) => h.srazky >= 0.1);
    const vyskaKrivky = 40.0;

    // Popisky i hodiny mají stejné výšky řádků, aby na sebe seděly.
    final vCas = 20 * meritko;
    const vIkona = 30.0;
    final vTeplota = vyskaKrivky + 24 * meritko;
    final vSrazky = 22 * meritko;
    const vMezera = 17.0;
    const vSipka = 24.0;
    final vVitr = 20 * meritko;

    Widget popisek(double vyska, String text) => SizedBox(
      height: vyska,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: tlumeny),
      ),
    );

    Widget radek(double vyska, Widget Function(int i, MeteoHodina h) bunka) => SizedBox(
      height: vyska,
      child: Row(
        children: [
          for (var i = 0; i < hodiny.length; i++)
            SizedBox(
              width: sirka,
              child: Center(child: bunka(i, hodiny[i])),
            ),
        ],
      ),
    );

    final cara = SizedBox(
      height: vMezera,
      child: Center(child: Divider(height: 1, color: barvy.outlineVariant)),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 32 * meritko,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              popisek(vCas, 'h'),
              const SizedBox(height: vIkona),
              popisek(vTeplota, '°C'),
              if (prsi) popisek(vSrazky, 'mm'),
              cara,
              SizedBox(
                height: vSipka,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.air, size: 18, color: barvy.onSurfaceVariant, semanticLabel: 'Vítr'),
                ),
              ),
              popisek(vVitr, 'm/s'),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 16),
            child: SizedBox(
              width: sirka * hodiny.length,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  radek(vCas, (i, h) {
                    final l = h.cas.toLocal();
                    if (i == 0) return Text('Teď', style: zvyrazneny);
                    if (l.hour == 0) return Text(den.format(l), style: zvyrazneny);
                    return Text(hod.format(l), style: tlumeny);
                  }),
                  radek(vIkona, (_, h) => Icon(ikonaPocasi(h.kod), size: 22)),
                  SizedBox(
                    height: vTeplota,
                    child: CustomPaint(
                      painter: _TeplotniKrivka(
                        teploty: [for (final h in hodiny) h.teplota],
                        sirkaSloupce: sirka,
                        vyskaKrivky: vyskaKrivky,
                        nahore: 22 * meritko,
                        barva: barvy.primary,
                        popisky: silny.copyWith(
                          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                          fontSize: 14 * meritko,
                        ),
                      ),
                    ),
                  ),
                  if (prsi)
                    radek(
                      vSrazky,
                      (_, h) => h.srazky >= 0.1
                          ? Text(_mm(h.srazky), style: silny.copyWith(fontSize: 13))
                          : Text('·', style: tlumeny),
                    ),
                  cara,
                  radek(
                    vSipka,
                    // Při bezvětří směr nic neříká, šipka by jen mátla.
                    (_, h) => h.vitr < bezvetri
                        ? Icon(Icons.circle, size: 6, color: barvy.onSurfaceVariant, semanticLabel: 'bezvětří')
                        : SipkaVetru(smer: h.smer, velikost: 20),
                  ),
                  radek(vVitr, (_, h) => Text(_ms(h.vitr), style: silny)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TeplotniKrivka extends CustomPainter {
  _TeplotniKrivka({
    required this.teploty,
    required this.sirkaSloupce,
    required this.vyskaKrivky,
    required this.nahore,
    required this.barva,
    required this.popisky,
  });

  final List<double> teploty;
  final double sirkaSloupce;
  final double vyskaKrivky;
  final double nahore;
  final Color barva;
  final TextStyle popisky;

  @override
  void paint(Canvas canvas, Size size) {
    if (teploty.isEmpty) return;
    final maxT = teploty.reduce(math.max);
    final minT = teploty.reduce(math.min);
    final rozsah = math.max(4.0, maxT - minT);
    double y(double t) => nahore + (maxT - t) / rozsah * (vyskaKrivky - 8);
    final body = [for (var i = 0; i < teploty.length; i++) Offset(sirkaSloupce * (i + 0.5), y(teploty[i]))];

    final cesta = Path()..moveTo(body.first.dx, body.first.dy);
    for (var i = 1; i < body.length; i++) {
      final a = body[i - 1], b = body[i];
      final cx = (a.dx + b.dx) / 2;
      cesta.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }
    canvas.drawPath(
      cesta,
      Paint()
        ..color = barva
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final tecka = Paint()..color = barva;
    for (var i = 0; i < body.length; i++) {
      canvas.drawCircle(body[i], 3.5, tecka);
      final tp = TextPainter(
        text: TextSpan(text: _st(teploty[i]), style: popisky),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(body[i].dx - tp.width / 2, body[i].dy - tp.height - 4));
    }
  }

  @override
  bool shouldRepaint(_TeplotniKrivka old) => old.teploty != teploty || old.barva != barva;
}

IconData ikonaPocasi(int? kod) => switch (kod) {
  0 || 1 => Icons.wb_sunny_outlined,
  2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  51 || 53 || 55 || 56 || 57 || 61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => Icons.water_drop_outlined,
  71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit,
  95 || 96 || 99 => Icons.thunderstorm_outlined,
  _ => Icons.cloud_outlined,
};
