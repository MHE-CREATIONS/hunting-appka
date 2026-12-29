# Průvodce kódem

Pro každého, kdo chce do aplikace zasáhnout. Názvy v kódu jsou česky bez diakritiky (`ulozUlovek`, `sledujHonitby`), komentáře vysvětlují hlavně *proč*.

## Kde co je

| Složka | Obsah |
| --- | --- |
| `lib/main.dart`, `lib/app/` | start, navigace (`router.dart`), spodní lišta |
| `lib/theme/` | barvy MHE a tři motivy |
| `lib/core/` | výpočty bez obrazovek: slunce, měsíc, geometrie hranic, formát dat a čísel |
| `lib/data/` | databáze, přílohy, úklid, předpisy (doby lovu, plán, zvěřina) |
| `lib/data/meteo/`, `lib/data/vitr/`, `lib/data/nli/` | počasí z Open-Meteo, místní vítr podle terénu, hranice honiteb z NLI |
| `lib/features/` | obrazovky, jedna složka na modul |
| `lib/widgets/` | stavební prvky společné pro víc obrazovek |
| `test/` | testy, názvem odpovídají tomu, co zkoušejí |

Soubory `*.g.dart` se generují, ručně je neupravujte.

## Jak tečou data

```
databaze.dart  →  providers.dart  →  obrazovka
   (SQLite)        (ref.watch)       (překreslí se sama)
```

Obrazovka nikdy nečeká na uložení, aby se překreslila: zapíše do databáze a změna k ní dorazí přes provider. Totéž platí pro všechny ostatní obrazovky, které stejná data ukazují.

## Kam se co ukládá

| Co | Kde | Kdy se to maže |
| --- | --- | --- |
| Záznamy (honitby, kontakty, úlovky, plomby, doklady…) | databáze `lovecka_appka.sqlite` | jen když je smaže uživatel |
| Přílohy (PDF, fotky) | složky `doklady/`, `protokoly/` | úklid smaže ty, na které už neodkazuje žádný záznam (starší než 1 den) |
| Poslední předpověď | nastavení (SharedPreferences) | po uplynutí předpovědi nebo smazání místa |
| Výškopis a předpověď pro vítr na mapě | složka `vitr/` | drží se 12 naposledy prohlížených území, asi 2,5 MB |
| Stažené mapy | databáze MapLibre | tlačítkem v Offline mapách; stažení pod stejným názvem starou nahradí |
| Hranice NLI k offline mapám | `nli_obrysy_2.json` | s mapou, ke které patří |
| Naposledy prohlížené dlaždice mapy | mezipaměť MapLibre | sama, drží nejvýš 50 MB |
| Objednávka pro SVÚ | dočasná složka | systém telefonu |

Úklid je v `lib/data/udrzba.dart`, běží nejvýš jednou denně, 15 sekund po startu. Pravidlo: **smí smazat jen to, k čemu se uživatel z aplikace nedostane, nebo co jde znovu stáhnout.** Když přidáte tabulku s cestou k souboru, doplňte ji do `pouzitePrilohy()` v `databaze.dart`, jinak by úklid její soubory smazal.

## Časté úpravy

**Změnit dobu lovu.** `lib/data/doby_lovu.dart`, tabulka `dobyLovu`. Dočasná pravidla mají `platiOd` a `platiDo`. Uveďte předpis, posuňte `dobyLovuOverenoK` a upravte `test/doby_lovu_test.dart`.

**Přidat druh do přehledu dob lovu nebo změnit filtry.** `lib/data/kalendar_lovu.dart`. Termíny se tu neopakují, druh jen odkazuje na pravidla z `dobyLovu`. Texty legendy jsou na jednom místě v `features/doby_lovu/znacky.dart`, bere je odtud i nápověda.

**Přidat ikonu Lucide.** Dopište ji do `tool/ikony_lucide/sestav_pismo.py` a `lib/widgets/lucide.dart`. V písmu jsou jen použité ikony.

**Prohlédnout si obrazovky bez telefonu.** `flutter test tool/nahledy/nahledy_test.dart` uloží snímky Dnes a Dob lovu do `build/nahledy/`.

**Přidat druh zařízení.** `TypZarizeni` v `lib/data/typy.dart`. Existující hodnoty nepřejmenovávejte, jejich názvy jsou uložené v databázi. Popisek měnit můžete.

**Přidat sloupec do databáze.**
1. Sloupec do `lib/data/tabulky.dart`.
2. V `lib/data/databaze.dart` zvyšte `schemaVersion` a přidejte krok do `migration` přes `_pridejSloupec`.
3. `dart run build_runner build`
4. Řádek do `_pribylo` v `test/migrace_test.dart`. Test pak převede databázi ze všech starších verzí.

**Přidat obrazovku.** Složka v `lib/features/`, adresa v `lib/app/router.dart`, odkaz ve `vice_screen.dart`.

**Přidat honitbu do turistické mapy nebo změnit její vzhled.** Postup je v `tool/turisticka_mapa/README.md`.

**Upravit výpočet místního větru.** Vztahy a konstanty jsou v `lib/data/vitr/proudeni.dart`, u každé je důvod. Co má platit na hřebeni, v údolí, za lesem a v noci, hlídá `test/vitr_test.dart`.

**Změnit barvy nebo písmo.** `lib/theme/`, rozměry obrazovek Dnes a Doby lovu v `rozmery.dart`, barvy značek v `barvy_stavu.dart`. Každou změnu zkontrolujte i v nočním červeném motivu.

## Aby aplikace zůstala rychlá

- Čas berte z `hodinyProvider` a den z `ceskyDen` (`lib/core/cas.dart`), ne z `DateTime.now()`. Den lovu se řídí hodinami v Česku a testy ho můžou posunout.
- Každá část obrazovky čeká jen na svá data (`CastObrazovky`). Celou obrazovku kvůli jedné části neblokujte.
- Dlouhé seznamy vykreslujte po částech (`SeznamPoCastech`).
- `.value == null` znamená „ještě se načítá“, ne „nic tu není“.
- Nejdřív ukažte uložená data, nová doplňte, až dorazí (viz `meteoProvider`).
- Výpočty nad tisíci bodů patří do samostatného vlákna (`Isolate.run`, `compute`).
- Hranici honitby čtěte přes `honitba.tvar`, text se tak rozebere jen jednou.

## Kontrola před odesláním

```
dart format lib test        # kromě *.g.dart, ty neformátujte
flutter analyze
flutter test
```

Totéž běží na GitHubu u každého pull requestu a na konci sestaví APK.
