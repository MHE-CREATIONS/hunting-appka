"""Vzhled turistické mapy: vytvoří denní a tmavý styl MapLibre a ikony.

Každá věc (les, cesta, potok…) se kreslí dvakrát se stejným vzhledem:
  1. z dlaždic OpenFreeMap (celý svět, potřebují internet),
  2. z přibalených dat honiteb (vždy, podrobněji). Pod nimi je plocha „území“,
     která dlaždice v okolí honitby zakryje, aby se obě mapy nepletly.
"""

import json
import math

from PIL import Image, ImageDraw

from spolecne import KOREN, VYSTUP

# Aplikace místo {aktiva} doplní adresu složky assets v telefonu (liší se Android a iPhone).
AKTIVA = "{aktiva}/mapy"
PISMO, TUCNE = ["NotoSans-Regular"], ["NotoSans-Bold"]

# Od jakého přiblížení se ukáže přibalená mapa. Menší měřítko kreslí dlaždice.
OD_ZOOMU = 9

DENNI = {
    "pozadi": "#f7f3e4", "les": "#c9dfae", "les_listnaty": "#cfe3b0", "les_jehlicnaty": "#bdd6a6",
    "krovi": "#dbe6b8", "louka": "#e9f0cb", "pole": "#faf4dd", "sad": "#dfeabb", "mokrad": "#cfe5dc",
    "voda": "#a5d0ea", "tok": "#4f9fcd", "zastavba": "#eadfce", "skala": "#d9d2c4", "budova": "#a48d79",
    "obrys_budovy": "#7f6a58", "vrstevnice": "#b5763a", "vrstevnice_popis": "#96591f",
    "okraj": "#8a6f55", "hlavni": "#f2a65a", "vedlejsi": "#f7c86f", "okresni": "#fbe38f", "mistni": "#ffffff",
    "ucelova": "#ffffff", "lesni": "#7a5230", "lesni_vypln": "#fffaf0", "pesina": "#5c3d22",
    "zeleznice": "#4d4d4d", "vedeni": "#8f8f8f", "sraz": "#6f6458", "plot": "#a89c8c", "stromoradi": "#8fb573",
    "text": "#33291f", "text_les": "#3f6428", "text_voda": "#1d6a99", "zar": "#fffdf5",
    "cervena": "#d7261e", "modra": "#1660c4", "zelena": "#158a3a", "zluta": "#f2c200", "podklad_trasy": "#ffffff",
    "stin": 0.55, "ikony": 1,
}  # fmt: skip

TMAVA = {
    "pozadi": "#20261f", "les": "#1c3324", "les_listnaty": "#20382a", "les_jehlicnaty": "#182d20",
    "krovi": "#26382a", "louka": "#2b3828", "pole": "#2c2f24", "sad": "#293a28", "mokrad": "#213834",
    "voda": "#1c4258", "tok": "#4a90b5", "zastavba": "#35322b", "skala": "#3a3831", "budova": "#6d6254",
    "obrys_budovy": "#8a7d6c", "vrstevnice": "#8f6b45", "vrstevnice_popis": "#c79a68",
    "okraj": "#14180f", "hlavni": "#b57a3e", "vedlejsi": "#a88746", "okresni": "#94834d", "mistni": "#7c786b",
    "ucelova": "#69665b", "lesni": "#b59468", "lesni_vypln": "#4a4030", "pesina": "#c9ab80",
    "zeleznice": "#8f8f8f", "vedeni": "#6c6c6c", "sraz": "#958a7a", "plot": "#6b6457", "stromoradi": "#47663f",
    "text": "#efe8da", "text_les": "#a9c994", "text_voda": "#8cc3e2", "zar": "#171d16",
    "cervena": "#ea5a50", "modra": "#5b9bf0", "zelena": "#45b968", "zluta": "#e8c53a", "podklad_trasy": "#171d16",
    "stin": 0.4, "ikony": 0.9,
}  # fmt: skip


def zoom(*dvojice, zaklad=1.4):
    """Hodnota rostoucí s přiblížením: zoom((10, 1), (16, 5))."""
    return ["interpolate", ["exponential", zaklad], ["zoom"], *[x for d in dvojice for x in d]]


def je(vlastnost, *hodnoty):
    return ["in", ["get", vlastnost], ["literal", list(hodnoty)]]


SIRKY = {
    "hlavni": [(6, 0.8), (10, 2), (14, 6), (18, 22)],
    "vedlejsi": [(8, 0.6), (11, 1.8), (14, 5), (18, 19)],
    "okresni": [(9, 0.5), (12, 1.8), (14, 4.2), (18, 16)],
    "mistni": [(11, 0.4), (13, 1.4), (15, 4), (18, 13)],
    "ucelova": [(13, 0.6), (15, 2.2), (18, 8)],
}


class Styl:
    def __init__(self, barvy):
        self.b = barvy
        self.vrstvy = []

    def vrstva(self, id_, typ, zdroj, filtr=None, od=None, paint=None, layout=None, source_layer=None):
        v = {"id": id_, "type": typ, "source": zdroj}
        if source_layer:
            v["source-layer"] = source_layer
        if od is not None:
            v["minzoom"] = od
        if filtr:
            v["filter"] = filtr
        if layout:
            v["layout"] = layout
        v["paint"] = paint or {}
        self.vrstvy.append(v)

    def silnice(self, predpona, zdroj, filtry, od, source_layer=None):
        """Silnice: nejdřív všechny okraje, pak výplně, aby křižovatky držely pohromadě."""
        kulate = {"line-cap": "round", "line-join": "round"}
        for okraj in (True, False):
            for druh in reversed(SIRKY):
                sirka = [(z, s + (1.6 if z >= 12 else 0.8)) if okraj else (z, s) for z, s in SIRKY[druh]]
                self.vrstva(
                    f"{predpona}-{druh}{'-okraj' if okraj else ''}", "line", zdroj, filtry[druh],
                    max(od, SIRKY[druh][0][0]), layout=kulate, source_layer=source_layer,
                    paint={"line-color": self.b["okraj" if okraj else druh], "line-width": zoom(*sirka)},
                )  # fmt: skip

    def lesni_cesty(self, predpona, zdroj, zpevnene, lesni, pesiny, od, source_layer=None):
        b = self.b
        spolecne = {"source_layer": source_layer}
        self.vrstva(f"{predpona}-pesina", "line", zdroj, pesiny, max(od, 12.5), **spolecne,
                    paint={"line-color": b["pesina"], "line-width": zoom((12, 0.7), (15, 1.4), (18, 2.6)),
                           "line-dasharray": [2.5, 1.8]})  # fmt: skip
        self.vrstva(f"{predpona}-lesni", "line", zdroj, lesni, max(od, 11.5), **spolecne,
                    paint={"line-color": b["lesni"], "line-width": zoom((11.5, 0.6), (14, 1.5), (18, 3.6)),
                           "line-dasharray": [6, 1.6]})  # fmt: skip
        if zpevnene:
            self.vrstva(f"{predpona}-zpevnena-okraj", "line", zdroj, zpevnene, max(od, 11.5), **spolecne,
                        layout={"line-join": "round"},
                        paint={"line-color": b["lesni"], "line-width": zoom((11.5, 0.9), (14, 3), (18, 8))})  # fmt: skip
            self.vrstva(f"{predpona}-zpevnena", "line", zdroj, zpevnene, 13, **spolecne,
                        layout={"line-join": "round"},
                        paint={"line-color": b["lesni_vypln"], "line-width": zoom((13, 0.8), (14, 1.5), (18, 5.4))})  # fmt: skip

    def popisek(self, id_, zdroj, filtr, od, text, velikost, barva="text", tucne=False, podel=False,
                ikona=None, source_layer=None, **layout):  # fmt: skip
        vzhled = {
            "text-field": text,
            "text-font": TUCNE if tucne else PISMO,
            "text-size": velikost,
            "text-max-width": 8,
        }
        if podel:
            vzhled |= {"symbol-placement": "line", "symbol-spacing": 350}
        paint = {"text-color": self.b[barva], "text-halo-color": self.b["zar"], "text-halo-width": 1.4}
        if ikona:
            vzhled |= {"icon-image": ikona, "text-optional": True, "text-anchor": "top", "text-offset": [0, 0.8]}
            paint["icon-opacity"] = self.b["ikony"]
        self.vrstva(id_, "symbol", zdroj, filtr, od, paint, vzhled | layout, source_layer)

    # --- celý svět z dlaždic OpenFreeMap (schéma OpenMapTiles) ---------------

    def svet(self):
        b, z = self.b, "svet"
        nazev = ["coalesce", ["get", "name:cs"], ["get", "name:latin"], ["get", "name"]]
        self.vrstva("svet-krajina", "fill", z, source_layer="landcover", paint={
            "fill-color": ["match", ["get", "class"], "wood", b["les"], "grass", b["louka"], "farmland", b["pole"],
                           "wetland", b["mokrad"], "rock", b["skala"], "sand", b["skala"], b["pozadi"]],
            "fill-antialias": False})  # fmt: skip
        self.vrstva("svet-zastavba", "fill", z, je("class", "residential", "industrial", "commercial", "retail"),
                    source_layer="landuse", paint={"fill-color": b["zastavba"]})  # fmt: skip
        self.vrstva("svet-toky", "line", z, od=9, source_layer="waterway", paint={
            "line-color": b["tok"], "line-width": zoom((9, 0.5), (14, 1.4), (18, 4))})  # fmt: skip
        self.vrstva("svet-voda", "fill", z, source_layer="water", paint={"fill-color": b["voda"]})
        self.vrstva("svet-budovy", "fill", z, od=13, source_layer="building", paint={"fill-color": b["budova"]})
        self.lesni_cesty("svet", z, None, je("class", "track"), je("class", "path"), 0, "transportation")
        tridy = {"hlavni": ("motorway", "trunk", "primary"), "vedlejsi": ("secondary",), "okresni": ("tertiary",),
                 "mistni": ("minor",), "ucelova": ("service",)}  # fmt: skip
        self.silnice("svet", z, {k: je("class", *t) for k, t in tridy.items()}, 0, "transportation")
        self.vrstva("svet-zeleznice", "line", z, je("class", "rail"), 10, source_layer="transportation",
                    paint={"line-color": b["zeleznice"], "line-width": zoom((10, 0.7), (16, 2))})  # fmt: skip
        self.vrstva("svet-staty", "line", z, ["<=", ["get", "admin_level"], 2], source_layer="boundary",
                    paint={"line-color": b["sraz"], "line-width": 1.5, "line-dasharray": [4, 2]})  # fmt: skip
        self.popisek("svet-vrcholy", z, ["has", "name"], 12, [
            "concat", nazev, "\n", ["to-string", ["get", "ele"]]], 11, source_layer="mountain_peak", ikona="vrchol")  # fmt: skip
        self.popisek("svet-nazvy-silnic", z, je("class", "primary", "secondary", "tertiary", "minor"), 14, nazev, 11,
                     podel=True, source_layer="transportation_name")  # fmt: skip
        self.popisek("svet-obce", z, je("class", "village", "hamlet", "suburb"), 11, nazev,
                     zoom((11, 11), (16, 16)), source_layer="place")  # fmt: skip
        self.popisek("svet-mesta", z, je("class", "city", "town"), 5, nazev, zoom((5, 11), (13, 20)), tucne=True,
                     source_layer="place")  # fmt: skip

    # --- přibalené honitby ----------------------------------------------------

    def honitby(self, uzemi):
        b, z, od = self.b, "honitby", OD_ZOOMU
        v = lambda jmeno, *dalsi: ["all", ["==", ["get", "v"], jmeno], *dalsi]  # noqa: E731
        self.vrstva("h-uzemi", "fill", z, v("uzemi"), od, {"fill-color": b["pozadi"]})
        plochy = ["pole", "louka", "zastavba", "sad", "krovi", "les", "les_listnaty", "les_jehlicnaty", "skala", "mokrad"]
        for druh in plochy:
            self.vrstva(f"h-{druh}", "fill", z, v("plocha", je("druh", druh)), od, {"fill-color": b[druh]})
        self.vrstva("h-mokrad-vzor", "fill", z, v("plocha", je("druh", "mokrad")), 13, {"fill-pattern": "mokrad"})
        for u in uzemi:
            self.vrstva(f"stinovani-{u['oblast']}", "raster", f"stinovani-{u['oblast']}", od=od,
                        paint={"raster-opacity": b["stin"], "raster-fade-duration": 0})  # fmt: skip
        self.vrstva("h-vrstevnice", "line", "vrstevnice", ["!", ["has", "hlavni"]], 13.3, {
            "line-color": b["vrstevnice"], "line-width": zoom((13, 0.4), (18, 1.1)), "line-opacity": 0.6})  # fmt: skip
        self.vrstva("h-vrstevnice-hlavni", "line", "vrstevnice", ["has", "hlavni"], 11.5, {
            "line-color": b["vrstevnice"], "line-width": zoom((11, 0.5), (18, 2)), "line-opacity": 0.8})  # fmt: skip
        self.vrstva("h-voda", "fill", z, v("plocha", je("druh", "voda")), od, {
            "fill-color": b["voda"], "fill-outline-color": b["tok"]})  # fmt: skip
        sirka_toku = lambda n: zoom((11, 0.6 * n), (14, 1.3 * n), (18, 4 * n))  # noqa: E731
        self.vrstva("h-prikop", "line", z, v("tok", ["any", je("druh", "prikop"), ["has", "obcasny"]]), 13, {
            "line-color": b["tok"], "line-width": sirka_toku(0.7), "line-dasharray": [4, 2]})  # fmt: skip
        self.vrstva("h-potok", "line", z, v("tok", je("druh", "potok"), ["!", ["has", "obcasny"]]), 10, {
            "line-color": b["tok"], "line-width": sirka_toku(1)})  # fmt: skip
        self.vrstva("h-reka", "line", z, v("tok", je("druh", "reka")), od, {
            "line-color": b["tok"], "line-width": sirka_toku(2)})  # fmt: skip
        for druh, od_z, sirka, carky in [
            ("stromoradi", 14, 2.5, [0.1, 2]), ("plot", 15, 0.9, [5, 1.5]), ("sraz", 13.5, 1.8, [0.6, 0.6]),
            ("vedeni", 13, 0.8, None),
        ]:  # fmt: skip
            kresba = {"line-color": b[druh], "line-width": sirka} | ({"line-dasharray": carky} if carky else {})
            self.vrstva(f"h-{druh}", "line", z, v("linie", je("druh", druh)), od_z, kresba,
                        {"line-cap": "round"} if druh == "stromoradi" else None)  # fmt: skip
        self.vrstva("h-budovy", "fill", z, v("budova"), 13, {
            "fill-color": b["budova"], "fill-outline-color": b["obrys_budovy"]})  # fmt: skip
        lesni = je("druh", "lesni")
        self.lesni_cesty("h", z, v("cesta", lesni, ["<=", ["get", "stupen"], 2]),
                         v("cesta", lesni, [">", ["get", "stupen"], 2]), v("cesta", je("druh", "pesina")), 11)  # fmt: skip
        self.silnice("h", z, {k: v("cesta", je("druh", k)) for k in SIRKY}, od)
        self.vrstva("h-zeleznice", "line", z, v("linie", je("druh", "zeleznice")), od, {
            "line-color": b["zeleznice"], "line-width": zoom((10, 0.8), (16, 2.4))})  # fmt: skip

        # Značené trasy: barevný pruh vedle sebe, když po cestě vede víc značek.
        odstup = zoom((11, ["*", ["get", "posun"], 0.8]), (15, ["*", ["get", "posun"], 1.6]),
                      (18, ["*", ["get", "posun"], 2.4]))  # fmt: skip
        spoj = {"line-join": "round"}
        self.vrstva("h-trasy-podklad", "line", z, v("trasa"), 11, {
            "line-color": b["podklad_trasy"], "line-width": zoom((11, 2.4), (15, 5), (18, 7)), "line-offset": odstup,
            "line-opacity": 0.75}, spoj)  # fmt: skip
        self.vrstva("h-trasy", "line", z, v("trasa"), 11, {
            "line-color": ["match", ["get", "druh"], *[x for k in ("cervena", "modra", "zelena") for x in (k, b[k])], b["zluta"]],
            "line-width": zoom((11, 1.5), (15, 3), (18, 4.6)), "line-offset": odstup}, spoj)  # fmt: skip

        nazev = ["get", "nazev"]
        self.popisek("h-vrstevnice-popis", "vrstevnice", ["has", "hlavni"], 14, ["to-string", ["get", "vyska"]], 10,
                     "vrstevnice_popis", podel=True)  # fmt: skip
        self.popisek("h-nazvy-toku", z, v("tok", ["has", "nazev"]), 13, nazev, 11.5, "text_voda", podel=True)
        self.popisek("h-nazvy-silnic", z, v("cesta", ["has", "nazev"]), 15, nazev, 11, podel=True)
        self.popisek("h-cisla-silnic", z, v("cesta", ["has", "cislo"]), 12, ["get", "cislo"], 10, tucne=True, podel=True)
        for druh, barva in (("voda", "text_voda"), ("les", "text_les"), ("mokrad", "text_voda"), ("skala", "text")):
            self.popisek(f"h-nazvy-{druh}", z, v("nazev", je("druh", druh)), 13.5, nazev, 12, barva)
        drobne = ["zavora", "krizek", "parkoviste", "pristresek", "rozcestnik"]
        dulezite = ["posed", "krmelec", "pramen", "vyhlidka", "jeskyne", "kostel", "zricenina"]
        for skupina, druhy, od_z in [("drobne", drobne, 14.5), ("dulezite", dulezite, 13.3)]:
            self.popisek(f"h-body-{skupina}", z, v("bod", je("druh", *druhy)), od_z,
                         ["step", ["zoom"], "", 15, ["coalesce", nazev, ""]], 11, ikona=["get", "druh"])  # fmt: skip
        self.popisek("h-vrcholy", z, v("bod", je("druh", "vrchol")), 12, [
            "concat", ["coalesce", nazev, ""], ["case", ["all", ["has", "nazev"], ["has", "vyska"]], "\n", ""],
            ["to-string", ["coalesce", ["get", "vyska"], ""]],
        ], 11.5, ikona="vrchol")  # fmt: skip
        self.popisek("h-mistni-nazvy", z, v("sidlo", je("druh", "locality", "isolated_dwelling", "farm")), 13.3, nazev, 12)
        self.popisek("h-obce", z, v("sidlo", je("druh", "village", "hamlet", "suburb")), 10.5, nazev,
                     zoom((11, 11.5), (16, 18)), tucne=True)  # fmt: skip
        self.popisek("h-mesta", z, v("sidlo", je("druh", "city", "town")), od, nazev, zoom((9, 13), (15, 22)), tucne=True)

    def hotovo(self, nazev, uzemi):
        zdroje = {
            "svet": {"type": "vector", "url": "https://tiles.openfreemap.org/planet"},
            "honitby": {
                "type": "geojson", "data": f"{AKTIVA}/turisticka/osm.geojson", "maxzoom": 16, "tolerance": 0.1,
                "attribution": "© přispěvatelé OpenStreetMap",
            },
            "vrstevnice": {
                "type": "geojson", "data": f"{AKTIVA}/turisticka/vrstevnice.geojson", "maxzoom": 16, "tolerance": 0.1,
                "attribution": "Výškopis © ČÚZK (DMR 5G)",
            },
        }  # fmt: skip
        for u in uzemi:
            zdroje[f"stinovani-{u['oblast']}"] = {
                "type": "image",
                "url": f"{AKTIVA}/turisticka/stinovani-{u['oblast']}.png",
                "coordinates": u["stinovani"],
            }
        return {
            "version": 8,
            "name": nazev,
            "glyphs": f"{AKTIVA}/pisma/{{fontstack}}/{{range}}.pbf",
            "sprite": f"{AKTIVA}/turisticka/ikony",
            "sources": zdroje,
            "layers": [{"id": "pozadi", "type": "background", "paint": {"background-color": self.b["pozadi"]}}, *self.vrstvy],
        }


# --- ikony ---------------------------------------------------------------------


def nakresli_ikonu(druh, px):
    """Ikona se kreslí ve čtverci 24 × 24 a čtyřikrát větší, aby měla hladké hrany."""
    m = px * 4 / 24
    o = Image.new("RGBA", (px * 4, px * 4))
    d = ImageDraw.Draw(o)
    p = lambda *body: [(x * m, y * m) for x, y in body]  # noqa: E731
    hneda, bila, modra, sediva = "#5a3a1e", "#ffffff", "#1d78b8", "#4a4a4a"

    if druh == "mokrad":
        for x, y in ((6, 6), (18, 18)):
            d.line(p((x - 5, y + 3), (x + 5, y + 3)), fill="#4f9fcd", width=round(1.2 * m))
            for dx in (-2.5, 0, 2.5):
                d.line(p((x, y + 3), (x + dx, y - 2)), fill="#4f9fcd", width=round(m))
        return o.resize((px, px), Image.Resampling.LANCZOS)

    if druh == "vrchol":
        d.polygon(p((12, 5), (20, 19), (4, 19)), fill=bila)
        d.polygon(p((12, 8), (17.6, 17.8), (6.4, 17.8)), fill=hneda)
        return o.resize((px, px), Image.Resampling.LANCZOS)

    # Ostatní mají bílý kroužek, aby byly čitelné na lese i ve tmě.
    barva = {"pramen": modra, "parkoviste": modra, "posed": hneda, "krmelec": hneda}.get(druh, sediva)
    d.ellipse(p((1, 1), (23, 23)), fill=bila, outline=barva, width=round(1.4 * m))
    t = round(1.8 * m)
    if druh == "posed":
        d.polygon(p((6, 8.5), (12, 4.5), (18, 8.5)), fill=barva)
        d.rectangle(p((8, 8.5), (16, 12.5)), fill=barva)
        d.line(p((9, 12), (7, 19.5)), fill=barva, width=t)
        d.line(p((15, 12), (17, 19.5)), fill=barva, width=t)
        d.line(p((8, 16), (16, 16)), fill=barva, width=round(1.2 * m))
    elif druh == "krmelec":
        d.polygon(p((4.5, 10), (12, 5), (19.5, 10)), fill=barva)
        d.line(p((7, 10), (9.5, 17), (14.5, 17), (17, 10)), fill=barva, width=t)
        d.line(p((12, 17), (12, 20)), fill=barva, width=t)
    elif druh == "pramen":
        d.polygon(p((12, 4.5), (16.8, 13), (7.2, 13)), fill=barva)
        d.ellipse(p((6.8, 9.5), (17.2, 19.5)), fill=barva)
    elif druh == "vyhlidka":
        for uhel in range(200, 341, 35):
            a = math.radians(uhel)
            d.line(p((12 + 4 * math.cos(a), 15 + 4 * math.sin(a)), (12 + 9 * math.cos(a), 15 + 9 * math.sin(a))), fill=barva, width=t)
        d.ellipse(p((10, 13), (14, 17)), fill=barva)
    elif druh == "jeskyne":
        d.pieslice(p((5, 7), (19, 25)), 180, 360, fill=barva)
        d.pieslice(p((9, 11), (15, 21)), 180, 360, fill=bila)
    elif druh == "kostel":
        d.line(p((12, 4), (12, 11)), fill=barva, width=t)
        d.line(p((9.5, 6.5), (14.5, 6.5)), fill=barva, width=t)
        d.polygon(p((12, 9), (17, 13.5), (17, 19), (7, 19), (7, 13.5)), fill=barva)
    elif druh == "krizek":
        d.line(p((12, 5), (12, 19)), fill=barva, width=round(2.4 * m))
        d.line(p((7.5, 9.5), (16.5, 9.5)), fill=barva, width=round(2.4 * m))
    elif druh == "zricenina":
        d.polygon(p((6, 18.5), (6, 7), (9, 7), (9, 10), (11, 10), (11, 7), (13, 9), (15, 12), (18, 13.5), (18, 18.5)), fill=barva)
    elif druh == "parkoviste":
        d.line(p((9.5, 6), (9.5, 18.5)), fill=barva, width=round(2.4 * m))
        d.ellipse(p((8.5, 5.5), (16.5, 13)), outline=barva, width=round(2.4 * m))
    elif druh == "pristresek":
        d.polygon(p((4.5, 11), (12, 5.5), (19.5, 11)), fill=barva)
        d.line(p((7.5, 11), (7.5, 18.5)), fill=barva, width=t)
        d.line(p((16.5, 11), (16.5, 18.5)), fill=barva, width=t)
    elif druh == "rozcestnik":
        d.line(p((12, 4.5), (12, 20)), fill=barva, width=t)
        d.polygon(p((7, 6), (16, 6), (18.5, 8), (16, 10), (7, 10)), fill=barva)
        d.polygon(p((17, 11.5), (8, 11.5), (5.5, 13.5), (8, 15.5), (17, 15.5)), fill=barva)
    elif druh == "zavora":
        d.line(p((6.5, 8), (6.5, 18)), fill=barva, width=round(2.4 * m))
        d.line(p((6.5, 11), (19, 11)), fill="#c62f25", width=round(2.6 * m))
    return o.resize((px, px), Image.Resampling.LANCZOS)


IKONY = ["posed", "krmelec", "pramen", "vrchol", "vyhlidka", "jeskyne", "kostel", "krizek", "zricenina", "parkoviste",
         "pristresek", "rozcestnik", "zavora", "mokrad"]  # fmt: skip


def uloz_ikony():
    for pomer, pripona in ((1, ""), (2, "@2x")):
        px = 20 * pomer
        arch = Image.new("RGBA", (px * len(IKONY), px))
        popis = {}
        for i, druh in enumerate(IKONY):
            arch.paste(nakresli_ikonu(druh, px), (i * px, 0))
            popis[druh] = {"x": i * px, "y": 0, "width": px, "height": px, "pixelRatio": pomer}
        arch.save(VYSTUP / f"ikony{pripona}.png", optimize=True)
        (VYSTUP / f"ikony{pripona}.json").write_text(json.dumps(popis), "utf-8")


if __name__ == "__main__":
    uloz_ikony()
    uzemi = json.loads((VYSTUP / "uzemi.json").read_text("utf-8"))
    for soubor, nazev, barvy in [
        ("turisticka_denni.json", "Turistická HuntXP", DENNI),
        ("turisticka_tmava.json", "Turistická HuntXP, tmavá", TMAVA),
    ]:
        s = Styl(barvy)
        s.svet()
        s.honitby(uzemi)
        cil = KOREN / "assets" / "mapy" / soubor
        cil.write_text(json.dumps(s.hotovo(nazev, uzemi), ensure_ascii=False, indent=1) + "\n", "utf-8")
        print(f"{soubor}: {len(s.vrstvy)} vrstev")
