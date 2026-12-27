/// Výčty hodnot pro databázi (druhy zařízení, stavy plomb, výsledky vyšetření…).
///
/// Do databáze se ukládá `name`, tedy název hodnoty v kódu
/// (např. `vnadiste`). Přejmenovat ho znamená ztratit uložená data. Český popisek
/// `nazev` měnit můžete.
library;

import 'package:material_ui/material_ui.dart';

/// Druhy mysliveckých zařízení a POI podle návrhu v0.1 (modul 3).
/// Pořadí je pořadí v nabídce. Hodnota `name` se ukládá do databáze,
/// proto se existující názvy nesmějí přejmenovat.
enum TypZarizeni {
  posed('Posed', Icons.chair_alt, Color(0xFFCE9240)),
  vnadiste('Vnadiště', Icons.grain, Color(0xFFE0B25A)),
  krmelec('Krmelec', Icons.house_siding, Color(0xFFB08A5A)),
  zasyp('Zásyp', Icons.grass, Color(0xFFC9B66B)),
  slanisko('Slanisko', Icons.diamond_outlined, Color(0xFFDCDCDC)),
  kaliste('Kaliště', Icons.water_drop_outlined, Color(0xFF9C7B5B)),
  napajedlo('Napajedlo / voda', Icons.water, Color(0xFF6FA8DC)),
  fotopast('Fotopast', Icons.photo_camera_outlined, Color(0xFF8BC34A)),
  ostatni('Jiné místo', Icons.place_outlined, Color(0xFFB9C2B5));

  const TypZarizeni(this.nazev, this.ikona, this.barva);

  final String nazev;
  final IconData ikona;

  /// Barva bodu na mapě. V nočním režimu mapa vše přebarví do červena.
  final Color barva;

  /// Typy, u kterých má smysl plánovat doplňování (modul 4).
  bool get doplnujeSe => switch (this) {
    vnadiste || krmelec || zasyp || slanisko => true,
    _ => false,
  };
}

/// Typ honitby ovlivňuje doby lovu (výjimky v oboře a bažantnici).
enum TypHonitby {
  honitba('Honitba'),
  obora('Obora'),
  bazantnice('Bažantnice');

  const TypHonitby(this.nazev);
  final String nazev;
}

/// Typ zóny uvnitř honitby (návrh v0.1, entita Zóna).
enum TypZony {
  usek('Úsek'),
  lec('Leč'),
  klidovaZona('Klidová zóna'),
  oblastChovuKur('Oblast chovu kur'),
  skody('Škody zvěří'),
  nehonebniPozemek('Nehonební pozemek'),
  jina('Jiná');

  const TypZony(this.nazev);
  final String nazev;
}

/// Stav plomby v evidenci uživatele.
enum StavPlomby {
  volna('Volná'),
  pouzita('Použitá'),
  ztracena('Ztracená nebo poškozená'),
  vracena('Vrácená');

  const StavPlomby(this.nazev);
  final String nazev;
}

/// Jak se kus dostal do evidence (do plánu se počítá i dohledaná a nalezená zvěř, § 37).
enum ZpusobUlovku {
  individualni('Individuální lov'),
  spolecny('Společný lov'),
  dohledavka('Dohledávka'),
  nalezeny('Nalezený uhynulý');

  const ZpusobUlovku(this.nazev);
  final String nazev;
}

enum Pohlavi {
  samec('Samec'),
  samice('Samice'),
  neurceno('Neurčeno');

  const Pohlavi(this.nazev);
  final String nazev;
}

/// Výsledek vyšetření na svalovce (trichinely).
enum VysledekVysetreni {
  ceka('Čeká na výsledek'),
  vyhovuje('Vyhovuje (negativní)'),
  nevyhovuje('Nevyhovuje (pozitivní)');

  const VysledekVysetreni(this.nazev);
  final String nazev;
}

enum MetodaVysetreni {
  traviciAkreditovana('Trávicí metoda, akreditovaná laboratoř'),
  kompresni('Kompresní metoda (jen pro osobní spotřebu)');

  const MetodaVysetreni(this.nazev);
  final String nazev;
}

/// Naložení s ulovenou zvěří (§ 51 odst. 1 zákona o myslivosti: evidence
/// ulovené zvěře, jejího prodeje a vlastní spotřeby).
enum TypNalozeni {
  vlastniSpotreba('Vlastní spotřeba', Icons.home_outlined),
  prodejVKuzi('Prodej v kůži', Icons.sell_outlined),
  vykup('Prodej do výkupu', Icons.local_shipping_outlined),
  likvidace('Likvidace', Icons.delete_outline);

  const TypNalozeni(this.nazev, this.ikona);
  final String nazev;
  final IconData ikona;
}

/// Komu jde zvěř v kůži (podle příručky SVS „Co s ulovenou zvěřinou“, 3/2026).
enum OdberatelVKuzi {
  spotrebitel('Konečný spotřebitel (domácnost)'),
  prodejna('Maloobchodní prodejna registrovaná KVS'),
  zarizeni('Restaurace nebo jiné zařízení registrované KVS'),
  trziste('Tržnice nebo tržiště (jen drobná zvěř)');

  const OdberatelVKuzi(this.nazev);
  final String nazev;
}

/// Koho v honitbě kontakt představuje. Hodnota `name` se ukládá do databáze.
enum RoleKontaktu {
  uzivatel('Uživatel honitby (nájemce)', Icons.groups_outlined),
  hospodar('Myslivecký hospodář', Icons.person_outlined),
  drzitel('Držitel honitby', Icons.landscape_outlined),
  jiny('Jiný kontakt', Icons.contact_phone_outlined);

  const RoleKontaktu(this.nazev, this.ikona);
  final String nazev;
  final IconData ikona;
}

/// Kdy se zvěř v teritoriu drží. Hodnota `name` se ukládá do databáze.
enum ObdobiTeritoria {
  celorocne('Celoročně'),
  vegetace('Jaro a léto'),
  zima('Zima'),
  rije('Říje');

  const ObdobiTeritoria(this.nazev);
  final String nazev;
}

/// Druhy dokladů a termínů. Hodnota `name` se ukládá do databáze.
enum TypDokladu {
  loveckyListek('Lovecký lístek', Icons.badge_outlined),
  povolenka('Povolenka k lovu', Icons.assignment_outlined),
  pojisteni('Pojištění myslivce', Icons.shield_outlined),
  zbrojniPrukaz('Zbrojní průkaz', Icons.credit_card),
  vypisZo('Výpis zbrojního oprávnění', Icons.picture_as_pdf_outlined),
  zkouskaPsa('Lovecký pes, zkoušky a očkování', Icons.pets_outlined),
  jiny('Jiný doklad nebo termín', Icons.event_outlined);

  const TypDokladu(this.nazev, this.ikona);
  final String nazev;
  final IconData ikona;
}
