import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../data/barvy_honiteb.dart';
import '../../data/databaze.dart';
import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';
import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';
import '../honitby/kontakty.dart';
import 'vyskyt_vrstva.dart';

final _ha = NumberFormat('#,##0', 'cs');

String formatHa(double? ha) => ha == null ? '' : '${_ha.format(ha)} ha';

/// Co uživateli říct po uložení honitby z NLI.
String zpravaOUlozeni(DetailHonitby d) {
  if (d.zMapy) return 'Honitba ${d.nazev} je uložená podle obrysu z mapy. Přesnou hranici teď NLI neposlal.';
  return 'Honitba ${d.nazev} je uložená a bude vidět i bez signálu.';
}

/// Po klepnutí do mapy: která honitba tu je podle NLI a možnost ji uložit.
Future<void> ukazHonitbuVBode(BuildContext context, Souradnice bod) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _HonitbaVBodeSheet(bod));

/// Detail uložené honitby (klepnutí dovnitř její hranice).
Future<void> ukazUlozenouHonitbu(BuildContext context, Honitba h) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _UlozenaHonitba(h.id));

class _UlozenaHonitba extends ConsumerStatefulWidget {
  const _UlozenaHonitba(this.id);

  final int id;

  @override
  ConsumerState<_UlozenaHonitba> createState() => _UlozenaHonitbaState();
}

class _UlozenaHonitbaState extends ConsumerState<_UlozenaHonitba> {
  // Vlastní honitba má kontakt uložený, NLI se proto ptáme jen na vyžádání.
  StavEvidence? _stav;
  DetailHonitby? _detail;

  Future<void> _nacti(String kod) async {
    setState(() => _stav = StavEvidence.nacita);
    try {
      _detail = await ref.read(nliKlientProvider).detailHonitby(kod);
      _stav = StavEvidence.hotovo;
    } on Exception {
      _stav = StavEvidence.chyba;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final vsechny = ref.watch(honitbyProvider).value ?? const <Honitba>[];
    final h = vsechny.where((x) => x.id == widget.id).firstOrNull;
    if (h == null) return const SizedBox(height: 120);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final kod = h.kod;
    final maKontakt = ref.watch(kontaktyProvider).value?.any((k) => k.honitbaKod == kod) ?? true;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(h.nazev, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              [if (kod != null) 'Kód $kod', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            if (kod != null) ...[
              KontaktyHonitbySekce(kod: kod, nazev: h.nazev, stav: _stav, detail: _detail, onZnovu: () => _nacti(kod)),
              if (_stav == null && !maKontakt)
                TextButton.icon(
                  icon: const Icon(Icons.search),
                  label: const Text('Najít kontakt v evidenci NLI'),
                  onPressed: () => _nacti(kod),
                ),
            ],
            if (h.tvar case final tvar? when tvar.prstence.isNotEmpty)
              ZverVOkoliSekce(tvar: tvar, honitbaId: h.id, kod: h.kod),
            const NadpisSekce('Barva hranice'),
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
                      borderRadius: Zaobleni.prvek,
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
  late final Future<List<InfoHonitby>> _info = _zjisti();
  bool _ukladam = false;
  String? _chyba;

  /// Údaje z evidence podle kódu. Chybějící kód = dotaz selhal.
  final _detaily = <String, DetailHonitby>{};
  var _evidence = StavEvidence.nacita;

  /// Vybraná honitba. Null, dokud není jisté, ve které bod leží.
  String? _kod;
  bool _vybranoRucne = false;

  Future<List<InfoHonitby>> _zjisti() async {
    final seznam = await ref.read(nliKlientProvider).honitbyVBode(widget.bod);
    if (seznam.length == 1) _kod = seznam.single.kod;
    if (seznam.isNotEmpty) unawaited(_nactiEvidenci(seznam));
    return seznam;
  }

  /// Služba vrací i sousední honitby. Při dohledávce by to znamenalo volat
  /// špatným lidem, proto o správné rozhodne až přesná hranice.
  Future<void> _nactiEvidenci(List<InfoHonitby> seznam) async {
    if (mounted) setState(() => _evidence = StavEvidence.nacita);
    final nli = ref.read(nliKlientProvider);
    await Future.wait([
      for (final h in seznam)
        if (!_detaily.containsKey(h.kod)) _nactiDetail(nli, h.kod),
      if (_kod == null) _urciZMapy(nli),
    ]);
    if (mounted) setState(() => _evidence = StavEvidence.hotovo);
  }

  /// Obrys z mapy určí honitbu, i když přesná služba neodpovídá.
  Future<void> _urciZMapy(NliKlient nli) async {
    try {
      final h = await nli.honitbaVBode(widget.bod);
      if (h != null && mounted && _kod == null) setState(() => _kod = h.kod);
    } on Exception {
      // Rozhodne přesná hranice, nebo si uživatel vybere sám.
    }
  }

  Future<void> _nactiDetail(NliKlient nli, String kod) async {
    try {
      final d = await nli.detailHonitby(kod);
      if (d == null || !mounted) return;
      setState(() {
        _detaily[kod] = d;
        if (!_vybranoRucne && d.tvar.obsahuje(widget.bod)) _kod = kod;
      });
    } on Exception {
      // Zůstane bez údajů, blok kontaktů nabídne nový pokus.
    }
  }

  Future<void> _uloz(InfoHonitby h) async {
    setState(() {
      _ukladam = true;
      _chyba = null;
    });
    try {
      final detail = await ref.read(nliKlientProvider).stahniHonitbu(h.kod, nazev: h.nazev, vymeraHa: h.vymeraHa);
      await ref.read(databazeProvider).ulozHonitbuZNli(detail);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(zpravaOUlozeni(detail))));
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
      child: SingleChildScrollView(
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
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Službu NLI se nepodařilo zastihnout. Honitbu jde vybrat jen s internetem.',
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  // Zavolat jde i bez dat, stačí mít kontakt uložený.
                  TextButton.icon(
                    icon: const Icon(Icons.contact_phone_outlined),
                    label: const Text('Uložené kontakty'),
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.pop(context);
                      router.go('/vice/kontakty');
                    },
                  ),
                ],
              );
            }
            final seznam = snap.data ?? const [];
            if (seznam.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Text('Tady podle NLI žádná honitba není.', style: text.bodyLarge),
              );
            }
            final h = seznam.where((x) => x.kod == _kod).firstOrNull;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (h == null)
                  Text(
                    _evidence == StavEvidence.nacita
                        ? 'Zjišťuji, ve které honitbě místo leží…'
                        : 'NLI místo nepřiřadilo k jedné honitbě. Vyberte ji podle mapy.',
                    style: text.bodyLarge,
                  )
                else ...[
                  Text(h.nazev, style: text.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    ['Kód ${h.kod}', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
                    style: text.bodyLarge,
                  ),
                ],
                if (seznam.length > 1) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final x in seznam)
                        ChoiceChip(
                          label: Text(x.nazev),
                          selected: x.kod == _kod,
                          onSelected: _ukladam
                              ? null
                              : (_) => setState(() {
                                  _kod = x.kod;
                                  _vybranoRucne = true;
                                }),
                        ),
                    ],
                  ),
                ],
                if (h != null)
                  KontaktyHonitbySekce(
                    kod: h.kod,
                    nazev: h.nazev,
                    detail: _detaily[h.kod],
                    stav: _detaily.containsKey(h.kod)
                        ? StavEvidence.hotovo
                        : _evidence == StavEvidence.nacita
                        ? StavEvidence.nacita
                        : StavEvidence.chyba,
                    onZnovu: () => _nactiEvidenci(seznam),
                  ),
                if (h != null)
                  ZverVOkoliSekce(
                    kod: h.kod,
                    tvar:
                        _detaily[h.kod]?.tvar ??
                        Polygon([
                          [widget.bod],
                        ]),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _ukladam || h == null ? null : () => _uloz(h),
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
