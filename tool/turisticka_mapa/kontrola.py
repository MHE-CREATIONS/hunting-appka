"""Ověří přibalenou mapu: přesah kolem honiteb, úplnost dat, odkazy ve stylech a velikost."""

import json
import re

from PIL import Image
from shapely.geometry import box, shape
from shapely.ops import unary_union

from spolecne import KOREN, VYSTUP, meritko, na_wgs, oblasti, rozsah

NEJMENSI_PRESAH_M = 500
NEJVIC_MB = 25


def nacti(nazev):
    return json.loads((VYSTUP / nazev).read_text("utf-8"))


uzemi = {u["oblast"]: u for u in nacti("uzemi.json")}
osm = nacti("osm.geojson")["features"]
vrstevnice = nacti("vrstevnice.geojson")["features"]

for oblast, clenove, _ in oblasti():
    u = uzemi[oblast]
    mapa = box(*u["ramec"])
    for h in clenove:
        r = na_wgs(rozsah(h["kod"]))
        x0, y0, x1, y1 = r.bounds
        na_sirku = 111320 / meritko((y0 + y1) / 2)
        presahy = [(x0 - u["ramec"][0]) * na_sirku, (y0 - u["ramec"][1]) * 111320,
                   (u["ramec"][2] - x1) * na_sirku, (u["ramec"][3] - y1) * 111320]  # fmt: skip
        assert min(presahy) >= NEJMENSI_PRESAH_M, f"{h['nazev']}: přesah jen {min(presahy):.0f} m"
        print(f"{h['nazev']}: přesah nejméně {min(presahy):.0f} m")

    # Data musí sahat až ke všem okrajům, jinak se stáhla jen část.
    for jmeno, prvky in (("OSM", [p for p in osm if p["properties"]["v"] != "uzemi"]), ("vrstevnice", vrstevnice)):
        pokryto = unary_union([box(*shape(p["geometry"]).bounds) for p in prvky]).intersection(mapa)
        assert pokryto.area > 0.98 * mapa.area, f"{jmeno} pokrývá jen {pokryto.area / mapa.area:.0%} území"
    with Image.open(VYSTUP / f"stinovani-{oblast}.png") as o:
        assert max(o.size) <= 4096, "Obrázek stínu je větší, než zvládne každý telefon."

for styl in ("turisticka_denni.json", "turisticka_tmava.json"):
    s = json.loads((KOREN / "assets" / "mapy" / styl).read_text("utf-8"))
    for odkaz in re.findall(r'"\{aktiva\}/([^"{]+\.(?:geojson|png))"', json.dumps(s, ensure_ascii=False)):
        assert (KOREN / "assets" / odkaz).exists(), f"{styl}: chybí {odkaz}"
    for v in s["layers"]:
        for pismo in v.get("layout", {}).get("text-font", []):
            assert (KOREN / "assets/mapy/pisma" / pismo / "0-255.pbf").exists(), f"{styl}: chybí písmo {pismo}"

ikony = set(nacti("ikony.json"))
chybi = {p["properties"]["druh"] for p in osm if p["properties"]["v"] == "bod"} - ikony
assert not chybi, f"Body bez ikony: {chybi}"

velikost = sum(f.stat().st_size for f in VYSTUP.iterdir()) / 1e6
assert velikost < NEJVIC_MB, f"Mapa má {velikost:.0f} MB."
print(f"V pořádku: {len(osm)} prvků, {len(vrstevnice)} vrstevnic, {velikost:.1f} MB")
