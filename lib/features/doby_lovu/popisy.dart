/// Stav doby lovu slovy, krátce na obrazovku a celou větou pro čtečku.
library;

import 'package:intl/intl.dart';

import '../../core/formaty.dart';
import '../../data/doby_lovu.dart';
import '../../data/kalendar_lovu.dart';

/// 31. prosince
String datumSlovy(DateTime d) => DateFormat('d. MMMM', 'cs').format(d);

/// Název kategorie v detailu. U druhů s kategorií do 2 let jsou samec a samice
/// dospělé kusy, proto obecný název místo mysliveckého.
String nazevKategorie(DruhLovu druh, TypKategorie typ) {
  final dospeli =
      druh.kategorie.any((k) => k.typ == TypKategorie.do2let) ||
      (druh.spolecnyTermin && druh.skupina == SkupinaZvere.sparkata);
  if (dospeli || druh.spolecnyTermin) {
    switch (typ) {
      case TypKategorie.samec:
        return dospeli ? 'Dospělý samec' : 'Samec';
      case TypKategorie.samice:
        return dospeli ? 'Dospělá samice' : 'Samice';
      case TypKategorie.do2let:
        return 'Zvěř do 2 let';
      case _:
    }
  }
  return druh.kategorie.where((k) => k.typ == typ).firstOrNull?.nazev ?? 'Všechny kategorie';
}

/// Termín v detailu: „Do 31. 3.“, „Končí zítra“, „Celoročně“…
String termin(StavKategorie s) {
  if (s.celorocne) return 'Celoročně';
  return switch (s.stav) {
    StavLovu.neznamy => 'Termín nelze ověřit',
    StavLovu.mimo => 'Mimo dobu lovu',
    StavLovu.konci when s.zbyva == 0 => 'Končí dnes',
    StavLovu.konci when s.zbyva == 1 => 'Končí zítra',
    StavLovu.konci => 'Končí ${formatDatumBezRoku(s.konec!)}',
    StavLovu.vDobe => 'Do ${formatDatumBezRoku(s.konec!)}',
  };
}

/// Totéž pro čtečku: „v době lovu, končí 31. prosince“.
String terminCtecka(StavKategorie s) {
  if (s.celorocne) return 'v době lovu, celoročně';
  final konec = s.konec == null ? '' : datumSlovy(s.konec!);
  return switch (s.stav) {
    StavLovu.neznamy => 'termín nelze ověřit',
    StavLovu.mimo => s.zacatek == null ? 'mimo dobu lovu' : 'mimo dobu lovu, od ${datumSlovy(s.zacatek!)}',
    StavLovu.konci when s.zbyva == 0 => 'v době lovu, končí dnes',
    StavLovu.konci when s.zbyva == 1 => 'v době lovu, končí zítra',
    StavLovu.konci => 'v době lovu, končí $konec',
    StavLovu.vDobe => 'v době lovu, do $konec',
  };
}

String maleNaZacatku(String s) => s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

/// za 3 dny, za 14 dní
String zaDni(int dni) => switch (dni) {
  0 => 'Dnes',
  1 => 'Zítra',
  < 5 => 'Za $dni dny',
  _ => 'Za $dni dní',
};
