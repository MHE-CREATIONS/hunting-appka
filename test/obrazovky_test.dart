import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lovecka_appka/data/meteo/meteo.dart';
import 'package:lovecka_appka/features/dnes/dnes_screen.dart';
import 'package:lovecka_appka/features/doby_lovu/doby_lovu_screen.dart';
import 'package:lovecka_appka/features/vice/vzhled_screen.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences nastaveni;

  setUpAll(() => initializeDateFormatting('cs'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    nastaveni = await SharedPreferences.getInstance();
  });

  Widget aplikace(Widget obrazovka) => ProviderScope(
    overrides: [
      nastaveniProvider.overrideWithValue(nastaveni),
      meteoKlientProvider.overrideWithValue(MeteoKlient(klient: MockClient((_) async => http.Response('', 503)))),
    ],
    child: Consumer(
      builder: (context, ref, _) => MaterialApp(theme: motivPro(ref.watch(motivProvider)), home: obrazovka),
    ),
  );

  testWidgets('obrazovka Dnes ukáže časy slunce', (tester) async {
    await tester.pumpWidget(aplikace(const DnesScreen()));
    await tester.pump();
    final seznam = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Svítání'), 300, scrollable: seznam);
    expect(find.text('Slunce'), findsOneWidget);
    expect(find.text('Soumrak'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Měsíc'), 300, scrollable: seznam);
    await tester.scrollUntilVisible(find.text('Dnes lze lovit'), 300, scrollable: seznam);
    expect(find.text('Dnes lze lovit'), findsOneWidget);
  });

  testWidgets('doby lovu: dnes a přepnutí na celý přehled', (tester) async {
    await tester.pumpWidget(aplikace(DobyLovuScreen(den: DateTime(2026, 11, 28))));
    final seznam = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Kachna divoká'), 300, scrollable: seznam);
    expect(find.text('Holub hřivnáč'), findsNothing);
    await tester.scrollUntilVisible(find.text('Celý rok'), -300, scrollable: seznam);
    await tester.tap(find.text('Celý rok'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Holub hřivnáč'), 300, scrollable: seznam);
    expect(find.text('Holub hřivnáč'), findsOneWidget);
  });

  for (final (pismo, rok) in [(1.0, false), (1.0, true), (1.4, false), (1.4, true)]) {
    testWidgets('doby lovu se vejdou na S25 (písmo $pismo, celý rok $rok)', (tester) async {
      tester.view
        ..physicalSize = const Size(1080, 12000)
        ..devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = pismo;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(aplikace(DobyLovuScreen(den: DateTime(2026, 12, 26))));
      if (rok) {
        await tester.tap(find.text('Celý rok'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Kamzík horský'), findsOneWidget);
      expect(find.textContaining('kamzice'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Kamzík horský'));
      await tester.pumpAndSettle();
      expect(find.textContaining('kamzice'), findsOneWidget);
    });
  }

  testWidgets('doby lovu: hledání bez diakritiky', (tester) async {
    await tester.pumpWidget(aplikace(DobyLovuScreen(den: DateTime(2026, 11, 28))));
    await tester.enterText(find.byType(TextField), 'liska');
    await tester.pumpAndSettle();
    expect(find.text('Liška obecná'), findsOneWidget);
    expect(find.text('Kachna divoká'), findsNothing);
  });

  testWidgets('výchozí vzhled je tmavý a volba nočního režimu se uloží', (tester) async {
    await tester.pumpWidget(aplikace(const VzhledScreen()));
    final kontext = tester.element(find.byType(VzhledScreen));
    expect(Theme.of(kontext).colorScheme.surface, motivPro(Motiv.tmavy).colorScheme.surface);

    await tester.tap(find.text('Noční červený'));
    await tester.pumpAndSettle();

    expect(nastaveni.getString('motiv'), 'nocni');
    final novy = tester.element(find.byType(VzhledScreen));
    expect(Theme.of(novy).colorScheme.surface, motivPro(Motiv.nocni).colorScheme.surface);
  });
}
