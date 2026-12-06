#!/usr/bin/env bash
# Průzkum mapového portálu NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
set -u
B="https://ga.nli.gov.cz/DsNli/Mysl/"
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
curl -sL -A "$UA" -m 60 "$B" -o index.html
for c in $(grep -oE 'js/(app|chunk)-?[a-z0-9]*\.[a-z0-9]+\.js' index.html | sort -u); do
  curl -sL -A "$UA" -m 60 "$B$c" -o "$(basename "$c")"
done
find . -name '*.js' -size +2M -delete
JS=$(ls *.js)

echo "== Konfigurace vrstev Nli_*Mysl =="
cat $JS | tr -cd '\11\12\15\40-\176\200-\377' | grep -oE '.{0,40}"id":"Nli_[A-Za-z]*Mysl".{0,900}' | sort -u | head -6
echo "== ServiceMap: funkce s Honi =="
cat $JS | grep -oE '(SuggestHoni|BboxHonitby|InfoHoni[A-Za-z]*|Honi[A-Za-z]*)\([^)]{0,60}\)\{.{0,400}' | sort -u | head -10

stav() { curl -s -o odp.tmp -A "$UA" -m 90 -w "%{http_code} %{content_type} %{size_download} B" "$1"; }
ukaz() { echo "$1 -> $(stav "$1")"; head -c ${2:-1500} odp.tmp | tr '\n' ' '; echo; echo; }

echo "== Dlaždice honiteb (TMS, okolí Brna) =="
for zxy in "12/2236/2694" "14/8947/10778" "16/35789/43112"; do
  echo "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/last/$zxy.png -> $(stav "https://gpc.nli.gov.cz/tiles/mercator/mysl/honi/last/$zxy.png")"
done

echo "== WMS MYSL: vrstvy =="
curl -s -A "$UA" -m 60 "https://gp.nli.gov.cz/wms_mysl/service.svc/get?SERVICE=WMS&REQUEST=GetCapabilities&VERSION=1.3.0" | grep -oE '<(Name|Title)>[^<]*</(Name|Title)>' | head -40

echo "== WFS: typy prvků s honitbami =="
for s in wfs_uhul wfs_iles wfs_mmp; do
  curl -s -A "$UA" -m 90 "https://gp.nli.gov.cz/$s/service.svc/get?SERVICE=WFS&REQUEST=GetCapabilities" -o "$s.xml"
  echo "-- $s: $(grep -oE '<Name>[^<]*</Name>' "$s.xml" | wc -l) typů"
  grep -oE '<Name>[^<]*</Name>\s*<Title>[^<]*</Title>' "$s.xml" | grep -iE 'honi|mysl|hon' | head -20
  grep -oE '<OutputFormats>.{0,600}' "$s.xml" | head -1
done
for s in wfs_mysl wfs_honi wfs_hon; do
  ukaz "https://gp.nli.gov.cz/$s/service.svc/get?SERVICE=WFS&REQUEST=GetCapabilities" 300
done
exit 0
