/// Český čas bez ohledu na nastavení telefonu.
///
/// Doby lovu platí po celých dnech v Česku. Kdyby se den bral z telefonu
/// s jiným časovým pásmem, změnil by se stav o hodiny dřív nebo později.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Aktuální okamžik. Testy a náhledy si ho přepíšou pevným časem.
final hodinyProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Poslední neděle měsíce v 1:00 UTC, kdy se v EU mění čas.
DateTime _zmenaCasu(int rok, int mesic) {
  final posledni = DateTime.utc(rok, mesic + 1, 0, 1);
  return posledni.subtract(Duration(days: posledni.weekday % 7));
}

/// Platí v daném okamžiku v Česku letní čas?
bool jeLetniCas(DateTime okamzik) {
  final utc = okamzik.toUtc();
  return !utc.isBefore(_zmenaCasu(utc.year, 3)) && utc.isBefore(_zmenaCasu(utc.year, 10));
}

/// Co ukazují v daném okamžiku hodiny v Česku.
///
/// Výsledek je jen k zobrazení a čtení hodin, minut a data. Není to okamžik,
/// proto ho neporovnávejte s jinými časy a nepřevádějte přes `toLocal()`.
DateTime ceskyCas(DateTime okamzik) => okamzik.toUtc().add(Duration(hours: jeLetniCas(okamzik) ? 2 : 1));

/// Kalendářní den v Česku (půlnoc bez časového pásma, jen jako datum).
DateTime ceskyDen(DateTime okamzik) {
  final c = ceskyCas(okamzik);
  return DateTime(c.year, c.month, c.day);
}

/// Okamžik, kdy v Česku začíná daný den.
DateTime zacatekDne(DateTime den) {
  final zimni = DateTime.utc(den.year, den.month, den.day).subtract(const Duration(hours: 1));
  return jeLetniCas(zimni) ? zimni.subtract(const Duration(hours: 1)) : zimni;
}

/// Rozdíl v kalendářních dnech. Změna času ho neovlivní.
int dnuMezi(DateTime od, DateTime po) =>
    DateTime.utc(po.year, po.month, po.day).difference(DateTime.utc(od.year, od.month, od.day)).inDays;

/// Datum posunuté o [dny] kalendářních dnů.
DateTime posunDen(DateTime den, int dny) => DateTime(den.year, den.month, den.day + dny);
