"""Sestaví assets/fonts/Lucide.ttf jen z ikon, které aplikace používá.

    pip install fonttools
    python3 tool/ikony_lucide/sestav_pismo.py SLOZKA_LUCIDE

SLOZKA_LUCIDE je rozbalený balíček `lucide-static` z npm (obsahuje font/lucide.ttf
a font/codepoints.json). Novou ikonu přidejte do IKONY, spusťte skript a vypsaný
řádek vložte do lib/widgets/lucide.dart.
"""

import json
import pathlib
import sys

from fontTools import subset

IKONY = """
calendar-days check chevron-down chevron-left chevron-right chevron-up clock cloud cloud-drizzle
cloud-fog cloud-lightning cloud-off cloud-rain cloud-snow cloud-sun crosshair droplet gauge infinity info
layers map-pin mars minus pointer search sliders-horizontal sun sunrise trending-down
trending-up venus wind x arrow-up move-right
""".split()

balicek = pathlib.Path(sys.argv[1])
koren = pathlib.Path(__file__).resolve().parents[2]
kody = json.loads((balicek / "font/codepoints.json").read_text())

volby = subset.Options()
volby.name_IDs = ["*"]
pismo = subset.load_font(str(balicek / "font/lucide.ttf"), volby)
for tabulka in ("GSUB", "GPOS", "GDEF"):  # ligatury se jmény ikon nepotřebujeme
    if tabulka in pismo:
        del pismo[tabulka]
vyber = subset.Subsetter(volby)
vyber.populate(unicodes=[kody[i] for i in IKONY])
vyber.subset(pismo)
subset.save_font(pismo, str(koren / "assets/fonts/Lucide.ttf"), volby)

for i in sorted(IKONY):
    casti = i.split("-")
    jmeno = casti[0] + "".join(c.capitalize() for c in casti[1:])
    print(f"  static const {jmeno} = IconData(0x{kody[i]:x}, fontFamily: _pismo);")
