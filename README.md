# HuntXP

Mobilní aplikace pro lovce: mapa honitby s offline podkladem, myslivecká zařízení a místa, úlovky, nástřely a dosled, doby lovu podle české legislativy a počasí. Vyvíjí se podle schváleného [návrhu v0.1](https://claude.ai/artifact/RwZyKLviXgNboxHUEUz4NR), nejdřív pro Android.

## Instalace do telefonu (Android)

1. V telefonu otevřete [nejnovější vydání](https://github.com/mhe-creations/hunting-appka/releases/latest) (musíte být přihlášení na GitHubu, repozitář je soukromý).
2. Klepněte na soubor `huntxp-….apk` a stáhněte ho.
3. Otevřete stažený soubor. Při první instalaci se telefon zeptá, jestli smí prohlížeč instalovat aplikace z neznámých zdrojů: povolte to (Samsung: *Nastavení → Aplikace → Chrome/Internet → Instalace neznámých aplikací*).
4. Potvrďte **Instalovat**. Google Play Protect může upozornit, že aplikaci nezná. Zvolte *Podrobnosti → Přesto nainstalovat*.

Novou verzi nainstalujete stejně, přes tu starou. Uložená data v telefonu zůstanou.

Testovací verze z rozpracovaných změn (pull requestů) jsou v [seznamu vydání](https://github.com/mhe-creations/hunting-appka/releases) jako *Test PR #…*.

## Co aplikace umí

- **Mapa**: turistická, topografická (ČÚZK), základní a ortofoto. Vrstvy hranice honiteb (NLI), katastr a vlastní zařízení. Noční červený režim jedním tlačítkem.
- **Turistická mapa honiteb**: Dobřeň a Dražejov s okolím aspoň 750 m jsou přibalené v aplikaci, fungují bez signálu.
- **Místní vítr**: tlačítkem na mapě zapnete animaci proudění větru na dva dny dopředu. Předpověď se přepočítá podle terénu, lesa a denní doby (hřebeny, údolí, závětří, noční stékání studeného vzduchu). Je to odhad, ne měření.
- **Offline mapy**: *Více → Offline mapy* stáhne viditelný výřez i s hranicemi honiteb.
- **Honitby**: vyhledání v evidenci NLI, uložení přesné hranice a údajů uživatele do telefonu.
- **Zařízení a místa**: dlouhým stiskem na mapě přidáte posed, vnadiště, krmelec a další. U doplňovaných zařízení aplikace odhadne, kdy zásoba dojde.
- **Teritoria spárkaté zvěře**: ve *Vrstvách mapy* zakreslíte, kde se který druh drží a v jakém období. Úlovky s polohou se ukážou jako tečky v barvě druhu.
- **Orientační výskyt zvěře**: vrstva z veřejných nálezů (na Mělnicku i z lovu v honitbách) pro jelena, daňka, siku, muflona, kamzíka a jelence. U každé honitby přehled *Zvěř v okolí* s upozorněním na blízkou hranici výskytu.
- **Dnes**: počasí, kam vítr nese pach, svítání a soumrak, předpověď na 48 hodin (Open-Meteo), slunce a měsíc.
- **Doby lovu**: 29 druhů pro vybraný den s filtry, hledáním a přehledem, co brzy končí. Obecné termíny podle vyhlášky č. 245/2002 Sb., bez výjimek pro obory a bažantnice.
- **Deník**: úlovky s plombou, prohlídkou, vyšetřením na svalovce a naložením, objednávka vyšetření pro SVÚ v PDF, plán lovu a jeho plnění, měsíční hlášení o plnění plánu (Mysl 8) v PDF.
- **Evidence**: doklady s hlídáním platnosti a přílohami, plomby.

Zatím chybí nástřel a dosled, pozorování, zóny v honitbě a synchronizace mezi telefony.

## Jak vývoj probíhá

Každá změna přijde jako pull request. GitHub ji automaticky zkontroluje, otestuje a sestaví APK (workflow *Sestavení pro Android*). Po schválení a sloučení do větve `main` vznikne nové vydání k instalaci. Drží se posledních 5 vydání, testovací vydání zmizí po uzavření pull requestu.

Workflow *Kontrola mapových zdrojů* jednou týdně ověří, že mapové služby odpovídají.

## Pro vývojáře

- Flutter 3.50 (Dart 3.14), Material přes balíček `material_ui`.
- Mapa: `maplibre_gl`. Databáze: Drift (SQLite). Stav: Riverpod. Navigace: go_router.
- Kde co v kódu je a jak udělat běžné úpravy: **[Průvodce kódem](docs/pruvodce-kodem.md)**.
- Kontroly: `flutter analyze` a `flutter test`.

### Podpis APK

Aplikace se podepisuje testovacím klíčem `android/app/podpis/testovaci-podpis.jks`, který je v repozitáři záměrně. Díky tomu mají všechna sestavení stejný podpis a nová verze jde nainstalovat přes starou bez ztráty dat. Pro osobní použití to stačí. Před zveřejněním (Google Play, sdílení s dalšími lidmi) je potřeba vytvořit nový tajný klíč a uložit ho do tajných proměnných GitHubu.

## Zdroje dat a licence

- Mapa © přispěvatelé [OpenStreetMap](https://www.openstreetmap.org/copyright) (ODbL), dlaždice [OpenFreeMap](https://openfreemap.org).
- Turistická mapa HuntXP: data OpenStreetMap (ODbL) a výškopis DMR 5G © ČÚZK (CC BY 4.0), postup v [tool/turisticka_mapa](tool/turisticka_mapa/README.md).
- Místní vítr: [Open-Meteo](https://open-meteo.com) (CC BY 4.0, zdarma **jen nekomerčně**), model ICON od DWD, výškopis DMR 5G a DMP 1G © ČÚZK (CC BY 4.0).
- Ortofoto © [ČÚZK](https://cuzk.gov.cz).
- Hranice honiteb © [Národní lesnický institut](https://nli.gov.cz). Zakreslení není právně závazné.
- Výskyt zvěře: [GBIF.org](https://doi.org/10.15468/dl.kbnnz3), část záznamů CC BY-NC (**jen nekomerčně**), a [ČSÚ](https://csu.gov.cz/myslivost) (CC BY 4.0), lov v honitbách Mělnicka OMS Mělník. Podrobnosti v [tool/vyskyt](tool/vyskyt/README.md).
- Písma Noto Sans, Noto Serif Display a Inter, licence SIL Open Font License 1.1 (`assets/fonts/`). Ikony na obrazovkách Dnes a Doby lovu: [Lucide](https://lucide.dev), licence ISC.
