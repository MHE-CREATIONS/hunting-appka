/// Vítr na mapě: co se právě ukazuje a odkud se to bere.
library;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo.dart';
import '../../data/vitr/oblast.dart';
import '../../data/vitr/predpoved_vetru.dart';
import '../../data/vitr/proudeni.dart';
import '../../data/vitr/vitr_mezipamet.dart';
import '../../data/vitr/vyskopis.dart';

enum FazeVetru { nacitaSe, hotovo, oddaleno, bezSpojeni }

class VitrStav {
  const VitrStav({
    this.faze = FazeVetru.nacitaSe,
    this.pole,
    this.hodiny = const [],
    this.hodina = 0,
    this.stazeno,
    this.sTerenem = true,
  });

  final FazeVetru faze;

  /// Spočtený vítr, null = není co kreslit.
  final PoleVetru? pole;

  /// Hodiny, mezi kterými se dá vybírat, a index té vybrané.
  final List<PodminkyVetru> hodiny;
  final int hodina;

  /// Kdy se předpověď stáhla.
  final DateTime? stazeno;

  /// Výpočet zná terén a les. Mimo ČR výškopis nemáme, zůstává jen předpověď.
  final bool sTerenem;
}

final predpovedVetruKlientProvider = Provider<PredpovedVetruKlient>((ref) => PredpovedVetruKlient());
final vyskopisKlientProvider = Provider<VyskopisKlient>((ref) => VyskopisKlient());
final vitrMezipametProvider = Provider<VitrMezipamet>((ref) => VitrMezipamet());

/// Žije, jen dokud je vítr na mapě zapnutý, pak se paměť uvolní.
final vitrProvider = NotifierProvider.autoDispose<VitrController, VitrStav>(VitrController.new);

class VitrController extends Notifier<VitrStav> {
  static const _platnostPredpovedi = Duration(hours: 1);

  OblastVetru? _oblast;
  TerenVetru? _teren;
  PredpovedVetru? _predpoved;

  /// Čas, který uživatel vybral. Přežije posun mapy na jiné území.
  DateTime? _vybranyCas;

  /// Území, které se právě načítá. Drobný posun mapy ho nemá spustit znovu.
  OblastVetru? _nacitam;

  /// Číslo posledního požadavku. Co dorazí ke staršímu, se zahodí.
  int _pozadavek = 0;

  @override
  VitrStav build() => const VitrStav();

  /// Připraví vítr pro viditelný výřez mapy.
  Future<void> ukaz(Vyrez vyrez) async {
    final oblast = OblastVetru.pro(vyrez);
    if (oblast == null) {
      _pozadavek++;
      _oblast = null;
      _nacitam = null;
      state = const VitrStav(faze: FazeVetru.oddaleno);
      return;
    }
    // Dokud současné území výřez pokrývá stejně podrobně, zůstane.
    final soucasna = _oblast;
    final staci = soucasna != null && soucasna.uroven == oblast.uroven && soucasna.pokryva(vyrez);
    final stara = _predpoved == null || DateTime.now().difference(_predpoved!.stazeno) > _platnostPredpovedi;
    if (staci && (_nacitam == soucasna || !stara && state.faze == FazeVetru.hotovo)) return;
    await _nacti(staci ? soucasna : oblast);
  }

  Future<void> _nacti(OblastVetru oblast) async {
    final pozadavek = ++_pozadavek;
    _nacitam = oblast;
    bool plati() => ref.mounted && pozadavek == _pozadavek;
    if (oblast != _oblast) {
      _oblast = oblast;
      _teren = null;
      _predpoved = null;
      state = const VitrStav();
    }

    final teren = _teren == null ? _nactiTeren(oblast) : Future.value((teren: _teren, chyba: false));
    final mezipamet = ref.read(vitrMezipametProvider);
    var predpoved = _predpoved ?? await mezipamet.predpoved(oblast);
    final ted = DateTime.now();
    var bezSpojeni = false;
    if (predpoved == null || ted.difference(predpoved.stazeno) > _platnostPredpovedi) {
      try {
        final telo = await ref.read(predpovedVetruKlientProvider).stahni(oblast);
        predpoved = PredpovedVetru.zOpenMeteo(telo, ted);
        await mezipamet.ulozPredpoved(oblast, telo);
      } on Object {
        // Bez signálu poslouží uložená předpověď, dokud celá neuplyne.
        bezSpojeni = true;
        if (predpoved != null && predpoved.od(ted).isEmpty) predpoved = null;
      }
    }
    final vysledek = await teren;
    if (!plati()) return;
    _nacitam = null;
    _teren = vysledek.teren;
    _predpoved = predpoved;
    // Bez výškopisu by se obyčejná předpověď vydávala za místní vítr.
    if (predpoved == null || vysledek.chyba) {
      state = const VitrStav(faze: FazeVetru.bezSpojeni);
      return;
    }
    _spocti(bezSpojeni ? FazeVetru.bezSpojeni : FazeVetru.hotovo);
  }

  /// Výškopis z telefonu nebo z ČÚZK. Terén null bez chyby = území mimo ČR.
  Future<({TerenVetru? teren, bool chyba})> _nactiTeren(OblastVetru oblast) async {
    final mezipamet = ref.read(vitrMezipametProvider);
    final klient = ref.read(vyskopisKlientProvider);
    try {
      var v = await mezipamet.vyskopis(oblast);
      if (v == null) {
        v = await klient.stahni(oblast);
        if (v == null) return (teren: null, chyba: false);
        await mezipamet.ulozVyskopis(oblast, v);
      }
      final teren = await compute(pripravTeren, (vyska: v.teren, porost: v.porost, bunkaM: oblast.bunkaM));
      return (teren: teren, chyba: false);
    } on Object {
      return (teren: null, chyba: true);
    }
  }

  /// Vybere hodinu podle pořadí v [VitrStav.hodiny].
  void vyberHodinu(int index) {
    if (index == state.hodina || index >= state.hodiny.length) return;
    // První hodina znamená „teď“ a posouvá se s časem.
    _vybranyCas = index == 0 ? null : state.hodiny[index].cas;
    _spocti(state.faze);
  }

  void _spocti(FazeVetru faze) {
    final hodiny = _predpoved!.od(DateTime.now());
    if (hodiny.isEmpty) {
      state = const VitrStav(faze: FazeVetru.bezSpojeni);
      return;
    }
    final i = _vybranyCas == null ? 0 : hodiny.indexWhere((h) => h.cas == _vybranyCas).clamp(0, hodiny.length - 1);
    state = VitrStav(
      faze: faze,
      pole: spoctiVitr(_oblast!, _teren, hodiny[i]),
      hodiny: hodiny,
      hodina: i,
      stazeno: _predpoved!.stazeno,
      sTerenem: _teren != null,
    );
  }
}
