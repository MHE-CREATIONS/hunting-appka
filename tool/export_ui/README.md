# Export UI k připomínkování

Vyrenderuje všechny obrazovky (Samsung S25, 1080 × 2340 px) ve třech motivech a složí z nich PDF.

```sh
flutter test tool/export_ui/export_test.dart          # PNG do build/export_ui/
python3 tool/export_ui/sestav_pdf.py build/export_ui build/HuntXP-UI.pdf assets/fonts
```

Proměnné: `MOTIVY=tmavy,denni,nocni`, `SCENY=01,06` (jen vybrané). Test hlásí chybu kvůli
nevyřízeným voláním platformního pohledu mapy, obrázky se přesto uloží. Mapa je schéma, ne skutečné dlaždice.
Barevné emoji bere z `/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf`, ikony z `MaterialIcons` ve Flutter SDK.
