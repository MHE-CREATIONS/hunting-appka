import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../widgets/spolecne.dart';
import '../ulovky/soubory.dart';

final _datum = DateFormat('d. M. y', 'cs');

/// Za kolik dní před koncem platnosti se doklad označí jako „končí“.
const _brzyKonciDni = 30;

enum StavDokladu { platny, brzyKonci, neplatny, bezOmezeni }

StavDokladu stavDokladu(Doklad d, DateTime ted) {
  final konec = d.platnostDo;
  if (konec == null) return StavDokladu.bezOmezeni;
  final dnes = DateTime(ted.year, ted.month, ted.day);
  if (konec.isBefore(dnes)) return StavDokladu.neplatny;
  if (konec.difference(dnes).inDays <= _brzyKonciDni) return StavDokladu.brzyKonci;
  return StavDokladu.platny;
}

String nazevDokladu(Doklad d) => d.typ == TypDokladu.jiny && (d.nazev?.isNotEmpty ?? false) ? d.nazev! : d.typ.nazev;

/// Doklady a termíny: přehled platnosti na jednom místě.
class DokladyScreen extends ConsumerWidget {
  const DokladyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doklady = ref.watch(dokladyProvider);
    final ted = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doklady a termíny'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Doklady a termíny',
            texty: [
              'Ukládejte si lovecký lístek, povolenky, pojištění, zbrojní průkaz i výpis zbrojního oprávnění '
                  '(PDF od MV). Soubor se zkopíruje do telefonu, takže je k dispozici i bez signálu.',
              'Doklad, kterému do konce platnosti zbývá méně než 30 dní, se zvýrazní.',
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => upravDoklad(context),
        icon: const Icon(Icons.add),
        label: const Text('Přidat doklad'),
      ),
      body: doklady.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Doklady se nepodařilo načíst: $e')),
        data: (seznam) {
          if (seznam.isEmpty) {
            return const PrazdnyStav(
              ikona: Icons.badge_outlined,
              text: 'Zatím žádné doklady.\nPřidejte lovecký lístek, pojištění nebo povolenku.',
            );
          }
          final pozornost = seznam
              .where((d) => {StavDokladu.neplatny, StavDokladu.brzyKonci}.contains(stavDokladu(d, ted)))
              .toList();
          final ostatni = seznam.where((d) => !pozornost.contains(d)).toList();
          return ListView(
            padding: Mezery.obrazovkaSFab,
            children: [
              if (pozornost.isNotEmpty) ...[
                const NadpisSekce('Vyžaduje pozornost', prvni: true),
                SkupinaKarta(children: [for (final d in pozornost) _DokladRadek(d, ted: ted)]),
              ],
              if (ostatni.isNotEmpty) ...[
                NadpisSekce('Platné', prvni: pozornost.isEmpty),
                SkupinaKarta(children: [for (final d in ostatni) _DokladRadek(d, ted: ted)]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DokladRadek extends StatelessWidget {
  const _DokladRadek(this.d, {required this.ted});

  final Doklad d;
  final DateTime ted;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final stav = stavDokladu(d, ted);
    final (text, barva) = switch (stav) {
      StavDokladu.neplatny => ('Neplatný od ${_datum.format(d.platnostDo!)}', barvy.error),
      StavDokladu.brzyKonci => (
        'Končí ${_zaDni(d.platnostDo!.difference(DateTime(ted.year, ted.month, ted.day)).inDays)}',
        barvy.primary,
      ),
      StavDokladu.platny => ('Do ${_datum.format(d.platnostDo!)}', barvy.onSurfaceVariant),
      StavDokladu.bezOmezeni => ('Bez omezení', barvy.onSurfaceVariant),
    };
    return ListTile(
      leading: Icon(d.typ.ikona),
      title: Text(nazevDokladu(d)),
      subtitle: d.cislo == null ? null : Text('č. ${d.cislo}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (d.soubor != null) ...[
            Icon(Icons.attach_file, size: 18, color: barvy.onSurfaceVariant, semanticLabel: 'Má přílohu'),
            const SizedBox(width: 6),
          ],
          Stitek(text, barva: barva),
        ],
      ),
      onTap: () => upravDoklad(context, d),
    );
  }

  static String _zaDni(int dni) => switch (dni) {
    0 => 'dnes',
    1 => 'zítra',
    < 5 => 'za $dni dny',
    _ => 'za $dni dní',
  };
}

/// Formulář nového dokladu nebo úprava existujícího.
Future<void> upravDoklad(BuildContext context, [Doklad? d]) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _DokladFormular(d),
);

class _DokladFormular extends ConsumerStatefulWidget {
  const _DokladFormular(this.d);

  final Doklad? d;

  @override
  ConsumerState<_DokladFormular> createState() => _DokladFormularState();
}

class _DokladFormularState extends ConsumerState<_DokladFormular> {
  late TypDokladu _typ = widget.d?.typ ?? TypDokladu.loveckyListek;
  late final _nazev = TextEditingController(text: widget.d?.nazev);
  late final _cislo = TextEditingController(text: widget.d?.cislo);
  late final _vydal = TextEditingController(text: widget.d?.vydal);
  late final _poznamka = TextEditingController(text: widget.d?.poznamka);
  late DateTime? _od = widget.d?.platnostOd;
  late DateTime? _do = widget.d?.platnostDo;
  late String? _soubor = widget.d?.soubor;
  bool _ukladam = false;

  @override
  void dispose() {
    for (final c in [_nazev, _cislo, _vydal, _poznamka]) {
      c.dispose();
    }
    super.dispose();
  }

  static String? _t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<DateTime?> _vyber(DateTime? puvodni) => showDatePicker(
    context: context,
    initialDate: puvodni ?? DateTime.now(),
    firstDate: DateTime(1990),
    lastDate: DateTime(2100),
  );

  Future<void> _uloz() async {
    setState(() => _ukladam = true);
    await ref
        .read(databazeProvider)
        .ulozDoklad(
          DokladyCompanion(
            typ: Value(_typ),
            nazev: Value(_t(_nazev)),
            cislo: Value(_t(_cislo)),
            vydal: Value(_t(_vydal)),
            platnostOd: Value(_od),
            platnostDo: Value(_do),
            soubor: Value(_soubor),
            poznamka: Value(_t(_poznamka)),
          ),
          id: widget.d?.id,
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _smaz() async {
    final ano = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Smazat doklad?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Ponechat')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
        ],
      ),
    );
    if (ano != true) return;
    await ref.read(databazeProvider).smazDoklad(widget.d!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget datum(String popis, DateTime? hodnota, ValueChanged<DateTime?> zmena) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final v = await _vyber(hodnota);
          if (v != null) setState(() => zmena(v));
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: popis,
            suffixIcon: hodnota == null
                ? const Icon(Icons.calendar_today_outlined, size: 20)
                : IconButton(
                    tooltip: 'Vymazat',
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => setState(() => zmena(null)),
                  ),
          ),
          child: Text(hodnota == null ? '–' : _datum.format(hodnota)),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: Text(widget.d == null ? 'Nový doklad' : 'Upravit doklad', style: text.titleLarge)),
                  if (widget.d != null)
                    IconButton(tooltip: 'Smazat', icon: const Icon(Icons.delete_outline), onPressed: _smaz),
                ],
              ),
              const SizedBox(height: Mezery.stredni),
              DropdownButtonFormField<TypDokladu>(
                initialValue: _typ,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Druh'),
                items: [
                  for (final t in TypDokladu.values)
                    DropdownMenuItem(
                      value: t,
                      child: Row(
                        children: [
                          Icon(t.ikona, size: 20),
                          const SizedBox(width: 12),
                          Flexible(child: Text(t.nazev)),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _typ = v!;
                  if (_typ == TypDokladu.pojisteni && _do == null) {
                    final d = DateTime.now();
                    _od ??= DateTime(d.year, d.month, d.day);
                    _do = DateTime(d.year + 1, d.month, d.day - 1);
                  }
                }),
              ),
              if (_typ == TypDokladu.jiny) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _nazev,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Název'),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _cislo,
                decoration: const InputDecoration(labelText: 'Číslo dokladu nebo smlouvy'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _vydal,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Vydal / pojišťovna'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  datum('Platí od', _od, (v) => _od = v),
                  const SizedBox(width: 12),
                  datum('Platí do', _do, (v) => _do = v),
                ],
              ),
              const SizedBox(height: 12),
              if (_soubor == null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: const Text('Přiložit PDF nebo fotku'),
                  onPressed: () async {
                    final cesta = await Dokumenty.vyberAUloz('doklady', 'doklad');
                    if (cesta != null) setState(() => _soubor = cesta);
                  },
                )
              else
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(Dokumenty.jmeno(_soubor!), maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => Dokumenty.otevri(_soubor!),
                    trailing: IconButton(
                      tooltip: 'Odebrat přílohu',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _soubor = null),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _poznamka,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Poznámka'),
              ),
              const SizedBox(height: Mezery.velke),
              FilledButton.icon(
                onPressed: _ukladam ? null : _uloz,
                icon: const Icon(Icons.check),
                label: const Text('Uložit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
