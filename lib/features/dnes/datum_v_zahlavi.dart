import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../theme/rozmery.dart';
import '../../widgets/obrazovka.dart';
import 'meteo_prvky.dart';

/// Dnešní datum uprostřed záhlaví, například „Po 28. 12.“
class DatumVZahlavi extends ConsumerWidget {
  const DatumVZahlavi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = DateFormat('EEE d. M.', 'cs').format(ceskyCas(ref.watch(hodinyProvider)()));
    return Text(
      t[0].toUpperCase() + t.substring(1),
      style: Rozmery.poznamka.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}

Future<void> ukazVysvetlivky(BuildContext context) => ukazPanel<void>(
  context,
  'Počasí a vítr',
  (c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final t in meteoVysvetlivky)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(t, style: Rozmery.text.copyWith(color: Theme.of(c).colorScheme.onSurfaceVariant)),
        ),
    ],
  ),
);
