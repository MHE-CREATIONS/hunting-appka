/// Kompas a šipka větru. Šipka vždy ukazuje, kam vítr nese pach.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/meteo/meteo_popisy.dart';
import '../../theme/mhe_barvy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';

/// Kam ukazuje šipka (0 = sever, 90 = východ), když vítr fouká z [smer].
double uhelPachu(double smer) => (smer + 180) % 360;

/// Kompas se severem nahoře. Bez [smer] (bezvětří, neznámý směr) nemá šipku.
class Kompas extends StatelessWidget {
  const Kompas({super.key, required this.smer});

  final double? smer;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final v = Rozmery.of(context).kompas;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: v,
        child: CustomPaint(
          painter: _KompasMalir(
            smer: smer,
            obrys: barvy.outline,
            plocha: Color.alphaBlend(barvy.surface.withValues(alpha: .4), barvy.surfaceContainer),
            strelka: barvy.primary,
            text: barvy.onSurfaceVariant,
            sever: barvy.primary,
            nocni: barvy.primary == NocniBarvy.akcent,
          ),
        ),
      ),
    );
  }
}

class _KompasMalir extends CustomPainter {
  _KompasMalir({
    required this.smer,
    required this.obrys,
    required this.plocha,
    required this.strelka,
    required this.text,
    required this.sever,
    required this.nocni,
  });

  final double? smer;
  final Color obrys;
  final Color plocha;
  final Color strelka;
  final Color text;
  final Color sever;
  final bool nocni;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final stred = Offset(r, r);
    canvas.drawCircle(stred, r - .5, Paint()..color = plocha);
    final cara = Paint()
      ..color = obrys
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(stred, r - .5, cara);
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18;
      final s = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(stred + s * (r - 7), stred + s * (r - 3.5), cara);
    }
    for (final (i, p) in const ['S', 'V', 'J', 'Z'].indexed) {
      final tp = TextPainter(
        text: TextSpan(
          text: p,
          style: TextStyle(
            fontFamily: 'NotoSans',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: i == 0 ? sever : text,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final a = i * math.pi / 2;
      final kde = stred + Offset(math.sin(a), -math.cos(a)) * (r * .72);
      tp.paint(canvas, kde - Offset(tp.width / 2, tp.height / 2));
    }
    final s = smer;
    if (s == null) return;
    // Střelka: špička po směru pachu, pravá půlka tmavší.
    canvas.save();
    canvas.translate(r, r);
    canvas.rotate(uhelPachu(s) * math.pi / 180);
    final d = r * .58;
    final spicka = Offset(0, -d), vyrez = Offset(0, d * .55);
    Path pulka(double strana) => Path()..addPolygon([spicka, Offset(strana * d * .68, d * .92), vyrez], true);
    canvas.drawPath(pulka(-1), Paint()..color = strelka);
    canvas.drawPath(pulka(1), Paint()..color = Color.lerp(strelka, const Color(0xFF000000), nocni ? .35 : .18)!);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KompasMalir o) => o.smer != smer || o.strelka != strelka || o.plocha != plocha;
}

/// Malá šipka do tabulky předpovědi, orientovaná stejně jako kompas.
class SipkaVetru extends StatelessWidget {
  const SipkaVetru({super.key, required this.smer, this.velikost = 16, this.barva});

  final double smer;
  final double velikost;
  final Color? barva;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: uhelPachu(smer) * math.pi / 180,
    child: Icon(
      Lucide.arrowUp,
      size: velikost,
      color: barva ?? Theme.of(context).colorScheme.onSurfaceVariant,
      semanticLabel: 'vítr ${zeStrany(smer)}',
    ),
  );
}
