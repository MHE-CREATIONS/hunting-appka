import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import 'soubory.dart';
import 'ulovek_formular.dart';

/// Záznam vyšetření na svalovce a připojení protokolu z laboratoře.
Future<void> ukazVysetreni(BuildContext context, {required int ulovekId, Vysetreni? vysetreni}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _VysetreniSheet(ulovekId, vysetreni),
    );

class _VysetreniSheet extends ConsumerStatefulWidget {
  const _VysetreniSheet(this.ulovekId, this.puvodni);

  final int ulovekId;
  final Vysetreni? puvodni;

  @override
  ConsumerState<_VysetreniSheet> createState() => _VysetreniSheetState();
}

class _VysetreniSheetState extends ConsumerState<_VysetreniSheet> {
  late DateTime _odebrano = widget.puvodni?.odebrano ?? DateTime.now();
  late MetodaVysetreni _metoda = widget.puvodni?.metoda ?? MetodaVysetreni.traviciAkreditovana;
  late final _laborator = TextEditingController(text: widget.puvodni?.laborator);
  late final _protokol = TextEditingController(text: widget.puvodni?.cisloProtokolu);
  late bool _pirko = widget.puvodni?.pirko ?? true;
  late VysledekVysetreni _vysledek = widget.puvodni?.vysledek ?? VysledekVysetreni.ceka;
  late final DateTime? _datumVysledku = widget.puvodni?.datumVysledku;
  late String? _soubor = widget.puvodni?.protokolSoubor;

  @override
  void dispose() {
    _laborator.dispose();
    _protokol.dispose();
    super.dispose();
  }

  Future<void> _uloz() async {
    String? t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    await ref
        .read(databazeProvider)
        .ulozVysetreni(
          VysetreniTabulkaCompanion(
            ulovekId: Value(widget.ulovekId),
            odebrano: Value(_odebrano),
            metoda: Value(_metoda),
            laborator: Value(t(_laborator)),
            cisloProtokolu: Value(t(_protokol)),
            pirko: Value(_pirko),
            vysledek: Value(_vysledek),
            datumVysledku: Value(_vysledek == VysledekVysetreni.ceka ? null : (_datumVysledku ?? DateTime.now())),
            protokolSoubor: Value(_soubor),
          ),
          id: widget.puvodni?.id,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vyšetření na svalovce', style: text.titleLarge),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Odběr vzorku'),
                subtitle: Text(formatDatum(_odebrano)),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _odebrano,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _odebrano = d);
                },
              ),
              DropdownButtonFormField<MetodaVysetreni>(
                initialValue: _metoda,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Metoda'),
                items: [for (final m in MetodaVysetreni.values) DropdownMenuItem(value: m, child: Text(m.nazev))],
                onChanged: (v) => setState(() => _metoda = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _laborator,
                decoration: const InputDecoration(labelText: 'Laboratoř (např. SVÚ Praha)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _protokol,
                decoration: const InputDecoration(labelText: 'Číslo protokolu'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Přiloženo pírko (ocásek)'),
                value: _pirko,
                onChanged: (v) => setState(() => _pirko = v),
              ),
              const SizedBox(height: 4),
              Text('Výsledek', style: text.labelLarge),
              RadioGroup<VysledekVysetreni>(
                groupValue: _vysledek,
                onChanged: (v) => setState(() => _vysledek = v!),
                child: Column(
                  children: [
                    for (final v in VysledekVysetreni.values)
                      RadioListTile(contentPadding: EdgeInsets.zero, value: v, title: Text(v.nazev)),
                  ],
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.attach_file),
                title: Text(_soubor == null ? 'Připojit protokol (PDF nebo fotka)' : Dokumenty.jmeno(_soubor!)),
                onTap: _soubor == null
                    ? () async {
                        final c = await Dokumenty.vyberAUloz('protokoly', 'protokol');
                        if (c != null) setState(() => _soubor = c);
                      }
                    : () => Dokumenty.otevri(_soubor!),
                trailing: _soubor == null
                    ? null
                    : IconButton(
                        tooltip: 'Odebrat soubor',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _soubor = null),
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (widget.puvodni != null)
                    TextButton(
                      onPressed: () async {
                        await ref.read(databazeProvider).smazVysetreni(widget.puvodni!.id);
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
