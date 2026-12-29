import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../core/svetlo.dart';
import '../../theme/rozmery.dart';

/// 7:22 podle hodin v Česku. Pomlčka = událost nenastane.
String hodina(DateTime? okamzik) => okamzik == null ? '–' : DateFormat('H:mm', 'cs').format(ceskyCas(okamzik));

/// Svítání, východ, západ a soumrak, společné pro Dnes i Slunce a Měsíc.
///
/// Každý čas stojí nad středem svého popisku. Čtyři stejně široké sloupce se
/// při nedostatku místa změní na mřížku 2 × 2, dvojice se nikdy nerozdělí.
class SlunecniCasyRadek extends StatelessWidget {
  const SlunecniCasyRadek({super.key, required this.svetlo});

  final Svetlo svetlo;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final uzke = Rozmery.of(context).uzke;
    final styl = Rozmery.text.copyWith(fontSize: uzke ? 17 : 19, height: 1.35, fontWeight: FontWeight.w700);
    final popisek = Rozmery.poznamka.copyWith(fontSize: uzke ? 12 : 13, height: 1.35);

    Widget dvojice(MapEntry<SvetelnaUdalost, DateTime?> e) => Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(
              hodina(e.value),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: styl.copyWith(color: e.key == svetlo.dalsi ? barvy.primary : barvy.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              e.key.nazev,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: popisek.copyWith(color: barvy.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
    Widget rada(Iterable<MapEntry<SvetelnaUdalost, DateTime?>> e) =>
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final x in e) dvojice(x)]);

    return LayoutBuilder(
      builder: (context, meze) {
        final plny = DefaultTextStyle.of(context).style;
        final skaler = MediaQuery.textScalerOf(context);
        final nejsirsi = [
          for (final u in SvetelnaUdalost.values) sirkaTextu(u.nazev, plny.merge(popisek), skaler),
          sirkaTextu('00:00', plny.merge(styl), skaler),
        ].reduce(math.max);
        final casy = svetlo.casy.entries;
        if (nejsirsi + 8 <= meze.maxWidth / 4) return rada(casy);
        return Column(children: [rada(casy.take(2)), const SizedBox(height: 14), rada(casy.skip(2))]);
      },
    );
  }
}
