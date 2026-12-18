import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/features/denik/denik_screen.dart';
import 'package:lovecka_appka/features/doklady/doklady_screen.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Databaze db;

  setUpAll(() => initializeDateFormatting('cs'));
  setUp(() => db = Databaze(NativeDatabase.memory()));
  tearDown(() => db.close());

  /// Drift pracuje asynchronně mimo falešný čas testu, proto runAsync.
  Future<void> nacti(WidgetTester tester, Widget w) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(w);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }

  Future<void> konec(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Widget aplikace(Widget obrazovka) => ProviderScope(
    overrides: [databazeProvider.overrideWithValue(db)],
    child: MaterialApp(theme: motivPro(Motiv.tmavy), home: obrazovka),
  );

  testWidgets('doklady: prázdný stav a přidání dokladu', (tester) async {
    await nacti(tester, aplikace(const DokladyScreen()));
    expect(find.text('Přidat doklad'), findsOneWidget);
    await tester.tap(find.text('Přidat doklad'));
    await tester.pumpAndSettle();
    expect(find.text('Nový doklad'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Číslo dokladu nebo smlouvy'), 'LL 123');
    await tester.ensureVisible(find.text('Uložit'));
    await tester.runAsync(() async {
      await tester.tap(find.text('Uložit'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Lovecký lístek'), findsOneWidget);
    expect(find.text('č. LL 123'), findsOneWidget);
    await konec(tester);
  });

  testWidgets('deník ukáže zařízení se stavem doplnění', (tester) async {
    final id = (await tester.runAsync(
      () => db.pridejZarizeni(typ: TypZarizeni.vnadiste, nazev: 'Vnadiště u buku', lat: 49, lon: 15),
    ))!;
    await tester.runAsync(
      () => db.ulozDoplneni(
        DoplneniTabulkaCompanion.insert(
          zarizeniId: id,
          datum: DateTime.now(),
          material: 'Kukuřice',
          mnozstvi: 20,
          zbytek: const Value(null),
        ),
      ),
    );
    await nacti(tester, aplikace(const DenikScreen()));
    expect(find.text('Vnadiště u buku'), findsOneWidget);
    expect(find.textContaining('Doplněno'), findsOneWidget);
    await konec(tester);
  });
}
