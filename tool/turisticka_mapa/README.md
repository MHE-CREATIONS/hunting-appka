# Turistická mapa honiteb

Vlastní podklad *Turistická*. Mapa v okolí uložených honiteb je přibalená v aplikaci, takže funguje
bez signálu hned po instalaci. Všude jinde se stejným vzhledem kreslí dlaždice OpenFreeMap.

| Co | Odkud | Licence |
| --- | --- | --- |
| lesy, cesty, pěšiny, značené trasy, voda, posedy, názvy | OpenStreetMap (Overpass API) | ODbL |
| vrstevnice po 5 m a stínování | výškový model ČÚZK DMR 5G | CC BY 4.0 |
| hranice honitby (jen k určení území) | NLI | neuvedená, do aplikace se odsud nepřibaluje |

## Přidat honitbu nebo obnovit data

1. Honitby jsou v `honitby.json` (kód NLI a název).
2. Spusťte:

```
pip install -r tool/turisticka_mapa/requirements.txt
python3 tool/turisticka_mapa/stahnout.py      # stáhne zdroje do build/turisticka_mapa/
python3 tool/turisticka_mapa/zpracovat.py     # vytvoří assets/mapy/turisticka/
python3 tool/turisticka_mapa/styl.py          # vytvoří styly a ikony
python3 tool/turisticka_mapa/kontrola.py      # ověří pokrytí, úplnost a velikost
```

Území každé honitby je obdélník s přesahem 750 m za hranici (`PRESAH_M` v `spolecne.py`).

Písma v `assets/mapy/pisma/` jsou Noto Sans z `assets/fonts/` převedená do formátu MapLibre:
`npm install fontnik && node tool/turisticka_mapa/pisma.js`.

Vzhled (barvy, tloušťky, od jakého přiblížení se co ukáže) je celý ve `styl.py`. Soubory
`assets/mapy/turisticka_*.json` se generují, ručně je neupravujte.
