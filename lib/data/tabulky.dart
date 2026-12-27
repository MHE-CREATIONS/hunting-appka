/// Tabulky lokální databáze (SQLite přes knihovnu Drift).
///
/// Tady je jen popis, co se ukládá. Čtení, zápisy a migrace jsou
/// v `databaze.dart`. Vazby mezi tabulkami:
///
///     Honitba ─┬─ Zóna
///              ├─ Zařízení ── Doplnění
///              ├─ Plán lovu
///              └─ Úlovek ─┬─ Vyšetření
///                 │       └─ Naložení
///              Plomba            Doklad (samostatně)
///     Teritorium (samostatně, může přesahovat hranice honiteb)
///     KontaktHonitby (samostatně, k honitbě patří podle kódu NLI)
///
/// `cascade` = smaže se s nadřazeným záznamem, `setNull` = záznam zůstane,
/// jen ztratí odkaz (úlovek se nesmí ztratit kvůli smazané honitbě).
///
/// Jak přidat nebo změnit sloupec:
///  1. upravte tabulku tady,
///  2. v `databaze.dart` zvyšte `schemaVersion` a doplňte krok migrace,
///  3. spusťte `dart run build_runner build` (přegeneruje `databaze.g.dart`),
///  4. přidejte případ do `test/migrace_test.dart`.
///
/// Soubory (PDF, fotky) v databázi nejsou, ukládá se jen cesta. O soubory se
/// stará `soubory.dart`, o úklid nepoužitých `udrzba.dart`.
library;

import 'package:drift/drift.dart';

import 'typy.dart';

/// Čas vytvoření a poslední změny. Má ho každý záznam, aby budoucí synchronizace
/// se serverem poznala, která verze je novější.
mixin Casy on Table {
  DateTimeColumn get vytvoreno => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get zmeneno => dateTime().withDefault(currentDateAndTime)();
}

/// Honitba je střed datového modelu, všechno ostatní k ní patří.
@DataClassName('Honitba')
class Honitby extends Table with Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();

  /// Kód honitby podle NLI (Národní lesnický institut).
  TextColumn get kod => text().nullable()();
  TextColumn get typ => textEnum<TypHonitby>().withDefault(Constant(TypHonitby.honitba.name))();

  /// Hranice jako GeoJSON (Polygon, WGS 84).
  TextColumn get hraniceGeojson => text().nullable()();

  /// Výměra v hektarech podle NLI (od verze schématu 2).
  RealColumn get vymeraHa => real().nullable()();
  TextColumn get poznamka => text().nullable()();

  // Uživatel honitby, objednavatel vyšetření na SVÚ (od verze schématu 3).
  TextColumn get uzivatelNazev => text().nullable()();
  TextColumn get uzivatelAdresa => text().nullable()();
  TextColumn get uzivatelPsc => text().nullable()();
  TextColumn get uzivatelIc => text().nullable()();
  TextColumn get uzivatelDic => text().nullable()();
  TextColumn get uzivatelTelefon => text().nullable()();
  TextColumn get uzivatelEmail => text().nullable()();
  TextColumn get okres => text().nullable()();

  /// Barva hranice na mapě jako ARGB číslo (od verze schématu 4).
  IntColumn get barva => integer().nullable()();
}

/// Vlastní části honitby: úseky, leče, klidové zóny a podobně.
@DataClassName('Zona')
class Zony extends Table with Casy {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().references(Honitby, #id, onDelete: KeyAction.cascade)();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();
  TextColumn get typ => textEnum<TypZony>()();
  TextColumn get polygonGeojson => text()();

  /// Barva jako ARGB číslo.
  IntColumn get barva => integer().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Myslivecká zařízení a další body zájmu (POI).
@DataClassName('Zarizeni')
class ZarizeniTabulka extends Table with Casy {
  @override
  String get tableName => 'zarizeni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().nullable().references(Honitby, #id, onDelete: KeyAction.setNull)();
  TextColumn get typ => textEnum<TypZarizeni>()();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  TextColumn get stav => text().nullable()();
  TextColumn get poznamka => text().nullable()();

  /// Odhad denní spotřeby pro plánovač doplňování (např. 2 kg za den).
  RealColumn get denniSpotreba => real().nullable()();
  TextColumn get jednotka => text().nullable()();
}

/// Záznam o doplnění zařízení (vnadiště, krmelec, slanisko…).
@DataClassName('Doplneni')
class DoplneniTabulka extends Table with Casy {
  @override
  String get tableName => 'doplneni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get zarizeniId => integer().references(ZarizeniTabulka, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get datum => dateTime()();
  TextColumn get material => text()();
  RealColumn get mnozstvi => real()();
  TextColumn get jednotka => text().withDefault(const Constant('kg'))();

  /// Kolik zbývalo při kontrole, z toho se upřesní spotřeba.
  RealColumn get zbytek => real().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Plomby vydané orgánem státní správy myslivosti (§ 49 odst. 1 zákona o myslivosti).
@DataClassName('Plomba')
class Plomby extends Table with Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get serie => text().nullable()();
  TextColumn get cislo => text()();
  IntColumn get rok => integer()();

  /// Pro jaký druh plomba je (když je to na plombě nebo ve výdejce uvedeno).
  TextColumn get druh => text().nullable()();
  TextColumn get stav => textEnum<StavPlomby>().withDefault(Constant(StavPlomby.volna.name))();
  TextColumn get poznamka => text().nullable()();
}

/// Ulovený, dohledaný nebo nalezený kus.
@DataClassName('Ulovek')
class Ulovky extends Table with Casy {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().nullable().references(Honitby, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get datum => dateTime()();
  TextColumn get druh => text()();
  TextColumn get kategorie => text().nullable()();
  TextColumn get pohlavi => textEnum<Pohlavi>().withDefault(Constant(Pohlavi.neurceno.name))();

  /// Věková třída samce spárkaté zvěře, 1 až 3 (od verze schématu 5).
  IntColumn get vekovaTrida => integer().nullable()();
  TextColumn get zpusob => textEnum<ZpusobUlovku>().withDefault(Constant(ZpusobUlovku.individualni.name))();

  /// Hmotnost vyvrženého kusu v kg.
  RealColumn get hmotnostKg => real().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  IntColumn get plombaId => integer().nullable().references(Plomby, #id, onDelete: KeyAction.setNull)();
  TextColumn get lovec => text().nullable()();
  TextColumn get cisloPovolenky => text().nullable()();

  // Prohlídka proškolenou osobou (zákon 166/1999 Sb. ve znění od 1. 4. 2025).
  DateTimeColumn get prohlidkaDatum => dateTime().nullable()();
  TextColumn get proskolenaOsoba => text().nullable()();
  TextColumn get proskolenaOsobaCislo => text().nullable()();
  BoolColumn get riziko => boolean().withDefault(const Constant(false))();
  TextColumn get poznamka => text().nullable()();
}

/// Vyšetření na svalovce (trichinely) a uložený protokol.
@DataClassName('Vysetreni')
class VysetreniTabulka extends Table with Casy {
  @override
  String get tableName => 'vysetreni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get ulovekId => integer().references(Ulovky, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get odebrano => dateTime()();
  TextColumn get metoda =>
      textEnum<MetodaVysetreni>().withDefault(Constant(MetodaVysetreni.traviciAkreditovana.name))();
  TextColumn get laborator => text().nullable()();
  TextColumn get cisloProtokolu => text().nullable()();
  BoolColumn get pirko => boolean().withDefault(const Constant(true))();
  TextColumn get vysledek => textEnum<VysledekVysetreni>().withDefault(Constant(VysledekVysetreni.ceka.name))();
  DateTimeColumn get datumVysledku => dateTime().nullable()();

  /// Cesta k souboru protokolu (PDF nebo fotka) v úložišti aplikace.
  TextColumn get protokolSoubor => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Naložení s kusem: vlastní spotřeba, prodej v kůži, výkup, likvidace.
/// Jeden kus může mít víc záznamů (např. prodej více spotřebitelům).
@DataClassName('Nalozeni')
class NalozeniTabulka extends Table with Casy {
  @override
  String get tableName => 'nalozeni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get ulovekId => integer().references(Ulovky, #id, onDelete: KeyAction.cascade)();
  TextColumn get typ => textEnum<TypNalozeni>()();
  TextColumn get odberatelTyp => textEnum<OdberatelVKuzi>().nullable()();
  DateTimeColumn get datum => dateTime()();

  /// Jméno nebo firma odběratele, u likvidace asanační podnik.
  TextColumn get odberatel => text().nullable()();
  TextColumn get odberatelAdresa => text().nullable()();
  RealColumn get mnozstviKg => real().nullable()();
  RealColumn get cenaKc => real().nullable()();
  TextColumn get doklad => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Doklady a termíny: lovecký lístek, povolenka, pojištění, zbrojní průkaz…
@DataClassName('Doklad')
class Doklady extends Table with Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get typ => textEnum<TypDokladu>()();

  /// Vlastní název (u typu Jiný doklad, nebo upřesnění).
  TextColumn get nazev => text().nullable()();
  TextColumn get cislo => text().nullable()();
  TextColumn get vydal => text().nullable()();
  DateTimeColumn get platnostOd => dateTime().nullable()();

  /// Konec platnosti. Prázdné = platí bez omezení.
  DateTimeColumn get platnostDo => dateTime().nullable()();

  /// Cesta k PDF nebo fotce dokladu v úložišti aplikace.
  TextColumn get soubor => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Plán lovu: počet kusů pro honitbu, hospodářský rok, druh a řádek plánu
/// (od verze schématu 5). Řádky popisuje `plan_lovu.dart`.
@DataClassName('PolozkaPlanuLovu')
class PlanLovuTabulka extends Table with Casy {
  @override
  String get tableName => 'plan_lovu';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().references(Honitby, #id, onDelete: KeyAction.cascade)();

  /// Rok, ve kterém hospodářský rok začíná (2026 = 1. 4. 2026 – 31. 3. 2027).
  IntColumn get sezona => integer()();
  TextColumn get druh => text()();
  TextColumn get polozka => text()();
  IntColumn get kusu => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {honitbaId, sezona, druh, polozka},
  ];
}

/// Na koho se obrátit v honitbě, vlastní i cizí (od verze schématu 6).
///
/// Na tabulku Honitby schválně neodkazuje: při dohledávce je potřeba hlavně
/// kontakt do sousední honitby, kterou uživatel mezi svými nemá. Patří k ní
/// podle kódu NLI.
@DataClassName('KontaktHonitby')
class KontaktyHoniteb extends Table with Casy {
  @override
  String get tableName => 'kontakty_honiteb';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get honitbaKod => text()();
  TextColumn get honitbaNazev => text()();
  TextColumn get role => textEnum<RoleKontaktu>()();
  TextColumn get jmeno => text().nullable()();

  /// Spolek nebo firma, za kterou osoba mluví.
  TextColumn get organizace => text().nullable()();
  TextColumn get telefon => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get poznamka => text().nullable()();

  /// Převzato z evidence NLI. Po ruční úpravě false, aby ho nové stažení
  /// nepřepsalo.
  BoolColumn get zNli => boolean().withDefault(const Constant(false))();
}

/// Teritorium spárkaté zvěře, jak ho uživatel zakreslil do mapy (od verze
/// schématu 7).
///
/// Na honitbu schválně neodkazuje: zvěř hranice nezná a teritorium jich může
/// zasahovat víc. Do které honitby patří, se pozná z tvaru.
@DataClassName('Teritorium')
class TeritoriaTabulka extends Table with Casy {
  @override
  String get tableName => 'teritoria';

  IntColumn get id => integer().autoIncrement()();

  /// Druh stejným názvem jako u úlovku a dob lovu (`dobyLovu`).
  TextColumn get druh => text()();
  TextColumn get obdobi => textEnum<ObdobiTeritoria>().withDefault(Constant(ObdobiTeritoria.celorocne.name))();

  /// Obvod jako GeoJSON (Polygon, WGS 84).
  TextColumn get polygonGeojson => text()();
  TextColumn get poznamka => text().nullable()();
}
