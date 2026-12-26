/// Přílohy v telefonu: protokoly z laboratoře, doklady, PDF pro sdílení.
library;

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Úložiště příloh. Vybraný soubor se zkopíruje do složky aplikace, aby
/// nezmizel, když ho uživatel smaže ze Stažených souborů. Do databáze se
/// ukládá jen cesta.
///
/// Odebrání přílohy ve formuláři soubor hned nemaže (uživatel může úpravu
/// zrušit). Nepoužité soubory uklidí `udrzba.dart`.
abstract final class Dokumenty {
  static const slozkaDoklady = 'doklady';
  static const slozkaProtokoly = 'protokoly';

  static Future<Directory> slozka(String nazev) async {
    final koren = await getApplicationDocumentsDirectory();
    final d = Directory('${koren.path}/$nazev');
    if (!d.existsSync()) await d.create(recursive: true);
    return d;
  }

  /// Vybere PDF nebo fotku a zkopíruje ji do složky aplikace. Vrátí cestu.
  /// Název má tvar `predpona_čas_původní název`, viz [jmeno].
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
    // Výběr souboru si v telefonu dělá vlastní dočasnou kopii, tu už nepotřebujeme.
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        await FilePicker.clearTemporaryFiles();
      } on Exception {
        // Dočasné soubory časem smaže i systém.
      }
    }
    return novy.path;
  }

  /// Soubor, který stačí jen pro sdílení. Leží v dočasné složce systému.
  static Future<File> docasny(String nazev) async => File('${(await getTemporaryDirectory()).path}/$nazev');

  static Future<void> otevri(String cesta) => OpenFilex.open(cesta);

  /// Původní název souboru bez předpony a času.
  static String jmeno(String cesta) =>
      cesta.split(Platform.pathSeparator).last.replaceFirst(RegExp(r'^[^_]+_\d+_'), '');
}
