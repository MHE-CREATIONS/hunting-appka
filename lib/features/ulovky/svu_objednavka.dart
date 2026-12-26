import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/formaty.dart';
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../data/zverina.dart';
import '../../widgets/spolecne.dart';
import '../honitby/honitby_screen.dart' show upravUzivateleHonitby;
import '../../data/soubory.dart';
import 'ulovek_detail.dart' show nazevUlovku;
import 'ulovek_formular.dart';

/// Kusy, které patří na objednávku (vzor SVS má 8 řádků).
const maxKusuNaObjednavce = 8;

/// Data objednávky vyšetření na svalovce podle vzoru SVS č. 7.
class ObjednavkaSvu {
  const ObjednavkaSvu({
    required this.honitba,
    required this.kusy,
    required this.plomby,
    required this.predavajici,
    required this.datum,
  });

  final Honitba honitba;
  final List<Ulovek> kusy;
  final Map<int, Plomba> plomby;
  final String predavajici;
  final DateTime datum;

  /// Co chybí pro proplacení příspěvku (povinné je CZ číslo honitby a číslo plomby).
  List<String> get chybi => [
    if ((honitba.kod ?? '').isEmpty) 'číslo honitby (CZ)',
    if ((honitba.uzivatelNazev ?? '').isEmpty) 'jméno nebo název uživatele honitby',
    for (final k in kusy)
      if (k.plombaId == null && jeSparkata(k.druh)) 'číslo plomby u kusu ${nazevUlovku(k)} (${formatDatum(k.datum)})',
  ];
}

Future<Uint8List> vytvorPdfObjednavky(ObjednavkaSvu o) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
  final tucne = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
  final h = o.honitba;
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: font, bold: tucne),
  );

  pw.Widget pole(String popis, String? hodnota) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: 120, child: pw.Text(popis, style: const pw.TextStyle(fontSize: 9))),
        pw.Expanded(child: pw.Text(hodnota ?? '', style: const pw.TextStyle(fontSize: 11))),
      ],
    ),
  );

  pw.Widget sekce(String nadpis, List<pw.Widget> obsah) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 10),
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.6)),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(nadpis, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
        pw.SizedBox(height: 4),
        ...obsah,
      ],
    ),
  );

  final radky = [for (var i = 0; i < maxKusuNaObjednavce; i++) i < o.kusy.length ? o.kusy[i] : null];

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Objednávka laboratorního vyšetření na svalovce u volně žijící zvěře',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('Údaje podle vzoru objednávky SVS č. 7', style: const pw.TextStyle(fontSize: 9)),
          sekce('Vyplňuje laboratoř', [
            pw.Row(
              children: [
                pw.Expanded(child: pole('Laboratorní protokol', '')),
                pw.Expanded(child: pole('Přijal / datum', '')),
              ],
            ),
            pw.Row(
              children: [
                pw.Expanded(child: pole('KVS SVS / inspektorát', '')),
                pw.Expanded(child: pole('Číslo objednávky', '')),
              ],
            ),
          ]),
          sekce('Objednavatel – uživatel honitby', [
            pole('Jméno / název', h.uzivatelNazev),
            pole('Adresa', [h.uzivatelAdresa, h.uzivatelPsc].whereType<String>().join(', ')),
            pole('IČ / DIČ', [h.uzivatelIc, h.uzivatelDic].whereType<String>().join(' / ')),
            pole('Telefon', h.uzivatelTelefon),
            pole('E-mail', h.uzivatelEmail),
          ]),
          sekce('Místo odběru vzorku – ulovení kusu', [
            pole('Honitba (CZ číslo)', h.kod),
            pole('Název honitby', h.nazev),
            pole('Okres', h.okres),
          ]),
          sekce('Vzorky', [
            pw.TableHelper.fromTextArray(
              headers: ['#', 'Druh zvířete', 'Číslo plomby', 'Pírko', 'Datum ulovení'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 10),
              cellHeight: 18,
              columnWidths: {
                0: const pw.FixedColumnWidth(20),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FixedColumnWidth(40),
                4: const pw.FlexColumnWidth(2),
              },
              data: [
                for (var i = 0; i < radky.length; i++)
                  [
                    '${i + 1}',
                    radky[i] == null ? '' : nazevUlovku(radky[i]!),
                    radky[i]?.plombaId == null ? '' : popisPlomby(o.plomby[radky[i]!.plombaId]!),
                    radky[i] == null ? '' : 'Ano',
                    radky[i] == null ? '' : formatDatum(radky[i]!.datum),
                  ],
              ],
            ),
          ]),
          pw.SizedBox(height: 14),
          pw.Row(
            children: [
              pw.Expanded(child: pole('Datum', formatDatum(o.datum))),
              pw.Expanded(child: pole('Předávající za uživatele honitby', o.predavajici)),
            ],
          ),
          pw.SizedBox(height: 24),
          pole('Podpis', '...............................................'),
          pw.Spacer(),
          pw.Text(
            'Vzorek svaloviny nejméně 10 g (z obou bráničních pilířů nebo žeberní části bránice, případně z přední '
            'nohy nebo jazyka), v nepropustném, neporušeném a označeném obalu, dodat chlazený. Pírko zabalit '
            'samostatně. Se zvěřinou lze nakládat až po výsledku vyšetření. Pro proplacení příspěvku je povinné '
            'číslo honitby (CZ) a číslo plomby. Objednávku vystavte nejméně 2× (pro uživatele honitby a pro '
            'laboratoř).',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

/// Obrazovka: výběr kusů, kontrola údajů a vytvoření objednávky.
class SvuObjednavkaScreen extends ConsumerStatefulWidget {
  const SvuObjednavkaScreen({super.key, this.ulovekId});

  final int? ulovekId;

  @override
  ConsumerState<SvuObjednavkaScreen> createState() => _SvuObjednavkaScreenState();
}

class _SvuObjednavkaScreenState extends ConsumerState<SvuObjednavkaScreen> {
  final _vybrane = <int>{};
  final _predavajici = TextEditingController();
  final _laborator = TextEditingController(text: 'SVÚ');
  bool _zalozitVysetreni = true;
  bool _inicializovano = false;
  bool _pracuji = false;

  @override
  void dispose() {
    _predavajici.dispose();
    _laborator.dispose();
    super.dispose();
  }

  Future<void> _vytvor(ObjednavkaSvu o) async {
    setState(() => _pracuji = true);
    try {
      final data = await vytvorPdfObjednavky(o);
      // Aplikace objednávku dál nepotřebuje, jen ji předá ke sdílení. Znovu se
      // dá kdykoli vytvořit, proto stačí dočasný soubor.
      final d = o.datum;
      final soubor = await Dokumenty.docasny('objednavka_svu_${d.year}-${d.month}-${d.day}.pdf');
      await soubor.writeAsBytes(data);
      if (_zalozitVysetreni) {
        final db = ref.read(databazeProvider);
        final existujici = ref.read(vysetreniProvider).value ?? const <Vysetreni>[];
        for (final k in o.kusy) {
          if (existujici.any((v) => v.ulovekId == k.id && v.vysledek == VysledekVysetreni.ceka)) continue;
          await db.ulozVysetreni(
            VysetreniTabulkaCompanion(
              ulovekId: Value(k.id),
              odebrano: Value(DateTime.now()),
              laborator: Value(textNeboNull(_laborator)),
            ),
          );
        }
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(soubor.path, mimeType: 'application/pdf')],
          subject: 'Objednávka vyšetření na svalovce',
        ),
      );
    } finally {
      if (mounted) setState(() => _pracuji = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final ulovky = ref.watch(ulovkyProvider).value ?? const <Ulovek>[];
    final honitby = ref.watch(honitbyProvider).value ?? const <Honitba>[];
    final plomby = {for (final p in ref.watch(plombyProvider).value ?? const <Plomba>[]) p.id: p};
    final vysetreni = ref.watch(vysetreniProvider).value ?? const <Vysetreni>[];

    // Kandidáti: prasata bez výsledku a kusy z posledních 30 dní.
    final kandidati = ulovky
        .where((u) => u.id == widget.ulovekId || DateTime.now().difference(u.datum).inDays <= 30)
        .toList();
    if (!_inicializovano && ulovky.isNotEmpty) {
      _inicializovano = true;
      if (widget.ulovekId != null) {
        _vybrane.add(widget.ulovekId!);
      } else {
        _vybrane.addAll(
          kandidati
              .where((u) => vyzadujeTrichinely(u.druh) && !vysetreni.any((v) => v.ulovekId == u.id))
              .take(maxKusuNaObjednavce)
              .map((u) => u.id),
        );
      }
    }
    final kusy = kandidati.where((u) => _vybrane.contains(u.id)).toList();
    final honitbaId = kusy.map((k) => k.honitbaId).whereType<int>().firstOrNull;
    final honitba = honitby.where((h) => h.id == honitbaId).firstOrNull ?? (honitby.length == 1 ? honitby.first : null);
    final vice = kusy.map((k) => k.honitbaId).whereType<int>().toSet().length > 1;
    final objednavka = honitba == null
        ? null
        : ObjednavkaSvu(
            honitba: honitba,
            kusy: kusy,
            plomby: plomby,
            predavajici: _predavajici.text.trim(),
            datum: DateTime.now(),
          );

    final muzeVytvorit = objednavka != null && kusy.isNotEmpty && !vice && !_pracuji;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Objednávka pro SVÚ'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Objednávka vyšetření na svalovce',
            texty: [
              'Objednávka laboratorního vyšetření podle vzoru SVS č. 7. Vyšetření trávicí metodou ve státním '
                  'veterinárním ústavu hradí SVS.',
              'Na jednu objednávku se vejde až $maxKusuNaObjednavce kusů z jedné honitby. Nabízí se úlovky '
                  'z posledních 30 dní.',
            ],
          ),
        ],
      ),
      body: ListView(
        padding: Mezery.obrazovka,
        children: [
          NadpisSekce('Kusy · ${kusy.length}/$maxKusuNaObjednavce', prvni: true),
          if (kandidati.isEmpty)
            const PrazdnyStav(ikona: Icons.emoji_nature_outlined, text: 'Žádné úlovky z posledních 30 dní')
          else
            SkupinaKarta(
              children: [
                for (final u in kandidati)
                  CheckboxListTile(
                    value: _vybrane.contains(u.id),
                    onChanged: (v) => setState(() {
                      if (v ?? false) {
                        if (_vybrane.length < maxKusuNaObjednavce) _vybrane.add(u.id);
                      } else {
                        _vybrane.remove(u.id);
                      }
                    }),
                    title: Text(nazevUlovku(u)),
                    subtitle: Text(
                      [
                        formatDatum(u.datum),
                        u.plombaId == null ? 'bez plomby' : 'plomba ${popisPlomby(plomby[u.plombaId]!)}',
                      ].join(' · '),
                    ),
                  ),
              ],
            ),
          if (vice) ...[
            const SizedBox(height: 8),
            Stitek(
              'Kusy z více honiteb: na každou zvláštní objednávku',
              barva: barvy.error,
              ikona: Icons.warning_amber,
            ),
          ],
          const NadpisSekce('Uživatel honitby'),
          if (honitba == null)
            PrazdnyStav(
              ikona: Icons.forest_outlined,
              text: 'Uložte si honitbu a přiřaďte ji úlovku',
              akce: OutlinedButton(onPressed: () => context.go('/vice/honitby'), child: const Text('Honitby')),
            )
          else
            Card(
              child: ListTile(
                title: Text(honitba.uzivatelNazev ?? 'Doplňte údaje uživatele'),
                subtitle: Text([honitba.nazev, if (honitba.kod != null) honitba.kod!].join(' · ')),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => upravUzivateleHonitby(context, ref, honitba),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _predavajici,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Předávající (jméno a příjmení)'),
          ),
          const NadpisSekce('Evidence'),
          Card(
            child: SwitchListTile(
              title: const Text('Založit vyšetření u úlovků'),
              subtitle: const Text('Stav „čeká na výsledek“'),
              value: _zalozitVysetreni,
              onChanged: (v) => setState(() => _zalozitVysetreni = v),
            ),
          ),
          if (_zalozitVysetreni) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _laborator,
              decoration: const InputDecoration(labelText: 'Laboratoř'),
            ),
          ],
          if (objednavka != null && objednavka.chybi.isNotEmpty) ...[
            const SizedBox(height: 16),
            Stitek('Chybí: ${objednavka.chybi.join(', ')}', barva: barvy.error, ikona: Icons.error_outline),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: muzeVytvorit ? () => _vytvor(objednavka) : null,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Vytvořit a sdílet PDF'),
          ),
        ),
      ),
    );
  }
}
