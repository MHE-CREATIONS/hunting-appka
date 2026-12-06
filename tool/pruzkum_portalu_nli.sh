#!/usr/bin/env bash
# Průzkum mapového portálu NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
set -u
B="https://ga.nli.gov.cz/DsNli/Mysl/"
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
cisti() { tr -cd '\11\12\15\40-\176\200-\377'; }
curl -sL -A "$UA" -m 60 "$B" -o index.html
i=0
for z in $(grep -oE '(src|href)="[^"]+\.js(on)?"' index.html | sed -E 's/^(src|href)="//; s/"$//' | sort -u); do
  i=$((i+1)); case "$z" in http*) u="$z";; /*) u="https://ga.nli.gov.cz$z";; *) u="$B$z";; esac
  curl -sL -A "$UA" -m 60 "$u" -o "f$i.js"
done
vyrez() { # soubor, text, bajtů
  for o in $(grep -aobF "$2" "$1" | head -3 | cut -d: -f1); do
    dd if="$1" bs=1 skip=$((o>150?o-150:0)) count=$3 2>/dev/null | cisti; echo; echo "--"
  done
}
echo "== Soubory =="; ls -la f*.js
echo "== Konfigurace WFS honiteb =="
for f in f*.js; do vyrez "$f" '"id":"Nli_WfsMysl"' 1400; done
echo "== ServiceMap: SuggestHoni / BboxHonitby =="
for f in f*.js; do vyrez "$f" 'SuggestHoni(' 700; vyrez "$f" 'BboxHonitby(' 700; done

stav() { curl -s -o odp.tmp -A "$UA" -m 90 -w "%{http_code} %{content_type} %{size_download} B" "$@"; }
echo "== Dlaždice honiteb s Referer =="
for zyx in "10/671/559" "12/2691/2237"; do
  echo "$zyx -> $(stav -e "$B" "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/last/$zyx.png")"
done
echo "== ČÚZK ZTM (Základní topografická mapa) =="
for zyx in "8/87/139" "13/2808/4474" "16/22466/35792" "17/44932/71584" "18/89864/143168"; do
  echo "ags.cuzk.gov.cz ZTM_WM $zyx -> $(stav "https://ags.cuzk.gov.cz/arcgis1/rest/services/ZTM_WM/MapServer/tile/$zyx")"
done
curl -s -A "$UA" -m 60 "https://ags.cuzk.gov.cz/arcgis1/rest/services/ZTM_WM/MapServer?f=pjson" | cisti | grep -E '"(level|copyrightText|maxScale|minScale|description)"' | head -30
echo "== ČÚZK katastrální mapa WMTS =="
curl -s -A "$UA" -m 60 "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/1.0.0/WMTSCapabilities.xml" -o km.xml -w "%{http_code} %{size_download} B\n"
[ -s km.xml ] || curl -s -A "$UA" -m 60 "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/service.svc/get?SERVICE=WMTS&REQUEST=GetCapabilities" -o km.xml -w "%{http_code} %{size_download} B\n"
cisti < km.xml | grep -oE '<ows:Identifier>[^<]*</ows:Identifier>|<ResourceURL[^>]*>|<Format>[^<]*</Format>|<ows:AccessConstraints>[^<]*|<ows:Fees>[^<]*' | sort -u | head -40
exit 0
