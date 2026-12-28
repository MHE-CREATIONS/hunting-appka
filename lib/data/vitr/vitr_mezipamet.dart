import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'oblast.dart';
import 'predpoved_vetru.dart';
import 'vyskopis.dart';

/// Výškopis a předpověď naposledy prohlížených území v telefonu. Vítr se tak
/// ukáže hned a v místech, která jste si otevřeli se signálem, i bez něj.
///
/// Na území připadají asi 0,2 MB, drží se jich [nejvic] naposledy použitých.
class VitrMezipamet {
  VitrMezipamet({Future<Directory> Function()? koren}) : _koren = koren ?? getApplicationSupportDirectory;

  static const nejvic = 12;
  static const _teren = '.teren';
  static const _predpoved = '.json';

  final Future<Directory> Function() _koren;

  Future<File> _soubor(OblastVetru o, String pripona) async {
    final slozka = Directory('${(await _koren()).path}/vitr');
    await slozka.create(recursive: true);
    return File('${slozka.path}/${o.klic}$pripona');
  }

  Future<Vyskopis?> vyskopis(OblastVetru o) async {
    try {
      final f = await _soubor(o, _teren);
      if (!await f.exists()) return null;
      final v = Vyskopis.zBajtu(await f.readAsBytes());
      // Čas změny slouží jako čas posledního použití.
      if (v != null) await f.setLastModified(DateTime.now());
      return v;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> ulozVyskopis(OblastVetru o, Vyskopis v) async => _zapis(o, _teren, v.doBajtu());

  Future<PredpovedVetru?> predpoved(OblastVetru o) async {
    try {
      final f = await _soubor(o, _predpoved);
      if (!await f.exists()) return null;
      return PredpovedVetru.zOpenMeteo(await f.readAsString(), await f.lastModified());
    } on Object {
      return null; // Poškozený soubor přepíše příští stažení.
    }
  }

  Future<void> ulozPredpoved(OblastVetru o, String telo) async =>
      _zapis(o, _predpoved, Uint8List.fromList(telo.codeUnits));

  /// Plný telefon vítr nerozbije, jen se příště stáhne znovu.
  Future<void> _zapis(OblastVetru o, String pripona, Uint8List data) async {
    try {
      final f = await _soubor(o, pripona);
      await f.writeAsBytes(data, flush: true);
      await _uklid(f.parent, pripona);
    } on FileSystemException {
      return;
    }
  }

  static Future<void> _uklid(Directory slozka, String pripona) async {
    final soubory = [
      await for (final f in slozka.list())
        if (f is File && f.path.endsWith(pripona)) (f, await f.lastModified()),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    for (final (f, _) in soubory.skip(nejvic)) {
      await f.delete();
    }
  }
}
