import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ViceScreen extends StatelessWidget {
  const ViceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget polozka(IconData ikona, String nazev, String popis, String cesta) => ListTile(
      leading: Icon(ikona),
      title: Text(nazev),
      subtitle: Text(popis),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(cesta),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Více')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          polozka(Icons.forest_outlined, 'Honitby', 'Hranice, zóny a typ honitby', '/vice/honitby'),
          polozka(
            Icons.download_for_offline_outlined,
            'Offline mapy',
            'Stažení mapy pro les bez signálu',
            '/vice/offline',
          ),
          polozka(
            Icons.badge_outlined,
            'Doklady a termíny',
            'Lovecký lístek, pojištění, zbrojní oprávnění',
            '/vice/doklady',
          ),
          polozka(Icons.label_outline, 'Plomby', 'Vydané, použité, ztracené a vrácené plomby', '/vice/plomby'),
          polozka(Icons.event_note_outlined, 'Doby lovu', 'Kalendář podle druhů a typu území', '/vice/doby-lovu'),
          const Divider(),
          polozka(Icons.palette_outlined, 'Vzhled', 'Tmavý, noční červený nebo denní režim', '/vice/vzhled'),
          polozka(Icons.info_outline, 'O aplikaci', 'Verze, zdroje dat a licence', '/vice/o-aplikaci'),
        ],
      ),
    );
  }
}
