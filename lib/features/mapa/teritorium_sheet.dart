import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../core/geo.dart';
import '../../data/barvy_honiteb.dart' show TvarHonitby;
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/teritoria.dart';
import '../../data/typy.dart';
import '../../widgets/spolecne.dart';
import 'honitba_sheet.dart';
import 'mapa_stav.dart';
import 'teritoria_vrstva.dart';

/// Která zvěř má teritorium v místě, na které uživatel klepl. Teritoria se
/// překrývají, proto seznam.
Future<void> ukazTeritoriaVMiste(BuildContext context, Souradnice misto) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _TeritoriaVMiste(misto));

class _TeritoriaVMiste extends ConsumerWidget {
  const _TeritoriaVMiste(this.misto);

  final Souradnice misto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final teritoria = [
      for (final t in ref.watch(teritoriaProvider).value ?? const <Teritorium>[])
        if (n.ukazujeDruh(t.druh) && t.tvar.obsahuje(misto)) t,
    ];
    final ulovky = ref.watch(ulovkyProvider).value ?? const <Ulovek>[];
    // Teritorium jinak zakrývá honitbu pod sebou, proto odkaz na ni.
    final honitba = ref.watch(honitbyProvider).value?.where((h) => h.tvar?.obsahuje(misto) ?? false).firstOrNull;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Zvěř v tomto místě', style: text.titleLarge),
            const SizedBox(height: 12),
            if (teritoria.isEmpty)
              const Text('Žádné teritorium tu není.')
            else
              SkupinaKarta(children: [for (final t in teritoria) _Radek(t, uloveno: ulovenoVTeritoriu(t, ulovky))]),
            if (honitba != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    navigator.pop();
                    ukazUlozenouHonitbu(navigator.context, honitba);
                  },
                  icon: const Icon(Icons.map_outlined),
                  label: Text('Honitba ${honitba.nazev}'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Akce { upravit, prekreslit, smazat }

class _Radek extends ConsumerWidget {
  const _Radek(this.t, {required this.uloveno});

  final Teritorium t;
  final int uloveno;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: ZnackaDruhu(t.druh, velikost: 24),
    title: Text(t.druh),
    subtitle: Text(
      [
        '${t.obdobi.nazev} · ${t.tvar.plochaHa.round()} ha${uloveno > 0 ? ' · uloveno $uloveno' : ''}',
        ?t.poznamka,
      ].join('\n'),
    ),
    onTap: () => ukazFormularTeritoria(context, teritorium: t),
    trailing: PopupMenuButton<_Akce>(
      tooltip: 'Možnosti',
      itemBuilder: (_) => const [
        PopupMenuItem(value: _Akce.upravit, child: Text('Upravit')),
        PopupMenuItem(value: _Akce.prekreslit, child: Text('Nakreslit nový obvod')),
        PopupMenuItem(value: _Akce.smazat, child: Text('Smazat')),
      ],
      onSelected: (a) async {
        switch (a) {
          case _Akce.upravit:
            await ukazFormularTeritoria(context, teritorium: t);
          case _Akce.prekreslit:
            ref.read(kresleniProvider.notifier).zacni(teritoriumId: t.id);
            Navigator.of(context).pop();
          case _Akce.smazat:
            await _smaz(context, ref);
        }
      },
    ),
  );

  Future<void> _smaz(BuildContext context, WidgetRef ref) async {
    final ano = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Smazat teritorium?'),
        content: Text('${t.druh}, ${t.tvar.plochaHa.round()} ha. Úlovky zůstanou.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Zrušit')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
        ],
      ),
    );
    if (ano ?? false) await ref.read(databazeProvider).smazTeritorium(t.id);
  }
}

/// Formulář teritoria: nového s nakresleným [obvod]em, nebo úprava stávajícího.
/// Vrací true, když se uložilo.
Future<bool> ukazFormularTeritoria(BuildContext context, {String? obvod, Teritorium? teritorium}) async {
  assert((obvod == null) != (teritorium == null), 'Nové teritorium má obvod, upravované záznam.');
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _Formular(obvod: obvod, teritorium: teritorium),
      ) ??
      false;
}

class _Formular extends ConsumerStatefulWidget {
  const _Formular({this.obvod, this.teritorium});

  final String? obvod;
  final Teritorium? teritorium;

  @override
  ConsumerState<_Formular> createState() => _FormularState();
}

class _FormularState extends ConsumerState<_Formular> {
  late String? _druh = widget.teritorium?.druh;
  late ObdobiTeritoria _obdobi = widget.teritorium?.obdobi ?? ObdobiTeritoria.celorocne;
  late final _poznamka = TextEditingController(text: widget.teritorium?.poznamka);
  bool _ukladam = false;

  @override
  void dispose() {
    _poznamka.dispose();
    super.dispose();
  }

  Future<void> _uloz() async {
    final druh = _druh;
    if (druh == null) return;
    setState(() => _ukladam = true);
    await ref
        .read(databazeProvider)
        .ulozTeritorium(
          TeritoriaTabulkaCompanion(
            druh: Value(druh),
            obdobi: Value(_obdobi),
            polygonGeojson: Value.absentIfNull(widget.obvod),
            poznamka: Value(textNeboNull(_poznamka)),
          ),
          id: widget.teritorium?.id,
        );
    if (!mounted) return;
    // Uložené teritorium má být hned vidět, i když byl druh skrytý.
    final n = ref.read(nastaveniMapyProvider);
    if (!n.ukazujeDruh(druh)) {
      ref
          .read(nastaveniMapyProvider.notifier)
          .nastav(n.copyWith(teritoria: true, skryteDruhy: n.skryteDruhy.difference({druh})));
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.teritorium == null ? 'Nové teritorium' : 'Upravit teritorium', style: text.titleLarge),
              const NadpisSekce('Druh'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final d in druhySparkate)
                    ChoiceChip(
                      avatar: ZnackaDruhu(d),
                      label: Text(kratkyDruh(d)),
                      selected: _druh == d,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _druh = d),
                    ),
                ],
              ),
              const NadpisSekce('Kdy se tu drží'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in ObdobiTeritoria.values)
                    ChoiceChip(
                      label: Text(o.nazev),
                      selected: _obdobi == o,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _obdobi = o),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _poznamka,
                decoration: const InputDecoration(labelText: 'Poznámka (nepovinné)'),
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                minLines: 1,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _druh == null || _ukladam ? null : _uloz,
                  icon: const Icon(Icons.check),
                  label: const Text('Uložit teritorium'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
