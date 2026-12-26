import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../widgets/ikony_zvere.dart';

const _kategorie = [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade];
const _odsazeni = EdgeInsets.symmetric(horizontal: 12, vertical: 12);

String _datum(DateTime d) => DateFormat('d. M.', 'cs').format(d);

/// Upozornění na blížící se konec doby lovu, nebo null.
String? textKonce(List<DobaLovu> pravidla, DateTime den, {int doDni = 14}) {
  final dny = pravidla.map((p) => p.dniDoKonce(den)).whereType<int>().where((n) => n <= doDni);
  if (dny.isEmpty) return null;
  return switch (dny.reduce((a, b) => a < b ? a : b)) {
    0 => 'Dnes poslední den',
    1 => 'Končí zítra',
    final n && < 5 => 'Končí za $n dny',
    final n => 'Končí za $n dní',
  };
}

/// Kategorie, kterých se [textKonce] týká. Prázdné, když končí všechny, které
/// se teď smí lovit (pak ikony nejsou potřeba).
List<KategorieLovu> kategorieKonce(List<DobaLovu> pravidla, DateTime den, {int doDni = 14}) {
  final otevrena = pravidla.where((p) => p.lzeLovit(den)).toList();
  final dny = otevrena.map((p) => p.dniDoKonce(den)).whereType<int>().where((n) => n <= doDni);
  if (dny.isEmpty) return const [];
  final nejdriv = dny.reduce((a, b) => a < b ? a : b);
  final konci = otevrena.where((p) => p.dniDoKonce(den) == nejdriv).toList();
  return konci.length == otevrena.length ? const [] : [for (final p in konci) ...p.ikonyKategorii];
}

/// Řádek „Končí za 5 dní“, s ikonou, když se týká jen některé kategorie.
class KonecLovu extends StatelessWidget {
  const KonecLovu({super.key, required this.pravidla, required this.den});

  final List<DobaLovu> pravidla;
  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final konec = textKonce(pravidla, den);
    if (konec == null) return const SizedBox.shrink();
    final barva = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        for (final k in kategorieKonce(pravidla, den))
          Padding(
            padding: const EdgeInsets.only(right: 3),
            child: Icon(k.ikona, size: 15, color: barva, semanticLabel: k.nazev),
          ),
        Flexible(
          child: Text(
            konec,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: barva),
          ),
        ),
      ],
    );
  }
}

/// Kdy se pravidlo loví z pohledu dneška: do kdy, celoročně, nebo od kdy.
String textDnes(DobaLovu p, DateTime den) {
  final o = p.platiK(den) ? p.obdobiK(den) : null;
  if (o == null) return 'od ${_datum(p.pristiZacatek(den))}';
  return o.celorocne ? 'celoročně' : 'do ${_datum(o.konecPro(den))}';
}

class _Hlavicka extends StatelessWidget {
  const _Hlavicka({required this.druh, this.konec, this.poznamky = const {}, this.vpravo, this.tlumene = false});

  final String druh;
  final Widget? konec;
  final Set<String> poznamky;
  final Widget? vpravo;
  final bool tlumene;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Row(
      children: [
        IkonaDruhu(druh, velikost: 32, barva: tlumene ? barvy.onSurfaceVariant.withValues(alpha: 0.6) : null),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(druh, style: Theme.of(context).textTheme.titleMedium),
              ?konec,
              for (final t in poznamky) Text(t, style: TextStyle(fontSize: 13, color: barvy.onSurfaceVariant)),
            ],
          ),
        ),
        if (vpravo != null) ...[const SizedBox(width: 8), vpravo!],
      ],
    );
  }
}

Set<String> _poznamky(List<DobaLovu> pravidla) => {for (final p in pravidla) ?p.poznamka};

/// Druh v pohledu „Dnes“. Kategorie mají pevné sloupce ♂, ♀ a mládě, takže
/// se dají číst shora dolů. Druh bez kategorií má datum vpravo u názvu.
class DruhDnes extends StatelessWidget {
  const DruhDnes({super.key, required this.druh, required this.pravidla, required this.den});

  final String druh;
  final List<DobaLovu> pravidla;
  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final bezKategorii = pravidla.every((p) => p.ikonyKategorii.isEmpty);
    return InkWell(
      onTap: () => ukazDetailDruhu(context, druh, pravidla),
      child: Padding(
        padding: _odsazeni,
        child: Column(
          children: [
            _Hlavicka(
              druh: druh,
              konec: KonecLovu(pravidla: pravidla, den: den),
              poznamky: _poznamky(pravidla),
              vpravo: bezKategorii
                  ? Text(
                      textDnes(pravidla.first, den),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: barvy.primary),
                    )
                  : null,
            ),
            if (!bezKategorii) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final k in _kategorie) ...[
                    if (k != _kategorie.first) const SizedBox(width: 6),
                    Expanded(
                      child: switch (pravidla.where((p) => p.ikonyKategorii.contains(k)).firstOrNull) {
                        null => const SizedBox.shrink(),
                        final p => _Bunka(kategorie: k, text: textDnes(p, den), lze: p.lzeLovit(den)),
                      },
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Buňka jedné kategorie: ikona a datum. Co se teď lovit nesmí, je bez výplně.
class _Bunka extends StatelessWidget {
  const _Bunka({required this.kategorie, required this.text, required this.lze});

  final KategorieLovu kategorie;
  final String text;
  final bool lze;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final barva = lze ? barvy.primary : barvy.onSurfaceVariant;
    final ikona = Icon(kategorie.ikona, size: 18, color: barva);
    final popis = Text(
      text,
      maxLines: 1,
      style: TextStyle(
        fontSize: 13,
        letterSpacing: 0,
        fontWeight: lze ? FontWeight.w700 : FontWeight.w400,
        color: barva,
      ),
    );
    // Při velkém písmu v telefonu ikona nad datem, jinak vedle něj.
    final velkePismo = MediaQuery.textScalerOf(context).scale(1) > 1.1;
    return Semantics(
      label: '${kategorie.nazev}: ${lze ? 'lze lovit' : 'nelze lovit'}, $text',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: lze ? barvy.primary.withValues(alpha: 0.14) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: velkePismo
              ? Column(children: [ikona, popis])
              : Row(children: [ikona, const SizedBox(width: 3), popis]),
        ),
      ),
    );
  }
}

/// Měsíce v pořadí mysliveckého roku (1. 4. – 31. 3.), takže zimní doby lovu
/// jsou na ose v jednom kuse.
const _mesice = [4, 5, 6, 7, 8, 9, 10, 11, 12, 1, 2, 3];
const _sirkaIkony = 24.0;

double _sirkaDatumu(BuildContext context) => 106 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);

/// Popisky měsíců nad pruhy v pohledu „Celý rok“.
class OsaMesicu extends StatelessWidget {
  const OsaMesicu({super.key, required this.den});

  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Row(
        children: [
          const SizedBox(width: _sirkaIkony),
          for (final m in _mesice)
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$m',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0,
                    fontWeight: m == den.month ? FontWeight.w800 : FontWeight.w400,
                    color: m == den.month ? barvy.onSurface : barvy.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 8),
          SizedBox(
            width: _sirkaDatumu(context),
            child: Text('měsíc', style: TextStyle(fontSize: 11, color: barvy.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

/// Druh v pohledu „Celý rok“: pruh období pro každou kategorii.
class DruhRok extends StatelessWidget {
  const DruhRok({super.key, required this.druh, required this.pravidla, required this.den});

  final String druh;
  final List<DobaLovu> pravidla;
  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    // Pravidlo společné pro všechny kategorie má ikony u názvu a jen jeden pruh.
    final spolecne = pravidla.length == 1 ? pravidla.first.ikonyKategorii : const <KategorieLovu>[];
    return InkWell(
      onTap: () => ukazDetailDruhu(context, druh, pravidla),
      child: Padding(
        padding: _odsazeni,
        child: Column(
          children: [
            _Hlavicka(
              druh: druh,
              tlumene: !pravidla.any((p) => p.lzeLovit(den)),
              vpravo: spolecne.length < 2
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final k in spolecne)
                          Icon(k.ikona, size: 18, color: barvy.onSurfaceVariant, semanticLabel: k.nazev),
                      ],
                    ),
            ),
            const SizedBox(height: 4),
            for (final p in pravidla)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _RadekRoku(p, den: den, ikona: p.ikonyKategorii.length == 1 ? p.ikonyKategorii.single : null),
              ),
          ],
        ),
      ),
    );
  }
}

class _RadekRoku extends StatelessWidget {
  const _RadekRoku(this.p, {required this.den, this.ikona});

  final DobaLovu p;
  final DateTime den;
  final KategorieLovu? ikona;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final lze = p.lzeLovit(den);
    return Row(
      children: [
        SizedBox(
          width: _sirkaIkony,
          child: ikona == null
              ? null
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    ikona!.ikona,
                    size: 18,
                    color: lze ? barvy.primary : barvy.onSurfaceVariant,
                    semanticLabel: ikona!.nazev,
                  ),
                ),
        ),
        Expanded(
          child: SizedBox(
            height: 14,
            child: CustomPaint(
              painter: _PruhRoku(
                obdobi: p.obdobi,
                den: den,
                vypln: lze ? barvy.primary : barvy.onSurfaceVariant.withValues(alpha: 0.6),
                podklad: barvy.onSurfaceVariant.withValues(alpha: 0.14),
                dnesek: barvy.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: _sirkaDatumu(context),
          child: Text(
            p.obdobi.map((o) => o.text.replaceAll('konec února', 'konec 2.')).join('\n'),
            style: TextStyle(
              fontSize: 13,
              letterSpacing: 0,
              fontWeight: lze ? FontWeight.w600 : FontWeight.w400,
              color: lze ? barvy.onSurface : barvy.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Úseky období na ose mysliveckého roku jako podíly 0–1.
List<(double, double)> usekyRoku(Obdobi o) {
  if (o.celorocne) return const [(0, 1)];
  const dny = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  double x(int den, int mesic) => (_mesice.indexOf(mesic) + den / dny[mesic - 1]) / 12;
  final od = x(o.odDen - 1, o.odMesic);
  final konec = x(o.doDen == 0 ? dny[o.doMesic - 1] : o.doDen, o.doMesic);
  return od < konec ? [(od, konec)] : [(0, konec), (od, 1)];
}

class _PruhRoku extends CustomPainter {
  _PruhRoku({
    required this.obdobi,
    required this.den,
    required this.vypln,
    required this.podklad,
    required this.dnesek,
  });

  final List<Obdobi> obdobi;
  final DateTime den;
  final Color vypln;
  final Color podklad;
  final Color dnesek;

  @override
  void paint(Canvas canvas, Size size) {
    RRect pruh(double a, double b) =>
        RRect.fromLTRBR(a * size.width, 3, b * size.width, size.height - 3, const Radius.circular(4));
    canvas.drawRRect(pruh(0, 1), Paint()..color = podklad);
    for (final o in obdobi) {
      for (final (a, b) in usekyRoku(o)) {
        canvas.drawRRect(pruh(a, b), Paint()..color = vypln);
      }
    }
    final dnu = DateTime(den.year, den.month + 1, 0).day;
    final x = (_mesice.indexOf(den.month) + (den.day - 0.5) / dnu) / 12 * size.width;
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = dnesek
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_PruhRoku o) =>
      o.obdobi != obdobi || o.den != den || o.vypln != vypln || o.podklad != podklad || o.dnesek != dnesek;
}

/// Přesné znění pro jeden druh: kategorie slovy, období a ustanovení vyhlášky.
Future<void> ukazDetailDruhu(BuildContext context, String druh, List<DobaLovu> pravidla) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (c) {
    final text = Theme.of(c).textTheme;
    final barvy = Theme.of(c).colorScheme;
    final tlumeny = text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(druh, style: text.titleLarge),
            for (final p in pravidla) ...[
              const SizedBox(height: 16),
              if (p.kategorie != null)
                Row(
                  children: [
                    for (final k in p.ikonyKategorii) Icon(k.ikona, size: 18, color: barvy.primary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p.kategorie!, style: tlumeny)),
                  ],
                ),
              Text(p.textObdobi, style: text.titleMedium),
              if (p.ustanoveni != null) Text(p.ustanoveni!, style: tlumeny),
            ],
            for (final t in {..._poznamky(pravidla), for (final p in pravidla) ?p.vyhled}) ...[
              const SizedBox(height: 16),
              Text(t, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  },
);
