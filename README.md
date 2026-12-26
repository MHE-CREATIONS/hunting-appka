# HuntXP

Mobilní aplikace pro lovce: mapa honitby s offline podkladem, myslivecká zařízení a místa, úlovky, nástřely a dosled, doby lovu podle české legislativy a počasí. Vyvíjí se podle schváleného [návrhu v0.1](https://claude.ai/artifact/RwZyKLviXgNboxHUEUz4NR), nejdřív pro Android.

## Instalace do telefonu (Android)

1. V telefonu otevřete [nejnovější vydání](https://github.com/mhe-creations/hunting-appka/releases/latest) (musíte být přihlášení na GitHubu, repozitář je soukromý).
2. Klepněte na soubor `huntxp-….apk` a stáhněte ho.
3. Otevřete stažený soubor. Při první instalaci se telefon zeptá, jestli smí prohlížeč instalovat aplikace z neznámých zdrojů: povolte to (Samsung: *Nastavení → Aplikace → Chrome/Internet → Instalace neznámých aplikací*).
4. Potvrďte **Instalovat**. Google Play Protect může upozornit, že aplikaci nezná. Zvolte *Podrobnosti → Přesto nainstalovat*.

Novou verzi nainstalujete stejně, přes tu starou. Uložená data v telefonu zůstanou.

Testovací verze z rozpracovaných změn (pull requestů) jsou v [seznamu vydání](https://github.com/mhe-creations/hunting-appka/releases) jako *Test PR #…*.

## Co aplikace zatím umí (kostra, verze 0.1)

- **Mapa** (OpenStreetMap), tmavá i světlá, s přepnutím na ortofoto ČÚZK a vrstvou hranic honiteb od NLI.
- **Offline mapa**: *Více → Offline mapy* stáhne aktuální výřez mapy do telefonu.
- **Zařízení a místa**: dlouhým stiskem na mapě přidáte posed, vnadiště, krmelec, slanisko, fotopast a další. Ukládají se do telefonu.
- **Dnes**: východ a západ slunce a občanský soumrak pro vaši polohu, počítané v telefonu.
- **Plán lovu**: počty z odsouhlaseného plánu podle honitby, hospodářského roku a věkových tříd. Plnění se počítá samo z úlovků (*Deník* nebo *Více → Plán lovu*).
- **Vzhled**: tmavý (výchozí), noční červený a denní režim. Noční režim jde přepnout i tlačítkem s měsícem přímo na mapě.

Ostatní části (honitby, doklady, úlovky, nástřel, doby lovu, meteo) jsou připravené jako místa v aplikaci a přibývají postupně po modulech.

## Jak vývoj probíhá

Každá změna přijde jako pull request. GitHub ji automaticky zkontroluje, otestuje a sestaví APK (workflow *Sestavení pro Android*). Po schválení a sloučení do větve `main` vznikne nové vydání k instalaci.

Workflow *Kontrola mapových zdrojů* jednou týdně ověří, že mapové služby odpovídají.

## Pro vývojáře

- Flutter 3.50 (Dart 3.14), Material přes balíček `material_ui`.
- Mapa: `maplibre_gl`. Databáze: Drift (SQLite). Stav: Riverpod. Navigace: go_router.
- Struktura:
  - `lib/app/` aplikace, navigace a spodní lišta
  - `lib/theme/` barvy MHE a tři motivy
  - `lib/data/` databáze a typy záznamů
  - `lib/core/` poloha, výpočet slunce
  - `lib/features/` obrazovky po modulech
- Po změně tabulek v `lib/data/databaze.dart` spusťte `dart run build_runner build` a zvyšte `schemaVersion`.
- Kontroly: `flutter analyze` a `flutter test`.

### Podpis APK

Aplikace se podepisuje testovacím klíčem `android/app/podpis/testovaci-podpis.jks`, který je v repozitáři záměrně. Díky tomu mají všechna sestavení stejný podpis a nová verze jde nainstalovat přes starou bez ztráty dat. Pro osobní použití to stačí. Před zveřejněním (Google Play, sdílení s dalšími lidmi) je potřeba vytvořit nový tajný klíč a uložit ho do tajných proměnných GitHubu.

## Zdroje dat a licence

- Mapa © přispěvatelé [OpenStreetMap](https://www.openstreetmap.org/copyright) (ODbL), dlaždice [OpenFreeMap](https://openfreemap.org).
- Ortofoto © [ČÚZK](https://cuzk.gov.cz).
- Hranice honiteb © [Národní lesnický institut](https://nli.gov.cz). Zakreslení není právně závazné.
- Písma Noto Sans, Noto Serif Display a Inter, licence SIL Open Font License 1.1 (`assets/fonts/`).
