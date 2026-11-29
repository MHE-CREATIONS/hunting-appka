import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/denik/denik_screen.dart';
import '../features/dnes/dnes_screen.dart';
import '../features/doby_lovu/doby_lovu_screen.dart';
import '../features/honitby/honitby_screen.dart';
import '../features/mapa/mapa_screen.dart';
import '../features/plomby/plomby_screen.dart';
import '../features/ulovky/svu_objednavka.dart';
import '../features/ulovky/ulovek_detail.dart';
import '../features/ulovky/ulovek_formular.dart';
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
          routes: [
            GoRoute(
              path: '/denik',
              builder: (_, _) => const DenikScreen(),
              routes: [
                GoRoute(path: 'ulovek/novy', builder: (_, _) => const UlovekFormular()),
                GoRoute(
                  path: 'ulovek/:id',
                  builder: (_, s) => UlovekDetail(id: int.parse(s.pathParameters['id']!)),
                ),
                GoRoute(
                  path: 'svu',
                  builder: (_, s) => SvuObjednavkaScreen(ulovekId: int.tryParse(s.uri.queryParameters['ulovek'] ?? '')),
                ),
              ],
            ),
          ],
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
                GoRoute(path: 'honitby', builder: (_, _) => const HonitbyScreen()),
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
                GoRoute(path: 'plomby', builder: (_, _) => const PlombyScreen()),
                GoRoute(path: 'doby-lovu', builder: (_, _) => const DobyLovuScreen()),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
