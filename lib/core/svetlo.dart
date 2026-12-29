/// Nejbližší změna světla: svítání, východ, západ nebo soumrak.
library;

import 'astro/slunce.dart';
import 'cas.dart';

enum SvetelnaUdalost {
  svitani('Svítání'),
  vychod('Východ'),
  zapad('Západ'),
  soumrak('Soumrak');

  const SvetelnaUdalost(this.nazev);
  final String nazev;
}

/// Čtyři sluneční časy jednoho dne a událost, která nastane nejdřív.
class Svetlo {
  const Svetlo({required this.casy, required this.dalsi, required this.zbyva, required this.zitra});

  /// Časy (UTC) ve stálém pořadí. Null = událost ten den nenastane.
  final Map<SvetelnaUdalost, DateTime?> casy;
  final SvetelnaUdalost? dalsi;
  final Duration? zbyva;

  /// Dnešní soumrak už byl, časy jsou zítřejší.
  final bool zitra;

  /// „Svítání za 6 h 17 min“
  String get popis {
    if (dalsi == null) return 'Slunce teď nevychází ani nezapadá';
    final m = zbyva!.inMinutes;
    // Pevná mezera, aby jednotka nezůstala sama na dalším řádku.
    final kolik = m >= 60 ? '${m ~/ 60}\u00a0h ${m % 60}\u00a0min' : '$m\u00a0min';
    return '${zitra ? 'Zítřejší svítání' : dalsi!.nazev} za $kolik';
  }
}

Svetlo svetloK(DateTime ted, double lat, double lon) {
  Map<SvetelnaUdalost, DateTime?> casy(DateTime den) {
    final s = vypoctiSlunce(den, lat, lon);
    return {
      SvetelnaUdalost.svitani: s.obcanskyUsvit,
      SvetelnaUdalost.vychod: s.vychod,
      SvetelnaUdalost.zapad: s.zapad,
      SvetelnaUdalost.soumrak: s.obcanskySoumrak,
    };
  }

  final den = ceskyDen(ted);
  for (final (zitra, c) in [(false, casy(den)), (true, casy(posunDen(den, 1)))]) {
    for (final MapEntry(key: udalost, value: cas) in c.entries) {
      if (cas != null && cas.isAfter(ted)) {
        return Svetlo(casy: c, dalsi: udalost, zbyva: cas.difference(ted), zitra: zitra);
      }
    }
  }
  return Svetlo(casy: casy(den), dalsi: null, zbyva: null, zitra: false);
}
