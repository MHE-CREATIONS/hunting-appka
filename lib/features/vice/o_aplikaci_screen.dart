import 'package:material_ui/material_ui.dart';

import '../../widgets/spolecne.dart';

/// Verze, zdroje dat a licence. Nový zdroj dat sem patří vždy uvést.
class OAplikaciScreen extends StatelessWidget {
  const OAplikaciScreen({super.key});

  /// Verzi doplní GitHub při sestavení (`--dart-define=VERZE_APLIKACE`).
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
          const Center(child: LogoMhe()),
          const SizedBox(height: 24),
          Text('HuntXP', style: text.headlineSmall),
          Text('Verze: $verze', style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant)),
          const SizedBox(height: 24),
          Text('Zdroje dat', style: text.titleMedium),
          const SizedBox(height: 8),
          odstavec(
            'Mapa © přispěvatelé OpenStreetMap (licence ODbL), © OpenMapTiles, dlaždice OpenFreeMap. '
            'Turistická mapa HuntXP: OpenStreetMap a výškopis ČÚZK (DMR 5G).',
          ),
          odstavec('Ortofoto, Základní topografická mapa a katastrální mapa © ČÚZK (CC BY 4.0).'),
          odstavec(
            'Hranice honiteb © Národní lesnický institut. Zakreslení předávají obce s rozšířenou působností, '
            'NLI neručí za úplnost a zobrazení není právně závazné.',
          ),
          odstavec(
            'Místní vítr: předpověď Open-Meteo (CC BY 4.0) z modelu ICON od DWD, přepočtená aplikací podle výškopisu '
            'DMR 5G a DMP 1G © ČÚZK (CC BY 4.0).',
          ),
          odstavec(
            'Orientační výskyt zvěře: GBIF.org (1. 12. 2026) GBIF Occurrence Download, '
            'doi.org/10.15468/dl.kbnnz3. Část nálezů má licenci CC BY-NC, jen pro nekomerční použití.',
          ),
          odstavec('Lov daňků a muflonů v honitbách na Mělnicku v roce 2022: OMS Mělník, Zpravodaj a katalog 2023.'),
          odstavec('Lov zvěře po krajích: ČSÚ (CC BY 4.0), přepočteno na 1 000 ha. Hranice krajů © ČÚZK (CC BY 4.0).'),
          const SizedBox(height: 16),
          Text('Písma', style: text.titleMedium),
          const SizedBox(height: 8),
          odstavec(
            'Noto Sans, Noto Serif Display a Inter, licence SIL Open Font License 1.1. Ikony Lucide, licence ISC.',
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'HuntXP'),
            child: const Text('Licence použitých knihoven'),
          ),
        ],
      ),
    );
  }
}
