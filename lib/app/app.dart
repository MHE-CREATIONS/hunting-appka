import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/motiv_controller.dart';
import '../theme/motivy.dart';
import 'router.dart';

class LoveckaAppka extends ConsumerStatefulWidget {
  const LoveckaAppka({super.key});

  @override
  ConsumerState<LoveckaAppka> createState() => _LoveckaAppkaState();
}

class _LoveckaAppkaState extends ConsumerState<LoveckaAppka> {
  late final GoRouter _router = vytvorRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motiv = ref.watch(motivProvider);
    final tema = motivPro(motiv);

    // Systémové lišty (stav, navigace) ve stejné barvě, ať v noci nesvítí.
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: motiv == Motiv.denni ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: tema.colorScheme.surfaceContainer,
        systemNavigationBarIconBrightness: motiv == Motiv.denni ? Brightness.dark : Brightness.light,
      ),
    );

    return MaterialApp.router(
      title: 'Lovecká appka',
      debugShowCheckedModeBanner: false,
      theme: tema,
      routerConfig: _router,
      locale: const Locale('cs'),
      supportedLocales: const [Locale('cs')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
