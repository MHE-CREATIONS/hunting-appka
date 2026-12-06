#!/usr/bin/env bash
# Kontrola služeb, které aplikace přebírá z portálu NLI „Honitby ČR“
# (https://ga.nli.gov.cz/DsNli/Mysl/) a z ČÚZK.
set -u
UA="Mozilla/5.0 (huntxp-kontrola)"
stav() { curl -s -o /tmp/odp.tmp -A "$UA" -m 120 -w "%{http_code} %{content_type} %{size_download} B %{time_total}s" "$1"; }
F='<fes:Filter xmlns:fes="http://www.opengis.net/fes/2.0"><fes:PropertyIsEqualTo><fes:ValueReference>HONITBA</fes:ValueReference><fes:Literal>CZ6208110007</fes:Literal></fes:PropertyIsEqualTo></fes:Filter>'
for U in \
  "https://gp.nli.gov.cz/wms_mysl/service.svc/get?SERVICE=WMS&REQUEST=GetCapabilities" \
  "https://gp.nli.gov.cz/wfs_uhul/service.svc/get?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi&OUTPUTFORMAT=application/geo%2Bjson&FILTER=$(printf %s "$F" | jq -sRr @uri)" \
  "https://gp.nli.gov.cz/wfs_uhul/service.svc/get?SERVICE=WFS&VERSION=2.0.0&REQUEST=GetFeature&TYPENAMES=gmgml:mysl_honi&OUTPUTFORMAT=application/geo%2Bjson&BBOX=1815000,6285000,1830000,6300000" \
  "https://gp.nli.gov.cz/ws.Map/ServiceMap.svc/SuggestHoni?Count=5&Phrase=Ivan" \
  "https://ags.cuzk.gov.cz/arcgis1/rest/services/ZTM_WM/MapServer/tile/16/22466/35792" \
  "https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/default/KN/18/89864/143168"; do
  echo "$U -> $(stav "$U")"; head -c 300 /tmp/odp.tmp | tr -cd '\11\12\15\40-\176\200-\377' | tr '\n' ' '; echo; echo
done
exit 0
