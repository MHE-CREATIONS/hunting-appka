import 'package:flutter/widgets.dart';

/// Barvy podle manuálu značky MHE (Matthew's Hunting Experience, v1.4)
/// a odvozené odstíny ze schváleného návrhu aplikace v0.1.
///
/// Pravidlo z manuálu: zlatý oker je jen akcent. Na slonové kosti má kontrast
/// 2,48 : 1, proto se ve světlém režimu pro text a funkční ikony používá
/// [okerTmavy].
abstract final class MheBarvy {
  // Barvy z manuálu
  static const lesniZelena = Color(0xFF20392A);
  static const slonovaKost = Color(0xFFFAF5EE);
  static const zlatyOker = Color(0xFFCE9240);

  // Tmavý režim podle revize R7. Okr je světlejší než v manuálu, aby byl na
  // tmavých plochách čitelný i drobný text.
  static const pozadiTmave = Color(0xFF101E16);
  static const plochaTlumena = Color(0xFF192D21);
  static const plochaTmava = Color(0xFF1D3427);
  static const zvyraznenaPlocha = Color(0xFF284333);
  static const delici = Color(0xFF344E3E);
  static const obrys = Color(0xFF6F8878);
  static const textTmavy = Color(0xFFF9F4E9);
  static const vedlejsiText = Color(0xFFBACABB);
  static const okerSvetly = Color(0xFFEDBD74);

  // Odvozené odstíny (návrh v0.1)
  static const okerTmavy = Color(0xFF8A5A1C);

  // Doplňkové odstíny pro světlý režim (odvozené, návrh)
  static const svetlaPlocha = Color(0xFFF1EADF);
  static const svetlaPlochaVyssi = Color(0xFFE7DED0);
  static const vedlejsiTextSvetly = Color(0xFF4A5A4F);

  // Stavové barvy, tlumené, aby v noci neoslňovaly
  static const chybaTmava = Color(0xFFE8857A);
  static const chybaSvetla = Color(0xFFA2321F);
}

/// Noční červený režim je záměrná výjimka ze značky: jen červené odstíny na
/// černé, bez loga a bez okru, aby nic nekazilo adaptaci zraku na tmu.
abstract final class NocniBarvy {
  static const pozadi = Color(0xFF000000);
  static const plocha = Color(0xFF120202);
  static const plochaVyssi = Color(0xFF1F0404);
  static const text = Color(0xFFE8392C);
  static const vedlejsiText = Color(0xFFBE2C22);
  static const akcent = Color(0xFFFF4A3B);
  static const okraj = Color(0xFF3A0905);
}
