import 'package:material_ui/material_ui.dart';

import 'motivy.dart';

/// Rozměry a písmo obrazovek Dnes a Doby lovu podle revize R7.
class Rozmery {
  const Rozmery._(this.uzke, this.pismo);

  factory Rozmery.of(BuildContext context) =>
      Rozmery._(MediaQuery.sizeOf(context).width <= 370, meritkoPisma(MediaQuery.textScalerOf(context)));

  /// Displej do 370 dp má menší nadpis, tabulku, okraje i kompas.
  final bool uzke;

  /// Kolikrát je v telefonu zvětšené písmo.
  final double pismo;

  double get okraj => uzke ? 13 : 18;
  double get kompas => uzke ? 78 : 94;

  /// Společná výška záhlaví všech skupin zvěře. Vychází z nejvyššího možného
  /// obsahu: buď značka pohlaví nad popiskem, nebo dvouřádkový název skupiny,
  /// včetně okrajů. Díky tomu jsou stejně vysoká i záhlaví bez značek.
  double get zahlavi => (50 * pismo).clamp(56, double.infinity).ceilToDouble();

  /// Ikony vedle textu rostou s písmem, ale nejvýš o polovinu.
  double ikona(double zaklad) => zaklad * pismo.clamp(1.0, 1.5);

  TextStyle get h1 => TextStyle(
    fontFamily: Pisma.nadpisy,
    fontSize: uzke ? 29 : 33,
    height: uzke ? 35 / 29 : 39 / 33,
    letterSpacing: -0.7,
  );
  static const h2 = TextStyle(fontFamily: Pisma.nadpisy, fontSize: 24, height: 30 / 24, letterSpacing: -0.3);
  static const hodnota = TextStyle(fontSize: 29, height: 36 / 29, fontWeight: FontWeight.w700, fontFeatures: cislice);
  static const polozka = TextStyle(fontSize: 16, height: 22 / 16, letterSpacing: 0);
  static const text = TextStyle(fontSize: 15, height: 21 / 15, letterSpacing: 0, fontFeatures: cislice);
  static const poznamka = TextStyle(fontSize: 13, height: 18 / 13, letterSpacing: 0, fontFeatures: cislice);

  TextStyle get tabulka => uzke ? text.copyWith(fontSize: 14, height: 19 / 14) : text;
  TextStyle get zahlaviSkupiny =>
      TextStyle(fontSize: uzke ? 14 : 15, height: 4 / 3, letterSpacing: 0, fontWeight: FontWeight.w700);

  /// Číslice stejně široké, aby se čísla pod sebou zarovnala.
  static const cislice = [FontFeature.tabularFigures()];
}

double meritkoPisma(TextScaler s) => s.scale(15) / 15;

/// Vejde se každý z [texty] na jeden řádek do šířky [sirka]?
bool vejdeSe(BuildContext context, Iterable<String> texty, TextStyle styl, double sirka) {
  final plny = DefaultTextStyle.of(context).style.merge(styl);
  final skaler = MediaQuery.textScalerOf(context);
  return texty.every((t) => sirkaTextu(t, plny, skaler) <= sirka);
}

double sirkaTextu(String text, TextStyle styl, TextScaler skaler) {
  final m = TextPainter(
    text: TextSpan(text: text, style: styl),
    textDirection: TextDirection.ltr,
    textScaler: skaler,
    maxLines: 1,
  )..layout();
  final w = m.width;
  m.dispose();
  return w;
}
