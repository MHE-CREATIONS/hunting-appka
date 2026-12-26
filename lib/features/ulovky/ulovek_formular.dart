import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/poloha.dart';
import '../../data/databaze.dart';
import '../../data/plan_lovu.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../data/zverina.dart';
import '../../widgets/ikony_zvere.dart';

final _datumCas = DateFormat('d. M. y H:mm', 'cs');
final _datum = DateFormat('d. M. y', 'cs');

/// Nový úlovek nebo úprava existujícího.
class UlovekFormular extends ConsumerStatefulWidget {
  const UlovekFormular({super.key, this.ulovek});

  final Ulovek? ulovek;

  @override
  ConsumerState<UlovekFormular> createState() => _UlovekFormularState();
}

class _UlovekFormularState extends ConsumerState<UlovekFormular> {
  late DateTime _datum = widget.ulovek?.datum ?? DateTime.now();
  late String _druh = widget.ulovek?.druh ?? 'Srnec obecný';
  late final _kategorie = TextEditingController(text: widget.ulovek?.kategorie);
  late Pohlavi _pohlavi = widget.ulovek?.pohlavi ?? Pohlavi.neurceno;
  late int? _vekovaTrida = widget.ulovek?.vekovaTrida;
  late ZpusobUlovku _zpusob = widget.ulovek?.zpusob ?? ZpusobUlovku.individualni;
  late final _hmotnost = TextEditingController(text: _cislo(widget.ulovek?.hmotnostKg));
  late int? _honitbaId = widget.ulovek?.honitbaId;
  late int? _plombaId = widget.ulovek?.plombaId;
  late final _lovec = TextEditingController(text: widget.ulovek?.lovec);
  late final _povolenka = TextEditingController(text: widget.ulovek?.cisloPovolenky);
  late Souradnice? _poloha = widget.ulovek?.lat == null ? null : (lat: widget.ulovek!.lat!, lon: widget.ulovek!.lon!);
  late bool _prohlednuto = widget.ulovek?.prohlidkaDatum != null;
  late DateTime _prohlidka = widget.ulovek?.prohlidkaDatum ?? DateTime.now();
  late final _osoba = TextEditingController(text: widget.ulovek?.proskolenaOsoba);
  late final _osobaCislo = TextEditingController(text: widget.ulovek?.proskolenaOsobaCislo);
  late bool _riziko = widget.ulovek?.riziko ?? false;
  late final _poznamka = TextEditingController(text: widget.ulovek?.poznamka);
  bool _ukladam = false;

  /// Kategorie zadaná ručně (není mezi nabídnutými).
  late bool _jina =
      (widget.ulovek?.kategorie?.isNotEmpty ?? false) &&
      !kategorieDruhu(widget.ulovek!.druh).any((k) => k.nazev == widget.ulovek!.kategorie);

  KategorieZvere? _vybranaKategorie(List<KategorieZvere> navrhy) =>
      _jina ? null : navrhy.where((k) => k.nazev == _kategorie.text).firstOrNull;

  static String _cislo(double? v) => v == null ? '' : NumberFormat('0.#', 'cs').format(v);
  static double? _naCislo(String s) => double.tryParse(s.replaceAll(',', '.').trim());
  static String? _text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  @override
  void initState() {
    super.initState();
    if (widget.ulovek == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final honitby = ref.read(honitbyProvider).value ?? const [];
        if (honitby.length == 1 && mounted) setState(() => _honitbaId = honitby.first.id);
        final p = await ref.read(posledniPolohaProvider.future);
        if (p != null && mounted && _poloha == null) setState(() => _poloha = p);
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_kategorie, _hmotnost, _lovec, _povolenka, _osoba, _osobaCislo, _poznamka]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _vyberDatumCas(DateTime puvodni) async {
    final d = await showDatePicker(
      context: context,
      initialDate: puvodni,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d == null || !mounted) return null;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(puvodni));
    return DateTime(d.year, d.month, d.day, t?.hour ?? puvodni.hour, t?.minute ?? puvodni.minute);
  }

  Future<void> _uloz() async {
    setState(() => _ukladam = true);
    final data = UlovkyCompanion(
      datum: Value(_datum),
      druh: Value(_druh),
      kategorie: Value(_text(_kategorie)),
      pohlavi: Value(_pohlavi),
      vekovaTrida: Value(maVekovouTridu(_druh, _text(_kategorie), _pohlavi) ? _vekovaTrida : null),
      zpusob: Value(_zpusob),
      hmotnostKg: Value(_naCislo(_hmotnost.text)),
      honitbaId: Value(_honitbaId),
      plombaId: Value(_plombaId),
      lovec: Value(_text(_lovec)),
      cisloPovolenky: Value(_text(_povolenka)),
      lat: Value(_poloha?.lat),
      lon: Value(_poloha?.lon),
      prohlidkaDatum: Value(_prohlednuto ? _prohlidka : null),
      proskolenaOsoba: Value(_prohlednuto ? _text(_osoba) : null),
      proskolenaOsobaCislo: Value(_prohlednuto ? _text(_osobaCislo) : null),
      riziko: Value(_prohlednuto && _riziko),
      poznamka: Value(_text(_poznamka)),
    );
    final id = await ref.read(databazeProvider).ulozUlovek(data, id: widget.ulovek?.id);
    if (!mounted) return;
    if (widget.ulovek == null) {
      context.pushReplacement('/denik/ulovek/$id');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final honitby = ref.watch(honitbyProvider).value ?? const <Honitba>[];
    final plomby = ref.watch(plombyProvider).value ?? const <Plomba>[];
    final dostupne = plomby.where((p) => p.stav == StavPlomby.volna || p.id == widget.ulovek?.plombaId).toList();
    final sparkata = jeSparkata(_druh);
    final navrhy = kategorieDruhu(_druh);

    Widget nadpis(String s) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(s, style: text.titleMedium?.copyWith(color: barvy.primary)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.ulovek == null ? 'Nový úlovek' : 'Upravit úlovek')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: const Text('Datum a čas ulovení'),
            subtitle: Text(_datumCas.format(_datum), style: text.bodyLarge),
            onTap: () async {
              final d = await _vyberDatumCas(_datum);
              if (d != null) setState(() => _datum = d);
            },
          ),
          DropdownButtonFormField<String>(
            initialValue: druhyZvere.contains(_druh) ? _druh : 'Jiný druh',
            decoration: const InputDecoration(labelText: 'Druh'),
            items: [for (final d in druhyZvere) DropdownMenuItem(value: d, child: Text(d))],
            onChanged: (v) => setState(() {
              _druh = v!;
              _kategorie.clear();
              _jina = false;
              _pohlavi = Pohlavi.neurceno;
              _vekovaTrida = null;
            }),
          ),
          if (navrhy.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Kategorie', style: text.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in navrhy)
                  ChoiceChip(
                    avatar: Icon(k.mlade ? Icons.child_care : k.pohlavi!.ikona, size: 18),
                    label: Text(k.nazev),
                    showCheckmark: false,
                    selected: !_jina && _kategorie.text == k.nazev,
                    onSelected: (_) => setState(() {
                      _jina = false;
                      _kategorie.text = k.nazev;
                      if (k.pohlavi != null) _pohlavi = k.pohlavi!;
                    }),
                  ),
                ChoiceChip(
                  label: const Text('Jiná'),
                  showCheckmark: false,
                  selected: _jina,
                  onSelected: (_) => setState(() {
                    _jina = true;
                    _kategorie.clear();
                  }),
                ),
              ],
            ),
            if (_jina) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _kategorie,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Kategorie (např. špičák, lončák)'),
              ),
            ],
          ],
          // Pohlaví jen tam, kde neplyne z kategorie (mláďata, jiná kategorie, druhy bez kategorií).
          if (_vybranaKategorie(navrhy)?.pohlavi == null) ...[
            const SizedBox(height: 16),
            Text('Pohlaví', style: text.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<Pohlavi>(
              showSelectedIcon: false,
              segments: [
                for (final p in Pohlavi.values) ButtonSegment(value: p, icon: Icon(p.ikona), label: Text(p.nazev)),
              ],
              selected: {_pohlavi},
              onSelectionChanged: (v) => setState(() => _pohlavi = v.first),
            ),
          ],
          if (maVekovouTridu(_druh, _text(_kategorie), _pohlavi)) ...[
            const SizedBox(height: 16),
            Text('Věková třída', style: text.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in vekoveTridy(_druh).entries)
                  ChoiceChip(
                    label: Text('${rimsky(t.key)}. · ${t.value}'),
                    showCheckmark: false,
                    selected: _vekovaTrida == t.key,
                    onSelected: (v) => setState(() => _vekovaTrida = v ? t.key : null),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<ZpusobUlovku>(
            initialValue: _zpusob,
            decoration: const InputDecoration(labelText: 'Způsob'),
            items: [for (final z in ZpusobUlovku.values) DropdownMenuItem(value: z, child: Text(z.nazev))],
            onChanged: (v) => setState(() => _zpusob = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hmotnost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Hmotnost vyvrženého kusu', suffixText: 'kg'),
          ),
          nadpis('Honitba a plomba'),
          DropdownButtonFormField<int?>(
            initialValue: _honitbaId,
            decoration: const InputDecoration(labelText: 'Honitba'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Neuvedeno')),
              for (final h in honitby) DropdownMenuItem(value: h.id, child: Text(h.nazev)),
            ],
            onChanged: (v) => setState(() => _honitbaId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: dostupne.any((p) => p.id == _plombaId) ? _plombaId : null,
            decoration: InputDecoration(
              labelText: sparkata ? 'Plomba (povinná u spárkaté)' : 'Plomba',
              helperText: dostupne.isEmpty ? 'Nemáte volné plomby. Přidejte je ve Více › Plomby.' : null,
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Bez plomby')),
              for (final p in dostupne) DropdownMenuItem(value: p.id, child: Text(popisPlomby(p))),
            ],
            onChanged: (v) => setState(() => _plombaId = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _lovec,
            decoration: const InputDecoration(labelText: 'Lovec'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _povolenka,
            decoration: const InputDecoration(labelText: 'Číslo povolenky k lovu'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: const Text('Místo ulovení'),
            subtitle: Text(
              _poloha == null ? 'Neuvedeno' : '${_poloha!.lat.toStringAsFixed(5)}, ${_poloha!.lon.toStringAsFixed(5)}',
            ),
            trailing: TextButton(
              onPressed: () async {
                final p = await ref.refresh(posledniPolohaProvider.future);
                if (p != null && mounted) setState(() => _poloha = p);
              },
              child: const Text('Moje poloha'),
            ),
          ),
          nadpis('Prohlídka proškolenou osobou'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Kus prohlédla proškolená osoba'),
            subtitle: const Text('Nutné před prodejem v kůži i do výkupu'),
            value: _prohlednuto,
            onChanged: (v) => setState(() => _prohlednuto = v),
          ),
          if (_prohlednuto) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Datum prohlídky'),
              subtitle: Text(_datumCas.format(_prohlidka)),
              onTap: () async {
                final d = await _vyberDatumCas(_prohlidka);
                if (d != null) setState(() => _prohlidka = d);
              },
            ),
            TextField(
              controller: _osoba,
              decoration: const InputDecoration(labelText: 'Proškolená osoba'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _osobaCislo,
              decoration: const InputDecoration(labelText: 'Evidenční číslo'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Zjištěno zdravotní riziko'),
              subtitle: const Text('Do lístku o původu se uvede RIZIKO, kus jde k úřednímu veterináři'),
              value: _riziko,
              onChanged: (v) => setState(() => _riziko = v),
            ),
          ],
          nadpis('Poznámka'),
          TextField(
            controller: _poznamka,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Poznámka'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ukladam ? null : _uloz,
        icon: const Icon(Icons.check),
        label: const Text('Uložit'),
      ),
    );
  }
}

String popisPlomby(Plomba p) => [if (p.serie != null) p.serie!, p.cislo, '(${p.rok})'].join(' ');

String formatDatum(DateTime d) => _datum.format(d);
String formatDatumCas(DateTime d) => _datumCas.format(d);
