/// Orientační výskyt spárkaté zvěře z veřejných zdrojů: nálezy z databáze GBIF,
/// normované stavy a lov v části honiteb a lov po krajích (ČSÚ). Data připravuje `tool/vyskyt/`, tam jsou
/// i licence a omezení.
///
/// Nález je jen tam, kde ho někdo zapsal. Texty proto nikdy netvrdí, že tu druh
/// není, jen že v okolí není doložený.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/geo.dart';
import 'databaze.dart';
import 'teritoria.dart';

/// Druhy, které žijí po celé ČR. Oblast výskytu by u nich nic neřekla.
const druhyPoCeleCr = ['Srnec obecný', 'Prase divoké'];

/// Do kolika kilometrů od oblasti výskytu aplikace upozorní na její hranici.
const blizkoHraniceKm = 10.0;

enum StavVyskytu { dolozeny, blizkoHranice, nedolozeny }

/// Kolik kusů se v honitbě ulovilo v mysliveckém roce [rok].
typedef LovVHonitbe = ({int rok, int kusy});

/// Druh a jeho vztah k jednomu místu nebo honitbě.
class DruhVOkoli {
  const DruhVOkoli({required this.druh, required this.kmKOblasti, this.lovNa1000Ha});

  final String druh;

  /// Vzdálenost k nejbližšímu okraji oblasti výskytu, 0 = zasahuje do ní.
  final double kmKOblasti;

  /// Ulovené kusy za rok na 1 000 ha v kraji. Null = statistika druh neuvádí.
  final double? lovNa1000Ha;

  StavVyskytu get stav => kmKOblasti == 0
      ? StavVyskytu.dolozeny
      : kmKOblasti <= blizkoHraniceKm
      ? StavVyskytu.blizkoHranice
      : StavVyskytu.nedolozeny;
}

class OblastVyskytu {
  const OblastVyskytu({required this.oblast, required this.nalezy});

  /// Všechny části oblasti dohromady. Vnitřek platí podle pravidla sudý/lichý.
  final Polygon oblast;
  final List<Souradnice> nalezy;
}

class Kraj {
  const Kraj({required this.nazev, required this.hranice, required this.ha, required this.lov});

  final String nazev;
  final Polygon hranice;
  final double ha;

  /// Ulovené kusy za myslivecký rok podle druhu.
  final Map<String, int> lov;
}

class Vyskyt {
  const Vyskyt({required this.druhy, required this.kraje, this.honitby = const {}, this.normovane = const {}});

  factory Vyskyt.zJson(String text) {
    Polygon polygon(Object? casti) => Polygon([
      for (final cast in casti as List)
        for (final prstenec in cast as List)
          [
            for (final b in (prstenec as List).cast<List<Object?>>())
              (lat: (b[1]! as num).toDouble(), lon: (b[0]! as num).toDouble()),
          ],
    ]);
    final d = jsonDecode(text) as Map<String, dynamic>;
    return Vyskyt(
      druhy: {
        for (final MapEntry(key: druh, value: v) in (d['druhy'] as Map<String, dynamic>).entries)
          druh: OblastVyskytu(
            oblast: polygon((v as Map)['oblast']),
            nalezy: [
              for (final n in (v['nalezy'] as List).cast<List<Object?>>())
                (lat: (n[1]! as num).toDouble(), lon: (n[0]! as num).toDouble()),
            ],
          ),
      },
      kraje: [
        for (final k in (d['kraje'] as List).cast<Map<String, dynamic>>())
          Kraj(
            nazev: k['nazev'] as String,
            hranice: polygon(k['hranice']),
            ha: (k['ha'] as num).toDouble(),
            lov: (k['lov'] as Map).cast<String, int>(),
          ),
      ],
      honitby: {
        for (final MapEntry(key: kod, value: lov) in (d['honitby'] as Map<String, dynamic>).entries)
          kod: {
            for (final MapEntry(key: druh, value: v) in (lov as Map<String, dynamic>).entries)
              druh: (rok: (v as Map)['rok'] as int, kusy: v['kusy'] as int),
          },
      },
      normovane: {
        for (final MapEntry(key: kod, value: druhy) in (d['normovane'] as Map<String, dynamic>).entries)
          kod: (druhy as List).cast<String>(),
      },
    );
  }

  final Map<String, OblastVyskytu> druhy;
  final List<Kraj> kraje;

  /// Lov podle kódu honitby a druhu, jen kde ho někdo zveřejnil.
  final Map<String, Map<String, LovVHonitbe>> honitby;

  /// Druhy, kterým úřad v honitbě stanovil normované stavy, podle kódu honitby.
  final Map<String, List<String>> normovane;

  Kraj? krajV(Souradnice misto) => kraje.where((k) => k.hranice.obsahuje(misto)).firstOrNull;

  /// Druhy seřazené od nejbližších. [tvar] je honitba, nebo jediný bod.
  /// Prázdný seznam mimo ČR, kde žádná data nemáme.
  List<DruhVOkoli> vOkoli(Polygon tvar) {
    final kraj = krajV(tvar.bodUvnitr ?? tvar.prstence.first.first);
    if (kraj == null) return const [];
    return [
      for (final MapEntry(key: druh, value: v) in druhy.entries)
        DruhVOkoli(
          druh: druh,
          kmKOblasti: vzdalenostKm(tvar, v.oblast),
          lovNa1000Ha: switch (kraj.lov[druh]) {
            final kusy? => kusy / kraj.ha * 1000,
            null => null,
          },
        ),
    ]..sort((a, b) => a.kmKOblasti.compareTo(b.kmKOblasti));
  }
}

/// Nejkratší vzdálenost dvou ploch v kilometrech, 0 = překrývají se. První
/// může být i jediný bod. Hranice honitby mívá tisíce bodů, pro přesnost
/// na desetiny kilometru jich stačí pár set.
double vzdalenostKm(Polygon a, Polygon b) {
  final body = [for (final r in a.prstence) ...r];
  final krok = math.max(1, body.length ~/ 300);
  final vybrane = [for (var i = 0; i < body.length; i += krok) body[i]];
  if (vybrane.any(b.obsahuje) || b.prstence.any((r) => r.isNotEmpty && a.obsahuje(r.first))) return 0;

  const kmLat = 111.32;
  final kmLon = kmLat * math.cos(body.first.lat * math.pi / 180);
  var nejmin = double.infinity;
  for (final r in b.prstence) {
    for (var i = 0, j = r.length - 1; i < r.length; j = i++) {
      final ux = (r[i].lon - r[j].lon) * kmLon, uy = (r[i].lat - r[j].lat) * kmLat;
      final delka2 = ux * ux + uy * uy;
      for (final p in vybrane) {
        final px = (p.lon - r[j].lon) * kmLon, py = (p.lat - r[j].lat) * kmLat;
        final t = delka2 == 0 ? 0.0 : ((px * ux + py * uy) / delka2).clamp(0.0, 1.0);
        final dx = px - t * ux, dy = py - t * uy;
        nejmin = math.min(nejmin, dx * dx + dy * dy);
      }
    }
  }
  return math.sqrt(nejmin);
}

/// Druhy, které v honitbě doložil sám uživatel: zakreslil tam teritorium, nebo
/// je tam ulovil. Zná ji líp než veřejné nálezy.
Set<String> vlastniDruhy(Polygon honitba, List<Teritorium> teritoria, List<Ulovek> ulovky, {int? honitbaId}) => {
  for (final t in teritoria)
    if (vzdalenostKm(honitba, t.tvar) == 0) t.druh,
  for (final u in ulovky)
    // Zvolená honitba je spolehlivější než poloha, ta může být z místa zápisu.
    if (u.honitbaId != null
        ? u.honitbaId == honitbaId
        : u.lat != null && u.lon != null && honitba.obsahuje((lat: u.lat!, lon: u.lon!)))
      u.druh,
};

/// Načte se až při prvním použití a pak zůstane v paměti.
final vyskytProvider = FutureProvider<Vyskyt>(
  (ref) async => Vyskyt.zJson(await rootBundle.loadString('assets/vyskyt/vyskyt.json')),
);
