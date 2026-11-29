import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Úložiště dokumentů v telefonu (protokoly z laboratoře, doklady o prodeji).
/// Soubory se kopírují do složky aplikace, aby nezmizely, když je uživatel
/// smaže ze Stažených souborů.
abstract final class Dokumenty {
  static Future<Directory> slozka(String nazev) async {
    final koren = await getApplicationDocumentsDirectory();
    final d = Directory('${koren.path}/$nazev');
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }

  /// Vybere PDF nebo fotku a zkopíruje ji do složky aplikace. Vrátí cestu.
  static Future<String?> vyberAUloz(String slozkaNazev, String predpona) async {
    final vyber = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'heic'],
    );
    final cesta = vyber?.path;
    if (cesta == null) return null;
    final cil = await slozka(slozkaNazev);
    final jmeno = cesta.split(Platform.pathSeparator).last;
    final novy = await File(cesta).copy('${cil.path}/${predpona}_${DateTime.now().millisecondsSinceEpoch}_$jmeno');
    return novy.path;
  }

  static Future<void> otevri(String cesta) => OpenFilex.open(cesta);

  static String jmeno(String cesta) =>
      cesta.split(Platform.pathSeparator).last.replaceFirst(RegExp(r'^[^_]+_\d+_'), '');
}
