import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/astro/mesic.dart';

/// Výška slunce během dne po 10 minutách od místní půlnoci (145 hodnot).
List<double> prubehVyskySlunce(DateTime den, double lat, double lon) {
  final pulnoc = DateTime(den.year, den.month, den.day);
  return [for (var i = 0; i <= 144; i++) vyskaSlunce(pulnoc.add(Duration(minutes: i * 10)), lat, lon)];
}

/// Křivka slunce nad obzorem během dne, s vyznačeným východem, západem a
/// aktuálním časem (jako na sportovních hodinkách).
class SlunecniKrivka extends StatelessWidget {
  const SlunecniKrivka({super.key, required this.ted, required this.lat, required this.lon, this.vychod, this.zapad});

  final DateTime ted;
  final double lat;
  final double lon;
  final DateTime? vychod;
  final DateTime? zapad;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final vysky = prubehVyskySlunce(ted, lat, lon);
    return Semantics(
      label: 'Graf výšky slunce během dne',
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: CustomPaint(
          painter: _KrivkaMalir(
            vysky: vysky,
            ted: ted,
            vychod: vychod?.toLocal(),
            zapad: zapad?.toLocal(),
            slunce: barvy.primary,
            obzor: barvy.outline,
            noc: barvy.onSurfaceVariant,
            popisky: text.labelMedium!.copyWith(color: barvy.onSurfaceVariant),
            casy: text.titleSmall!.copyWith(color: barvy.onSurface, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _KrivkaMalir extends CustomPainter {
  _KrivkaMalir({
    required this.vysky,
    required this.ted,
    required this.vychod,
    required this.zapad,
    required this.slunce,
    required this.obzor,
    required this.noc,
    required this.popisky,
    required this.casy,
  });

  final List<double> vysky;
  final DateTime ted;
  final DateTime? vychod;
  final DateTime? zapad;
  final Color slunce;
  final Color obzor;
  final Color noc;
  final TextStyle popisky;
  final TextStyle casy;

  static final _hm = DateFormat.Hm('cs');

  @override
  void paint(Canvas canvas, Size size) {
    const dole = 22.0; // místo na hodiny
    final vyskaGrafu = size.height - dole;
    final obzorY = vyskaGrafu * 0.62;
    final maxNad = math.max(15.0, vysky.reduce(math.max));
    final maxPod = math.max(15.0, -vysky.reduce(math.min));
    double x(double hodina) => size.width * hodina / 24;
    double y(double vyska) =>
        vyska >= 0 ? obzorY - vyska / maxNad * (obzorY - 6) : obzorY - vyska / maxPod * (vyskaGrafu - obzorY - 2);
    double hodinaZ(DateTime d) => d.hour + d.minute / 60 + d.second / 3600;

    final body = [for (var i = 0; i < vysky.length; i++) Offset(x(i / 6), y(vysky[i]))];
    final cesta = Path()..addPolygon(body, false);

    // Den: výplň pod křivkou nad obzorem.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, size.width, obzorY));
    canvas.drawPath(
      Path.from(cesta)
        ..lineTo(size.width, obzorY)
        ..lineTo(0, obzorY)
        ..close(),
      Paint()..color = slunce.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      cesta,
      Paint()
        ..color = slunce
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.restore();

    // Noc: tenká křivka pod obzorem.
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, obzorY, size.width, vyskaGrafu));
    canvas.drawPath(
      cesta,
      Paint()
        ..color = noc.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();

    // Obzor.
    canvas.drawLine(
      Offset(0, obzorY),
      Offset(size.width, obzorY),
      Paint()
        ..color = obzor
        ..strokeWidth = 1,
    );

    // Hodiny dole.
    for (final h in [0, 6, 12, 18, 24]) {
      final tp = _text('$h', popisky);
      final px = (x(h.toDouble()) - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(px, size.height - tp.height));
    }

    // Východ a západ: značka na obzoru a čas nad ní.
    for (final d in [vychod, zapad]) {
      if (d == null) continue;
      final px = x(hodinaZ(d));
      canvas.drawCircle(Offset(px, obzorY), 4, Paint()..color = slunce);
      final tp = _text(_hm.format(d), casy);
      final lx = (px - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(lx, obzorY + 6));
    }

    // Teď: svislá čára a slunce na křivce.
    final hTed = hodinaZ(ted);
    final i = (hTed * 6).clamp(0, vysky.length - 1.0);
    final a = vysky[i.floor()];
    final b = vysky[math.min(i.floor() + 1, vysky.length - 1)];
    final vTed = a + (b - a) * (i - i.floor());
    final bod = Offset(x(hTed), y(vTed));
    final cara = Paint()
      ..color = obzor
      ..strokeWidth = 1;
    for (var yy = 0.0; yy < vyskaGrafu; yy += 6) {
      canvas.drawLine(Offset(bod.dx, yy), Offset(bod.dx, math.min(yy + 3, vyskaGrafu)), cara);
    }
    final nadObzorem = vTed > -0.833;
    canvas.drawCircle(bod, 8, Paint()..color = nadObzorem ? slunce : noc);
    if (!nadObzorem) {
      canvas.drawCircle(
        bod,
        8,
        Paint()
          ..color = slunce
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  TextPainter _text(String s, TextStyle styl) => TextPainter(
    text: TextSpan(text: s, style: styl),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_KrivkaMalir stary) =>
      stary.ted != ted || stary.slunce != slunce || stary.vysky.first != vysky.first;
}

/// Kotouč měsíce s osvětlenou částí podle fáze.
class MesicniKotouc extends StatelessWidget {
  const MesicniKotouc({super.key, required this.osvetleni, this.velikost = 76});

  final OsvetleniMesice osvetleni;
  final double velikost;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Semantics(
      label: '${osvetleni.nazevFaze.nazev}, osvětleno ${(osvetleni.osvetleno * 100).round()} %',
      child: SizedBox.square(
        dimension: velikost,
        child: CustomPaint(
          painter: _MesicMalir(
            osvetleno: osvetleni.osvetleno,
            dorusta: osvetleni.dorusta,
            svetla: barvy.onSurface,
            tmava: barvy.surfaceContainerHighest,
            okraj: barvy.outlineVariant,
          ),
        ),
      ),
    );
  }
}

/// Tvar osvětlené části kotouče o poloměru [r] se středem v počátku.
/// Při dorůstání svítí pravá strana (pohled ze severní polokoule).
Path cestaOsvetleni(double r, double osvetleno, {required bool dorusta}) {
  final s = dorusta ? 1.0 : -1.0;
  final terminator = r * (1 - 2 * osvetleno);
  final cesta = Path();
  const kroky = 48;
  for (var i = 0; i <= kroky; i++) {
    final t = -math.pi / 2 + math.pi * i / kroky;
    final p = Offset(s * r * math.cos(t), r * math.sin(t));
    i == 0 ? cesta.moveTo(p.dx, p.dy) : cesta.lineTo(p.dx, p.dy);
  }
  for (var i = kroky; i >= 0; i--) {
    final t = -math.pi / 2 + math.pi * i / kroky;
    cesta.lineTo(s * terminator * math.cos(t), r * math.sin(t));
  }
  return cesta..close();
}

class _MesicMalir extends CustomPainter {
  _MesicMalir({
    required this.osvetleno,
    required this.dorusta,
    required this.svetla,
    required this.tmava,
    required this.okraj,
  });

  final double osvetleno;
  final bool dorusta;
  final Color svetla;
  final Color tmava;
  final Color okraj;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 1;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(Offset.zero, r, Paint()..color = tmava);
    canvas.drawPath(cestaOsvetleni(r, osvetleno, dorusta: dorusta), Paint()..color = svetla);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = okraj
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_MesicMalir stary) =>
      stary.osvetleno != osvetleno || stary.dorusta != dorusta || stary.svetla != svetla;
}
