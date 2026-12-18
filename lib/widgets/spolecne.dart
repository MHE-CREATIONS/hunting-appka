import 'package:material_ui/material_ui.dart';

import '../theme/mhe_barvy.dart';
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
/// Symbol MHE (jelen se sluncem). V nočním režimu se kreslí jen červeně.
class LogoMhe extends StatelessWidget {
  const LogoMhe({super.key, this.velikost = 160});

  final double velikost;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final nocni = barvy.primary == NocniBarvy.akcent;
    return Semantics(
      label: 'Logo MHE',
      image: true,
      child: Image.asset(
        'assets/brand/symbol.png',
        height: velikost,
        color: nocni ? NocniBarvy.akcent : null,
        colorBlendMode: nocni ? BlendMode.srcIn : null,
      ),
    );
  }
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

/// Jednotné mezery mezi bloky obsahu (násobky 4 px).
abstract final class Mezery {
  static const male = 8.0;
  static const stredni = 16.0;
  static const velke = 24.0;

  /// Okraj obsahu obrazovky. Dole místo pro plovoucí tlačítko.
  static const obrazovka = EdgeInsets.fromLTRB(16, 8, 16, 32);
  static const obrazovkaSFab = EdgeInsets.fromLTRB(16, 8, 16, 112);
}

/// Nadpis sekce: malý, výrazný, s volitelnou akcí vpravo.
/// Odděluje bloky obrazovky bez potřeby vysvětlujícího textu.
class NadpisSekce extends StatelessWidget {
  const NadpisSekce(this.text, {super.key, this.akce, this.prvni = false});

  final String text;
  final Widget? akce;

  /// První sekce na obrazovce nemá horní mezeru.
  final bool prvni;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: prvni ? 4 : Mezery.velke, bottom: Mezery.male),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: TextStyle(
                fontFamily: Pisma.rozhrani,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: barvy.primary,
              ),
            ),
          ),
          ?akce,
        ],
      ),
    );
  }
}

/// Prázdný stav: ikona, jedna věta a hlavní akce.
class PrazdnyStav extends StatelessWidget {
  const PrazdnyStav({super.key, required this.ikona, required this.text, this.akce});

  final IconData ikona;
  final String text;
  final Widget? akce;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Mezery.velke, horizontal: Mezery.stredni),
      child: Column(
        children: [
          Icon(ikona, size: 48, color: barvy.onSurfaceVariant.withValues(alpha: 0.7)),
          const SizedBox(height: Mezery.male),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
          ),
          if (akce != null) ...[const SizedBox(height: Mezery.stredni), akce!],
        ],
      ),
    );
  }
}

/// Malé tlačítko „i“: vysvětlení nebo zdroj schovaný mimo hlavní obsah.
class InfoTlacitko extends StatelessWidget {
  const InfoTlacitko({super.key, required this.nadpis, required this.texty});

  final String nadpis;
  final List<String> texty;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: nadpis,
    icon: const Icon(Icons.info_outline),
    onPressed: () => ukazInfo(context, nadpis, texty),
  );
}

Future<void> ukazInfo(BuildContext context, String nadpis, List<String> texty) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (c) {
    final text = Theme.of(c).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(nadpis, style: text.titleLarge),
            for (final t in texty) ...[const SizedBox(height: 12), Text(t, style: text.bodyMedium)],
          ],
        ),
      ),
    );
  },
);

/// Barevný štítek se stavem (platí, končí, chybí…).
class Stitek extends StatelessWidget {
  const Stitek(this.text, {super.key, this.barva, this.ikona});

  final String text;
  final Color? barva;
  final IconData? ikona;

  @override
  Widget build(BuildContext context) {
    final b = barva ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: b.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: b.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikona != null) ...[Icon(ikona, size: 15, color: b), const SizedBox(width: 4)],
          Text(
            text,
            style: TextStyle(fontFamily: Pisma.rozhrani, fontSize: 13, fontWeight: FontWeight.w600, color: b),
          ),
        ],
      ),
    );
  }
}

/// Seskupené řádky v jedné kartě (seznam bez „stěny“ jednotlivých dlaždic).
class SkupinaKarta extends StatelessWidget {
  const SkupinaKarta({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final oddelovac = Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) oddelovac, children[i]],
        ],
      ),
    );
  }
}
