import 'package:material_ui/material_ui.dart';

import 'mhe_barvy.dart';

/// Barvy značek dob lovu a kresby v záhlaví. Barva je vždy jen doplněk,
/// stav musí jít poznat i podle symbolu a textu.
class BarvyStavu extends ThemeExtension<BarvyStavu> {
  const BarvyStavu({
    required this.vDobe,
    required this.konci,
    required this.mimo,
    required this.neznamy,
    required this.upozorneniPlocha,
    required this.upozorneniText,
    required this.otevrenyRadek,
    this.teren,
  });

  final Color vDobe;
  final Color konci;
  final Color mimo;
  final Color neznamy;

  /// Podklad a text řádku, kterému brzy končí doba lovu.
  final Color upozorneniPlocha;
  final Color upozorneniText;

  /// Podklad řádku druhu, který má otevřený detail.
  final Color otevrenyRadek;

  /// Krajina v záhlaví, null = nekreslí se (noční režim).
  final BarvyTerenu? teren;

  static BarvyStavu of(BuildContext context) => Theme.of(context).extension<BarvyStavu>()!;

  static const tmave = BarvyStavu(
    vDobe: Color(0xFF83DBA9),
    konci: Color(0xFFFFAB52),
    mimo: Color(0xFFFF938E),
    neznamy: MheBarvy.vedlejsiText,
    upozorneniPlocha: Color(0xFF373926),
    upozorneniText: Color(0xFFFFCF80),
    otevrenyRadek: Color(0xFF162B1E),
    teren: BarvyTerenu(
      slunce: Color(0xFFC59D62),
      hreben: Color(0xFF334A39),
      stromy: [Color(0xFF243D2B), Color(0xFF192E21), MheBarvy.pozadiTmave],
    ),
  );

  /// V nočním režimu jen odstíny červené, stavy rozlišuje symbol.
  static const nocni = BarvyStavu(
    vDobe: NocniBarvy.akcent,
    konci: NocniBarvy.akcent,
    mimo: NocniBarvy.vedlejsiText,
    neznamy: NocniBarvy.vedlejsiText,
    upozorneniPlocha: Color(0xFF2B0705),
    upozorneniText: NocniBarvy.akcent,
    otevrenyRadek: NocniBarvy.plocha,
  );

  static const denni = BarvyStavu(
    vDobe: Color(0xFF1C6A41),
    konci: Color(0xFF9A4A00),
    mimo: MheBarvy.chybaSvetla,
    neznamy: MheBarvy.vedlejsiTextSvetly,
    upozorneniPlocha: Color(0xFFF3DFBB),
    upozorneniText: Color(0xFF7A4300),
    otevrenyRadek: MheBarvy.svetlaPlocha,
    teren: BarvyTerenu(
      slunce: Color(0xFFE6BD7C),
      hreben: Color(0xFFDDE0D0),
      stromy: [Color(0xFFCBD2BE), Color(0xFFDADDCB), MheBarvy.slonovaKost],
    ),
  );

  @override
  BarvyStavu copyWith() => this;

  @override
  BarvyStavu lerp(BarvyStavu? other, double t) => t < 0.5 || other == null ? this : other;
}

class BarvyTerenu {
  const BarvyTerenu({required this.slunce, required this.hreben, required this.stromy});

  final Color slunce;
  final Color hreben;

  /// Tři řady stromů od nejvzdálenější.
  final List<Color> stromy;
}
