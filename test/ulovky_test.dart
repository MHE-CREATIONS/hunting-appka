import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/data/zverina.dart';
import 'package:lovecka_appka/features/ulovky/svu_objednavka.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Databaze db;

  setUpAll(() => initializeDateFormatting('cs'));

  setUp(() => db = Databaze(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<Ulovek> ulovek(String druh, {int? plombaId, DateTime? datum, DateTime? prohlidka, bool riziko = false}) async {
    final id = await db.ulozUlovek(
      UlovkyCompanion.insert(
        datum: datum ?? DateTime(2026, 11, 28, 17),
        druh: druh,
        plombaId: Value(plombaId),
        prohlidkaDatum: Value(prohlidka),
        riziko: Value(riziko),
      ),
    );
    return (await db.sledujUlovek(id).first)!;
  }

  test('řada plomb zachová úvodní nuly', () async {
    expect(await db.pridejPlomby(serie: 'A', od: '0098', doCisla: '0102', rok: 2026), 5);
    final p = await db.sledujPlomby().first;
    expect(p.map((x) => x.cislo), ['0098', '0099', '0100', '0101', '0102']);
    expect(p.every((x) => x.stav == StavPlomby.volna), isTrue);
  });

  test('stejná plomba se do evidence nepřidá dvakrát', () async {
    await db.pridejPlomby(serie: 'A', od: '1', doCisla: '3', rok: 2026);
    expect(await db.pridejPlomby(serie: 'A', od: '2', doCisla: '5', rok: 2026), 2);
    expect(await db.pridejPlomby(serie: 'A', od: '1', rok: 2026), 0);
    // Jiná série nebo rok je jiná plomba.
    expect(await db.pridejPlomby(od: '1', rok: 2026), 1);
    expect(await db.pridejPlomby(serie: 'A', od: '1', rok: 2027), 1);
    expect(await db.sledujPlomby().first, hasLength(7));
  });

  test('plomba přidělená úlovku je použitá, po smazání úlovku zase volná', () async {
    await db.pridejPlomby(od: '7', rok: 2026);
    final plomba = (await db.sledujPlomby().first).single;
    final u = await ulovek('Srnec obecný', plombaId: plomba.id);
    expect((await db.sledujPlomby().first).single.stav, StavPlomby.pouzita);
    await db.smazUlovek(u.id);
    expect((await db.sledujPlomby().first).single.stav, StavPlomby.volna);
  });

  test('spárkatá bez plomby a prase bez vyšetření na svalovce', () async {
    final u = await ulovek('Prase divoké');
    final texty = upozorneniUlovku(u, vysetreni: const []).map((x) => x.text).join('\n');
    expect(texty, contains('§ 49 odst. 1'));
    expect(texty, contains('svalovce'));
  });

  test('prodej prasete: potřeba prohlídka a trávicí metoda, kompresní nestačí', () async {
    final u = await ulovek('Prase divoké', prohlidka: DateTime(2026, 11, 28, 19));
    await db.ulozVysetreni(
      VysetreniTabulkaCompanion.insert(
        ulovekId: u.id,
        odebrano: DateTime(2026, 11, 29),
        metoda: const Value(MetodaVysetreni.kompresni),
        vysledek: const Value(VysledekVysetreni.vyhovuje),
      ),
    );
    final v = await db.sledujVysetreni().first;
    final prodej = upozorneniUlovku(u, vysetreni: v, typ: TypNalozeni.prodejVKuzi, ted: DateTime(2026, 11, 30));
    expect(prodej.map((x) => x.text).join(), contains('trávicí metodou'));
    final doma = upozorneniUlovku(u, vysetreni: v, typ: TypNalozeni.vlastniSpotreba, ted: DateTime(2026, 11, 30));
    expect(doma.where((x) => x.text.contains('svalovce')), isEmpty);
  });

  test('tržiště jen drobná zvěř, skladování nejvýš 7 dní', () async {
    final u = await ulovek('Srnec obecný', prohlidka: DateTime(2026, 11, 28));
    final x = upozorneniUlovku(
      u,
      vysetreni: const [],
      typ: TypNalozeni.prodejVKuzi,
      odberatel: OdberatelVKuzi.trziste,
      ted: DateTime(2026, 12, 8),
    ).map((e) => e.text).join('\n');
    expect(x, contains('jen drobnou zvěř'));
    expect(x, contains('nejvýše 7 dní'));
    final zajic = await ulovek('Zajíc polní', prohlidka: DateTime(2026, 11, 28));
    expect(
      upozorneniUlovku(
        zajic,
        vysetreni: const [],
        typ: TypNalozeni.prodejVKuzi,
        odberatel: OdberatelVKuzi.trziste,
        ted: DateTime(2026, 11, 29),
      ),
      isEmpty,
    );
  });

  test('kus s rizikem jen k likvidaci', () async {
    final u = await ulovek('Zajíc polní', prohlidka: DateTime(2026, 11, 28), riziko: true);
    final x = upozorneniUlovku(u, vysetreni: const [], typ: TypNalozeni.vlastniSpotreba);
    expect(x.map((e) => e.text).join(), contains('nelze spotřebovat'));
  });

  test('objednávka SVÚ: PDF a kontrola povinných údajů', () async {
    await db.pridejPlomby(od: '123456', rok: 2026);
    final plomba = (await db.sledujPlomby().first).single;
    await db.ulozHonitbu(nazev: 'Testovací', kod: 'CZ1234567890', hraniceGeojson: '{}');
    final h = (await db.sledujHonitby().first).single;
    final kus = await ulovek('Prase divoké', plombaId: plomba.id);
    final o = ObjednavkaSvu(
      honitba: h,
      kusy: [kus],
      plomby: {plomba.id: plomba},
      predavajici: 'Jan Novák',
      datum: DateTime(2026, 11, 29),
    );
    expect(o.chybi, ['jméno nebo název uživatele honitby']);
    final pdf = await vytvorPdfObjednavky(o);
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
  });
}
