import 'package:material_ui/material_ui.dart';

import '../theme/motivy.dart';

/// Karta s nadpisem, jednotný blok obsahu na obrazovkách.
class Karta extends StatelessWidget {
  const Karta({super.key, required this.nadpis, required this.child, this.ikona});

  final String nadpis;
  final IconData? ikona;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (ikona != null) ...[Icon(ikona, color: barvy.primary), const SizedBox(width: 10)],
                Expanded(
                  child: Text(nadpis, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// Označení části, která přijde v dalším kroku vývoje.
class Pripravujeme extends StatelessWidget {
  const Pripravujeme(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.schedule, size: 20, color: barvy.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 15)),
        ),
      ],
    );
  }
}

/// Obrazovka „připravujeme“ pro položky, které přijdou v dalších etapách.
class PripravujemeScreen extends StatelessWidget {
  const PripravujemeScreen({super.key, required this.nazev, required this.popis, required this.ikona});

  final String nazev;
  final String popis;
  final IconData ikona;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(nazev)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikona, size: 64, color: barvy.primary),
              const SizedBox(height: 16),
              Text(nazev, style: text.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                popis,
                style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zástupný prvek za logo MHE, dokud nedorazí SVG soubory z finálního balíku.
/// Záměrně nenapodobuje skutečné logo: je to jen kruh slunce nad obzorem.
class ZastupneLogo extends StatelessWidget {
  const ZastupneLogo({super.key, this.velikost = 240});

  final double velikost;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Místo pro logo',
      child: SizedBox(
        width: velikost,
        height: velikost * 0.6,
        child: CustomPaint(painter: _LogoMalir(barvy.primary, barvy.onSurfaceVariant)),
      ),
    );
  }
}

class _LogoMalir extends CustomPainter {
  _LogoMalir(this.akcent, this.okraj);

  final Color akcent;
  final Color okraj;

  @override
  void paint(Canvas canvas, Size size) {
    final slunce = Paint()
      ..color = akcent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    final r = size.height * 0.32;
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.48), r, slunce);
    final obzor = Paint()
      ..color = akcent
      ..strokeWidth = size.width * 0.012;
    final y = size.height * 0.78;
    canvas.drawLine(Offset(size.width * 0.12, y), Offset(size.width * 0.88, y), obzor);
    final ramecek = Paint()
      ..color = okraj.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), ramecek);
  }

  @override
  bool shouldRepaint(_LogoMalir old) => old.akcent != akcent || old.okraj != okraj;
}

/// Velké číslo písmem Inter Thin (jen od 48 px, jednou na obrazovce).
class VelkeCislo extends StatelessWidget {
  const VelkeCislo(this.text, {super.key, this.velikost = 64});

  final String text;
  final double velikost;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: Pisma.velkaCisla,
      fontSize: velikost < 48 ? 48 : velikost,
      height: 1.0,
      color: Theme.of(context).colorScheme.primary,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
