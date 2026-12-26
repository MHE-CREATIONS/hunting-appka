"""Z dat stažených skriptem stahnout.py vytvoří soubory přibalené v aplikaci:

  osm.geojson         co je v terénu (vlastnost „v“ = vrstva, „druh“ = o co jde)
  vrstevnice.geojson  po 5 m, „hlavni“ po 25 m
  stinovani-*.png     jemný stín terénu, jeden obrázek na oblast
  uzemi.json          kde mapa je (čte ho i aplikace)
"""

import gzip
import json
import re
from collections import defaultdict

import contourpy
import numpy as np
from PIL import Image
from scipy import ndimage
from shapely import make_valid, set_precision
from shapely.geometry import LineString, Point, Polygon, box, mapping
from shapely.ops import linemerge, polygonize, unary_union

from spolecne import PRACOVNI, VYSTUP, ZDROJE, meritko, na_wgs, oblasti

KROK_VRSTEVNIC = 5
HLAVNI_VRSTEVNICE = 25

SILNICE = {
    "motorway": "hlavni", "trunk": "hlavni", "primary": "hlavni", "secondary": "vedlejsi", "tertiary": "okresni",
    "unclassified": "mistni", "residential": "mistni", "living_street": "mistni", "road": "mistni",
    "pedestrian": "mistni", "service": "ucelova", "track": "lesni", "path": "pesina", "footway": "pesina",
    "bridleway": "pesina", "steps": "pesina", "cycleway": "pesina",
}  # fmt: skip
BARVY_TRAS = {"red": "cervena", "blue": "modra", "green": "zelena", "yellow": "zluta"}
PORADI_BAREV = ["cervena", "modra", "zelena", "zluta"]
SIDLA = {"city", "town", "village", "hamlet", "suburb", "isolated_dwelling", "locality", "farm"}


def druh_plochy(t):
    lu, na, le = t.get("landuse"), t.get("natural"), t.get("leisure")
    if na == "water" or lu in ("reservoir", "basin") or t.get("waterway") == "riverbank":
        return "voda"
    if na == "wetland":
        return "mokrad"
    if lu == "forest" or na == "wood":
        return {"needleleaved": "les_jehlicnaty", "broadleaved": "les_listnaty"}.get(t.get("leaf_type"), "les")
    if na in ("scrub", "heath"):
        return "krovi"
    if na in ("bare_rock", "scree", "shingle", "sand") or lu == "quarry":
        return "skala"
    if lu in ("meadow", "grass", "village_green") or na == "grassland":
        return "louka"
    if lu == "farmland":
        return "pole"
    if lu in ("orchard", "vineyard", "plant_nursery", "allotments") or le == "garden":
        return "sad"
    if lu in ("residential", "farmyard", "commercial", "industrial", "retail", "cemetery", "construction"):
        return "zastavba"
    return None


def druh_bodu(t):
    am, na, hi, to = t.get("amenity"), t.get("natural"), t.get("historic"), t.get("tourism")
    if am == "hunting_stand":
        return "posed"
    if am in ("game_feeding", "feeding_place"):
        return "krmelec"
    if na in ("spring", "peak", "cave_entrance"):
        return {"spring": "pramen", "peak": "vrchol", "cave_entrance": "jeskyne"}[na]
    if am == "drinking_water" or t.get("man_made") == "water_well":
        return "pramen"
    if to == "viewpoint":
        return "vyhlidka"
    if t.get("information") == "guidepost":
        return "rozcestnik"
    if am == "shelter":
        return "pristresek"
    if am == "place_of_worship":
        return "kostel"
    if hi in ("wayside_cross", "wayside_shrine"):
        return "krizek"
    if hi in ("castle", "ruins", "archaeological_site"):
        return "zricenina"
    if am == "parking" and t.get("access") not in ("private", "no"):
        return "parkoviste"
    if t.get("barrier") in ("gate", "lift_gate"):
        return "zavora"
    return None


def cara(prvek):
    body = [(b["lon"], b["lat"]) for b in prvek.get("geometry") or [] if b]
    return LineString(body) if len(body) > 1 else None


def plocha_relace(prvek):
    """Multipolygon z OSM: vnější obrysy minus díry."""
    casti = {"outer": [], "inner": []}
    for clen in prvek["members"]:
        c = cara(clen) if clen["type"] == "way" else None
        if c is not None:
            casti["inner" if clen.get("role") == "inner" else "outer"].append(c)
    vnejsi, diry = (unary_union(list(polygonize(unary_union(c)))) if c else Polygon() for c in casti.values())
    return vnejsi.difference(diry)


def barva_trasy(t):
    """Barva turistické značky KČT (první část osmc:symbol, jinak colour)."""
    return BARVY_TRAS.get((t.get("osmc:symbol") or t.get("colour") or "").split(":")[0].lower())


class Sberac:
    """Skládá prvky a u čar spojuje navazující úseky se stejnými vlastnostmi."""

    def __init__(self, ramec):
        self.ramec = ramec
        self.prvky = []
        self.cary = defaultdict(list)

    def pridej(self, geometrie, **vlastnosti):
        g = geometrie if geometrie.is_valid else make_valid(geometrie)
        g = g.intersection(self.ramec)
        vlastnosti = {k: v for k, v in vlastnosti.items() if v is not None}
        if g.is_empty:
            return
        if geometrie.geom_type == "LineString":
            self.cary[json.dumps(vlastnosti, sort_keys=True, ensure_ascii=False)].append(g)
        else:
            self._uloz(g, vlastnosti, geometrie.geom_type)

    def _uloz(self, g, vlastnosti, puvodni):
        druh = {"Polygon": 2, "MultiPolygon": 2, "Point": 0}.get(puvodni, 1)
        for cast in getattr(g, "geoms", [g]):
            cast = set_precision(cast, 1e-6)
            if cast.is_empty or {"Polygon": 2, "MultiPolygon": 2, "Point": 0}.get(cast.geom_type, 1) != druh:
                continue
            self.prvky.append({"type": "Feature", "properties": vlastnosti, "geometry": mapping(cast)})

    def hotovo(self):
        for klic, casti in self.cary.items():
            rovne = [c for g in casti for c in getattr(g, "geoms", [g]) if c.geom_type == "LineString"]
            self._uloz(linemerge(rovne) if len(rovne) > 1 else unary_union(rovne), json.loads(klic), "LineString")
        return self.prvky


def zpracuj_osm(oblast, uzemi):
    data = json.loads(gzip.decompress((ZDROJE / f"osm_{oblast}.json.gz").read_bytes()))["elements"]
    s = Sberac(na_wgs(uzemi))

    # Které barvy značek vedou po které cestě.
    trasy, tvary = defaultdict(set), {}
    for p in data:
        t = p.get("tags", {})
        if p["type"] == "relation" and t.get("type") == "route" and (barva := barva_trasy(t)):
            for clen in p["members"]:
                if clen["type"] == "way" and (c := cara(clen)) is not None:
                    trasy[clen["ref"]].add(barva)
                    tvary[clen["ref"]] = c
    for cislo, barvy in trasy.items():
        barvy = sorted(barvy, key=PORADI_BAREV.index)
        for i, barva in enumerate(barvy):
            s.pridej(tvary[cislo], v="trasa", druh=barva, posun=2 * i - len(barvy) + 1)

    for p in data:
        t = p.get("tags", {})
        nazev = t.get("name")
        if p["type"] == "node":
            bod = Point(p["lon"], p["lat"])
            if t.get("place") in SIDLA:
                s.pridej(bod, v="sidlo", druh=t["place"], nazev=nazev)
            elif druh := druh_bodu(t):
                vyska = re.match(r"\d+", t.get("ele", ""))
                s.pridej(bod, v="bod", druh=druh, nazev=nazev, vyska=vyska and int(vyska[0]))
            continue
        if p["type"] == "relation":
            if t.get("type") != "multipolygon":
                continue
            g, uzavrena = plocha_relace(p), True
        else:
            g = cara(p)
            if g is None:
                continue
            uzavrena = g.is_ring
        if g.is_empty:
            continue

        # Čáry
        if g.geom_type == "LineString":
            if (druh := SILNICE.get(t.get("highway"))) and t.get("area") != "yes":
                stupen = re.match(r"grade([1-5])$", t.get("tracktype", ""))
                s.pridej(g, v="cesta", druh=druh, nazev=nazev, cislo=t.get("ref") if druh != "lesni" else None,
                         stupen=(int(stupen[1]) if stupen else 3) if druh == "lesni" else None)  # fmt: skip
                continue
            if (w := t.get("waterway")) in ("river", "stream", "ditch", "drain", "canal") and t.get("tunnel") is None:
                druh = {"river": "reka", "canal": "reka", "stream": "potok"}.get(w, "prikop")
                s.pridej(g, v="tok", druh=druh, nazev=nazev, obcasny=t.get("intermittent") == "yes" or None)
                continue
            if t.get("railway") in ("rail", "light_rail", "narrow_gauge"):
                s.pridej(g, v="linie", druh="zeleznice")
                continue
            if t.get("power") == "line":
                s.pridej(g, v="linie", druh="vedeni")
                continue
            if t.get("natural") in ("cliff", "tree_row"):
                s.pridej(g, v="linie", druh={"cliff": "sraz", "tree_row": "stromoradi"}[t["natural"]])
                continue
            if t.get("barrier") in ("fence", "wall") and not (uzavrena and t.get("building")):
                s.pridej(g, v="linie", druh="plot")
        if not uzavrena:
            continue

        # Plochy
        plocha = Polygon(g) if g.geom_type == "LineString" else g
        if t.get("building", "no") != "no":
            s.pridej(plocha, v="budova")
        elif druh := druh_plochy(t):
            s.pridej(plocha, v="plocha", druh=druh)
            if nazev and druh.startswith(("les", "voda", "mokrad", "skala")):
                viditelna = make_valid(plocha).intersection(s.ramec)
                if not viditelna.is_empty:
                    s.pridej(viditelna.representative_point(), v="nazev", druh=druh.split("_")[0], nazev=nazev)
        if druh := druh_bodu(t):
            s.pridej(make_valid(plocha).representative_point(), v="bod", druh=druh, nazev=nazev)
    return s.hotovo()


def zpracuj_vysky(oblast, uzemi):
    d = np.load(PRACOVNI / f"vysky_{oblast}.npz")
    vysky, x0, y1, krok = d["vysky"].astype(np.float32), float(d["x0"]), float(d["y1"]), float(d["krok"])
    if not np.isfinite(vysky).all() or vysky.min() < 50 or vysky.max() > 1650:
        raise SystemExit(f"{oblast}: výškový model má díry nebo nesmyslné hodnoty.")
    ramec = uzemi
    lat = na_wgs(ramec).centroid.y

    # Vyhlazení asi 6 m: vrstevnice jsou čitelné a drobné nerovnosti zmizí.
    hladke = ndimage.gaussian_filter(vysky, 3)
    osa_x = x0 + (np.arange(vysky.shape[1]) + 0.5) * krok
    osa_y = y1 - (np.arange(vysky.shape[0]) + 0.5) * krok
    generator = contourpy.contour_generator(osa_x, osa_y, hladke)
    prvky = []
    od = int(np.ceil(hladke.min() / KROK_VRSTEVNIC)) * KROK_VRSTEVNIC
    for vyska in range(od, int(hladke.max()) + 1, KROK_VRSTEVNIC):
        for body in generator.lines(vyska):
            c = LineString(body).simplify(1.0 * meritko(lat)).intersection(ramec)
            for cast in getattr(c, "geoms", [c]):
                if cast.geom_type != "LineString" or cast.length < 50 * meritko(lat):
                    continue
                vlastnosti = {"vyska": vyska} | ({"hlavni": True} if vyska % HLAVNI_VRSTEVNICE == 0 else {})
                prvky.append(
                    {"type": "Feature", "properties": vlastnosti, "geometry": mapping(set_precision(na_wgs(cast), 1e-6))}
                )

    # Stínování: světlo ze severozápadu. Průhledný obrázek, tmavý jen na odvrácených svazích.
    skutecny_krok = krok / meritko(lat)
    dy, dx = np.gradient(ndimage.gaussian_filter(vysky, 2), skutecny_krok)
    svetlo = np.array([-1.0, 1.0, 1.4]) / np.linalg.norm([-1.0, 1.0, 1.4])
    delka = np.sqrt(1 + dx**2 + dy**2)
    osvit = (-dx * svetlo[0] + dy * svetlo[1] + svetlo[2]) / delka
    rovina = svetlo[2]
    stin = np.clip((rovina - osvit) / rovina, 0, 1) * 150
    jas = np.clip((osvit - rovina) / (1 - rovina), 0, 1) * 90
    odstin = np.where(jas > stin, 255, 40).astype(np.uint8)
    # Průhlednost po osmi stupních: rozdíl není vidět a soubor je o polovinu menší.
    pruhlednost = np.maximum(stin, jas).astype(np.uint8) // 8 * 8
    odstin[pruhlednost == 0] = 255
    obrazek = Image.fromarray(np.dstack([odstin, pruhlednost]), "LA")
    bx0, by0, bx1, by1 = ramec.bounds
    vyrez = (round((bx0 - x0) / krok), round((y1 - by1) / krok), round((bx1 - x0) / krok), round((y1 - by0) / krok))
    obrazek = obrazek.crop(vyrez)
    obrazek = obrazek.resize((obrazek.width // 2, obrazek.height // 2), Image.Resampling.NEAREST)
    obrazek.save(VYSTUP / f"stinovani-{oblast}.png", optimize=True)
    # Přesný rámec obrázku po zaokrouhlení na buňky modelu.
    return prvky, box(x0 + vyrez[0] * krok, y1 - vyrez[3] * krok, x0 + vyrez[2] * krok, y1 - vyrez[1] * krok)


def uloz(nazev, prvky):
    text = json.dumps({"type": "FeatureCollection", "features": prvky}, ensure_ascii=False, separators=(",", ":"))
    (VYSTUP / nazev).write_text(text, "utf-8")
    print(f"{nazev}: {len(prvky)} prvků, {len(text) / 1e6:.1f} MB")


if __name__ == "__main__":
    VYSTUP.mkdir(parents=True, exist_ok=True)
    osm, vrstevnice, seznam = [], [], []
    for oblast, clenove, uzemi in oblasti():
        osm += zpracuj_osm(oblast, uzemi)
        cary, ramec_stinu = zpracuj_vysky(oblast, uzemi)
        vrstevnice += cary
        ctverec = na_wgs(uzemi)
        osm.append({"type": "Feature", "properties": {"v": "uzemi"}, "geometry": mapping(set_precision(ctverec, 1e-6))})
        zapad, jih, vychod, sever = (round(x, 6) for x in ctverec.bounds)
        z, j, v, s = (round(x, 7) for x in na_wgs(ramec_stinu).bounds)
        seznam.append(
            {
                "oblast": oblast,
                "honitby": clenove,
                "ramec": [zapad, jih, vychod, sever],
                "stinovani": [[z, s], [v, s], [v, j], [z, j]],
            }
        )
    uloz("osm.geojson", osm)
    uloz("vrstevnice.geojson", vrstevnice)
    (VYSTUP / "uzemi.json").write_text(json.dumps(seznam, ensure_ascii=False, indent=2) + "\n", "utf-8")
