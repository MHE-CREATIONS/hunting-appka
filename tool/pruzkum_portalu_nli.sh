#!/usr/bin/env bash
# Průzkum mapového portálu NLI „Myslivost“ (https://ga.nli.gov.cz/DsNli/Mysl/).
# Portál je JavaScriptová aplikace, proto vypíšeme adresy služeb a vrstev,
# které načítá (z HTML, skriptů a konfiguračních JSON).
set -u
BASE="https://ga.nli.gov.cz/DsNli/Mysl/"
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0

curl -sL -A "$UA" -m 60 "$BASE" -o index.html -w "index: %{http_code} %{size_download} B\n"
echo "-- HTML:"; head -c 3000 index.html; echo
grep -oE '(src|href)="[^"]+"' index.html | sed -E 's/^(src|href)="//; s/"$//' | sort -u > zdroje.txt
echo "-- odkazované soubory:"; cat zdroje.txt

absolutni() { case "$1" in http*) echo "$1";; /*) echo "https://ga.nli.gov.cz$1";; *) echo "$BASE$1";; esac; }

i=0
while read -r z; do
  case "$z" in *.js|*.json) ;; *) continue;; esac
  i=$((i+1)); u=$(absolutni "$z")
  curl -sL -A "$UA" -m 60 "$u" -o "f$i" -w "$u -> %{http_code} %{size_download} B\n"
done < zdroje.txt

echo
echo "== Adresy v kódu (služby, konfigurace) =="
cat f* 2>/dev/null | grep -oE '"(https?:)?//[^" ]+"|'"'"'(https?:)?//[^'"'"' ]+'"'"'|"/[A-Za-z0-9_./-]*(api|Api|API|config|Config|json|wms|WMS|wmts|WMTS|rest|tile|Tile|ows|OWS|Service|service)[A-Za-z0-9_./?=&-]*"' \
  | tr -d "\"'" | sort -u | head -300

echo
echo "== Okolí slov WMS / WMTS / layers / Honit v kódu =="
for slovo in WMTS WMService Honitb honitb layers: GetCapabilities TileMatrix arcgis geoserver mapserver api/; do
  echo "--- $slovo"
  cat f* 2>/dev/null | grep -oE ".{0,160}$slovo.{0,200}" | head -8
done

echo
echo "== Pokus o běžné konfigurace a API =="
for p in config.json appsettings.json static/config.json api/config api/layers api/mapy ../api/ ../DsNli/api/; do
  u=$(absolutni "$p")
  echo "$u -> $(curl -s -o r.tmp -A "$UA" -m 30 -w '%{http_code} %{content_type} %{size_download} B' "$u")"
  head -c 800 r.tmp | tr '\n' ' '; echo
done
exit 0
