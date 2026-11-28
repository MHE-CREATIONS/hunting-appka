import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'theme/motiv_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('cs');
  final nastaveni = await SharedPreferences.getInstance();

  runApp(ProviderScope(overrides: [nastaveniProvider.overrideWithValue(nastaveni)], child: const LoveckaAppka()));
}
