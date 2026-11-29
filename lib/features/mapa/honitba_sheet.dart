import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../data/databaze.dart';
import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';

final _ha = NumberFormat('#,##0', 'cs');

String formatHa(double? ha) => ha == null ? '' : '${_ha.format(ha)} ha';

/// Po klepnutí do mapy: která honitba tu je podle NLI a možnost ji uložit.
Future<void> ukazHonitbuVBode(BuildContext context, Souradnice bod) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _HonitbaVBodeSheet(bod));

/// Detail uložené honitby (klepnutí dovnitř její hranice).
Future<void> ukazUlozenouHonitbu(BuildContext context, Honitba h) => showModalBottomSheet<void>(
  context: context,
  builder: (c) {
    final text = Theme.of(c).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.nazev, style: text.titleLarge),
            const SizedBox(height: 6),
            Text(
              [if (h.kod != null) 'Kód ${h.kod}', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 6),
            Text('Moje honitba, uložená v telefonu.', style: text.bodyMedium),
          ],
        ),
      ),
    );
  },
);

class _HonitbaVBodeSheet extends ConsumerStatefulWidget {
  const _HonitbaVBodeSheet(this.bod);

  final Souradnice bod;

  @override
  ConsumerState<_HonitbaVBodeSheet> createState() => _HonitbaVBodeSheetState();
}

class _HonitbaVBodeSheetState extends ConsumerState<_HonitbaVBodeSheet> {
  late final Future<List<InfoHonitby>> _info = ref.read(nliKlientProvider).honitbyVBode(widget.bod);
  bool _ukladam = false;
  String? _chyba;

  Future<void> _uloz(InfoHonitby h) async {
    setState(() {
      _ukladam = true;
      _chyba = null;
    });
    try {
      final tvar = await ref.read(nliKlientProvider).tvarHonitby(widget.bod, vymeraHa: h.vymeraHa);
      if (tvar == null) throw const ChybaNli('Na tomto místě se nepodařilo najít hranici honitby.');
      await ref
          .read(databazeProvider)
          .ulozHonitbu(nazev: h.nazev, kod: h.kod, hraniceGeojson: tvar.toGeojson(), vymeraHa: h.vymeraHa);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Honitba ${h.nazev} je uložená a bude vidět i bez signálu.')));
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _ukladam = false;
          _chyba = e is ChybaNli ? e.zprava : 'Uložení se nepovedlo. Zkontrolujte připojení k internetu.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: FutureBuilder(
          future: _info,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Row(
                  children: [
                    SizedBox.square(dimension: 28, child: CircularProgressIndicator()),
                    SizedBox(width: 16),
                    Text('Zjišťuji honitbu podle NLI…'),
                  ],
                ),
              );
            }
            if (snap.hasError) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Službu NLI se nepodařilo zastihnout. Honitbu jde vybrat jen s internetem.',
                  style: text.bodyLarge,
                ),
              );
            }
            final seznam = snap.data ?? const [];
            if (seznam.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Text('Tady podle NLI žádná honitba není.', style: text.bodyLarge),
              );
            }
            final h = seznam.first;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h.nazev, style: text.titleLarge),
                const SizedBox(height: 6),
                Text(['Kód ${h.kod}', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '), style: text.bodyLarge),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _ukladam ? null : () => _uloz(h),
                    icon: _ukladam
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.bookmark_add_outlined),
                    label: Text(_ukladam ? 'Stahuji hranici…' : 'Uložit jako moji honitbu'),
                  ),
                ),
                if (_chyba != null) ...[
                  const SizedBox(height: 10),
                  Text(_chyba!, style: TextStyle(color: barvy.error)),
                ],
                const SizedBox(height: 12),
                Text(
                  'Hranice se uloží do telefonu, takže bude na mapě i bez signálu. Zakreslení NLI není právně '
                  'závazné.',
                  style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
