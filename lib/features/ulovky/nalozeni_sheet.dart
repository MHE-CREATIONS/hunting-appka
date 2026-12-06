import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../data/zverina.dart';
import 'soubory.dart';
import 'ulovek_detail.dart' show UpozorneniSeznam;
import 'ulovek_formular.dart';

/// Záznam o naložení s kusem (§ 51 odst. 1: evidence prodeje a vlastní spotřeby).
Future<void> ukazNalozeni(BuildContext context, {required Ulovek ulovek, Nalozeni? nalozeni}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NalozeniSheet(ulovek, nalozeni),
    );

class _NalozeniSheet extends ConsumerStatefulWidget {
  const _NalozeniSheet(this.ulovek, this.puvodni);

  final Ulovek ulovek;
  final Nalozeni? puvodni;

  @override
  ConsumerState<_NalozeniSheet> createState() => _NalozeniSheetState();
}

class _NalozeniSheetState extends ConsumerState<_NalozeniSheet> {
  late TypNalozeni _typ = widget.puvodni?.typ ?? TypNalozeni.vlastniSpotreba;
  late OdberatelVKuzi _odberatelTyp = widget.puvodni?.odberatelTyp ?? OdberatelVKuzi.spotrebitel;
  late DateTime _datum = widget.puvodni?.datum ?? DateTime.now();
  late final _odberatel = TextEditingController(text: widget.puvodni?.odberatel);
  late final _adresa = TextEditingController(text: widget.puvodni?.odberatelAdresa);
  late final _mnozstvi = TextEditingController(text: _c(widget.puvodni?.mnozstviKg));
  late final _cena = TextEditingController(text: _c(widget.puvodni?.cenaKc));
  late final _poznamka = TextEditingController(text: widget.puvodni?.poznamka);
  late String? _doklad = widget.puvodni?.doklad;

  static String _c(double? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '').replaceAll('.', ',');
  static double? _n(String s) => double.tryParse(s.replaceAll(',', '.').replaceAll(' ', ''));

  @override
  void dispose() {
    for (final c in [_odberatel, _adresa, _mnozstvi, _cena, _poznamka]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _popisOdberatele => switch (_typ) {
    TypNalozeni.vlastniSpotreba => 'Kdo (lovec, člen spolku)',
    TypNalozeni.prodejVKuzi => 'Odběratel (jméno nebo firma)',
    TypNalozeni.vykup => 'Výkup (zařízení pro zacházení se zvěřinou)',
    TypNalozeni.likvidace => 'Asanační podnik',
  };

  Future<void> _uloz() async {
    String? t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    await ref
        .read(databazeProvider)
        .ulozNalozeni(
          NalozeniTabulkaCompanion(
            ulovekId: Value(widget.ulovek.id),
            typ: Value(_typ),
            odberatelTyp: Value(_typ == TypNalozeni.prodejVKuzi ? _odberatelTyp : null),
            datum: Value(_datum),
            odberatel: Value(t(_odberatel)),
            odberatelAdresa: Value(t(_adresa)),
            mnozstviKg: Value(_n(_mnozstvi.text)),
            cenaKc: Value(_typ == TypNalozeni.vlastniSpotreba ? null : _n(_cena.text)),
            doklad: Value(_doklad),
            poznamka: Value(t(_poznamka)),
          ),
          id: widget.puvodni?.id,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final vysetreni = ref.watch(vysetreniProvider).value ?? const <Vysetreni>[];
    final upozorneni = upozorneniUlovku(
      widget.ulovek,
      vysetreni: vysetreni,
      typ: _typ,
      odberatel: _typ == TypNalozeni.prodejVKuzi ? _odberatelTyp : null,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Naložení s kusem', style: text.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in TypNalozeni.values)
                    ChoiceChip(
                      avatar: Icon(t.ikona, size: 20),
                      label: Text(t.nazev),
                      selected: _typ == t,
                      onSelected: (_) => setState(() => _typ = t),
                    ),
                ],
              ),
              if (_typ == TypNalozeni.prodejVKuzi) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<OdberatelVKuzi>(
                  initialValue: _odberatelTyp,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Komu'),
                  items: [for (final o in OdberatelVKuzi.values) DropdownMenuItem(value: o, child: Text(o.nazev))],
                  onChanged: (v) => setState(() => _odberatelTyp = v!),
                ),
              ],
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Datum'),
                subtitle: Text(formatDatum(_datum)),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _datum,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (d != null) setState(() => _datum = d);
                },
              ),
              TextField(
                controller: _odberatel,
                decoration: InputDecoration(labelText: _popisOdberatele),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _adresa,
                decoration: const InputDecoration(labelText: 'Adresa'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mnozstvi,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Množství', suffixText: 'kg'),
                    ),
                  ),
                  if (_typ != TypNalozeni.vlastniSpotreba) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _cena,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: _typ == TypNalozeni.likvidace ? 'Náklady' : 'Cena',
                          suffixText: 'Kč',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _poznamka,
                decoration: const InputDecoration(labelText: 'Poznámka'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.attach_file),
                title: Text(_doklad == null ? 'Připojit doklad (PDF nebo fotka)' : Dokumenty.jmeno(_doklad!)),
                onTap: _doklad == null
                    ? () async {
                        final c = await Dokumenty.vyberAUloz('doklady', 'doklad');
                        if (c != null) setState(() => _doklad = c);
                      }
                    : () => Dokumenty.otevri(_doklad!),
                trailing: _doklad == null
                    ? null
                    : IconButton(
                        tooltip: 'Odebrat soubor',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _doklad = null),
                      ),
              ),
              UpozorneniSeznam(upozorneni),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (widget.puvodni != null)
                    TextButton(
                      onPressed: () async {
                        await ref.read(databazeProvider).smazNalozeni(widget.puvodni!.id);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Smazat'),
                    ),
                  const Spacer(),
                  FilledButton(onPressed: _uloz, child: const Text('Uložit')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
