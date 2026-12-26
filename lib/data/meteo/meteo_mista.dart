import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/motiv_controller.dart';
import 'meteo.dart';

/// Trvale uložené místo, pro které se dá zobrazit počasí.
class MeteoMisto {
  const MeteoMisto({required this.id, required this.nazev, required this.lat, required this.lon});

  final String id;
  final String nazev;
  final double lat;
  final double lon;

  MeteoMisto prejmenuj(String novy) => MeteoMisto(id: id, nazev: novy, lat: lat, lon: lon);

  Map<String, dynamic> doJson() => {'id': id, 'nazev': nazev, 'lat': lat, 'lon': lon};

  static MeteoMisto zJson(Map<String, dynamic> j) => MeteoMisto(
    id: j['id'] as String,
    nazev: j['nazev'] as String,
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
  );
}

/// Uložená místa a to, které je vybrané (null = aktuální poloha telefonu).
class MeteoMistaStav {
  const MeteoMistaStav({this.mista = const [], this.vybraneId});

  final List<MeteoMisto> mista;
  final String? vybraneId;

  MeteoMisto? get vybrane => mista.where((m) => m.id == vybraneId).firstOrNull;
}

final meteoMistaProvider = NotifierProvider<MeteoMistaController, MeteoMistaStav>(MeteoMistaController.new);

class MeteoMistaController extends Notifier<MeteoMistaStav> {
  static const _klicMista = 'meteo_mista';
  static const _klicVybrane = 'meteo_vybrane';

  @override
  MeteoMistaStav build() {
    final n = ref.read(nastaveniProvider);
    var mista = <MeteoMisto>[];
    try {
      final s = n.getString(_klicMista);
      if (s != null) {
        mista = [for (final m in jsonDecode(s) as List) MeteoMisto.zJson(m as Map<String, dynamic>)];
      }
    } on Object {
      // Poškozená data: začneme s prázdným seznamem.
    }
    final vybrane = n.getString(_klicVybrane);
    return MeteoMistaStav(mista: mista, vybraneId: mista.any((m) => m.id == vybrane) ? vybrane : null);
  }

  void _uloz(MeteoMistaStav novy) {
    state = novy;
    final n = ref.read(nastaveniProvider);
    n.setString(_klicMista, jsonEncode([for (final m in novy.mista) m.doJson()]));
    if (novy.vybraneId == null) {
      n.remove(_klicVybrane);
    } else {
      n.setString(_klicVybrane, novy.vybraneId!);
    }
  }

  /// Přidá místo a rovnou ho vybere.
  MeteoMisto pridej(String nazev, double lat, double lon) {
    final m = MeteoMisto(id: DateTime.now().microsecondsSinceEpoch.toString(), nazev: nazev, lat: lat, lon: lon);
    _uloz(MeteoMistaStav(mista: [...state.mista, m], vybraneId: m.id));
    return m;
  }

  /// Vybere místo, null = aktuální poloha.
  void vyber(String? id) => _uloz(MeteoMistaStav(mista: state.mista, vybraneId: id));

  void prejmenuj(String id, String nazev) => _uloz(
    MeteoMistaStav(
      mista: [for (final m in state.mista) m.id == id ? m.prejmenuj(nazev) : m],
      vybraneId: state.vybraneId,
    ),
  );

  void smaz(String id) {
    ref.read(nastaveniProvider).remove(MeteoMezipamet.klic(id));
    _uloz(
      MeteoMistaStav(
        mista: state.mista.where((m) => m.id != id).toList(),
        vybraneId: state.vybraneId == id ? null : state.vybraneId,
      ),
    );
  }
}
