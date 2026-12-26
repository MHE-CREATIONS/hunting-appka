import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/databaze.dart';
import '../../data/plan_lovu.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../data/zverina.dart';
import '../../widgets/spolecne.dart';
import 'nalozeni_sheet.dart';
import '../../data/soubory.dart';
import 'ulovek_formular.dart';
import 'vysetreni_sheet.dart';

final ulovekProvider = StreamProvider.family<Ulovek?, int>((ref, id) => ref.watch(databazeProvider).sledujUlovek(id));

String nazevUlovku(Ulovek u) => [u.druh, if (u.kategorie != null) u.kategorie!].join(', ');

/// Detail úlovku: plomba, prohlídka, vyšetření na svalovce a naložení.
class UlovekDetail extends ConsumerWidget {
  const UlovekDetail({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(ulovekProvider(id)).value;
    if (u == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    final text = Theme.of(context).textTheme;
    final plomby = ref.watch(plombyProvider).value ?? const <Plomba>[];
    final plomba = plomby.where((p) => p.id == u.plombaId).firstOrNull;
    final honitba = (ref.watch(honitbyProvider).value ?? const <Honitba>[])
        .where((h) => h.id == u.honitbaId)
        .firstOrNull;
    final vysetreni = (ref.watch(vysetreniProvider).value ?? const <Vysetreni>[])
        .where((v) => v.ulovekId == id)
        .toList();
    final nalozeni = (ref.watch(nalozeniProvider).value ?? const <Nalozeni>[]).where((n) => n.ulovekId == id).toList();
    final upozorneni = upozorneniUlovku(u, vysetreni: vysetreni, plomba: plomba);
    final kg = NumberFormat('0.#', 'cs');

    Widget radek(String a, String? b) => b == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 150, child: Text(a, style: text.bodyMedium)),
                Expanded(child: Text(b, style: text.bodyLarge)),
              ],
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(nazevUlovku(u)),
        actions: [
          IconButton(
            tooltip: 'Upravit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UlovekFormular(ulovek: u))),
          ),
          IconButton(
            tooltip: 'Smazat',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final ano = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Smazat úlovek?'),
                  content: const Text('Smaže se i vyšetření a naložení. Plomba se vrátí mezi volné.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Zrušit')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
                  ],
                ),
              );
              if (ano ?? false) {
                await ref.read(databazeProvider).smazUlovek(id);
                if (context.mounted) context.pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: Mezery.obrazovka,
        children: [
          UpozorneniSeznam(upozorneni),
          Karta(
            nadpis: 'Úlovek',
            ikona: Icons.emoji_nature_outlined,
            child: Column(
              children: [
                radek('Datum', formatDatumCas(u.datum)),
                radek('Způsob', u.zpusob.nazev),
                radek('Pohlaví', u.pohlavi == Pohlavi.neurceno ? null : u.pohlavi.nazev),
                radek('Věková třída', u.vekovaTrida == null ? null : '${rimsky(u.vekovaTrida!)}.'),
                radek('Hmotnost', u.hmotnostKg == null ? null : '${kg.format(u.hmotnostKg)} kg vyvrženého'),
                radek('Honitba', honitba?.nazev),
                radek('Plomba', plomba == null ? 'bez plomby' : popisPlomby(plomba)),
                radek('Lovec', u.lovec),
                radek('Povolenka', u.cisloPovolenky),
                radek('Poznámka', u.poznamka),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Karta(
            nadpis: 'Prohlídka proškolenou osobou',
            ikona: Icons.health_and_safety_outlined,
            child: u.prohlidkaDatum == null
                ? Text('Neprovedena. Doplníte ji úpravou úlovku.', style: text.bodyLarge)
                : Column(
                    children: [
                      radek('Datum', formatDatumCas(u.prohlidkaDatum!)),
                      radek('Proškolená osoba', u.proskolenaOsoba),
                      radek('Evidenční číslo', u.proskolenaOsobaCislo),
                      radek('Výsledek', u.riziko ? 'RIZIKO' : 'Bez zjištěného rizika'),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          Karta(
            nadpis: 'Vyšetření na svalovce',
            ikona: Icons.biotech_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vysetreni.isEmpty)
                  Text(
                    vyzadujeTrichinely(u.druh)
                        ? 'Zatím nezadáno. U prasete divokého je vyšetření povinné.'
                        : 'U tohoto druhu není podle příručky SVS povinné.',
                    style: text.bodyLarge,
                  ),
                for (final v in vysetreni)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(switch (v.vysledek) {
                      VysledekVysetreni.ceka => Icons.hourglass_top,
                      VysledekVysetreni.vyhovuje => Icons.check_circle_outline,
                      VysledekVysetreni.nevyhovuje => Icons.error_outline,
                    }),
                    title: Text(v.vysledek.nazev),
                    subtitle: Text(
                      [
                        'odběr ${formatDatum(v.odebrano)}',
                        if (v.laborator != null) v.laborator!,
                        if (v.cisloProtokolu != null) 'protokol ${v.cisloProtokolu}',
                      ].join(' · '),
                    ),
                    trailing: v.protokolSoubor == null
                        ? null
                        : IconButton(
                            tooltip: 'Otevřít protokol',
                            icon: const Icon(Icons.description_outlined),
                            onPressed: () => Dokumenty.otevri(v.protokolSoubor!),
                          ),
                    onTap: () => ukazVysetreni(context, ulovekId: id, vysetreni: v),
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => ukazVysetreni(context, ulovekId: id),
                      icon: const Icon(Icons.add),
                      label: const Text('Zadat vyšetření'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/denik/svu?ulovek=$id'),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Objednávka pro SVÚ'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Karta(
            nadpis: 'Naložení se zvěřinou',
            ikona: Icons.inventory_2_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (nalozeni.isEmpty) Text('Zatím nezadáno.', style: text.bodyLarge),
                for (final n in nalozeni)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(n.typ.ikona),
                    title: Text(n.typ.nazev),
                    subtitle: Text(
                      [
                        formatDatum(n.datum),
                        if (n.odberatelTyp != null) n.odberatelTyp!.nazev,
                        if (n.odberatel != null) n.odberatel!,
                        if (n.mnozstviKg != null) '${kg.format(n.mnozstviKg)} kg',
                        if (n.cenaKc != null) '${NumberFormat('#,##0', 'cs').format(n.cenaKc)} Kč',
                      ].join(' · '),
                    ),
                    onTap: () => ukazNalozeni(context, ulovek: u, nalozeni: n),
                  ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => ukazNalozeni(context, ulovek: u),
                  icon: const Icon(Icons.add),
                  label: const Text('Přidat naložení'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Upozornění podle předpisů, barevně podle závažnosti. Ukazuje se jen
/// první věta, celé znění (s paragrafem) po klepnutí.
class UpozorneniSeznam extends StatelessWidget {
  const UpozorneniSeznam(this.upozorneni, {super.key});

  final List<Upozorneni> upozorneni;

  static String prvniVeta(String text) {
    final konec = RegExp(r'[.](\s|$)').firstMatch(text);
    var veta = konec == null ? text : text.substring(0, konec.start);
    // Paragrafy v závorce patří do detailu.
    veta = veta.replaceAll(RegExp(r'\s*\([^)]*§[^)]*\)'), '');
    return veta;
  }

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    if (upozorneni.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: SkupinaKarta(
        children: [
          for (final u in upozorneni)
            ListTile(
              leading: Icon(switch (u.zavaznost) {
                Zavaznost.chyba => Icons.error_outline,
                Zavaznost.varovani => Icons.warning_amber,
                Zavaznost.info => Icons.info_outline,
              }, color: u.zavaznost == Zavaznost.info ? barvy.onSurfaceVariant : barvy.error),
              title: Text(prvniVeta(u.text), style: Theme.of(context).textTheme.bodyMedium),
              trailing: prvniVeta(u.text) == u.text ? null : const Icon(Icons.chevron_right),
              onTap: prvniVeta(u.text) == u.text ? null : () => ukazInfo(context, 'Upozornění', [u.text]),
            ),
        ],
      ),
    );
  }
}
