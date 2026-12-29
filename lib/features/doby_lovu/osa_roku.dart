import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../theme/barvy_stavu.dart';

/// Měsíce v pořadí mysliveckého roku (1. 4. – 31. 3.), takže zimní doby lovu
/// jsou na ose v jednom kuse.
const _mesice = [4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 2, 3];

/// Období lovu na ose mysliveckého roku, s čárkou v místě vybraného dne.
class OsaRoku extends StatelessWidget {
  const OsaRoku({super.key, required this.obdobi, required this.den, required this.vDobe});

  final List<Obdobi> obdobi;
  final DateTime den;
  final bool vDobe;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Column(
        children: [
          SizedBox(
            height: 14,
            width: double.infinity,
            child: CustomPaint(
              painter: _PruhRoku(
                obdobi: obdobi,
                den: den,
                vypln: vDobe ? BarvyStavu.of(context).vDobe : barvy.onSurfaceVariant.withValues(alpha: 0.6),
                podklad: barvy.onSurfaceVariant.withValues(alpha: 0.18),
                dnesek: barvy.onSurface,
              ),
            ),
          ),
          Row(
            children: [
              for (final m in _mesice)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$m',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: m == den.month ? FontWeight.w700 : FontWeight.w400,
                          color: m == den.month ? barvy.onSurface : barvy.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Úseky období na ose mysliveckého roku jako podíly 0–1.
List<(double, double)> usekyRoku(Obdobi o) {
  if (o.celorocne) return const [(0, 1)];
  const dny = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  double x(int den, int mesic) => (_mesice.indexOf(mesic) + den / dny[mesic - 1]) / 12;
  final od = x(o.odDen - 1, o.odMesic);
  final konec = x(o.doDen == 0 ? dny[o.doMesic - 1] : o.doDen, o.doMesic);
  return od < konec ? [(od, konec)] : [(0, konec), (od, 1)];
}

class _PruhRoku extends CustomPainter {
  _PruhRoku({
    required this.obdobi,
    required this.den,
    required this.vypln,
    required this.podklad,
    required this.dnesek,
  });

  final List<Obdobi> obdobi;
  final DateTime den;
  final Color vypln;
  final Color podklad;
  final Color dnesek;

  @override
  void paint(Canvas canvas, Size size) {
    RRect pruh(double a, double b) =>
        RRect.fromLTRBR(a * size.width, 3, b * size.width, size.height - 3, const Radius.circular(2));
    canvas.drawRRect(pruh(0, 1), Paint()..color = podklad);
    for (final o in obdobi) {
      for (final (a, b) in usekyRoku(o)) {
        canvas.drawRRect(pruh(a, b), Paint()..color = vypln);
      }
    }
    final dnu = DateTime(den.year, den.month + 1, 0).day;
    final x = (_mesice.indexOf(den.month) + (den.day - 0.5) / dnu) / 12 * size.width;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = dnesek
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_PruhRoku o) =>
      o.obdobi != obdobi || o.den != den || o.vypln != vypln || o.podklad != podklad || o.dnesek != dnesek;
}
