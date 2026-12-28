"""Sestaví ikonové písmo assets/fonts/HuntXPIkony.ttf z SVG v této složce.

Každé SVG má plátno 24 × 24 (jako Material Icons) a jednu plnou cestu.
Nová ikona: přidat SVG, řádek do IKONY a konstantu do lib/widgets/ikony_zvere.dart.

    pip install fonttools skia-pathops
    python3 tool/ikony/sestav_pismo.py
"""

import re
from pathlib import Path

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path

IKONY = {0xE900: "mlade"}

SLOZKA = Path(__file__).parent
CIL = SLOZKA.parent.parent / "assets/fonts/HuntXPIkony.ttf"
EM = 960
MERITKO = EM / 24


def glyf(nazev: str):
    d = re.search(r'\sd="([^"]+)"', (SLOZKA / f"{nazev}.svg").read_text())[1]
    cesta = pathops.Path(fillType=pathops.FillType.EVEN_ODD)
    # SVG má osu y dolů, písmo nahoru.
    parse_path(d, TransformPen(cesta.getPen(), (MERITKO, 0, 0, -MERITKO, 0, EM)))
    # Otvory (skvrny) musí mít opačný směr, písmo pravidlo even-odd nezná.
    cesta.simplify(fix_winding=True, keep_starting_points=False)
    pero = TTGlyphPen(None)
    cesta.draw(Cu2QuPen(pero, max_err=0.5, reverse_direction=False))
    return pero.glyph()


def main():
    glyfy = {".notdef": TTGlyphPen(None).glyph()} | {n: glyf(n) for n in IKONY.values()}
    fb = FontBuilder(EM, isTTF=True)
    fb.setupGlyphOrder(list(glyfy))
    fb.setupCharacterMap(IKONY)
    fb.setupGlyf(glyfy)
    tabulka = fb.font["glyf"]
    fb.setupHorizontalMetrics({n: (EM, getattr(tabulka[n], "xMin", 0)) for n in glyfy})
    fb.setupHorizontalHeader(ascent=EM, descent=0)
    fb.setupNameTable({"familyName": "HuntXPIkony", "styleName": "Regular"})
    fb.setupOS2(sTypoAscender=EM, sTypoDescender=0, usWinAscent=EM, usWinDescent=0)
    fb.setupPost()
    # Pevné datum, ať stejné SVG dá vždy stejný soubor.
    fb.font["head"].created = fb.font["head"].modified = 0
    fb.font.recalcTimestamp = False
    fb.save(CIL)


if __name__ == "__main__":
    main()
