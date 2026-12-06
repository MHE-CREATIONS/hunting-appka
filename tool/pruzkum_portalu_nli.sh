#!/usr/bin/env bash
# Průzkum mapového portálu NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
set -u
B="https://ga.nli.gov.cz/DsNli/Mysl/"
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
curl -sL -A "$UA" -m 60 "$B" -o index.html
i=0
for z in $(grep -oE '(src|href)="[^"]+\.js(on)?"' index.html | sed -E 's/^(src|href)="//; s/"$//' | sort -u); do
  i=$((i+1)); case "$z" in http*) u="$z";; /*) u="https://ga.nli.gov.cz$z";; *) u="$B$z";; esac
  curl -sL -A "$UA" -m 60 "$u" -o "f$i.js"
done
find . -name 'f*.js' -size +2M -delete
cisti() { tr -cd '\11\12\15\40-\176\200-\377'; }

echo "== Konfigurace WFS honiteb =="
for f in f*.js; do timeout 60 grep -aoE '"id":"Nli_WfsMysl".{0,1200}' "$f" | head -1 | cisti; done
echo "== ServiceMap: volání (SuggestHoni, BboxHonitby, Wfs) =="
for f in f*.js; do
  timeout 60 grep -aoE '.{0,80}(SuggestHoni|BboxHonitby)\([a-zA-Z,]*\)\{return.{0,500}' "$f" | head -4 | cisti
  timeout 60 grep -aoE '.{0,200}GetFeature.{0,300}' "$f" | head -4 | cisti
done

stav() { curl -s -o odp.tmp -A "$UA" -m 90 -w "%{http_code} %{content_type} %{size_download} B" "$1"; }
ukaz() { echo "$1 -> $(stav "$1")"; head -c ${2:-1500} odp.tmp | cisti | tr '\n' ' '; echo; echo; }

echo "== Dlaždice honiteb ({z}/{-y}/{x}, okolí Brna a Jihlavy) =="
for zyx in "8/167/139" "10/671/559" "11/1343/1118" "12/2691/2237" "12/2709/2207" "13/5382/4474"; do
  echo "$zyx -> $(stav "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/last/$zyx.png")"
done

W="https://gp.nli.gov.cz/wms_mysl/service.svc/get"
O="https://geoportal.nli.gov.cz/wms_mysl/WMService.aspx"
BB="1820000,6290000,1850000,6320000"
echo "== Nová vs. stará WMS: GetMap PNG (Brno a okolí) =="
for s in "$W" "$O"; do
  echo "$s -> $(stav "$s?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:3857&BBOX=$BB&WIDTH=512&HEIGHT=512&FORMAT=image/png&TRANSPARENT=true")"
  cp odp.tmp "$(basename "$(dirname "$s")").png" 2>/dev/null
done
cmp -s wms_mysl.png wms_mysl.png && echo "(porovnání sum)"; md5sum *.png 2>/dev/null
echo "== Nová WMS: GetMap SVG =="
ukaz "$W?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:3857&BBOX=$BB&WIDTH=512&HEIGHT=512&FORMAT=image/svg%2Bxml" 1200
echo "== Nová WMS: GetFeatureInfo geo+json =="
ukaz "$W?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetFeatureInfo&LAYERS=Honitby_hranice&QUERY_LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:3857&BBOX=$BB&WIDTH=512&HEIGHT=512&I=100&J=400&INFO_FORMAT=application/geo%2Bjson&FEATURE_COUNT=3" 3000
echo "== Stará WMS: GetFeatureInfo geo+json (stejný bod) =="
ukaz "$O?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetFeatureInfo&LAYERS=Honitby_hranice&QUERY_LAYERS=Honitby_hranice&STYLES=&CRS=EPSG:3857&BBOX=$BB&WIDTH=512&HEIGHT=512&I=100&J=400&INFO_FORMAT=application/geo%2Bjson&FEATURE_COUNT=3" 3000
echo "== ServiceMap: SuggestHoni (pokus) =="
for p in "SuggestHoni?text=Bílovice" "SuggestHoni?search=Bílovice" "SuggestHoni?q=Bílovice"; do ukaz "https://gp.nli.gov.cz/ws.Map/ServiceMap.svc/$p" 800; done
exit 0
