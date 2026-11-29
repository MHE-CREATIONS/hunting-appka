#!/usr/bin/env bash
# Kontrola externích mapových zdrojů, které aplikace používá.
# Spouští se na GitHubu (workflow „Kontrola mapových zdrojů“), výsledek je v logu.
set -u

NLI="https://geoportal.nli.gov.cz/wms_mysl/WMService.aspx"
UA="huntxp-kontrola/1.0"

stav() { curl -s -o /dev/null -A "$UA" -m 30 -w "%{http_code} %{content_type} %{size_download} B" "$1"; }

echo "== Základní mapa OpenFreeMap =="
for s in liberty dark; do echo "styl $s: $(stav "https://tiles.openfreemap.org/styles/$s")"; done

echo
echo "== Turistická mapa OpenTopoMap (dlaždice z=13, Praha) =="
for sub in a b c; do echo "$sub: $(stav "https://$sub.tile.opentopomap.org/13/4422/2776.png")"; done

echo
echo "== Ortofoto ČÚZK (dlaždice z=12) =="
echo "$(stav 'https://ags.cuzk.gov.cz/arcgis1/rest/services/ORTOFOTO_WM/MapServer/tile/12/1405/2210')"

echo
echo "== NLI WMS: GetCapabilities =="
curl -s -A "$UA" -m 60 "$NLI?SERVICE=WMS&REQUEST=GetCapabilities&VERSION=1.3.0" -o cap.xml
echo "velikost: $(wc -c < cap.xml) B"
echo "-- vrstvy (Name):"
grep -o '<Name>[^<]*</Name>' cap.xml | head -40
echo "-- formáty GetFeatureInfo:"
python3 - <<'P'
import re
s=open('cap.xml',encoding='utf-8',errors='replace').read()
m=re.search(r'<GetFeatureInfo>(.*?)</GetFeatureInfo>',s,re.S)
print(re.findall(r'<Format>([^<]*)</Format>',m.group(1)) if m else 'GetFeatureInfo nenalezeno')
m=re.search(r'<GetMap>(.*?)</GetMap>',s,re.S)
print('GetMap:',re.findall(r'<Format>([^<]*)</Format>',m.group(1)) if m else '-')
print('CRS:',sorted(set(re.findall(r'<CRS>([^<]*)</CRS>',s)))[:20])
for q in re.findall(r'<Layer[^>]*queryable="1"[^>]*>\s*<Name>([^<]*)</Name>',s): print('queryable:',q)
P

echo
echo "== NLI WMS: GetMap hranic (EPSG:3857, okolí Brna) =="
echo "$(stav "$NLI?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:3857&BBOX=1843000,6300000,1853000,6310000&WIDTH=512&HEIGHT=512&FORMAT=image/png&TRANSPARENT=true")"

echo
echo "== NLI WMS: GetFeatureInfo v bodech (obsahuje odpověď tvar honitby?) =="
# lat lon název
BODY="49.30 16.60 Brno-venkov
49.45 15.60 Vysočina
48.95 13.60 Šumava"
FORMATY="application/geo+json application/gml+xml;%20version=3.1 text/xml"
while read -r LAT LON NAZEV; do
  # Malý čtverec kolem bodu, WMS 1.3.0 + EPSG:4326 má pořadí os šířka, délka.
  BBOX=$(python3 -c "print(f'{$LAT-0.005},{$LON-0.005},{$LAT+0.005},{$LON+0.005}')")
  for F in $FORMATY; do
    URL="$NLI?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetFeatureInfo&LAYERS=Honitby_hranice&QUERY_LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:4326&BBOX=$BBOX&WIDTH=101&HEIGHT=101&I=50&J=50&INFO_FORMAT=$F&FEATURE_COUNT=5"
    curl -s -A "$UA" -m 60 -o odpoved.txt -w "%{http_code} %{content_type}" "$URL" > hlavicka.txt
    VEL=$(wc -c < odpoved.txt)
    GEOM=$(grep -c -i -E '"coordinates"|<gml:(pos|posList|coordinates)|Polygon' odpoved.txt || true)
    echo "--- $NAZEV ($LAT, $LON) formát $F: $(cat hlavicka.txt), $VEL B, známky geometrie: $GEOM"
    head -c 1200 odpoved.txt | tr '\n' ' '; echo
  done
done <<< "$BODY"

echo
echo "== NLI WMS: GetMap jako SVG (vektorové obrysy, šlo by z nich získat tvar?) =="
curl -s -A "$UA" -m 60 -o hranice.svg -w "%{http_code} %{content_type} %{size_download} B\n" \
  "$NLI?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:4326&BBOX=49.25,16.55,49.35,16.65&WIDTH=1000&HEIGHT=1000&FORMAT=image/svg%2Bxml"
echo "počet <path>: $(grep -o '<path' hranice.svg | wc -l), <polygon>: $(grep -o '<polygon' hranice.svg | wc -l), <polyline>: $(grep -o '<polyline' hranice.svg | wc -l)"
echo "-- prvky mimo <path> (text, image, use, g):"
grep -o '<\(text\|image\|use\|g\)[^>]*>' hranice.svg | sort | uniq -c | sort -rn | head -30
echo "-- celé SVG pro malý výřez (0,02°):"
curl -s -A "$UA" -m 60 "$NLI?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:4326&BBOX=49.29,16.59,49.31,16.61&WIDTH=500&HEIGHT=500&FORMAT=image/svg%2Bxml" | tr '\n' ' ' | fold -w 3000

echo
echo "== NLI: existuje WFS (stažení tvarů jako data)? =="
for U in "$NLI?SERVICE=WFS&REQUEST=GetCapabilities" \
         "https://geoportal.nli.gov.cz/wfs_mysl/WFService.aspx?SERVICE=WFS&REQUEST=GetCapabilities" \
         "https://geoportal.nli.gov.cz/arcgis/rest/services?f=json"; do
  echo "$U -> $(stav "$U")"
  curl -s -A "$UA" -m 30 "$U" | head -c 600 | tr '\n' ' '; echo
done
