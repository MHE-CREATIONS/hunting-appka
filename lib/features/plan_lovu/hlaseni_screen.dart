import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/databaze.dart';
import '../../data/mesicni_hlaseni.dart';
import '../../data/providers.dart';
import '../../data/soubory.dart';
import '../../theme/motiv_controller.dart' show nastaveniProvider;
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import '../honitby/honitby_screen.dart' show upravUzivateleHonitby;
import 'hlaseni_pdf.dart';

/// Měsíční hlášení o plnění plánu (Mysl 8): kontrola čísel a PDF k podpisu.
class HlaseniScreen extends ConsumerStatefulWidget {
  const HlaseniScreen({super.key, required this.honitbaId, required this.doplnit});

  final int honitbaId;

  /// Otevře seznam kusů, kterým chybí pohlaví nebo věk.
  final void Function(List<Ulovek>) doplnit;

  @override
  ConsumerState<HlaseniScreen> createState() => _HlaseniScreenState();
}

class _HlaseniScreenState extends ConsumerState<HlaseniScreen> {
  DateTime _mesic = mesicKPodani(DateTime.now());
  bool _pracuji = false;

  // Úřad a držitel se měsíc od měsíce nemění, pamatují se u honitby.
  late final _klicUradu = 'hlaseni_urad_${widget.honitbaId}';
  late final _klicDrzitele = 'hlaseni_drzitel_${widget.honitbaId}';
  late final _urad = TextEditingController(text: ref.read(nastaveniProvider).getString(_klicUradu));
  late final _drzitel = TextEditingController(text: ref.read(nastaveniProvider).getString(_klicDrzitele));

  @override
  void dispose() {
    _urad.dispose();
    _drzitel.dispose();
    super.dispose();
  }

  Future<void> _vytvor(MesicniHlaseni h) async {
    setState(() => _pracuji = true);
    try {
      final nastaveni = ref.read(nastaveniProvider);
      await nastaveni.setString(_klicUradu, _urad.text.trim());
      await nastaveni.setString(_klicDrzitele, _drzitel.text.trim());
      final data = await vytvorPdfHlaseni(h, urad: _urad.text.trim(), drzitel: _drzitel.text.trim());
      final soubor = await Dokumenty.docasny(nazevSouboruHlaseni(h));
      await soubor.writeAsBytes(data);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(soubor.path, mimeType: 'application/pdf')],
          subject: 'Měsíční hlášení o plnění plánu, ${h.honitba.nazev}, ${h.mesic}/${h.rok}',
        ),
      );
    } finally {
      if (mounted) setState(() => _pracuji = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final honitba = (ref.watch(honitbyProvider).value ?? const <Honitba>[])
        .where((h) => h.id == widget.honitbaId)
        .firstOrNull;
    final ulovky = ref.watch(ulovkyProvider).value;
    if (honitba == null || ulovky == null) return Scaffold(appBar: AppBar(title: const Text('Měsíční hlášení')));

    final h = sestavHlaseni(honitba: honitba, rok: _mesic.year, mesic: _mesic.month, ulovky: ulovky);
    final radky = [
      ...h.sparkata,
      ...h.drobna,
    ].where((r) => (r.mesic?.celkem ?? 0) + (r.kumulativne?.celkem ?? 0) > 0).toList();
    final sPuvodem = radky.any((r) => druhySPuvodem.contains(r.druh));
    final kRozepsani = radky.any((r) => druhyKRozepsani.contains(r.druh));
    final ted = DateTime.now();
    final lzeDal = DateTime(_mesic.year, _mesic.month + 1).isBefore(ted);
    final chybi = [
      if ((honitba.kod ?? '').isEmpty) 'číslo honitby',
      if ((honitba.uzivatelNazev ?? '').isEmpty) 'uživatel honitby',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Měsíční hlášení'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Měsíční hlášení o plnění plánu',
            texty: [
              'PDF je rozvržené jako formulář Mysl 8 (příloha č. 8 vyhlášky č. 553/2004 Sb.). Uživatel honitby ho '
                  'podává úřadu do 5. dne následujícího měsíce, pokud se nedohodnou jinak (§ 36 odst. 4 zákona '
                  'č. 449/2001 Sb., o myslivosti).',
              'Počítají se úlovky z Deníku s vyplněnou honitbou, i dohledané a nalezené uhynulé kusy.',
              'Bažanty, kachny a krocany dělí formulář na divokou populaci a voliérový chov. Aplikace původ nesleduje '
                  'a píše je k divoké populaci.',
              'Dva druhy siky a tři druhy hus vede aplikace společně. Jejich počet napíše na volný řádek a předtištěné '
                  'řádky nechá prázdné k rozepsání. Na volných řádcích jsou i druhy, které formulář nemá (liška, kuna…).',
            ],
          ),
        ],
      ),
      body: ListView(
        padding: Mezery.obrazovka,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Předchozí měsíc',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _mesic = DateTime(_mesic.year, _mesic.month - 1)),
              ),
              Flexible(child: Text('${nazvyMesicu[_mesic.month - 1]} ${_mesic.year}', style: text.titleLarge)),
              IconButton(
                tooltip: 'Další měsíc',
                icon: const Icon(Icons.chevron_right),
                onPressed: lzeDal ? () => setState(() => _mesic = DateTime(_mesic.year, _mesic.month + 1)) : null,
              ),
            ],
          ),
          Center(child: Text('Podat do ${textTerminu(h)}', style: text.bodyMedium)),
          const NadpisSekce('Uloveno'),
          if (radky.isEmpty)
            const PrazdnyStav(ikona: Icons.fact_check_outlined, text: 'Nic uloveného, hlášení bude s nulami')
          else
            SkupinaKarta(
              children: [
                for (final r in radky)
                  ListTile(
                    leading: IkonaDruhu(r.druh!),
                    title: Text(r.druh!),
                    subtitle: Text('od počátku ${r.kumulativne!.celkem}'),
                    trailing: Text('${r.mesic!.celkem}', style: text.titleLarge),
                  ),
              ],
            ),
          if (h.nezarazeno.isNotEmpty || kRozepsani || sPuvodem) ...[
            const NadpisSekce('Ke kontrole'),
            SkupinaKarta(
              children: [
                if (h.nezarazeno.isNotEmpty)
                  ListTile(
                    leading: Icon(Icons.warning_amber, color: Theme.of(context).colorScheme.error),
                    title: Text('Bez pohlaví nebo věku: ${h.nezarazeno.length} ks'),
                    subtitle: const Text('Budou jen ve sloupci celkem'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.doplnit(h.nezarazeno),
                  ),
                if (sPuvodem)
                  const ListTile(leading: Icon(Icons.info_outline), title: Text('Voliérový chov doplňte v PDF ručně')),
                if (kRozepsani)
                  const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Siky a husy v PDF rozepište podle druhu'),
                  ),
              ],
            ),
          ],
          const NadpisSekce('Hlavička'),
          Card(
            child: ListTile(
              title: Text(honitba.uzivatelNazev ?? 'Doplňte uživatele honitby'),
              subtitle: Text(chybi.isEmpty ? [honitba.nazev, honitba.kod!].join(' · ') : 'Chybí: ${chybi.join(', ')}'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => upravUzivateleHonitby(context, ref, honitba),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _drzitel,
            decoration: const InputDecoration(labelText: 'Držitel honitby'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urad,
            decoration: const InputDecoration(labelText: 'Úřad obce s rozšířenou působností'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _pracuji ? null : () => _vytvor(h),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Vytvořit a sdílet PDF'),
          ),
        ),
      ),
    );
  }
}
