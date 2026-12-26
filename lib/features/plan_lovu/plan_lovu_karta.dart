import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../data/plan_lovu.dart';
import '../../data/providers.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';

/// Pruh plnění. Přes plán je celý plný v barvě chyby.
class PruhPlneni extends StatelessWidget {
  const PruhPlneni({super.key, required this.uloveno, required this.plan, this.vyska = 8});

  final int uloveno;
  final int plan;
  final double vyska;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: plan == 0 ? (uloveno > 0 ? 1 : 0) : (uloveno / plan).clamp(0, 1),
        minHeight: vyska,
        borderRadius: BorderRadius.circular(vyska / 2),
        color: uloveno > plan ? barvy.error : barvy.primary,
        backgroundColor: barvy.outlineVariant,
      ),
    );
  }
}

/// Popis řádku plánu: pohlaví a mládě ikonou, slovo jen tam, kde ikona nestačí.
class PopisPolozky extends StatelessWidget {
  const PopisPolozky(this.p, {super.key});

  final PolozkaPlanu p;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodyLarge;
    final ikona = p.mlade ? Icons.child_care : p.pohlavi?.ikona;
    if (ikona == null) return Text(p.nazev, style: text);
    return Tooltip(
      message: p.nazev,
      child: Row(
        children: [
          Icon(ikona, size: 24, color: Theme.of(context).colorScheme.primary),
          if (p.popisek != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: ExcludeSemantics(child: Text(p.popisek!, style: text)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Souhrn plnění v Deníku: první honitba s plánem, po klepnutí celý přehled.
class PlanLovuKarta extends ConsumerWidget {
  const PlanLovuKarta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final honitby = ref.watch(honitbyProvider).value;
    final plan = ref.watch(planLovuProvider).value;
    final ulovky = ref.watch(ulovkyProvider).value;
    // Bez všech tří by karta problikla jako „Zatím nezadaný“ nebo s nulami.
    if (honitby == null || plan == null || ulovky == null) return const SizedBox(height: 72);
    final barvy = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sezona = sezonaDne(DateTime.now());

    final honitba = honitby.where((h) => plan.any((p) => p.honitbaId == h.id && p.sezona == sezona)).firstOrNull;
    if (honitba == null) {
      return SkupinaKarta(
        children: [
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: const Text('Plán lovu'),
            subtitle: const Text('Zatím nezadaný'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/denik/plan'),
          ),
        ],
      );
    }

    final druhy = plneniPlanu(
      honitbaId: honitba.id,
      sezona: sezona,
      plan: plan,
      ulovky: ulovky,
    ).where((d) => d.plan > 0).toList();
    // Spárkatá zvěř má přednost, na kartu se vejdou čtyři druhy.
    final ukazane = [
      ...druhy.where((d) => d.skupina == SkupinaZvere.sparkata),
      ...druhy.where((d) => d.skupina != SkupinaZvere.sparkata),
    ].take(4).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/denik/plan'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Plán lovu ${nazevSezony(sezona)}',
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: barvy.onSurfaceVariant),
                ],
              ),
              if (honitby.length > 1)
                Text(honitba.nazev, style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant)),
              const SizedBox(height: 12),
              for (final d in ukazane)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Semantics(
                    label: '${d.druh}: uloveno ${d.uloveno} z ${d.plan}',
                    excludeSemantics: true,
                    child: Row(
                      children: [
                        IkonaDruhu(d.druh, velikost: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PruhPlneni(uloveno: d.uloveno, plan: d.plan),
                        ),
                        SizedBox(
                          width: 76,
                          child: Text(
                            '${d.uloveno} / ${d.plan}',
                            textAlign: TextAlign.end,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: d.uloveno > d.plan ? barvy.error : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (druhy.length > ukazane.length)
                Text(
                  'a další druhy (${druhy.length - ukazane.length})',
                  style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
