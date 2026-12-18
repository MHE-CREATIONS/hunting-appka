import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../widgets/spolecne.dart';

final _fmtDatum = DateFormat('d. M. y', 'cs');
final _cislo = NumberFormat('0.#', 'cs');

String formatMnozstvi(double v, String jednotka) => '${_cislo.format(v)} $jednotka';

/// Odhad dalšího doplnění z historie zařízení.
class OdhadDoplneni {
  const OdhadDoplneni({this.posledni, this.spotrebaZaDen, this.pristi, this.zOdhadu = false});

  final Doplneni? posledni;

  /// Průměrná spotřeba za den (v jednotce posledního doplnění).
  final double? spotrebaZaDen;

  /// Kdy zásoba nejspíš dojde.
  final DateTime? pristi;

  /// Spotřeba je spočtená z historie (ne zadaná ručně).
  final bool zOdhadu;
}

/// Spotřeba se počítá z dvojic po sobě jdoucích doplnění: co bylo po minulém
/// doplnění (doplněno + zbytek), minus co zbývalo při dalším, za počet dní.
/// Když historie nestačí, použije se ručně zadaná denní spotřeba zařízení.
OdhadDoplneni odhadDoplneni(Zarizeni z, List<Doplneni> vse) {
  final historie = vse.where((d) => d.zarizeniId == z.id).toList()..sort((a, b) => a.datum.compareTo(b.datum));
  if (historie.isEmpty) return OdhadDoplneni(spotrebaZaDen: z.denniSpotreba);
  final sazby = <double>[];
  for (var i = 1; i < historie.length; i++) {
    final a = historie[i - 1];
    final b = historie[i];
    final dni = b.datum.difference(a.datum).inHours / 24;
    if (b.zbytek == null || dni < 0.5 || a.jednotka != b.jednotka) continue;
    final spotreba = a.mnozstvi + (a.zbytek ?? 0) - b.zbytek!;
    if (spotreba > 0) sazby.add(spotreba / dni);
  }
  final posledni = historie.last;
  final poslednich = sazby.length > 3 ? sazby.sublist(sazby.length - 3) : sazby;
  final zOdhadu = poslednich.isNotEmpty;
  final sazba = zOdhadu ? poslednich.reduce((a, b) => a + b) / poslednich.length : z.denniSpotreba;
  DateTime? pristi;
  if (sazba != null && sazba > 0) {
    final zasoba = posledni.mnozstvi + (posledni.zbytek ?? 0);
    pristi = posledni.datum.add(Duration(hours: (zasoba / sazba * 24).round()));
  }
  return OdhadDoplneni(posledni: posledni, spotrebaZaDen: sazba, pristi: pristi, zOdhadu: zOdhadu);
}

/// Štítek s termínem dalšího doplnění.
Widget stitekDoplneni(BuildContext context, OdhadDoplneni o) {
  final barvy = Theme.of(context).colorScheme;
  final pristi = o.pristi;
  if (o.posledni == null) return Stitek('Nedoplněno', barva: barvy.onSurfaceVariant);
  if (pristi == null) return Stitek('Doplněno ${_fmtDatum.format(o.posledni!.datum)}', barva: barvy.onSurfaceVariant);
  final dnes = DateUtils.dateOnly(DateTime.now());
  final dni = DateUtils.dateOnly(pristi).difference(dnes).inDays;
  if (dni < 0) return Stitek('Došlo', barva: barvy.error, ikona: Icons.warning_amber);
  if (dni == 0) return Stitek('Doplnit dnes', barva: barvy.error);
  if (dni <= 3) return Stitek('Doplnit do $dni d.', barva: barvy.primary);
  return Stitek('Vydrží do ${DateFormat('d. M.', 'cs').format(pristi)}', barva: barvy.onSurfaceVariant);
}

String _navrhMaterialu(TypZarizeni t) => switch (t) {
  TypZarizeni.vnadiste || TypZarizeni.zasyp => 'Kukuřice',
  TypZarizeni.krmelec => 'Seno',
  TypZarizeni.slanisko => 'Sůl',
  _ => '',
};

const _navrhyMaterialu = ['Kukuřice', 'Pšenice', 'Oves', 'Seno', 'Jadrné krmivo', 'Řepa', 'Sůl'];
const _jednotky = ['kg', 'l', 'ks', 'balík'];

/// Volba zařízení k doplnění (z tlačítka + dole).
Future<void> vyberZarizeniKDoplneni(BuildContext context) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _VyberZarizeni());

class _VyberZarizeni extends ConsumerWidget {
  const _VyberZarizeni();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vse = ref.watch(zarizeniProvider).value ?? const <Zarizeni>[];
    final doplneni = ref.watch(doplneniProvider).value ?? const <Doplneni>[];
    final seznam = vse.where((z) => z.typ.doplnujeSe).toList();
    final odhady = {for (final z in seznam) z.id: odhadDoplneni(z, doplneni)};
    // Nejdřív to, co dojde nejdřív.
    seznam.sort((a, b) {
      final pa = odhady[a.id]!.pristi;
      final pb = odhady[b.id]!.pristi;
      if (pa == null && pb == null) return a.nazev.compareTo(b.nazev);
      if (pa == null) return 1;
      if (pb == null) return -1;
      return pa.compareTo(pb);
    });

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Které zařízení?', style: Theme.of(context).textTheme.titleLarge),
            ),
            if (seznam.isEmpty)
              const PrazdnyStav(
                ikona: Icons.inventory_2_outlined,
                text: 'Nemáte žádné vnadiště, krmelec, zásyp ani slanisko.\nPřidáte je dlouhým stiskem na mapě.',
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final z in seznam)
                      ListTile(
                        leading: Icon(z.typ.ikona),
                        title: Text(z.nazev),
                        trailing: stitekDoplneni(context, odhady[z.id]!),
                        onTap: () {
                          Navigator.pop(context);
                          zapisDoplneni(context, z);
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Formulář záznamu o doplnění.
Future<void> zapisDoplneni(BuildContext context, Zarizeni z) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _DoplneniFormular(z),
);

class _DoplneniFormular extends ConsumerStatefulWidget {
  const _DoplneniFormular(this.z);

  final Zarizeni z;

  @override
  ConsumerState<_DoplneniFormular> createState() => _DoplneniFormularState();
}

class _DoplneniFormularState extends ConsumerState<_DoplneniFormular> {
  DateTime _datum = DateTime.now();
  late final _material = TextEditingController(text: _navrhMaterialu(widget.z.typ));
  final _mnozstvi = TextEditingController();
  final _zbytek = TextEditingController();
  late String _jednotka = widget.z.jednotka ?? 'kg';
  bool _ukladam = false;

  @override
  void initState() {
    super.initState();
    // Předvyplnit podle posledního doplnění.
    final posledni = odhadDoplneni(widget.z, ref.read(doplneniProvider).value ?? const []).posledni;
    if (posledni != null) {
      _material.text = posledni.material;
      _mnozstvi.text = _cislo.format(posledni.mnozstvi);
      _jednotka = posledni.jednotka;
    }
  }

  @override
  void dispose() {
    for (final c in [_material, _mnozstvi, _zbytek]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _naCislo(String s) => double.tryParse(s.replaceAll(',', '.').trim());

  Future<void> _uloz() async {
    final mnozstvi = _naCislo(_mnozstvi.text);
    if (mnozstvi == null || _material.text.trim().isEmpty) return;
    setState(() => _ukladam = true);
    final db = ref.read(databazeProvider);
    await db.ulozDoplneni(
      DoplneniTabulkaCompanion.insert(
        zarizeniId: widget.z.id,
        datum: _datum,
        material: _material.text.trim(),
        mnozstvi: mnozstvi,
        jednotka: Value(_jednotka),
        zbytek: Value(_naCislo(_zbytek.text)),
      ),
    );
    if (widget.z.jednotka != _jednotka) {
      await db.upravZarizeni(widget.z.id, ZarizeniTabulkaCompanion(jednotka: Value(_jednotka)));
    }
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Doplnění ${widget.z.nazev} uloženo')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final platne = _naCislo(_mnozstvi.text) != null && _material.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(widget.z.typ.ikona, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Doplnění · ${widget.z.nazev}', style: text.titleLarge)),
                ],
              ),
              const SizedBox(height: Mezery.stredni),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _datum,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _datum = DateTime(d.year, d.month, d.day, _datum.hour, _datum.minute));
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Datum',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 20),
                  ),
                  child: Text(DateUtils.isSameDay(_datum, DateTime.now()) ? 'Dnes' : _datum_(_datum)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _material,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Co'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final m in _navrhyMaterialu)
                    ChoiceChip(
                      label: Text(m),
                      showCheckmark: false,
                      selected: _material.text == m,
                      onSelected: (_) => setState(() => _material.text = m),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mnozstvi,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Doplněno'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: DropdownButtonFormField<String>(
                      initialValue: _jednotky.contains(_jednotka) ? _jednotka : 'kg',
                      decoration: const InputDecoration(labelText: 'Jednotka'),
                      items: [for (final j in _jednotky) DropdownMenuItem(value: j, child: Text(j))],
                      onChanged: (v) => setState(() => _jednotka = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _zbytek,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Kolik ještě zbývalo (nepovinné)',
                  suffixText: _jednotka,
                  helperText: 'Z toho aplikace spočítá spotřebu a příští termín.',
                ),
              ),
              const SizedBox(height: Mezery.velke),
              FilledButton.icon(
                onPressed: !platne || _ukladam ? null : _uloz,
                icon: const Icon(Icons.check),
                label: const Text('Uložit doplnění'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _datum_(DateTime d) => _fmtDatum.format(d);
}
