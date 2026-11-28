import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/denik/denik_screen.dart';
import '../features/dnes/dnes_screen.dart';
import '../features/mapa/mapa_screen.dart';
import '../features/vice/o_aplikaci_screen.dart';
import '../features/vice/offline_mapy_screen.dart';
import '../features/vice/vice_screen.dart';
import '../features/vice/vzhled_screen.dart';
import '../widgets/spolecne.dart';
import 'shell.dart';

GoRouter vytvorRouter() => GoRouter(
  initialLocation: '/mapa',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigace) => AppShell(navigace: navigace),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/mapa', builder: (_, _) => const MapaScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/dnes', builder: (_, _) => const DnesScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/denik', builder: (_, _) => const DenikScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/vice',
              builder: (_, _) => const ViceScreen(),
              routes: [
                GoRoute(path: 'vzhled', builder: (_, _) => const VzhledScreen()),
                GoRoute(path: 'offline', builder: (_, _) => const OfflineMapyScreen()),
                GoRoute(path: 'o-aplikaci', builder: (_, _) => const OAplikaciScreen()),
                GoRoute(
                  path: 'honitby',
                  builder: (_, _) => const PripravujemeScreen(
                    nazev: 'Honitby',
                    ikona: Icons.forest_outlined,
                    popis:
                        'Tady si založíte honitbu: klepnutím do mapy podle hranic NLI, importem souboru '
                        'nebo obkreslením. Přibude jako první modul.',
                  ),
                ),
                GoRoute(
                  path: 'doklady',
                  builder: (_, _) => const PripravujemeScreen(
                    nazev: 'Doklady a termíny',
                    ikona: Icons.badge_outlined,
                    popis:
                        'Lovecký lístek, povolenka, pojištění a výpis zbrojního oprávnění, zamčené otiskem prstu, '
                        's připomínkami konce platnosti.',
                  ),
                ),
                GoRoute(
                  path: 'doby-lovu',
                  builder: (_, _) => const PripravujemeScreen(
                    nazev: 'Doby lovu',
                    ikona: Icons.event_note_outlined,
                    popis:
                        'Kalendář dob lovu podle vyhlášky č. 245/2002 Sb. ve znění vyhlášky č. 64/2025 Sb., '
                        'včetně výjimek pro oboru, bažantnici a oblasti chovu kur.',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
