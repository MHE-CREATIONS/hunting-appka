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

/// První telefonní číslo z textu ve tvaru pro vytočení (+420602123456).
/// V evidenci bývá i víc čísel v jednom poli nebo mezery a pomlčky uvnitř.
String? telefonniCislo(String? s) {
  final m = RegExp(r'(?:(\+|00)([1-9]\d{0,2})[\s-]*)?(\d{3}[\s-]*\d{3}[\s-]*\d{3})(?!\d)').firstMatch(s ?? '');
  if (m == null) return null;
  return '+${m[2] ?? '420'}${m[3]!.replaceAll(RegExp(r'\D'), '')}';
}

/// +420602123456 → 602 123 456. Cizí předvolba zůstane vidět, a co se jako
/// číslo přečíst nedá, se ukáže tak, jak je.
String formatTelefon(String s) {
  final cislo = telefonniCislo(s);
  if (cislo == null) return s;
  final n = cislo.length;
  final skupiny = '${cislo.substring(n - 9, n - 6)} ${cislo.substring(n - 6, n - 3)} ${cislo.substring(n - 3)}';
  final predvolba = cislo.substring(0, n - 9);
  return predvolba == '+420' ? skupiny : '$predvolba $skupiny';
}
