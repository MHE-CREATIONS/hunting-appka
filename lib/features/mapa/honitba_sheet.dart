import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../data/barvy_honiteb.dart';
import '../../data/databaze.dart';
import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';

final _ha = NumberFormat('#,##0', 'cs');

String formatHa(double? ha) => ha == null ? '' : '${_ha.format(ha)} ha';

/// Po klepnutí do mapy: která honitba tu je podle NLI a možnost ji uložit.
Future<void> ukazHonitbuVBode(BuildContext context, Souradnice bod) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _HonitbaVBodeSheet(bod));

/// Detail uložené honitby (klepnutí dovnitř její hranice).
Future<void> ukazUlozenouHonitbu(BuildContext context, Honitba h) =>
    showModalBottomSheet<void>(context: context, builder: (_) => _UlozenaHonitba(h.id));

class _UlozenaHonitba extends ConsumerWidget {
  const _UlozenaHonitba(this.id);

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vsechny = ref.watch(honitbyProvider).value ?? const <Honitba>[];
    final h = vsechny.where((x) => x.id == id).firstOrNull;
    if (h == null) return const SizedBox(height: 120);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.nazev, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              [if (h.kod != null) 'Kód ${h.kod}', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Text('Barva hranice', style: text.labelLarge),
            const SizedBox(height: 8),
            VolbaBarvyHonitby(h: h, vsechny: vsechny),
          ],
        ),
      ),
    );
  }
}

/// Řada barevných koleček pro volbu barvy hranice honitby.
class VolbaBarvyHonitby extends ConsumerWidget {
  const VolbaBarvyHonitby({super.key, required this.h, required this.vsechny});

  final Honitba h;
  final List<Honitba> vsechny;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aktualni = barvaHonitby(h, vsechny);
    final okraj = Theme.of(context).colorScheme.onSurface;
    return Wrap(
      spacing: 4,
      children: [
        for (final b in barvyHoniteb)
          Semantics(
            selected: b == aktualni,
            label: 'Barva ${hexBarvy(b)}',
            child: InkResponse(
              radius: 28,
              onTap: () => ref.read(databazeProvider).upravHonitbu(h.id, HonitbyCompanion(barva: Value(b.toARGB32()))),
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: b,
                      shape: BoxShape.circle,
                      border: b == aktualni ? Border.all(color: okraj, width: 3) : null,
                    ),
                    child: b == aktualni ? const Icon(Icons.check, size: 18, color: Colors.black87) : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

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
      final detail = await ref
          .read(nliKlientProvider)
          .stahniHonitbu(h.kod, nazev: h.nazev, vymeraHa: h.vymeraHa, bod: widget.bod);
      await ref.read(databazeProvider).ulozHonitbuZNli(detail);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            detail.neuplna
                ? 'Honitba ${detail.nazev} je uložená, ale jen část: ${formatHa(detail.tvar.plochaHa)} '
                      'z ${formatHa(detail.vymeraHa)}. Přesnou hranici teď NLI neposlal.'
                : detail.zMapy
                ? 'Honitba ${detail.nazev} je uložená podle obrysu z mapy. Přesnou hranici teď NLI neposlal.'
                : 'Honitba ${detail.nazev} je uložená a bude vidět i bez signálu.',
          ),
        ),
      );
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
