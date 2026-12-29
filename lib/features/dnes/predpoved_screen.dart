import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_popisy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'datum_v_zahlavi.dart';
import 'meteo_prvky.dart';
import 'slunecni_casy.dart';
import 'vitr.dart';

/// Kolik hodin má jeden úsek předpovědi.
const hodinVUseku = 6;

/// Hodina do tabulky. Když se na podzim hodina opakuje, rozliší je letní
/// (SELČ) a zimní (SEČ) čas.
String popisHodiny(DateTime cas) {
  final zaklad = hodina(cas);
  final opakuje = [-1, 1].any((o) => hodina(cas.add(Duration(hours: o))) == zaklad);
  return opakuje ? '$zaklad ${jeLetniCas(cas) ? 'SELČ' : 'SEČ'}' : zaklad;
}

/// Předpověď na 48 skutečných hodin po úsecích, s grafem teploty.
class PredpovedScreen extends ConsumerStatefulWidget {
  const PredpovedScreen({super.key});

  @override
  ConsumerState<PredpovedScreen> createState() => _PredpovedScreenState();
}

class _PredpovedScreenState extends ConsumerState<PredpovedScreen> {
  int _usek = 0;

  @override
  Widget build(BuildContext context) {
    final p = predpovedKZobrazeni(ref.watch(meteoProvider));
    return Obrazovka(
      nadpis: 'Předpověď',
      vlevo: const Zpet('Dnes', adresa: '/dnes'),
      uprostred: const DatumVZahlavi(),
      onInfo: () => ukazVysvetlivky(context),
      onObnovit: () => obnovMeteo(ref),
      children: [const StavMeteo(), if (p != null && p.hodiny.isNotEmpty) ..._obsah(p.hodiny)],
    );
  }

  List<Widget> _obsah(List<MeteoHodina> hodiny) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final useku = (hodiny.length / hodinVUseku).ceil();
    final usek = _usek.clamp(0, useku - 1);
    final od = usek * hodinVUseku;
    final videt = hodiny.sublist(od, math.min(od + hodinVUseku, hodiny.length));
    final tlumeny = Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant);
    final den = DateFormat('d. MMMM', 'cs');

    return [
      Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 14),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(den.format(ceskyCas(videt.first.cas)), style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700)),
            Text('Výhled na ${hodiny.length} hodin', style: tlumeny),
          ],
        ),
      ),
      GrafTeploty(hodiny: hodiny, od: od, delka: videt.length),
      const SizedBox(height: 12),
      Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: {
          0: FlexColumnWidth(r.pismo > 1.2 ? 25 : 19),
          1: const FlexColumnWidth(18),
          2: const FlexColumnWidth(17),
          3: const FlexColumnWidth(18),
          4: FlexColumnWidth(r.pismo > 1.2 ? 28 : 26),
        },
        children: [
          _radek([
            for (final t in ['Čas', 'Počasí', '°C', 'mm', 'm/s']) Text(t, maxLines: 1, style: tlumeny),
          ], 32),
        ],
      ),
      for (final (i, h) in videt.indexed) ...[
        // Změna dne má vlastní řádek přes celou tabulku.
        if (od + i > 0 && ceskyDen(h.cas) != ceskyDen(hodiny[od + i - 1].cas))
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: barvy.outlineVariant)),
            ),
            child: Text(
              den.format(ceskyCas(h.cas)),
              style: Rozmery.poznamka.copyWith(color: barvy.primary, fontWeight: FontWeight.w700),
            ),
          ),
        MergeSemantics(
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: {
              0: FlexColumnWidth(r.pismo > 1.2 ? 25 : 19),
              1: const FlexColumnWidth(18),
              2: const FlexColumnWidth(17),
              3: const FlexColumnWidth(18),
              4: FlexColumnWidth(r.pismo > 1.2 ? 28 : 26),
            },
            children: [_hodina(h, od + i == 0)],
          ),
        ),
      ],
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Předchozích šest hodin',
            icon: const Icon(Lucide.chevronLeft, size: 20),
            color: barvy.primary,
            onPressed: usek == 0 ? null : () => setState(() => _usek = usek - 1),
          ),
          Text('${usek + 1} / $useku', style: tlumeny.copyWith(fontSize: 14)),
          IconButton(
            tooltip: 'Dalších šest hodin',
            icon: const Icon(Lucide.chevronRight, size: 20),
            color: barvy.primary,
            onPressed: usek == useku - 1 ? null : () => setState(() => _usek = usek + 1),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Panel(
        onTap: () => context.go('/dnes/pocasi'),
        child: Row(
          children: [
            Icon(Lucide.wind, size: r.ikona(20), color: barvy.onSurface),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vítr v tomto úseku', style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    '${metryZaSekundu(videt.first.vitr)} až ${metryZaSekundu(videt.last.vitr)} m/s',
                    style: tlumeny.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(sledujNazevMista(ref), textAlign: TextAlign.center, style: tlumeny),
    ];
  }

  TableRow _hodina(MeteoHodina h, bool ted) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final barva = ted ? barvy.primary : barvy.onSurface;
    final styl = r.tabulka.copyWith(color: barva);
    final smer = smerSipky(h.vitr, h.smer);
    return _radek(
      [
        Text(ted ? 'Teď' : popisHodiny(h.cas), textAlign: TextAlign.center, style: styl),
        Icon(ikonaPocasi(h.kod), size: r.ikona(20), color: barva, semanticLabel: popisPocasi(h.kod)),
        Text('${stupne(h.teplota)}°', style: styl.copyWith(fontWeight: FontWeight.w700)),
        Text(h.srazky < 0.05 ? '–' : milimetry(h.srazky), style: styl),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (smer != null) ...[
              SipkaVetru(smer: smer, velikost: r.ikona(16), barva: ted ? barva : null),
              const SizedBox(width: 3),
            ],
            Text(metryZaSekundu(h.vitr), style: styl),
          ],
        ),
      ],
      50,
      podklad: ted ? barvy.surfaceContainer : null,
    );
  }

  TableRow _radek(List<Widget> bunky, double vyska, {Color? podklad}) => TableRow(
    decoration: BoxDecoration(
      color: podklad,
      border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
    ),
    children: [
      for (final b in bunky)
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: vyska),
          // Při velkém písmu se obsah buňky raději zmenší, než aby přetekl.
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: b),
          ),
        ),
    ],
  );
}

/// Teplota za celý výhled s vyznačeným úsekem, maximem a minimem.
class GrafTeploty extends StatelessWidget {
  const GrafTeploty({super.key, required this.hodiny, required this.od, required this.delka});

  final List<MeteoHodina> hodiny;
  final int od;
  final int delka;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final skaler = MediaQuery.textScalerOf(context);
    final t = hodiny.map((h) => h.teplota).toList();
    return Semantics(
      label:
          'Teplota za ${hodiny.length} hodin, nejvýš ${stupne(t.reduce(math.max))}, nejníž ${stupne(t.reduce(math.min))} '
          'stupňů. Zvýrazněný je úsek ${od ~/ hodinVUseku + 1}.',
      image: true,
      child: SizedBox(
        height: 70 + 22 * Rozmery.of(context).pismo,
        width: double.infinity,
        child: CustomPaint(
          painter: _GrafMalir(
            teploty: t,
            od: od,
            delka: delka,
            popisky: _popisky(),
            krivka: barvy.primary,
            usek: barvy.surfaceContainerHighest,
            body: barvy.onSurface,
            text: Rozmery.poznamka.copyWith(fontFamily: 'NotoSans', fontSize: 12, color: barvy.onSurfaceVariant),
            skaler: skaler,
          ),
        ),
      ),
    );
  }

  /// „Teď“ a dál každé poledne a půlnoc podle českých hodin.
  Map<int, String> _popisky() => {
    0: 'Teď',
    for (final (i, h) in hodiny.indexed)
      if (i > 3 && ceskyCas(h.cas).hour % 12 == 0) i: hodina(h.cas),
  };
}

class _GrafMalir extends CustomPainter {
  _GrafMalir({
    required this.teploty,
    required this.od,
    required this.delka,
    required this.popisky,
    required this.krivka,
    required this.usek,
    required this.body,
    required this.text,
    required this.skaler,
  });

  final List<double> teploty;
  final int od;
  final int delka;
  final Map<int, String> popisky;
  final Color krivka;
  final Color usek;
  final Color body;
  final TextStyle text;
  final TextScaler skaler;

  @override
  void paint(Canvas canvas, Size size) {
    final maxT = teploty.reduce(math.max), minT = teploty.reduce(math.min);
    final rozsah = math.max(4.0, maxT - minT);
    TextPainter popis(String s, Color barva) => TextPainter(
      text: TextSpan(
        text: s,
        style: text.copyWith(color: barva),
      ),
      textDirection: TextDirection.ltr,
      textScaler: skaler,
    )..layout();

    final radek = popis('0', body).height;
    final nahore = radek + 6, dole = size.height - radek - 12;
    double x(int i) => 12 + (size.width - 24) * i / math.max(1, teploty.length - 1);
    double y(double t) => nahore + (maxT - t) / rozsah * (dole - nahore);

    canvas.drawRRect(
      RRect.fromLTRBR(x(od) - 4, 2, x(od + delka - 1) + 4, dole + 6, const Radius.circular(3)),
      Paint()..color = usek,
    );
    canvas.drawPath(
      Path()..addPolygon([for (final (i, t) in teploty.indexed) Offset(x(i), y(t))], false),
      Paint()
        ..color = krivka
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    double vMezich(double stred, double sirka) => (stred - sirka / 2).clamp(0, size.width - sirka);
    for (final i in {teploty.indexOf(maxT), teploty.indexOf(minT)}) {
      canvas.drawCircle(Offset(x(i), y(teploty[i])), 2.5, Paint()..color = body);
      final tp = popis('${stupne(teploty[i])}°', body);
      tp.paint(canvas, Offset(vMezich(x(i), tp.width), y(teploty[i]) - tp.height - 3));
    }
    var konec = double.negativeInfinity;
    for (final MapEntry(key: i, value: s) in popisky.entries) {
      final tp = popis(s, text.color!);
      final levy = vMezich(x(i), tp.width);
      if (levy < konec + 6) continue;
      tp.paint(canvas, Offset(levy, size.height - tp.height));
      konec = levy + tp.width;
    }
  }

  @override
  bool shouldRepaint(_GrafMalir o) => o.teploty != teploty || o.od != od || o.krivka != krivka || o.skaler != skaler;
}
