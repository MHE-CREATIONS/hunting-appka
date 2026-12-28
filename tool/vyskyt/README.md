# Orientační výskyt spárkaté zvěře

Podklad pro vrstvu *Orientační výskyt* a přehled *Zvěř v okolí* u honitby. Aplikace čte jen `assets/vyskyt/vyskyt.json`.

| Soubor | Co v něm je |
|---|---|
| `nalezy_gbif.csv` | Nálezy z ČR ze snímku GBIF z 1. 12. 2026, jen šest druhů s ostrůvkovitým výskytem |
| `csu_kraje.csv` | Jarní kmenové stavy k 31. 3. 2025 a lov 1. 4. 2024 – 31. 3. 2025 po krajích (ČSÚ). Součty krajů souhlasí s celostátními čísly. |
| `lov_honitby.csv` | Ulovení daňci (152) a mufloni (18) v honitbách Mělnicka v mysliveckém roce 2022, součty souhlasí se zdrojem |
| `normovane_honitby.csv` | Druhy, kterým úřad stanovil normované stavy, pro 121 honiteb, s odkazem na smlouvu |
| `honitby.csv` | Zjednodušené tvary těchto honiteb (NLI) |
| `stahnout_gbif.py` | Nové stažení nálezů (asi 15 minut) |
| `zpracovat.py` | Složí `vyskyt.json` |

## Jak oblast vzniká

Berou se nálezy od roku 2010 s přesností do 5 km. Kolem každého je okruh 5 km a nálezy do 16 km od sebe se spojí.
Stejně se počítá i okolí honiteb, kde se druh lovil nebo kde pro něj úřad stanovil normované stavy.
U muflona jen záznamy určené jako *musimon*, ostatní *Ovis aries* mohou být ovce domácí. Koza bezoárová chybí, záznamy *Capra* jsou kozy domácí.

## Omezení

- Nález je jen tam, kde ho někdo zapsal. **Prázdné místo neznamená, že tam druh nežije.** Nejvíc to platí pro jelena evropského.
- Lov po honitbách úřady souhrnně nezveřejňují, máme ho jen pro Mělnicko. Tabulky zdroje jsou přehledy trofejové zvěře, čísla proto nejspíš zahrnují jen samce. Honitba bez řádku neznamená nulu.
- Normované stavy jsou z rozhodnutí úřadů v přílohách nájemních smluv Lesů ČR, které registr smluv zveřejnil v lednu až říjnu 2023 (439 smluv). Přepsané jsou z textové vrstvy skenů a zkontrolované ručně, nejasné řádky jsou vynechané, obory také. Kód honitby je ověřený podle názvu v NLI. Část rozhodnutí je z let 2002 a 2003 a stav stanovený úřadem není doklad, že se tam druh dnes zdržuje. Honitba, která v seznamu chybí, druh mít může.
- Srnec a prase žijí po celé ČR, oblast se pro ně nepočítá.
- Nálezy za státní hranicí v datech nejsou.

## Licence

- **GBIF:** GBIF.org (1. 12. 2026) GBIF Occurrence Download, https://doi.org/10.15468/dl.kbnnz3. Část záznamů (hlavně iNaturalist a Observation.org) je **CC BY-NC, tedy jen pro nekomerční použití**. Před placenou verzí je potřeba řádky s `CC_BY_NC_4_0` z CSV vynechat (oblasti se výrazně zmenší), nebo získat souhlas.
- **Normované stavy:** [registr smluv](https://smlouvy.gov.cz), měsíční výpisy na data.smlouvy.gov.cz. Převzatý je jen kód honitby, druh a odkaz, žádné osobní údaje.
- **Lov v honitbách:** OMS Mělník, [Zpravodaj a katalog 2023](https://melnik.cmmj.cz/wp-content/uploads/sites/25/2023/05/zpravodaj_a_katalog_2023_cely.pdf), licence neuvedena. Převzatá jsou jen čísla, žádná jména.
- **Tvary honiteb:** NLI, licence neuvedena. Před šířením aplikace si vyžádat souhlas.
- **ČSÚ:** CC BY 4.0, údaje přepočtené na 1 000 ha.
- **Hranice krajů:** ČÚZK, CC BY 4.0, zjednodušené.
