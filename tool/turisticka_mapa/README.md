# Turistická mapa honiteb

Vlastní podklad *Turistická*. Mapa v okolí uložených honiteb je přibalená v aplikaci, takže funguje
bez signálu hned po instalaci. Všude jinde se stejným vzhledem kreslí dlaždice OpenFreeMap.

| Co | Odkud | Licence |
| --- | --- | --- |
| lesy, cesty, pěšiny, značené trasy, voda, posedy, názvy | OpenStreetMap (Overpass API) | ODbL |
| vrstevnice po 5 m a stínování | výškový model ČÚZK DMR 5G | CC BY 4.0 |
| rozsah honitby (jen k určení území) | NLI | neuvedená, do aplikace se odsud nepřibaluje |

## Přidat honitbu nebo obnovit data

1. Na pracovní větvi upravte `honitby.json` (kód NLI a název) a odešlete ji na GitHub. Workflow
   *Data turistické mapy* stáhne OpenStreetMap a uloží ji do `zdroje/`. (Stačí i `stahnout.py` na
   počítači, ale Overpass některé sítě odmítá.) Pro čerstvá data stejných honiteb nejdřív smažte `zdroje/osm_*`.
2. `git pull` a spusťte:

```
pip install -r tool/turisticka_mapa/requirements.txt
python3 tool/turisticka_mapa/stahnout.py      # doplní výškopis ČÚZK do build/turisticka_mapa/ (asi minuta)
python3 tool/turisticka_mapa/zpracovat.py     # vytvoří assets/mapy/turisticka/
python3 tool/turisticka_mapa/styl.py          # vytvoří styly a ikony
python3 tool/turisticka_mapa/kontrola.py      # ověří přesah, úplnost a velikost
```

Území každé honitby je obdélník s přesahem 750 m za hranici (`PRESAH_M` v `spolecne.py`). Honitby, jejichž
území se překrývají, tvoří jednu oblast.

Písma v `assets/mapy/pisma/` jsou Noto Sans z `assets/fonts/` převedená do formátu MapLibre:
`npm install fontnik && node tool/turisticka_mapa/pisma.js`.

Vzhled (barvy, tloušťky, od jakého přiblížení se co ukáže) je celý ve `styl.py`. Soubory
`assets/mapy/turisticka_*.json` se generují, ručně je neupravujte.
