import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../dnes/meteo_mista_vyber.dart';
import 'mapa_stav.dart';

/// Formulář pro nové zařízení nebo místo na mapě.
Future<void> ukazNovyBod(BuildContext context, {required double lat, required double lon}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NovyBodSheet(lat: lat, lon: lon),
    );

class _NovyBodSheet extends ConsumerStatefulWidget {
  const _NovyBodSheet({required this.lat, required this.lon});

  final double lat;
  final double lon;

  @override
  ConsumerState<_NovyBodSheet> createState() => _NovyBodSheetState();
}

class _NovyBodSheetState extends ConsumerState<_NovyBodSheet> {
  TypZarizeni _typ = TypZarizeni.posed;
  final _nazev = TextEditingController();
  final _poznamka = TextEditingController();
  bool _nazevUpraven = false;
  bool _ukladam = false;

  @override
  void initState() {
    super.initState();
    _navrhniNazev();
  }

  @override
  void dispose() {
    _nazev.dispose();
    _poznamka.dispose();
    super.dispose();
  }

  Future<void> _navrhniNazev() async {
    if (_nazevUpraven) return;
    final pocet = await ref.read(databazeProvider).pocetZarizeni(_typ);
    if (mounted && !_nazevUpraven) _nazev.text = '${_typ.nazev} ${pocet + 1}';
  }

  Future<void> _uloz() async {
    final nazev = _nazev.text.trim();
    if (nazev.isEmpty) return;
    setState(() => _ukladam = true);
    await ref
        .read(databazeProvider)
        .pridejZarizeni(typ: _typ, nazev: nazev, lat: widget.lat, lon: widget.lon, poznamka: textNeboNull(_poznamka));
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uloženo: $nazev')));
  }

  /// Uloží bod jen jako místo pro předpověď počasí (ne jako zařízení).
  Future<void> _ulozProPocasi() async {
    final ulozeno = await ulozMistoProPocasi(context, ref, lat: widget.lat, lon: widget.lon);
    if (!ulozeno || !mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uloženo pro počasí na obrazovce Dnes')));
  }

  /// Začne kreslit teritorium, tohle místo je jeho první bod.
  void _zakresliTeritorium() {
    ref.read(kresleniProvider.notifier).zacni(prvniBod: (lat: widget.lat, lon: widget.lon));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nové místo', style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${widget.lat.toStringAsFixed(5)} N, ${widget.lon.toStringAsFixed(5)} E',
                style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in TypZarizeni.values)
                    ChoiceChip(
                      avatar: Icon(t.ikona, size: 20),
                      label: Text(t.nazev),
                      selected: _typ == t,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _typ = t);
                        _navrhniNazev();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nazev,
                decoration: const InputDecoration(labelText: 'Název'),
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _nazevUpraven = true,
              ),
              const SizedBox(height: 12),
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
                  onPressed: _ukladam ? null : _uloz,
                  icon: const Icon(Icons.check),
                  label: const Text('Uložit místo'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _ukladam ? null : _ulozProPocasi,
                  icon: const Icon(Icons.air),
                  label: const Text('Místo pro počasí'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _ukladam ? null : _zakresliTeritorium,
                  icon: const Icon(Icons.pentagon_outlined),
                  label: const Text('Zakreslit teritorium zvěře'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
