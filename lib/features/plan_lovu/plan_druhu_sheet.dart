import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/doby_lovu.dart';
import '../../data/plan_lovu.dart';
import '../../data/providers.dart';
import '../../data/zverina.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import 'plan_lovu_karta.dart';

/// Výběr druhu, který v plánu ještě není.
Future<String?> vyberDruhPlanu(BuildContext context, Set<String> uzVPlanu) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  builder: (c) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.8),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          Text('Který druh?', style: Theme.of(c).textTheme.titleLarge),
          for (final s in SkupinaZvere.values) ...[
            NadpisSekce(s.nazev),
            SkupinaKarta(
              children: [
                for (final d in druhyZvere)
                  if (!uzVPlanu.contains(d) && dobyLovu.any((x) => x.druh == d && x.skupina == s))
                    ListTile(leading: IkonaDruhu(d), title: Text(d), onTap: () => Navigator.pop(c, d)),
              ],
            ),
          ],
        ],
      ),
    ),
  ),
);

/// Zadání plánovaných kusů jednoho druhu.
Future<void> upravPlanDruhu(
  BuildContext context, {
  required Honitba honitba,
  required int sezona,
  required String druh,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _PlanDruhuSheet(honitba: honitba, sezona: sezona, druh: druh),
);

class _PlanDruhuSheet extends ConsumerStatefulWidget {
  const _PlanDruhuSheet({required this.honitba, required this.sezona, required this.druh});

  final Honitba honitba;
  final int sezona;
  final String druh;

  @override
  ConsumerState<_PlanDruhuSheet> createState() => _PlanDruhuSheetState();
}

class _PlanDruhuSheetState extends ConsumerState<_PlanDruhuSheet> {
  late final List<PolozkaPlanu> _polozky = polozkyPlanu(widget.druh);
  late final Map<String, TextEditingController> _pole = {
    for (final p in _polozky) p.klic: TextEditingController(text: _ulozeno(p.klic)),
  };
  late final bool _existuje = _pole.values.any((c) => c.text.isNotEmpty);

  String _ulozeno(String klic) {
    final kusu = (ref.read(planLovuProvider).value ?? const <PolozkaPlanuLovu>[])
        .where(
          (p) =>
              p.honitbaId == widget.honitba.id &&
              p.sezona == widget.sezona &&
              p.druh == widget.druh &&
              p.polozka == klic,
        )
        .firstOrNull
        ?.kusu;
    return kusu == null ? '' : '$kusu';
  }

  int _hodnota(String klic) => int.tryParse(_pole[klic]!.text) ?? 0;

  void _zmen(String klic, int o) => setState(() {
    final nova = (_hodnota(klic) + o).clamp(0, 9999);
    _pole[klic]!.text = nova == 0 ? '' : '$nova';
  });

  Future<void> _uloz(Map<String, int> kusy) async {
    await ref
        .read(databazeProvider)
        .ulozPlanDruhu(honitbaId: widget.honitba.id, sezona: widget.sezona, druh: widget.druh, kusy: kusy);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final c in _pole.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final celkem = _polozky.fold(0, (s, p) => s + _hodnota(p.klic));
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.druh, style: text.titleLarge),
              Text(
                'Plán ${nazevSezony(widget.sezona)} · ${widget.honitba.nazev}',
                style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              for (final p in _polozky)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PopisPolozky(p),
                            if (p.upresneni != null)
                              Text(p.upresneni!, style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ubrat: ${p.nazev}',
                        icon: const Icon(Icons.remove),
                        onPressed: _hodnota(p.klic) == 0 ? null : () => _zmen(p.klic, -1),
                      ),
                      SizedBox(
                        width: 72,
                        child: Semantics(
                          label: p.nazev,
                          child: TextField(
                            key: ValueKey('plan-${p.klic}'),
                            controller: _pole[p.klic],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                            decoration: const InputDecoration(hintText: '0'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Přidat: ${p.nazev}',
                        icon: const Icon(Icons.add),
                        onPressed: () => _zmen(p.klic, 1),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: double.infinity, height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  if (_existuje)
                    TextButton(onPressed: () => _uloz(const {}), child: const Text('Odebrat z plánu'))
                  else if (_polozky.length > 1)
                    Text('Celkem $celkem', style: text.titleMedium)
                  else
                    const SizedBox.shrink(),
                  FilledButton(
                    onPressed: celkem == 0 ? null : () => _uloz({for (final p in _polozky) p.klic: _hodnota(p.klic)}),
                    child: Text(_existuje && _polozky.length > 1 ? 'Uložit ($celkem)' : 'Uložit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
