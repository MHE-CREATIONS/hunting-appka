#!/usr/bin/env bash
# Průzkum služeb za portálem NLI „Honitby ČR“ (https://ga.nli.gov.cz/DsNli/Mysl/).
set -u
UA="Mozilla/5.0 (huntxp-kontrola)"
mkdir -p portal && cd portal || exit 0
cisti() { tr -cd '\11\12\15\40-\176\200-\377'; }
stav() { curl -s -o odp.tmp -A "$UA" -m 120 -w "%{http_code} %{content_type} %{size_download} B" "$@"; }
ukaz() { echo "$1 -> $(stav "$1")"; head -c ${2:-1500} odp.tmp | cisti | tr '\n' ' '; echo; echo; }
W="https://gp.nli.gov.cz/wfs_uhul/service.svc/get"

echo "== WFS UHUL: typ mysl_honi a licence =="
curl -s -A "$UA" -m 120 "$W?SERVICE=WFS&REQUEST=GetCapabilities" -o cap.xml -w "%{http_code} %{size_download} B\n"
cisti < cap.xml | tr '\n' ' ' | grep -oE '<(ows:)?(Fees|AccessConstraints)>[^<]*' | head
cisti < cap.xml | tr '\n' ' ' | grep -oE '<(wfs:)?FeatureType>.{0,200}mysl_honi.{0,900}' | head -c 1500; echo
cisti < cap.xml | tr '\n' ' ' | grep -oE 'outputFormat.{0,800}' | head -c 1200; echo
echo "== DescribeFeatureType =="
ukaz "$W?SERVICE=WFS&VERSION=2.0.0&REQUEST=DescribeFeatureType&TYPENAMES=gmgml:mysl_honi" 3000
BB="49.15,16.30,49.17,16.33,urn:ogc:def:crs:EPSG::4326"
echo "== GetFeature GML (WGS84) =="
ukaz "$W?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi&COUNT=1&SRSNAME=urn:ogc:def:crs:EPSG::4326&BBOX=$BB" 2500
echo "== GetFeature GeoJSON? =="
for f in "application/json" "application/geo%2Bjson" "json"; do
  ukaz "$W?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi&COUNT=1&SRSNAME=EPSG:4326&BBOX=$BB&OUTPUTFORMAT=$f" 800
done
echo "== GetFeature podle kódu =="
F='<fes:Filter xmlns:fes="http://www.opengis.net/fes/2.0"><fes:PropertyIsLike wildCard="*" singleChar="?" escapeChar="\"><fes:ValueReference>OZNACENI</fes:ValueReference><fes:Literal>CZ6208110007</fes:Literal></fes:PropertyIsLike></fes:Filter>'
ukaz "$W?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi&COUNT=1&RESULTTYPE=hits&FILTER=$(printf %s "$F" | jq -sRr @uri)" 600
echo "== ServiceMap SuggestHoni =="
ukaz "https://gp.nli.gov.cz/ws.Map/ServiceMap.svc/SuggestHoni?Count=5&Phrase=Ivan" 2000
ukaz "https://gp.nli.gov.cz/ws.Map/ServiceMap.svc/SuggestHoni?Phrase=CZ62081" 1500
echo "== ČÚZK katastr WMTS =="
curl -s -A "$UA" -m 60 "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/1.0.0/WMTSCapabilities.xml" | cisti | tr '\n' ' ' | grep -oE '<Layer>.{0,1500}' | head -c 2000; echo
for t in "default/googlemapscompatibleext2:epsg:3857/16/22466/35792" "default/GoogleMapsCompatible/16/22466/35792" "default/default/16/22466/35792"; do
  echo "$t -> $(stav "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/$t")"
done
exit 0
