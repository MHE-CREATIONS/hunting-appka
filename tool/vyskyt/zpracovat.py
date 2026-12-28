"""Z nálezů, lovu v honitbách a statistiky ČSÚ složí assets/vyskyt/vyskyt.json pro aplikaci.

Oblast výskytu: okolí nálezů a honiteb s doloženým druhem (5 km), blízké se spojí. Je to orientační odhad,
ne úřední hranice. Použití: python zpracovat.py   (pip install shapely)
"""

import csv
import json
import urllib.request
from collections import defaultdict
from pathlib import Path

from shapely import from_wkt
from shapely.affinity import scale
from shapely.geometry import Point, mapping, shape
from shapely.ops import unary_union

SLOZKA = Path(__file__).parent
VYSTUP = SLOZKA.parents[1] / "assets" / "vyskyt" / "vyskyt.json"

OD_ROKU = 2010
NEJVYS_NEPRESNOST_M = 5000
SPOJENI_KM = 8  # nálezy do 16 km od sebe se spojí
STAZENI_KM = 3  # o tolik se obvod zase stáhne, okolo nálezu zbude 5 km

# Kilometry na stupeň ve střední zeměpisné šířce ČR (49,8°).
KM_LON, KM_LAT = 71.85, 111.32

DRUHY_CSU = {"jelen": "Jelen evropský", "danek": "Daněk skvrnitý", "muflon": "Muflon",
             "srnec": "Srnec obecný", "prase": "Prase divoké"}  # fmt: skip
KRAJE_CUZK = (
    "https://ags.cuzk.gov.cz/arcgis/rest/services/RUIAN/MapServer/17/query?where=1%3D1&outFields=nazev"
    "&outSR=4326&maxAllowableOffset=0.003&geometryPrecision=4&f=geojson"
)


def stupne(tvar):
    return scale(tvar, 1 / KM_LON, 1 / KM_LAT, origin=(0, 0))


def kilometry(tvar):
    return scale(tvar, KM_LON, KM_LAT, origin=(0, 0))


def polygony(tvar):
    """Seznam polygonů, každý jako seznam prstenců [lon, lat] bez opakovaného posledního bodu."""
    g = mapping(tvar)
    casti = [g["coordinates"]] if g["type"] == "Polygon" else g["coordinates"]
    return [[[[round(x, 3), round(y, 3)] for x, y in r[:-1]] for r in p] for p in casti]


def lov_honitby():
    """Ulovené kusy podle honitby a druhu: {kod: {druh: {"rok": …, "kusy": …}}}."""
    lov = defaultdict(dict)
    with open(SLOZKA / "lov_honitby.csv", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            lov[r["kod"]][r["druh"]] = {"rok": int(r["rok"]), "kusy": int(r["uloveno"])}
    return lov


def normovane_honitby():
    """Druhy, pro které úřad honitbě stanovil normované stavy: {kod: [druh, …]}."""
    normovane = defaultdict(list)
    with open(SLOZKA / "normovane_honitby.csv", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            normovane[r["kod"]].append(r["druh"])
    return normovane


def druhy(lov, normovane):
    with open(SLOZKA / "honitby.csv", encoding="utf-8") as f:
        honitby = {r["kod"]: kilometry(from_wkt(r["tvar_wkt"])) for r in csv.DictReader(f)}
    nalezy = defaultdict(dict)
    with open(SLOZKA / "nalezy_gbif.csv", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            if not r["rok"] or int(r["rok"]) < OD_ROKU or int(r["presnost_m"] or 0) > NEJVYS_NEPRESNOST_M:
                continue
            misto = round(float(r["lon"]), 2), round(float(r["lat"]), 2)
            nalezy[r["druh"]][misto] = max(int(r["rok"]), nalezy[r["druh"]].get(misto, 0))
    for druh, mista in sorted(nalezy.items()):
        okoli = [kilometry(Point(m)).buffer(SPOJENI_KM) for m in mista]
        okoli += [
            tvar.buffer(SPOJENI_KM)
            for kod, tvar in honitby.items()
            if druh in lov.get(kod, {}) or druh in normovane.get(kod, [])
        ]
        oblast = unary_union(okoli).buffer(-STAZENI_KM).simplify(0.25)
        yield druh, {
            "oblast": polygony(stupne(oblast)),
            "nalezy": [[*m, rok] for m, rok in sorted(mista.items())],
        }


def kraje():
    tvary = {}
    for p in json.load(urllib.request.urlopen(KRAJE_CUZK, timeout=60))["features"]:
        nazev = p["properties"]["nazev"].replace(" kraj", "").replace("Kraj ", "")
        # ČSÚ uvádí Prahu dohromady se Středočeským krajem.
        nazev = "Praha a Středočeský" if nazev in ("Hlavní město Praha", "Středočeský") else nazev
        tvary[nazev] = unary_union([shape(p["geometry"]).buffer(0), *filter(None, [tvary.get(nazev)])])
    with open(SLOZKA / "csu_kraje.csv", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            tvar = kilometry(tvary.pop(r["kraj"]))
            yield {
                "nazev": r["kraj"],
                "ha": round(tvar.area * 100),
                "hranice": polygony(stupne(tvar.simplify(0.3))),
                "lov": {DRUHY_CSU[d]: int(r[f"lov_{d}"]) for d in DRUHY_CSU},
            }
    assert not tvary, f"Kraje bez statistiky: {list(tvary)}"


VYSTUP.parent.mkdir(exist_ok=True)
lov, normovane = lov_honitby(), normovane_honitby()
data = {"druhy": dict(druhy(lov, normovane)), "kraje": list(kraje()), "honitby": lov, "normovane": normovane}
VYSTUP.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), "utf-8")
print(f"{VYSTUP.name}: {VYSTUP.stat().st_size / 1000:.0f} kB")
