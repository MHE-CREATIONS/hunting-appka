import 'package:material_ui/material_ui.dart';

import '../data/doby_lovu.dart';
import '../data/typy.dart';

/// Ilustrativní ikona druhu zvěře.
///
/// Kreslí se ze systémových emoji, ale jednobarevně (jako silueta) v barvě
/// textu, takže sedí k tmavému i nočnímu červenému režimu.
class IkonaDruhu extends StatelessWidget {
  const IkonaDruhu(this.druh, {super.key, this.velikost = 28, this.barva});

  final String druh;
  final double velikost;
  final Color? barva;

  @override
  Widget build(BuildContext context) {
    final b = barva ?? Theme.of(context).colorScheme.primary;
    return SizedBox.square(
      dimension: velikost,
      child: Center(
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(b, BlendMode.srcIn),
          child: Text(
            symbolDruhu(druh),
            style: TextStyle(fontSize: velikost * 0.8, height: 1.0),
            textAlign: TextAlign.center,
            semanticsLabel: '',
          ),
        ),
      ),
    );
  }
}

/// Emoji, ze kterého se kreslí silueta druhu.
String symbolDruhu(String druh) {
  final d = druh.toLowerCase();
  if (d.startsWith('prase')) return '🐗';
  if (d.startsWith('muflon')) return '🐏';
  if (d.startsWith('kamzík') || d.startsWith('koza')) return '🐐';
  if (d.startsWith('jelen') || d.startsWith('daněk') || d.startsWith('sika') || d.startsWith('srnec')) return '🦌';
  if (d.startsWith('liška')) return '🦊';
  if (d.startsWith('jezevec')) return '🦡';
  if (d.startsWith('kuna')) return '🦦';
  if (d.startsWith('zajíc') || d.startsWith('králík')) return '🐇';
  if (d.startsWith('bažant') || d.startsWith('perlička')) return '🐓';
  if (d.startsWith('krocan')) return '🦃';
  if (d.startsWith('husa')) return '🪿';
  if (d.startsWith('kachna')) return '🦆';
  if (d.startsWith('holub') || d.startsWith('hrdlička')) return '🕊';
  if (d.startsWith('straka') || d.startsWith('vrána')) return '🐦‍⬛';
  return '🐦';
}

/// Mládě zvěře: stojící kolouch se skvrnami. Vlastní ikonové písmo, zdroj
/// a postup sestavení v tool/ikony/.
const ikonaMladete = IconData(0xe900, fontFamily: 'HuntXPIkony');

/// Ikony kategorií podle pohlaví a věku.
extension IkonaKategorie on KategorieLovu {
  IconData get ikona => switch (this) {
    KategorieLovu.samec => Icons.male,
    KategorieLovu.samice => Icons.female,
    KategorieLovu.mlade => ikonaMladete,
    KategorieLovu.vse => Icons.all_inclusive,
  };
}

extension IkonaPohlavi on Pohlavi {
  IconData get ikona => switch (this) {
    Pohlavi.samec => Icons.male,
    Pohlavi.samice => Icons.female,
    Pohlavi.neurceno => Icons.question_mark,
  };
}
