import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../core/formaty.dart';
import '../../data/doby_lovu.dart';
import '../../data/kalendar_lovu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'co_konci.dart';
import 'druhy.dart';
import 'filtry.dart';
import 'prehled.dart';
import 'znacky.dart';

enum _Zalozka {
  prehled('Přehled'),
  druhy('Druhy'),
  coKonci('Co končí');

  const _Zalozka(this.nazev);
  final String nazev;
}

/// Kolik druhů se ukáže najednou, další přidá tlačítko.
const _davka = 10;

/// Doby lovu ve třech pohledech nad společným dnem.
///
/// Den je dnešek v Česku, dokud uživatel nevybere jiný. Dnešek se o půlnoci a
/// po návratu do aplikace přepočítá sám, vybraný den zůstane.
class DobyLovuScreen extends ConsumerStatefulWidget {
  const DobyLovuScreen({super.key, this.zVice = false, this.druhy});

  /// Obrazovka otevřená ze záložky Více, zpět tedy vede tam.
  final bool zVice;

  /// Jiná data pro testy, jinak [druhyLovu].
  final List<DruhLovu>? druhy;

  @override
  ConsumerState<DobyLovuScreen> createState() => _DobyLovuScreenState();
}

class _DobyLovuScreenState extends ConsumerState<DobyLovuScreen> with WidgetsBindingObserver {
  Timer? _hodiny;
  late DateTime _dnes = _zjistiDnes();
  DateTime? _vybranyDen;

  _Zalozka _zalozka = _Zalozka.prehled;
  VyberDruhu _vyber = const VyberDruhu();
  int _limit = _davka;
  bool _hledani = false;
  bool _legenda = false;
  Otevreno? _otevreno;
  final _rozbaleneDruhy = <String>{};

  /// Null = otevřené je jen nejbližší datum.
  Set<DateTime>? _otevrenaData;

  final _pole = TextEditingController();
  final _posun = ScrollController();
  final _klice = <Otevreno, GlobalKey>{};
  final _klicDetailu = GlobalKey();

  DateTime get _den => _vybranyDen ?? _dnes;
  DateTime _zjistiDnes() => ceskyDen(ref.read(hodinyProvider)());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hodiny = Timer.periodic(const Duration(seconds: 20), (_) => _obnovDnes());
  }

  @override
  void dispose() {
    _hodiny?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _pole.dispose();
    _posun.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _obnovDnes();
  }

  void _obnovDnes() {
    final dnes = _zjistiDnes();
    if (dnes != _dnes) {
      setState(() {
        _dnes = dnes;
        if (_vybranyDen == null) _otevrenaData = null;
      });
    }
  }

  void _nastavVyber(VyberDruhu v) => setState(() {
    _vyber = v;
    _limit = _davka;
    _otevreno = null;
    if (v.dotaz.isEmpty) _pole.clear();
  });

  void _zrusFiltry() {
    _hledani = false;
    _nastavVyber(const VyberDruhu());
  }

  Future<void> _vyberDen() async {
    final den = await showDatePicker(
      context: context,
      initialDate: _den,
      currentDate: _dnes,
      // Vyhláška v tomto znění platí od 1. 4. 2025, dočasný § 2a do 31. 3. 2030.
      firstDate: DateTime(2025, 4),
      lastDate: DateTime(math.max(2030, _dnes.year + 1), 12, 31),
      helpText: 'Den, pro který ukázat doby lovu',
    );
    if (den == null || !mounted) return;
    setState(() {
      _vybranyDen = den == _dnes ? null : den;
      _otevrenaData = null;
    });
  }

  /// Rozbalí nebo zavře detail. Klepnutý prvek zůstane pod prstem, i když se
  /// nad ním zavřel jiný detail, a nový detail se posune do výřezu.
  void _klepni(Otevreno co) {
    double? poloha() {
      final o = _klice[co]?.currentContext?.findRenderObject();
      return o is RenderBox && o.attached ? o.localToGlobal(Offset.zero).dy : null;
    }

    final pred = poloha();
    setState(() => _otevreno = _otevreno == co ? null : co);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_posun.hasClients) return;
      final meze = _posun.position;
      double omez(double v) => v.clamp(meze.minScrollExtent, meze.maxScrollExtent);
      var cil = meze.pixels;
      final po = poloha();
      if (pred != null && po != null) cil = omez(cil + po - pred);
      if (cil != meze.pixels) _posun.jumpTo(cil);

      final detail = _klicDetailu.currentContext?.findRenderObject();
      final vyrez = _posun.position.context.storageContext.findRenderObject();
      if (pred == null || detail is! RenderBox || vyrez is! RenderBox) return;
      final nahore = vyrez.localToGlobal(Offset.zero).dy + MediaQuery.paddingOf(context).top;
      final dole = vyrez.localToGlobal(Offset(0, vyrez.size.height)).dy;
      final spodek = detail.localToGlobal(Offset(0, detail.size.height)).dy;
      final chybi = math.min(spodek + 12 - dole, (poloha() ?? pred) - nahore - 8);
      if (chybi > 0) {
        _posun.animateTo(omez(cil + chybi), duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _napoveda() => ukazPanel<void>(context, 'Jak číst přehled', (c) {
    final barvy = Theme.of(c).colorScheme;
    Widget odstavec(String t) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(t, style: Rozmery.poznamka.copyWith(fontSize: 14, height: 1.5, color: barvy.onSurfaceVariant)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Legenda(okraj: 0),
        odstavec(
          'U spárkaté zvěře označují sloupce Samec a Samice dospělé kusy. Sloupec Do 2 let zahrnuje obě pohlaví. '
          'U prasete divokého mají sele a lončák vlastní sloupce.',
        ),
        odstavec(
          'Přehled ukazuje obecné doby lovu v ČR mimo obory a bažantnice. Zelená značka sama nepotvrzuje oprávnění '
          'ke konkrétnímu lovu. Před lovem ověřte také místní podmínky, způsob lovu a veterinární opatření.',
        ),
        for (final v in vyjimkyDobLovu) odstavec(v),
        odstavec('$zdrojDobLovu Porovnáno s textem na webu Ministerstva zemědělství ${formatDatum(dobyLovuOverenoK)}.'),
      ],
    );
  });

  @override
  Widget build(BuildContext context) {
    final r = Rozmery.of(context);
    final barvy = Theme.of(context).colorScheme;
    return Obrazovka(
      nadpis: 'Doby lovu',
      posun: _posun,
      vlevo: widget.zVice ? const Zpet('Více', adresa: '/vice') : const Zpet('Dnes', adresa: '/dnes'),
      uprostred: TextoveTlacitko(
        text: formatDatum(_den),
        velikost: r.uzke ? 13 : 14,
        ikona: Lucide.calendarDays,
        ikonaZa: Lucide.chevronDown,
        popis: 'Změnit datum, ${formatDatum(_den)}',
        onTap: _vyberDen,
      ),
      onInfo: _napoveda,
      children: [
        _zalozky(),
        if (_vybranyDen != null)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Vybraný den', style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)),
              TextoveTlacitko(
                text: 'Zpět na dnešek',
                velikost: 13,
                barva: barvy.primary,
                onTap: () => setState(() {
                  _vybranyDen = null;
                  _otevrenaData = null;
                }),
              ),
            ],
          ),
        if (_zalozka == _Zalozka.coKonci) _coKonci() else ..._seznam(),
        const SizedBox(height: 12),
        Text(
          'ČR · běžná honitba bez obory a bažantnice',
          textAlign: TextAlign.center,
          style: Rozmery.poznamka.copyWith(fontSize: 12, color: barvy.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _zalozky() {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: barvy.outlineVariant)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final z in _Zalozka.values)
              Expanded(
                child: Dotyk(
                  vybrano: z == _zalozka,
                  onTap: () => setState(() => _zalozka = z),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.fromLTRB(2, 8, 2, 5),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: z == _zalozka ? barvy.primary : Colors.transparent, width: 3),
                      ),
                    ),
                    child: Text(
                      z.nazev,
                      textAlign: TextAlign.center,
                      style: Rozmery.text.copyWith(
                        fontSize: r.uzke ? 14 : 15,
                        color: z == _zalozka ? barvy.onSurface : barvy.onSurfaceVariant,
                        fontWeight: z == _zalozka ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _coKonci() {
    final konce = coKonci(_den, druhy: widget.druhy);
    final otevrena = _otevrenaData ?? {?konce.firstOrNull?.datum};
    return CoKonci(
      konce: konce,
      den: _den,
      otevrena: otevrena,
      onKlepnuti: (d) =>
          setState(() => _otevrenaData = otevrena.contains(d) ? ({...otevrena}..remove(d)) : {...otevrena, d}),
    );
  }

  List<Widget> _seznam() {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final celkem = (widget.druhy ?? druhyLovu).length;
    final radky = vyberDruhy(_den, _vyber, druhy: widget.druhy);
    final videt = radky.take(_limit).toList();
    final souhrn = [
      '${radky.length} z $celkem druhů',
      if (_vyber.kategorie != FiltrKategorie.vse) _vyber.kategorie.nazev,
      if (_vyber.razeni != RazeniDruhu.vychozi) _vyber.razeni.nazev,
    ].join(' · ');

    return [
      const SizedBox(height: 4),
      Row(
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextoveTlacitko(
                  text: switch (_vyber.skupina) {
                    null => 'Všechny druhy',
                    final s => s.nazev.split(' ').first,
                  },
                  tucne: true,
                  velikost: r.uzke ? 13 : 14,
                  ikonaZa: Lucide.chevronDown,
                  popis: 'Skupina zvěře, ${nazevSkupiny(_vyber.skupina)}',
                  onTap: () async {
                    final s = await vyberSkupinu(context, _vyber.skupina);
                    if (s != null && mounted) _nastavVyber(_vyber.zmen(skupina: s));
                  },
                ),
                TextoveTlacitko(
                  text: 'Řadit a filtrovat',
                  velikost: r.uzke ? 13 : 14,
                  ikona: Lucide.slidersHorizontal,
                  onTap: () async {
                    final v = await ukazFiltry(context, _vyber);
                    if (v == null || !mounted) return;
                    if (v.dotaz.isEmpty) _hledani = false;
                    _nastavVyber(v);
                  },
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _hledani ? 'Zavřít hledání' : 'Hledat druh',
            style: IconButton.styleFrom(minimumSize: const Size.square(48)),
            icon: Icon(_hledani ? Lucide.x : Lucide.search, size: 20, color: barvy.onSurface),
            onPressed: () {
              _hledani = !_hledani;
              _nastavVyber(_vyber.zmen(dotaz: ''));
            },
          ),
        ],
      ),
      if (_hledani)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: _pole,
            autofocus: true,
            textInputAction: TextInputAction.search,
            style: Rozmery.polozka,
            decoration: const InputDecoration(
              hintText: 'Druh nebo kategorie',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            onChanged: (t) => setState(() {
              _vyber = _vyber.zmen(dotaz: t);
              _limit = _davka;
              _otevreno = null;
            }),
          ),
        ),
      RychleFiltry(
        vybrany: _vyber.stav,
        onZmena: (f) => _nastavVyber(_vyber.zmen(stav: f)),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(souhrn, style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)),
            ),
            if (_zalozka == _Zalozka.prehled)
              TextoveTlacitko(
                text: 'Legenda',
                velikost: 13,
                barva: barvy.primary,
                ikonaZa: _legenda ? Lucide.chevronUp : Lucide.chevronDown,
                otevreno: _legenda,
                onTap: () => setState(() => _legenda = !_legenda),
              ),
          ],
        ),
      ),
      if (_zalozka == _Zalozka.prehled && _legenda)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Material(
            color: barvy.surfaceContainer,
            borderRadius: Zaobleni.karta,
            clipBehavior: Clip.antiAlias,
            child: const Legenda(),
          ),
        ),
      if (radky.isEmpty) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Text(
            'Nic neodpovídá výběru',
            textAlign: TextAlign.center,
            style: Rozmery.text.copyWith(color: barvy.onSurfaceVariant),
          ),
        ),
        FilledButton(onPressed: _zrusFiltry, child: const Text('Zrušit filtry')),
      ] else if (_zalozka == _Zalozka.prehled)
        PrehledDruhu(
          radky: videt,
          vyber: _vyber,
          den: _den,
          otevreno: _otevreno,
          klice: (co) => _klice[co] ??= GlobalKey(),
          klicDetailu: _klicDetailu,
          onKlepnuti: _klepni,
        )
      else
        for (final radek in videt)
          KartaDruhu(
            key: ValueKey(radek.druh.klic),
            radek: radek,
            den: _den,
            jenCast: _vyber.jenCast,
            otevrena: _rozbaleneDruhy.contains(radek.druh.klic),
            onKlepnuti: () => setState(() {
              final klic = radek.druh.klic;
              _rozbaleneDruhy.contains(klic) ? _rozbaleneDruhy.remove(klic) : _rozbaleneDruhy.add(klic);
            }),
          ),
      if (radky.length > _limit)
        Center(
          child: TextoveTlacitko(
            text: 'Další druhy (${radky.length - _limit})',
            ikonaZa: Lucide.chevronDown,
            barva: barvy.primary,
            onTap: () => setState(() => _limit += _davka),
          ),
        ),
    ];
  }
}
