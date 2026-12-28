"""Najde nálezy spárkaté zvěře z Česka v měsíčním snímku GBIF na AWS.

Snímek má přes 270 GB, proto se z každého souboru čte nejdřív jen patička a sloupec
země a zbytek až tam, kde má smysl. I tak to trvá asi 15 minut.
Výstup: JSON se záznamy, z něj se ručně vybírá do nalezy_gbif.csv (viz README).
Použití: python stahnout_gbif.py 2026-12-01 vystup.json   (pip install pyarrow)
"""

import io
import json
import re
import sys
import time
import urllib.parse
import urllib.request
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

import pyarrow as pa
import pyarrow.compute as pc
import pyarrow.parquet as pq

ADRESA = "https://gbif-open-data-eu-central-1.s3.eu-central-1.amazonaws.com/"
DRUHY = ["Cervus elaphus", "Cervus nippon", "Dama dama", "Odocoileus virginianus", "Ovis aries", "Rupicapra rupicapra"]
SLOUPCE = ["species", "scientificname", "decimallatitude", "decimallongitude", "coordinateuncertaintyinmeters",
           "year", "license", "datasetkey", "basisofrecord"]  # fmt: skip
RAMEC_CR = {"decimallatitude": (48.5, 51.1), "decimallongitude": (12.0, 18.9)}


def stahni(url, od=None, do=None):
    hlavicky = {} if od is None else {"Range": f"bytes={od}-{do}"}
    for pokus in range(6):
        try:
            return urllib.request.urlopen(urllib.request.Request(url, headers=hlavicky), timeout=60).read()
        except OSError:
            if pokus == 5:
                raise
            time.sleep(1 + 2 * pokus)


class VzdalenySoubor(io.RawIOBase):
    """Soubor na webu, ze kterého se stahují jen čtené úseky. Konec s patičkou drží v paměti."""

    def __init__(self, klic, velikost):
        self.url, self.velikost, self.pozice = ADRESA + klic, velikost, 0
        self.konec = stahni(self.url, max(0, velikost - 65536), velikost - 1)

    def readable(self):
        return True

    def seekable(self):
        return True

    def tell(self):
        return self.pozice

    def seek(self, kam, odkud=0):
        self.pozice = kam + (0, self.pozice, self.velikost)[odkud]
        return self.pozice

    def read(self, kolik=-1):
        zbyva = self.velikost - self.pozice
        kolik = zbyva if kolik < 0 else min(kolik, zbyva)
        if kolik <= 0:
            return b""
        zacatek_konce = self.velikost - len(self.konec)
        if self.pozice >= zacatek_konce:
            data = self.konec[self.pozice - zacatek_konce :][:kolik]
        else:
            data = stahni(self.url, self.pozice, self.pozice + kolik - 1)
        self.pozice += kolik
        return data


def mimo_cr(soubor):
    skupina = soubor.metadata.row_group(0)
    for i in range(skupina.num_columns):
        s = skupina.column(i)
        meze = RAMEC_CR.get(s.path_in_schema)
        if meze and s.statistics and s.statistics.has_min_max:
            if s.statistics.max < meze[0] or s.statistics.min > meze[1]:
                return True
    return False


def zaznamy(polozka):
    soubor = pq.ParquetFile(VzdalenySoubor(*polozka))
    if mimo_cr(soubor):
        return []
    maska = pc.fill_null(pc.equal(soubor.read(columns=["countrycode"]).column(0), "CZ"), False)
    if not pc.any(maska).as_py():
        return []
    druhy = soubor.read(columns=["species"]).column(0)
    maska = pc.and_(maska, pc.fill_null(pc.is_in(druhy, pa.array(DRUHY)), False))
    return soubor.read(columns=SLOUPCE).filter(maska).to_pylist() if pc.any(maska).as_py() else []


def davka(polozky):
    with ThreadPoolExecutor(8) as vlakna:
        return [z for seznam in vlakna.map(zaznamy, polozky) for z in seznam]


def soubory(snimek):
    dalsi = ""
    while True:
        dotaz = f"?list-type=2&prefix=occurrence/{snimek}/occurrence.parquet/"
        xml = stahni(ADRESA + dotaz + (f"&continuation-token={urllib.parse.quote(dalsi, safe='')}" if dalsi else ""))
        xml = xml.decode()
        for klic, velikost in re.findall(r"<Key>([^<]*)</Key>.*?<Size>(\d+)", xml):
            if int(velikost) > 1000:
                yield klic, int(velikost)
        m = re.search("<NextContinuationToken>([^<]*)", xml)
        if not m:
            return
        dalsi = m[1]


if __name__ == "__main__":
    seznam = list(soubory(sys.argv[1]))
    vysledek = []
    with ProcessPoolExecutor() as procesy:
        for i, nalezy in enumerate(procesy.map(davka, [seznam[i::200] for i in range(200)]), 1):
            vysledek += nalezy
            print(f"{i}/200, záznamů {len(vysledek)}", flush=True)
    with open(sys.argv[2], "w") as f:
        json.dump(vysledek, f, ensure_ascii=False)
