import 'package:material_ui/material_ui.dart';

import '../../widgets/spolecne.dart';

class OAplikaciScreen extends StatelessWidget {
  const OAplikaciScreen({super.key});

  static const verze = String.fromEnvironment('VERZE_APLIKACE', defaultValue: 'vývojová verze');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    Widget odstavec(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(s, style: text.bodyLarge),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('O aplikaci')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: ZastupneLogo()),
          const SizedBox(height: 8),
          Center(
            child: Text('Místo pro logo MHE', style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant)),
          ),
          const SizedBox(height: 24),
          Text('Lovecká appka', style: text.headlineSmall),
          Text('Verze: $verze', style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant)),
          const SizedBox(height: 24),
          Text('Zdroje dat', style: text.titleMedium),
          const SizedBox(height: 8),
          odstavec('Mapa © přispěvatelé OpenStreetMap (licence ODbL), dlaždice OpenFreeMap.'),
          odstavec('Ortofoto © ČÚZK.'),
          odstavec(
            'Hranice honiteb © Národní lesnický institut. Zakreslení předávají obce s rozšířenou působností, '
            'NLI neručí za úplnost a zobrazení není právně závazné.',
          ),
          const SizedBox(height: 16),
          Text('Písma', style: text.titleMedium),
          const SizedBox(height: 8),
          odstavec('Noto Sans, Noto Serif Display a Inter, licence SIL Open Font License 1.1.'),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'Lovecká appka'),
            child: const Text('Licence použitých knihoven'),
          ),
        ],
      ),
    );
  }
}
