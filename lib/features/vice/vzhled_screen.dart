import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/motiv_controller.dart';
import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';

class VzhledScreen extends ConsumerWidget {
  const VzhledScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motiv = ref.watch(motivProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Vzhled')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RadioGroup<Motiv>(
            groupValue: motiv,
            onChanged: (m) => ref.read(motivProvider.notifier).nastav(m!),
            child: Card(
              child: Column(
                children: [
                  for (final m in Motiv.values)
                    RadioListTile<Motiv>(value: m, title: Text(m.nazev), subtitle: Text(m.popis)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Pripravujeme(
            'Automatické přepnutí do nočního režimu podle soumraku v místě honitby přibude, až bude hotový modul Meteo a astro.',
          ),
        ],
      ),
    );
  }
}
