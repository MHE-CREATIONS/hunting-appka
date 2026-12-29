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

  Future<File> _soubor() async => File('${(await _adresar()).path}/nli_obrysy_2.json');

  /// Soubor starších verzí, obrysy v něm můžou být zkreslené.
  Future<File> _starySoubor() async => File('${(await _adresar()).path}/nli_obrysy.json');

  /// Stáhne znovu obrysy uložené starší verzí aplikace a starý soubor smaže.
  /// Vrátí false, když se něco nepovedlo a má se to zkusit příště.
  Future<bool> obnovStare(Future<List<Polygon>> Function(Vyrez) stahni) async {
    final stary = await _starySoubor();
    if (!await stary.exists()) return true;
    try {
      for (final j in jsonDecode(await stary.readAsString()) as List) {
        final o = _Oblast.zJson(j as Map<String, dynamic>);
        final uzMame = (await _nacti()).any((n) => n.klic == o.klic);
        if (!uzMame) await uloz(o.klic, o.vyrez, await stahni(o.vyrez));
      }
    } on FormatException {
      // Poškozený soubor nemá co obnovit.
    } on Exception {
      return false;
    }
    await stary.delete();
    return true;
  }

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
    await _smazStarou(klic);
    await (await _soubor()).writeAsString(jsonEncode([for (final o in oblasti) o.doJson()]));
  }

  /// Smazaná mapa se nesmí vrátit z neobnoveného souboru starší verze.
  Future<void> _smazStarou(String klic) async {
    final stary = await _starySoubor();
    if (!await stary.exists()) return;
    try {
      final data = jsonDecode(await stary.readAsString()) as List;
      await stary.writeAsString(jsonEncode([...data.where((o) => (o as Map)['klic'] != klic)]));
    } on FormatException {
      await stary.delete();
    }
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
