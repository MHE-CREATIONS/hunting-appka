/// Jednotný zápis dat a čísel česky a čtení hodnot z formulářů.
/// Používají ho všechny obrazovky, ať se datum nepíše pokaždé jinak.
library;

import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:intl/intl.dart';

final _datum = DateFormat('d. M. y', 'cs');
final _datumBezRoku = DateFormat('d. M.', 'cs');
final _datumCas = DateFormat('d. M. y H:mm', 'cs');
final _cislo = NumberFormat('0.##', 'cs');

/// 26. 12. 2026
String formatDatum(DateTime d) => _datum.format(d);

/// 26. 12.
String formatDatumBezRoku(DateTime d) => _datumBezRoku.format(d);

/// 26. 12. 2026 17:05
String formatDatumCas(DateTime d) => _datumCas.format(d);

/// Číslo s desetinnou čárkou, nejvýš dvě místa: 2,5. Null = prázdný text.
String formatCislo(double? v) => v == null ? '' : _cislo.format(v);

/// 2,5 kg
String formatMnozstvi(double v, String jednotka) => '${formatCislo(v)} $jednotka';

/// Přečte číslo z pole formuláře. Bere čárku i tečku, mezery přeskočí.
double? cisloZTextu(String s) => double.tryParse(s.replaceAll(',', '.').replaceAll(RegExp(r'\s'), ''));

/// Obsah pole pro uložení: ořezaný text, prázdné pole jako null.
String? textNeboNull(TextEditingController c) {
  final t = c.text.trim();
  return t.isEmpty ? null : t;
}
