import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/geo.dart';

/// Obrysy honiteb NLI uložené pro oblasti stažené v Offline mapách, aby byly
/// hranice vidět i bez signálu.
class NliMezipamet {
  NliMezipamet({Future<Directory> Function()? adresar}) : _adresar = adresar ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _adresar;

  /// Obsah souboru po prvním načtení. Soubor se pak už jen přepisuje.
  List<_Oblast>? _oblasti;

  Future<File> _soubor() async => File('${(await _adresar()).path}/nli_obrysy.json');

  Future<List<_Oblast>> _nacti() async {
    if (_oblasti != null) return _oblasti!;
    try {
      final f = await _soubor();
      if (await f.exists()) {
        _oblasti = [
          for (final o in jsonDecode(await f.readAsString()) as List) _Oblast.zJson(o as Map<String, dynamic>),
        ];
        return _oblasti!;
      }
    } on Exception {
      // Poškozený soubor: začneme znovu.
    }
    return _oblasti = [];
  }

  /// Uloží obrysy oblasti pod daným klíčem (název stažené mapy). Stejný klíč přepíše.
  Future<void> uloz(String klic, Vyrez vyrez, List<Polygon> obrysy) async {
    final oblasti = await _nacti();
    oblasti
      ..removeWhere((o) => o.klic == klic)
      ..add(_Oblast(klic, vyrez, obrysy));
    await (await _soubor()).writeAsString(jsonEncode([for (final o in oblasti) o.doJson()]));
  }

  Future<void> smaz(String klic) async {
    final oblasti = await _nacti();
    oblasti.removeWhere((o) => o.klic == klic);
    await (await _soubor()).writeAsString(jsonEncode([for (final o in oblasti) o.doJson()]));
  }

  /// Uložené obrysy, které zasahují do výřezu.
  Future<List<Polygon>> obrysy(Vyrez vyrez) async => [
    for (final o in await _nacti())
      if (_prekryvaji(o.vyrez, vyrez))
        for (final p in o.obrysy)
          if (_prekryvaji(p.obalka, vyrez)) p,
  ];

  static bool _prekryvaji(Vyrez a, Vyrez b) =>
      a.zapad <= b.vychod && a.vychod >= b.zapad && a.jih <= b.sever && a.sever >= b.jih;
}

class _Oblast {
  _Oblast(this.klic, this.vyrez, this.obrysy);

  factory _Oblast.zJson(Map<String, dynamic> j) {
    final v = (j['vyrez'] as List).cast<num>();
    return _Oblast(
      j['klic'] as String,
      Vyrez(jih: v[0].toDouble(), zapad: v[1].toDouble(), sever: v[2].toDouble(), vychod: v[3].toDouble()),
      [for (final g in j['obrysy'] as List) Polygon.zGeojson(jsonEncode(g))],
    );
  }

  final String klic;
  final Vyrez vyrez;
  final List<Polygon> obrysy;

  Map<String, dynamic> doJson() => {
    'klic': klic,
    'vyrez': [vyrez.jih, vyrez.zapad, vyrez.sever, vyrez.vychod],
    'obrysy': [for (final p in obrysy) p.geojsonGeometrie],
  };
}
