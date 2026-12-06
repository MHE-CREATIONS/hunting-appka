#!/usr/bin/env bash
# Průzkum služeb za portálem NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
set -u
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
cisti() { tr -cd '\11\12\15\40-\176\200-\377'; }
stav() { curl -s -o odp.tmp -A "$UA" -m 120 -w "%{http_code} %{content_type} %{size_download} B %{time_total}s" "$@"; }
ukaz() { echo "$1 -> $(stav "$1")"; head -c ${2:-1500} odp.tmp | cisti | tr '\n' ' '; echo; echo; }
W="https://gp.nli.gov.cz/wfs_uhul/service.svc/get?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi"
BB="1820000,6290000,1825000,6295000"
echo "== WFS GeoJSON v EPSG:3857 =="
ukaz "$W&COUNT=2&BBOX=$BB&OUTPUTFORMAT=application/geo%2Bjson" 2500
ukaz "$W&COUNT=2&BBOX=$BB,urn:ogc:def:crs:EPSG::3857&OUTPUTFORMAT=application/geo%2Bjson" 600
ukaz "$W&COUNT=2&BBOX=$BB&SRSNAME=EPSG:3857&OUTPUTFORMAT=application/geo%2Bjson" 600
ukaz "$W&COUNT=1&BBOX=$BB&SRSNAME=urn:ogc:def:crs:EPSG::4326&OUTPUTFORMAT=application/geo%2Bjson" 900
echo "== Celé honitby ve výřezu (počet, velikost) =="
ukaz "$W&BBOX=1800000,6270000,1860000,6330000&OUTPUTFORMAT=application/geo%2Bjson" 200
echo "== Podle kódu (rovnost) =="
F='<fes:Filter xmlns:fes="http://www.opengis.net/fes/2.0"><fes:PropertyIsEqualTo><fes:ValueReference>HONITBA</fes:ValueReference><fes:Literal>CZ6208110007</fes:Literal></fes:PropertyIsEqualTo></fes:Filter>'
ukaz "$W&FILTER=$(printf %s "$F" | jq -sRr @uri)&OUTPUTFORMAT=application/geo%2Bjson" 1500
F1='<Filter><PropertyIsEqualTo><PropertyName>HONITBA</PropertyName><Literal>CZ6208110007</Literal></PropertyIsEqualTo></Filter>'
ukaz "https://gp.nli.gov.cz/wfs_uhul/service.svc/get?SERVICE=WFS&VERSION=1.1.0&REQUEST=GetFeature&TYPENAME=gmgml:mysl_honi&FILTER=$(printf %s "$F1" | jq -sRr @uri)&OUTPUTFORMAT=application/geo%2Bjson" 800
echo "== ČÚZK katastr: dlaždice KN =="
for t in "default/KN/17/44932/71584" "default/KN/18/89864/143168" "default/KN_I/18/89864/143168" "default/HP_BAREVNE/18/89864/143168"; do
  echo "$t -> $(stav "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/$t")"
done
exit 0
