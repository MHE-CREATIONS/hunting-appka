import 'package:material_ui/material_ui.dart';

import '../../data/kalendar_lovu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'detail.dart';
import 'popisy.dart';
import 'znacky.dart';

const _znackyRozsahu = {
  RozsahKonce.samice: [TypKategorie.samice],
  RozsahKonce.kruta: [TypKategorie.samice],
  RozsahKonce.samci: [TypKategorie.samec],
  RozsahKonce.krocan: [TypKategorie.samec],
  RozsahKonce.kohout: [TypKategorie.samec],
  RozsahKonce.dospeli: [TypKategorie.samec, TypKategorie.samice],
  RozsahKonce.krocanKruta: [TypKategorie.samec, TypKategorie.samice],
  RozsahKonce.vse: [TypKategorie.vse],
};

/// Konce běžících období podle data. Rozbalit jde víc dat najednou.
class CoKonci extends StatelessWidget {
  const CoKonci({super.key, required this.konce, required this.den, required this.otevrena, required this.onKlepnuti});

  final List<KonecObdobi> konce;
  final DateTime den;
  final Set<DateTime> otevrena;
  final ValueChanged<DateTime> onKlepnuti;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            konce.isEmpty ? 'Žádná doba lovu teď nekončí.' : 'Nejbližší konce aktuálních dob lovu',
            style: Rozmery.poznamka.copyWith(fontSize: 14, color: barvy.onSurfaceVariant),
          ),
        ),
        for (final k in konce) ...[
          Divider(height: 1, color: barvy.outlineVariant),
          Dotyk(
            minVyska: 62,
            otevreno: otevrena.contains(k.datum),
            popis: '${datumSlovy(k.datum)} ${k.datum.year}, ${maleNaZacatku(zaDni(k.zbyva))}, počet druhů ${k.druhu}',
            onTap: () => onKlepnuti(k.datum),
            child: Row(
              children: [
                Expanded(child: Text(datumSlovy(k.datum), style: Rozmery.h2.copyWith(fontSize: 22))),
                Text(
                  zaDni(k.zbyva),
                  style: Rozmery.poznamka.copyWith(
                    color: k.zbyva <= dniUpozorneni ? barvy.primary : barvy.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  otevrena.contains(k.datum) ? Lucide.chevronUp : Lucide.chevronDown,
                  size: r.ikona(16),
                  color: barvy.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (otevrena.contains(k.datum))
            for (final MapEntry(key: rozsah, value: druhy) in k.skupiny.entries)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                decoration: BoxDecoration(color: barvy.surfaceContainer, borderRadius: Zaobleni.karta),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          for (final t in _znackyRozsahu[rozsah]!) ...[
                            ZnackaKategorie(t, barva: rozsah == RozsahKonce.vse ? null : barvy.primary),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              rozsah.nazev,
                              style: Rozmery.text.copyWith(
                                fontWeight: FontWeight.w700,
                                color: rozsah == RozsahKonce.vse ? null : barvy.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final d in druhy)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: barvy.outlineVariant)),
                        ),
                        child: Dotyk(
                          // Detail se otevře nad seznamem, takže po návratu
                          // zůstane rozbalené datum i pozice.
                          onTap: () => ukazCeleObdobi(context, d.druh, den),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 28),
                            child: Row(
                              children: [
                                Expanded(child: Text(d.nazev, style: Rozmery.text)),
                                Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ],
    );
  }
}
