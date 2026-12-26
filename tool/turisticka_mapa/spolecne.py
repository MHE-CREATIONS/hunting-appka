"""Cesty, území honiteb a převod souřadnic společné pro všechny kroky."""

import json
import math
from pathlib import Path

from shapely import transform
from shapely.geometry import box

KOREN = Path(__file__).resolve().parents[2]
PRACOVNI = KOREN / "build" / "turisticka_mapa"  # výškový model, velký, do repozitáře nepatří
ZDROJE = Path(__file__).parent / "zdroje"
VYSTUP = KOREN / "assets" / "mapy" / "turisticka"

# O kolik metrů mapa přesahuje hranici honitby. Zadání je aspoň 500 m.
PRESAH_M = 750

_R = 6378137.0


def honitby():
    return json.loads((Path(__file__).parent / "honitby.json").read_text("utf-8"))


def do_mercatoru(lon, lat):
    return _R * math.radians(lon), _R * math.log(math.tan(math.pi / 4 + math.radians(lat) / 2))


def z_mercatoru(x, y):
    return math.degrees(x / _R), math.degrees(2 * math.atan(math.exp(y / _R)) - math.pi / 2)


def na_wgs(geometrie):
    """Geometrie z Web Mercatoru (EPSG:3857) do stupňů."""
    return transform(geometrie, lambda b: [z_mercatoru(x, y) for x, y in b])


def meritko(lat):
    """Kolik jednotek Web Mercatoru má v dané šířce jeden skutečný metr."""
    return 1 / math.cos(math.radians(lat))


def rozsah(kod):
    """Obdélník v EPSG:3857, do kterého se vejde celá honitba (podle NLI)."""
    x0, y0, x1, y1 = json.loads((ZDROJE / f"rozsah_{kod}.json").read_text("utf-8"))
    return box(x0, y0, x1, y1)


def oblasti(presah_m=PRESAH_M):
    """Území k přibalení: [(název souboru, [honitby], obdélník v EPSG:3857)].

    Honitby, jejichž území se překrývají, tvoří jednu oblast. Jinak by se
    vrstevnice, stín i popisky v překryvu kreslily dvakrát.
    """
    skupiny = []
    for h in honitby():
        r = rozsah(h["kod"])
        p = presah_m * meritko(na_wgs(r).centroid.y)
        x0, y0, x1, y1 = r.bounds
        clenove, ramec = [h], box(x0 - p, y0 - p, x1 + p, y1 + p)
        while prekryv := [s for s in skupiny if s[1].intersects(ramec)]:
            for s in prekryv:
                skupiny.remove(s)
                clenove = s[0] + clenove
                ramec = box(*ramec.union(s[1]).bounds)
        skupiny.append((clenove, ramec))
    return [("-".join(h["kod"] for h in clenove), clenove, ramec) for clenove, ramec in skupiny]
