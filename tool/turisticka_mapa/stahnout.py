"""Stáhne zdroje mapy: rozsah honiteb (NLI), OpenStreetMap a výškový model ČÚZK.

Co už je stažené, se znovu nestahuje. Pro nová data smažte zdroje/osm_*
(a build/turisticka_mapa/ pro výškopis).
"""

import gzip
import io
import json
import math
import sys
import time
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from itertools import product

import numpy as np
import tifffile
from pyproj import Transformer

from spolecne import PRACOVNI, ZDROJE, honitby, meritko, na_wgs, oblasti

UA = {"User-Agent": "huntxp-mapa/1.0"}
HLEDANI = "https://gp.nli.gov.cz/ws.Map/ServiceMap.svc/SuggestHoni"
OVERPASS = "https://overpass-api.de/api/interpreter"
DMR5G = "https://ags.cuzk.gov.cz/arcgis2/rest/services/dmr5g/ImageServer/exportImage"

# Velikost buňky výškového modelu ve skutečných metrech (DMR 5G má 2 m).
BUNKA_M = 2
DLAZDICE_PX = 800


def stahni(url, data=None, pokusu=6):
    """Veřejné služby bývají přetížené, proto několik pokusů s delší pauzou."""
    for pokus in range(pokusu):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=UA), timeout=180) as r:
                return r.read()
        except OSError as e:
            if pokus == pokusu - 1:
                raise
            print(f"  {e}, zkusím znovu")
            time.sleep(5 * 2**pokus)


def stahni_rozsah(kod):
    """Rozsah honitby z vyhledávání NLI. Přesný tvar (WFS) pro výřez mapy
    nepotřebujeme a ta služba bývá přetížená."""
    soubor = ZDROJE / f"rozsah_{kod}.json"
    if soubor.exists():
        return
    odpoved = json.loads(stahni(f"{HLEDANI}?{urllib.parse.urlencode({'Count': 5, 'Phrase': kod})}"))
    nalezene = [n["userData"] for n in odpoved["Navrh"] if n["userData"]["suggestFirstRow"] == kod]
    if not nalezene:
        raise SystemExit(f"NLI honitbu {kod} nezná.")
    b = nalezene[0]["bbox"]
    prevod = Transformer.from_crs(b["EpsgCode"], 3857, always_xy=True)
    soubor.write_text(json.dumps(prevod.transform_bounds(b["Xmin"], b["Ymin"], b["Xmax"], b["Ymax"])), "utf-8")


def stahni_osm(oblast, uzemi):
    soubor = ZDROJE / f"osm_{oblast}.json.gz"
    if soubor.exists():
        return
    x0, y0, x1, y1 = na_wgs(uzemi).bounds
    ramec = f"{y0},{x0},{y1},{x1}"
    # Velké relace (kraje, povodí) nepotřebujeme, proto jen vyjmenované druhy.
    dotaz = f"""[out:json][timeout:170];
(
  node({ramec})[~"."~"."];
  way({ramec})[~"."~"."];
  relation({ramec})[type=multipolygon];
  relation({ramec})[type=route][route~"^(hiking|foot)$"];
);
out geom;"""
    data = stahni(OVERPASS, urllib.parse.urlencode({"data": dotaz}).encode())
    vysledek = json.loads(data)
    if vysledek.get("remark"):
        raise SystemExit(f"Overpass nedokončil dotaz: {vysledek['remark']}")
    soubor.write_bytes(gzip.compress(data, mtime=0))


def stahni_vysky(oblast, uzemi):
    """Výšky v mřížce Web Mercatoru, po dlaždicích složené do jednoho pole."""
    soubor = PRACOVNI / f"vysky_{oblast}.npz"
    if soubor.exists():
        return
    krok = BUNKA_M * meritko(na_wgs(uzemi).centroid.y)
    # Okraj navíc, aby vyhlazení a sklon nebyly na kraji mapy zkreslené.
    x0, y0, x1, y1 = uzemi.buffer(30 * krok, join_style="mitre").bounds
    sirka, vyska = math.ceil((x1 - x0) / krok), math.ceil((y1 - y0) / krok)
    pole = np.full((vyska, sirka), np.nan, np.float32)

    def stahni_dlazdici(misto):
        r, s = misto
        v, w = min(DLAZDICE_PX, vyska - r), min(DLAZDICE_PX, sirka - s)
        dotaz = {
            "bbox": f"{x0 + s * krok},{y1 - (r + v) * krok},{x0 + (s + w) * krok},{y1 - r * krok}",
            "bboxSR": 3857,
            "imageSR": 3857,
            "size": f"{w},{v}",
            "format": "tiff",
            "pixelType": "F32",
            "compression": "LZ77",
            "interpolation": "RSP_BilinearInterpolation",
            "f": "image",
        }
        data = stahni(f"{DMR5G}?{urllib.parse.urlencode(dotaz)}")
        pole[r : r + v, s : s + w] = tifffile.imread(io.BytesIO(data))

    # Tři dlaždice najednou, ať server ČÚZK zbytečně nezatěžujeme.
    with ThreadPoolExecutor(3) as vlakna:
        list(vlakna.map(stahni_dlazdici, product(range(0, vyska, DLAZDICE_PX), range(0, sirka, DLAZDICE_PX))))
    np.savez_compressed(soubor, vysky=pole, x0=x0, y1=y1, krok=krok)


if __name__ == "__main__":
    PRACOVNI.mkdir(parents=True, exist_ok=True)
    ZDROJE.mkdir(exist_ok=True)
    for h in honitby():
        stahni_rozsah(h["kod"])
    for oblast, clenove, uzemi in oblasti():
        print(", ".join(h["nazev"] for h in clenove))
        stahni_osm(oblast, uzemi)
        if "--jen-osm" not in sys.argv:
            stahni_vysky(oblast, uzemi)
