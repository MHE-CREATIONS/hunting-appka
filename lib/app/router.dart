/// Seznam obrazovek a jejich adres.
///
/// Záložky dole (Mapa, Dnes, Deník, Více) si pamatují svůj stav. Záložka se
/// vytvoří, až když ji uživatel poprvé otevře. Novou obrazovku přidejte jako
/// `GoRoute` do větve záložky, do které patří.
library;

import 'package:go_router/go_router.dart';

import '../features/denik/denik_screen.dart';
import '../features/dnes/dnes_screen.dart';
import '../features/dnes/pocasi_screen.dart';
import '../features/dnes/predpoved_screen.dart';
import '../features/dnes/slunce_mesic_screen.dart';
import '../features/doby_lovu/doby_lovu_screen.dart';
import '../features/doklady/doklady_screen.dart';
import '../features/honitby/honitby_screen.dart';
import '../features/honitby/kontakty_screen.dart';
import '../features/mapa/mapa_screen.dart';
import '../features/plan_lovu/plan_lovu_screen.dart';
import '../features/plomby/plomby_screen.dart';
import '../features/ulovky/svu_objednavka.dart';
import '../features/ulovky/ulovek_detail.dart';
import '../features/ulovky/ulovek_formular.dart';
import '../features/vice/o_aplikaci_screen.dart';
import '../features/vice/offline_mapy_screen.dart';
import '../features/vice/vice_screen.dart';
import '../features/vice/vzhled_screen.dart';
import 'shell.dart';

/// [vychozi] je první obrazovka, v aplikaci vždy mapa.
GoRouter vytvorRouter({String vychozi = '/mapa'}) => GoRouter(
  initialLocation: vychozi,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigace) => AppShell(navigace: navigace),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/mapa', builder: (_, _) => const MapaScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dnes',
              builder: (_, _) => const DnesScreen(),
              routes: [
                GoRoute(path: 'pocasi', builder: (_, _) => const PocasiScreen()),
                GoRoute(path: 'predpoved', builder: (_, _) => const PredpovedScreen()),
                GoRoute(path: 'slunce-mesic', builder: (_, _) => const SlunceMesicScreen()),
                GoRoute(path: 'doby-lovu', builder: (_, _) => const DobyLovuScreen()),
              ],
            ),
          ],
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
                GoRoute(path: 'plan', builder: (_, _) => const PlanLovuScreen()),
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
                GoRoute(path: 'kontakty', builder: (_, _) => const KontaktyScreen()),
                GoRoute(path: 'plan', builder: (_, _) => const PlanLovuScreen()),
                GoRoute(path: 'doklady', builder: (_, _) => const DokladyScreen()),
                GoRoute(path: 'plomby', builder: (_, _) => const PlombyScreen()),
                GoRoute(path: 'doby-lovu', builder: (_, _) => const DobyLovuScreen(zVice: true)),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
