import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/databaze.dart';
import '../../data/doby_lovu.dart';
import '../../data/plan_lovu.dart';
import '../../data/providers.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import '../ulovky/ulovek_detail.dart' show nazevUlovku;
import '../ulovky/ulovek_formular.dart' show UlovekFormular;
import 'hlaseni_screen.dart';
import 'plan_druhu_sheet.dart';
import 'plan_lovu_karta.dart';

/// Přehled plnění plánu lovu podle honitby a hospodářského roku.
class PlanLovuScreen extends ConsumerStatefulWidget {
  const PlanLovuScreen({super.key});

  @override
  ConsumerState<PlanLovuScreen> createState() => _PlanLovuScreenState();
}

class _PlanLovuScreenState extends ConsumerState<PlanLovuScreen> {
  int _sezona = sezonaDne(DateTime.now());
  int? _honitbaId;

  Future<void> _pridatDruh(Honitba h, Set<String> uzVPlanu) async {
    final druh = await vyberDruhPlanu(context, uzVPlanu);
    if (druh == null || !mounted) return;
    await upravPlanDruhu(context, honitba: h, sezona: _sezona, druh: druh);
  }

  /// Doplnění pohlaví nebo věkové třídy u kusů, které nejdou zařadit.
  Future<void> _dopln(List<Ulovek> kusy) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          Text('Doplňte pohlaví nebo věkovou třídu', style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 12),
          SkupinaKarta(
            children: [
              for (final u in kusy)
                ListTile(
                  leading: IkonaDruhu(u.druh),
                  title: Text(nazevUlovku(u)),
                  subtitle: Text(formatDatum(u.datum)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () {
                    Navigator.pop(c);
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => UlovekFormular(ulovek: u)));
                  },
                ),
            ],
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final honitby = ref.watch(honitbyProvider).value ?? const <Honitba>[];
    final plan = ref.watch(planLovuProvider).value ?? const <PolozkaPlanuLovu>[];
    final ulovky = ref.watch(ulovkyProvider).value ?? const <Ulovek>[];
    final nacteno = [honitbyProvider, planLovuProvider, ulovkyProvider].every((p) => ref.watch(p).hasValue);
    final h = honitby.where((x) => x.id == _honitbaId).firstOrNull ?? honitby.firstOrNull;

    final druhy = h == null
        ? const <PlneniDruhu>[]
        : plneniPlanu(honitbaId: h.id, sezona: _sezona, plan: plan, ulovky: ulovky);
    final vPlanu = druhy.where((d) => d.plan > 0).toList();
    final mimoPlan = druhy.where((d) => d.plan == 0).toList();
    final bezHonitby = ulovky.where((u) => u.honitbaId == null && sezonaKusu(u) == _sezona).length;
    final lonskyPlan = h != null && plan.any((p) => p.honitbaId == h.id && p.sezona == _sezona - 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plán lovu'),
        actions: [
          if (h != null)
            IconButton(
              tooltip: 'Měsíční hlášení',
              icon: const Icon(Icons.outgoing_mail),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HlaseniScreen(honitbaId: h.id, doplnit: _dopln),
                ),
              ),
            ),
          const InfoTlacitko(
            nadpis: 'Plán lovu',
            texty: [
              'Zadejte počty z odsouhlaseného plánu mysliveckého hospodaření. Plnění se počítá z úlovků v Deníku, '
                  'které mají vyplněnou honitbu.',
              'Do plnění se počítá i zvěř ulovená na nehonebních pozemcích, dohledaná a nalezená uhynulá '
                  '(§ 37 zákona č. 449/2001 Sb., o myslivosti).',
              'Plán platí od 1. 4. do 31. 3. Jen u selete a lončáka prasete divokého a u krocana divokého platí '
                  'od 25. 4. do 24. 4. (§ 2 vyhlášky č. 553/2004 Sb.). Aplikace podle toho kusy zařadí sama.',
              'Když uživatel honitby nesplní celkový lov druhu spárkaté zvěře podle plánu a tím dojde k překročení '
                  'normovaného stavu, jde o přestupek (§ 64 odst. 3 písm. d) zákona).',
              'Lončák se počítá podle pohlaví jako v tiskopisu Mysl 1: samec do I. věkové třídy kňourů, samice mezi '
                  'bachyně. Proto u lončáka vyplňte pohlaví.',
            ],
          ),
        ],
      ),
      floatingActionButton: h == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _pridatDruh(h, {for (final d in vPlanu) d.druh}),
              icon: const Icon(Icons.add),
              label: const Text('Přidat druh'),
            ),
      body: !nacteno
          ? const SizedBox.shrink()
          : h == null
          ? PrazdnyStav(
              ikona: Icons.forest_outlined,
              text: 'Plán patří k honitbě. Nejdřív si ji uložte.',
              akce: FilledButton(onPressed: () => context.go('/vice/honitby'), child: const Text('Najít honitbu')),
            )
          : ListView(
              padding: Mezery.obrazovkaSFab,
              children: [
                if (honitby.length > 1)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final x in honitby)
                        ChoiceChip(
                          label: Text(x.nazev),
                          selected: x.id == h.id,
                          onSelected: (_) => setState(() => _honitbaId = x.id),
                        ),
                    ],
                  ),
                _VyberSezony(sezona: _sezona, zmena: (s) => setState(() => _sezona = s)),
                if (vPlanu.isNotEmpty) _Souhrn(druhy: vPlanu, sezona: _sezona),
                if (bezHonitby > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SkupinaKarta(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: Text('Úlovky bez honitby: $bezHonitby'),
                          subtitle: const Text('Do plnění se nepočítají'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.go('/denik'),
                        ),
                      ],
                    ),
                  ),
                if (vPlanu.isEmpty)
                  PrazdnyStav(
                    ikona: Icons.fact_check_outlined,
                    text: 'Na rok ${nazevSezony(_sezona)} zatím není plán',
                    akce: lonskyPlan
                        ? FilledButton.tonal(
                            onPressed: () => ref
                                .read(databazeProvider)
                                .prevezmiPlan(honitbaId: h.id, zeSezony: _sezona - 1, doSezony: _sezona),
                            child: Text('Převzít počty z ${nazevSezony(_sezona - 1)}'),
                          )
                        : null,
                  ),
                for (final s in SkupinaZvere.values)
                  if (vPlanu.any((d) => d.skupina == s)) ...[
                    NadpisSekce(s.nazev),
                    for (final d in vPlanu.where((d) => d.skupina == s))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _DruhKarta(
                          d,
                          upravit: () => upravPlanDruhu(context, honitba: h, sezona: _sezona, druh: d.druh),
                          doplnit: () => _dopln(d.nezarazeno),
                        ),
                      ),
                  ],
                if (mimoPlan.isNotEmpty) ...[
                  const NadpisSekce('Uloveno bez plánu'),
                  SkupinaKarta(
                    children: [
                      for (final d in mimoPlan)
                        ListTile(
                          leading: IkonaDruhu(d.druh),
                          title: Text(d.druh),
                          subtitle: Text('${d.uloveno} ks'),
                          trailing: d.skupina == null ? null : const Text('Zadat plán'),
                          onTap: d.skupina == null
                              ? null
                              : () => upravPlanDruhu(context, honitba: h, sezona: _sezona, druh: d.druh),
                        ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _VyberSezony extends StatelessWidget {
  const _VyberSezony({required this.sezona, required this.zmena});

  final int sezona;
  final ValueChanged<int> zmena;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(tooltip: 'Předchozí rok', icon: const Icon(Icons.chevron_left), onPressed: () => zmena(sezona - 1)),
        Text(nazevSezony(sezona), style: text.titleLarge),
        IconButton(
          tooltip: 'Další rok',
          icon: const Icon(Icons.chevron_right),
          onPressed: sezona > sezonaDne(DateTime.now()) ? null : () => zmena(sezona + 1),
        ),
      ],
    );
  }
}

/// Hlavní čísla: spárkatá zvěř celkem (nebo vše, když v plánu žádná není).
class _Souhrn extends StatelessWidget {
  const _Souhrn({required this.druhy, required this.sezona});

  final List<PlneniDruhu> druhy;
  final int sezona;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final sparkata = druhy.where((d) => d.skupina == SkupinaZvere.sparkata).toList();
    final pocitane = sparkata.isEmpty ? druhy : sparkata;
    final plan = pocitane.fold(0, (s, d) => s + d.plan);
    final uloveno = pocitane.fold(0, (s, d) => s + d.uloveno);
    // Zbývá podle druhů, aby přelov jednoho nezakryl nesplnění druhého.
    final zbyva = pocitane.fold(0, (s, d) => s + (d.plan - d.uloveno).clamp(0, d.plan));
    final dni = zbyvaDni(sezona, DateTime.now());

    Widget udaj(String hodnota, String popis) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hodnota, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(popis, style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant)),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sparkata.isEmpty ? 'Uloveno' : 'Spárkatá zvěř',
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            // Při velkém písmu se údaje zalomí pod sebe.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    VelkeCislo('$uloveno', velikost: 56),
                    const SizedBox(width: 8),
                    Text('z $plan ks', style: text.titleMedium),
                  ],
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [udaj('$zbyva', 'zbývá ks'), if (dni != null) udaj('$dni', 'dní do 31. 3.')],
                ),
              ],
            ),
            const SizedBox(width: double.infinity, height: 14),
            PruhPlneni(uloveno: uloveno, plan: plan, vyska: 10),
          ],
        ),
      ),
    );
  }
}

class _DruhKarta extends StatelessWidget {
  const _DruhKarta(this.d, {required this.upravit, required this.doplnit});

  final PlneniDruhu d;
  final VoidCallback upravit;
  final VoidCallback doplnit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final rozdil = d.plan - d.uloveno;
    final (stav, barva, ikona) = switch (rozdil) {
      > 0 => ('zbývá $rozdil', null, null),
      0 => ('splněno', barvy.primary, Icons.check),
      _ => ('${-rozdil} nad plán', barvy.error, Icons.warning_amber),
    };
    final zahrnuto = [
      if (d.dohledano > 0) 'dohledané ${d.dohledano}',
      if (d.nalezeno > 0) 'nalezené uhynulé ${d.nalezeno}',
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: upravit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IkonaDruhu(d.druh, velikost: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(d.druh, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  Stitek(stav, barva: barva, ikona: ikona),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: PruhPlneni(uloveno: d.uloveno, plan: d.plan, vyska: 10),
                  ),
                  const SizedBox(width: 12),
                  Text('${d.uloveno} / ${d.plan}', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
              if (d.polozky.length > 1) ...[
                const SizedBox(height: 8),
                for (final p in d.polozky)
                  if (p.plan > 0 || p.uloveno > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: PopisPolozky(p.polozka)),
                          SizedBox(
                            width: 90,
                            child: PruhPlneni(uloveno: p.uloveno, plan: p.plan, vyska: 5),
                          ),
                          SizedBox(
                            width: 64,
                            child: Text(
                              '${p.uloveno} / ${p.plan}',
                              textAlign: TextAlign.end,
                              style: text.bodyMedium?.copyWith(color: p.uloveno > p.plan ? barvy.error : null),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
              if (d.nezarazeno.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: doplnit,
                    icon: const Icon(Icons.help_outline),
                    label: Text('Doplnit zařazení: ${d.nezarazeno.length} ks'),
                  ),
                ),
              if (zahrnuto.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Z toho ${zahrnuto.join(', ')}',
                    style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
