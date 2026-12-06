#!/usr/bin/env bash
# Průzkum mapového portálu NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
# Vypíše konfiguraci vrstev honiteb a vyzkouší služby, které portál používá.
set -u
B="https://ga.nli.gov.cz/DsNli/Mysl/"
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
curl -sL -A "$UA" -m 60 "$B" -o index.html
APP=$(grep -oE 'js/app\.[a-z0-9]+\.js' index.html | head -1)
curl -sL -A "$UA" -m 60 "$B$APP" -o app.js
for c in $(grep -oE 'js/chunk-[a-z0-9]+\.[a-z0-9]+\.js' index.html | sort -u); do
  curl -sL -A "$UA" -m 60 "$B$c" -o "$(basename "$c")"
done
# Velký vendorový balík (knihovna mapy) vynecháme, konfigurace je jinde.
find . -name 'chunk-*.js' -size +2M -delete

echo "== Konfigurace vrstev honiteb (Nli_*Mysl) =="
cat app.js chunk-*.js | grep -oE '\{"id":"Nli_[A-Za-z]*Mysl[^}]*(\}[^}]*){0,4}\}' | sort -u | head -20

echo "== Konfigurace aplikace Mysl =="
cat app.js chunk-*.js | grep -oE '"Mysl":\{.{0,3000}' | head -1

echo "== Všechny wfs/wms/url bloky s mysl/honi =="
cat app.js chunk-*.js | grep -oiE '.{0,300}(wfs_mysl|wms_mysl|honi/|BboxHonitby|Honitby_).{0,400}' | sort -u | head -20

echo "== Funkce ServiceMap (honitby) =="
cat app.js chunk-*.js | grep -oE '.{0,200}ServiceMap.{0,300}' | grep -i honi | head -10

stav() { curl -s -o odp.tmp -A "$UA" -m 60 -w "%{http_code} %{content_type} %{size_download} B" "$1"; }
ukaz() { echo "$1 -> $(stav "$1")"; head -c ${2:-1500} odp.tmp | tr '\n' ' '; echo; echo; }

echo "== Dlaždice honiteb (TMS) =="
# Praha-západ / Brno okolí, z=12..16, y je převrácené (TMS)
for zxy in "12/2236/2697" "14/8945/10789" "16/35780/43157"; do
  z=${zxy%%/*}; ukaz "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/last/$zxy.png" 100
done
ukaz "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/" 600
ukaz "https://gpc.nli.gov.cz/tiles/mercator/mysl/" 600

echo "== WFS a WMS služby NLI =="
for s in wfs_mysl wfs_uhul wfs_iles wfs_mmp; do
  ukaz "https://gp.nli.gov.cz/$s/service.svc/get?SERVICE=WFS&REQUEST=GetCapabilities" 3000
done
ukaz "https://gp.nli.gov.cz/wms_mysl/service.svc/get?SERVICE=WMS&REQUEST=GetCapabilities&VERSION=1.3.0" 4000
exit 0
