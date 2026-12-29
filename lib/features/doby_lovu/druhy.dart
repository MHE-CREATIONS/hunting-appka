import 'package:material_ui/material_ui.dart';

import '../../data/kalendar_lovu.dart';
import '../../theme/barvy_stavu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'detail.dart';
import 'popisy.dart';
import 'znacky.dart';

/// Druh v pohledu „Druhy“. Sbalený řádek vždy říká, které kategorie se datum
/// týká, rozbalený ukáže všechny kategorie.
class KartaDruhu extends StatelessWidget {
  const KartaDruhu({
    super.key,
    required this.radek,
    required this.den,
    required this.jenCast,
    required this.otevrena,
    required this.onKlepnuti,
  });

  final RadekDruhu radek;
  final DateTime den;

  /// Filtr vybral jen část kategorií, souhrn proto vypíše právě tyto.
  final bool jenCast;
  final bool otevrena;
  final VoidCallback onKlepnuti;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final sipka = Icon(
      otevrena ? Lucide.chevronUp : Lucide.chevronDown,
      size: Rozmery.of(context).ikona(16),
      color: barvy.onSurfaceVariant,
    );
    final hlava = Dotyk(
      onTap: onKlepnuti,
      otevreno: otevrena,
      minVyska: 58,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: otevrena
                  ? Text(radek.druh.nazev, style: Rozmery.h2)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(radek.druh.nazev, style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700)),
                        for (final s in _souhrn()) s,
                      ],
                    ),
            ),
            const SizedBox(width: 8),
            sipka,
          ],
        ),
      ),
    );
    if (!otevrena) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: barvy.outlineVariant)),
        ),
        child: hlava,
      );
    }
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 6),
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 2),
      decoration: BoxDecoration(color: barvy.surfaceContainer, borderRadius: Zaobleni.karta),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: hlava),
          StavyDruhu(radek: radek, den: den),
        ],
      ),
    );
  }

  List<Widget> _souhrn() {
    final druh = radek.druh;
    if (jenCast && radek.vyhovuje.length < radek.stavy.length) {
      return [
        for (final s in radek.vyhovuje) _Souhrn([s.typ], nazevKategorie(druh, s.typ), s),
      ];
    }
    if (druh.spolecnyTermin) {
      return [
        _Souhrn(const [TypKategorie.vse], 'Všechny kategorie', radek.stavy.single),
      ];
    }
    if (druh.jePrase && radek.stavy.every((s) => s.celorocne)) {
      return [_Souhrn(const [], 'Všechny kategorie', radek.stavy.first)];
    }
    // Jinak nejbližší konec a všechny kategorie, kterých se týká.
    final konce = radek.stavy.where((s) => s.konec != null).toList()..sort((a, b) => a.konec!.compareTo(b.konec!));
    final prvni = konce.firstOrNull ?? radek.stavy.where((s) => s.vDobe).firstOrNull ?? radek.stavy.first;
    final stejne = konce.where((s) => s.konec == prvni.konec).toList();
    if (stejne.length == 2) {
      final nazev = druh.klic == 'krocan' ? 'Krocan a krůta' : 'Dospělí';
      return [
        _Souhrn([for (final s in stejne) s.typ], nazev, prvni),
      ];
    }
    final nazev = prvni.typ == TypKategorie.do2let && prvni.vDobe
        ? 'Jen zvěř do 2 let'
        : nazevKategorie(druh, prvni.typ);
    return [
      _Souhrn([prvni.typ], nazev, prvni),
    ];
  }
}

class _Souhrn extends StatelessWidget {
  const _Souhrn(this.typy, this.nazev, this.stav);

  /// Prázdné = celoročně pro všechny kategorie.
  final List<TypKategorie> typy;
  final String nazev;
  final StavKategorie stav;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final barva = stav.stav == StavLovu.konci ? BarvyStavu.of(context).upozorneniText : barvy.onSurfaceVariant;
    final r = Rozmery.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          for (final t in typy) ...[ZnackaKategorie(t, barva: barva), const SizedBox(width: 5)],
          if (typy.isEmpty) ...[Icon(Lucide.infinity, size: r.ikona(20), color: barva), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              '$nazev · ${termin(stav)}',
              style: Rozmery.poznamka.copyWith(fontSize: r.uzke ? 13 : 14, color: barva),
            ),
          ),
        ],
      ),
    );
  }
}
