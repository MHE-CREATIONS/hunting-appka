import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/zaznam/zaznam_sheet.dart';
import '../theme/motivy.dart';

/// Spodní lišta: Mapa · Dnes · Záznam (+) · Deník · Více.
/// Prostřední tlačítko není záložka, otevírá rychlou volbu záznamu.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigace});

  final StatefulNavigationShell navigace;

  // Pořadí v liště -> číslo větve v routeru (null = tlačítko Záznam).
  static const _vetve = [0, 1, null, 2, 3];

  @override
  Widget build(BuildContext context) {
    final vybrano = _vetve.indexOf(navigace.currentIndex);
    return Scaffold(
      body: navigace,
      // Lišta má pevnou výšku. Při velkém písmu by se „Záznam“ zalomil a uřízl.
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.15,
        child: NavigationBar(
          selectedIndex: vybrano,
          onDestinationSelected: (i) {
            final vetev = _vetve[i];
            if (vetev == null) {
              ukazZaznam(context);
            } else {
              navigace.goBranch(vetev, initialLocation: vetev == navigace.currentIndex);
            }
          },
          destinations: [
            const NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Mapa'),
            const NavigationDestination(
              icon: Icon(Icons.wb_twilight_outlined),
              selectedIcon: Icon(Icons.wb_twilight),
              label: 'Dnes',
            ),
            NavigationDestination(icon: _TlacitkoZaznam(), label: 'Záznam'),
            const NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Deník',
            ),
            const NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Více'),
          ],
        ),
      ),
    );
  }
}

class _TlacitkoZaznam extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Container(
      width: 52,
      height: 36,
      decoration: BoxDecoration(color: barvy.primary, borderRadius: Zaobleni.prvek),
      child: Icon(Icons.add, color: barvy.onPrimary, size: 28),
    );
  }
}
