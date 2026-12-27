# Orientační výskyt spárkaté zvěře

Podklad pro vrstvu *Orientační výskyt* a přehled *Zvěř v okolí* u honitby. Aplikace čte jen `assets/vyskyt/vyskyt.json`.

| Soubor | Co v něm je |
|---|---|
| `nalezy_gbif.csv` | Nálezy z ČR ze snímku GBIF z 1. 12. 2026, jen šest druhů s ostrůvkovitým výskytem |
| `csu_kraje.csv` | Jarní kmenové stavy k 31. 3. 2025 a lov 1. 4. 2024 – 31. 3. 2025 po krajích (ČSÚ). Součty krajů souhlasí s celostátními čísly. |
| `stahnout_gbif.py` | Nové stažení nálezů (asi 15 minut) |
| `zpracovat.py` | Složí `vyskyt.json` |

## Jak oblast vzniká

Berou se nálezy od roku 2010 s přesností do 5 km. Kolem každého je okruh 5 km a nálezy do 16 km od sebe se spojí.
U muflona jen záznamy určené jako *musimon*, ostatní *Ovis aries* mohou být ovce domácí. Koza bezoárová chybí, záznamy *Capra* jsou kozy domácí.

## Omezení

- Nález je jen tam, kde ho někdo zapsal. **Prázdné místo neznamená, že tam druh nežije.** Nejvíc to platí pro jelena evropského.
- Srnec a prase žijí po celé ČR, oblast se pro ně nepočítá.
- Nálezy za státní hranicí v datech nejsou.

## Licence

- **GBIF:** GBIF.org (1. 12. 2026) GBIF Occurrence Download, https://doi.org/10.15468/dl.kbnnz3. Část záznamů (hlavně iNaturalist a Observation.org) je **CC BY-NC, tedy jen pro nekomerční použití**. Před placenou verzí je potřeba řádky s `CC_BY_NC_4_0` z CSV vynechat (oblasti se výrazně zmenší), nebo získat souhlas.
- **ČSÚ:** CC BY 4.0, údaje přepočtené na 1 000 ha.
- **Hranice krajů:** ČÚZK, CC BY 4.0, zjednodušené.
