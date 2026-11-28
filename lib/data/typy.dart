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
