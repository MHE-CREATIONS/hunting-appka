/// Stavební prvky obrazovek Dnes a Doby lovu: záhlaví s krajinou, řádek
/// s odkazem, panel, dotyková plocha a hlášení, že údaj chybí.
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/barvy_stavu.dart';
import '../theme/motivy.dart';
import '../theme/rozmery.dart';
import 'lucide.dart';

/// Obrazovka s jedním hlavním nadpisem, který se posouvá s obsahem.
class Obrazovka extends StatelessWidget {
  const Obrazovka({
    super.key,
    required this.nadpis,
    required this.children,
    this.vlevo,
    this.uprostred,
    this.onInfo,
    this.posun,
    this.onObnovit,
  });

  final String nadpis;
  final List<Widget> children;

  /// Vlevo nahoře návrat nebo volba místa, uprostřed datum.
  final Widget? vlevo;
  final Widget? uprostred;
  final VoidCallback? onInfo;
  final ScrollController? posun;
  final Future<void> Function()? onObnovit;

  @override
  Widget build(BuildContext context) {
    final r = Rozmery.of(context);
    final barvy = Theme.of(context).colorScheme;
    final teren = BarvyStavu.of(context).teren;
    // Se zvětšeným písmem potřebuje místo slunce datum.
    final slunce = uprostred == null || r.pismo <= 1.15;
    Widget obsah = SingleChildScrollView(
      controller: posun,
      physics: onObnovit == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomPaint(
            painter: teren == null ? null : _Teren(teren, slunce: slunce),
            child: Padding(
              padding: EdgeInsets.fromLTRB(r.okraj, MediaQuery.paddingOf(context).top + 4, r.okraj - 8, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [?vlevo, uprostred ?? const SizedBox.shrink()],
                        ),
                      ),
                      SizedBox(width: teren != null && uprostred != null && slunce ? 40 : 4),
                      if (onInfo != null)
                        IconButton(
                          tooltip: 'Nápověda',
                          style: IconButton.styleFrom(minimumSize: const Size.square(48)),
                          icon: Icon(Lucide.info, size: 20, color: barvy.onSurface),
                          onPressed: onInfo,
                        )
                      else
                        const SizedBox.square(dimension: 48),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    header: true,
                    child: Text(nadpis, style: r.h1.copyWith(color: barvy.onSurface)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: r.okraj),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ],
      ),
    );
    if (onObnovit case final obnov?) obsah = RefreshIndicator(onRefresh: obnov, child: obsah);
    return Scaffold(body: obsah);
  }
}

/// Návrat vlevo nahoře, například „‹ Dnes“.
class Zpet extends StatelessWidget {
  const Zpet(this.kam, {super.key, required this.adresa});

  final String kam;

  /// Kam jít, když není žádná předchozí obrazovka.
  final String adresa;

  @override
  Widget build(BuildContext context) => TextoveTlacitko(
    text: kam,
    ikona: Lucide.chevronLeft,
    popis: 'Zpět na $kam',
    barva: Theme.of(context).colorScheme.primary,
    onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go(adresa),
  );
}

/// Dotyková plocha: aspoň 48 × 48 dp a jeden souvislý popis pro čtečku.
class Dotyk extends StatelessWidget {
  const Dotyk({
    super.key,
    required this.onTap,
    required this.child,
    this.popis,
    this.otevreno,
    this.vybrano,
    this.barva,
    this.rohy = BorderRadius.zero,
    this.minVyska = 48,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// Text pro čtečku místo obsahu. Null = přečte se obsah.
  final String? popis;
  final bool? otevreno;
  final bool? vybrano;
  final Color? barva;
  final BorderRadius rohy;
  final double minVyska;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      label: popis,
      expanded: otevreno,
      selected: vybrano,
      child: Material(
        color: barva ?? Colors.transparent,
        borderRadius: rohy,
        clipBehavior: rohy == BorderRadius.zero ? Clip.none : Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minVyska, minWidth: 48),
            child: ExcludeSemantics(excluding: popis != null, child: child),
          ),
        ),
      ),
    ),
  );
}

/// Text s ikonou bez rámečku.
class TextoveTlacitko extends StatelessWidget {
  const TextoveTlacitko({
    super.key,
    required this.text,
    required this.onTap,
    this.ikona,
    this.ikonaZa,
    this.barva,
    this.barvaIkony,
    this.tucne = false,
    this.popis,
    this.otevreno,
    this.velikost,
  });

  final String text;
  final VoidCallback onTap;
  final IconData? ikona;
  final IconData? ikonaZa;
  final Color? barva;
  final Color? barvaIkony;
  final bool tucne;
  final String? popis;
  final bool? otevreno;
  final double? velikost;

  @override
  Widget build(BuildContext context) {
    final b = barva ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final i = Rozmery.of(context).ikona(16);
    return Dotyk(
      onTap: onTap,
      popis: popis,
      otevreno: otevreno,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikona != null) ...[Icon(ikona, size: i, color: barvaIkony ?? b), const SizedBox(width: 6)],
          Flexible(
            child: Text(
              text,
              style: Rozmery.poznamka.copyWith(
                fontSize: velikost ?? 14,
                color: b,
                fontWeight: tucne ? FontWeight.w700 : null,
              ),
            ),
          ),
          if (ikonaZa != null) ...[const SizedBox(width: 5), Icon(ikonaZa, size: i, color: b)],
        ],
      ),
    );
  }
}

/// Řádek s odkazem na další obrazovku. Při velkém písmu se údaj vpravo přesune
/// pod název.
class RadekOdkazu extends StatelessWidget {
  const RadekOdkazu({
    super.key,
    required this.ikona,
    required this.text,
    required this.onTap,
    this.udaj,
    this.dulezity = false,
  });

  final IconData ikona;
  final String text;
  final String? udaj;
  final bool dulezity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: barvy.outlineVariant)),
      ),
      child: Dotyk(
        onTap: onTap,
        minVyska: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(ikona, size: r.ikona(20), color: barvy.onSurfaceVariant),
              const SizedBox(width: 9),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(text, style: Rozmery.text.copyWith(fontWeight: FontWeight.w700)),
                    if (udaj != null)
                      Text(
                        udaj!,
                        style: Rozmery.poznamka.copyWith(
                          fontSize: r.uzke ? 13 : 14,
                          color: dulezity ? barvy.primary : barvy.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zvýrazněná plocha s obsahem, volitelně celá jako odkaz.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final barva = Theme.of(context).colorScheme.surfaceContainer;
    final obsah = Padding(padding: padding, child: child);
    return onTap == null
        ? Material(color: barva, borderRadius: Zaobleni.karta, child: obsah)
        : Dotyk(onTap: onTap, barva: barva, rohy: Zaobleni.karta, child: obsah);
  }
}

/// Hlášení, že údaj chybí nebo není čerstvý, s tlačítkem na nový pokus.
class Hlaseni extends StatelessWidget {
  const Hlaseni({super.key, required this.text, this.podrobnost, this.akce, this.onAkce, this.ikona = Lucide.cloudOff});

  final String text;
  final String? podrobnost;
  final String? akce;
  final VoidCallback? onAkce;
  final IconData ikona;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      child: Row(
        children: [
          Icon(ikona, size: r.ikona(20), color: BarvyStavu.of(context).konci),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(text, style: Rozmery.text.copyWith(fontWeight: FontWeight.w700)),
                      if (podrobnost != null)
                        Text(podrobnost!, style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)),
                    ],
                  ),
                  if (akce != null)
                    TextoveTlacitko(text: akce!, onTap: onAkce ?? () {}, barva: barvy.primary, tucne: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel vysunutý zespodu s nadpisem a křížkem. Po zavření se zaměření vrátí na
/// prvek, který ho otevřel.
Future<T?> ukazPanel<T>(BuildContext context, String nadpis, WidgetBuilder obsah) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (c) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(18, 0, 18, 22 + MediaQuery.viewInsetsOf(c).bottom + MediaQuery.paddingOf(c).bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(header: true, child: Text(nadpis, style: Rozmery.h2)),
            ),
            IconButton(tooltip: 'Zavřít', icon: const Icon(Lucide.x, size: 20), onPressed: () => Navigator.of(c).pop()),
          ],
        ),
        const SizedBox(height: 6),
        obsah(c),
      ],
    ),
  ),
);

/// Slunce, hřeben a stromy vpravo v záhlaví. Do leva se ztrácejí.
class _Teren extends CustomPainter {
  _Teren(this.barvy, {required this.slunce});

  final BarvyTerenu barvy;
  final bool slunce;

  static const _hreben = [
    (0.0, 1.0), (0.0, .87), (.13, .78), (.22, .64), (.31, .70), (.46, .46), (.49, .47), (.54, .54), //
    (.63, .50), (.70, .56), (.82, .45), (.96, .28), (1.0, .30), (1.0, 1.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * .58;
    final h = size.height;
    canvas.save();
    canvas.translate(size.width - w, 0);
    final plocha = Offset.zero & Size(w, h);
    canvas.saveLayer(plocha, Paint());
    if (slunce) canvas.drawCircle(Offset(w * .71 - 15, h * .20 + 15), 15, Paint()..color = barvy.slunce);
    canvas.drawPath(
      Path()..addPolygon([for (final (x, y) in _hreben) Offset(x * w, y * h)], true),
      Paint()..color = barvy.hreben,
    );
    // Pevná řada „náhodných“ čísel, aby stromy při překreslení nepřeskakovaly.
    var semeno = 55;
    double nahodne() => (semeno = semeno * 16807 % 2147483647) / 2147483647;
    for (var rada = 0; rada < 3; rada++) {
      final stetec = Paint()..color = barvy.stromy[rada];
      for (var j = 0; j < 90; j++) {
        final x = j / 90;
        final v = (8 + nahodne() * 11 + rada * 6) * (.55 + x * .75);
        final dole = h * (1 - (.07 + .28 * x - .08 * rada)) + v * .86 * h / 100;
        final sirka = v * .39, vyska = v * 1.9;
        canvas.drawPath(
          Path()
            ..moveTo(x * w + sirka / 2, dole - vyska)
            ..lineTo(x * w + sirka, dole)
            ..lineTo(x * w, dole)
            ..close(),
          stetec,
        );
      }
    }
    // Dole přechod do pozadí, vlevo do ztracena.
    canvas.drawRect(
      plocha,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [barvy.stromy[2].withValues(alpha: 0), barvy.stromy[2]],
          stops: const [.62, .96],
        ).createShader(plocha),
    );
    canvas.drawRect(
      plocha,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const LinearGradient(
          colors: [Color(0x00000000), Color(0xFF000000)],
          stops: [0, .43],
        ).createShader(plocha),
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Teren stary) => stary.barvy != barvy || stary.slunce != slunce;
}
