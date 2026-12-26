/// Jak se honitba kreslí na mapě: barva a tvar hranice.
library;

import 'package:material_ui/material_ui.dart';

import '../core/geo.dart';
import 'databaze.dart';

/// Barvy hranic honiteb. Dobře viditelné na mapě, ortofotu i ve tmě.
const barvyHoniteb = <Color>[
  Color(0xFFCE9240), // okr MHE
  Color(0xFF4FC3F7), // modrá
  Color(0xFFE57373), // červená
  Color(0xFFAED581), // zelená
  Color(0xFFBA68C8), // fialová
  Color(0xFFFFF176), // žlutá
  Color(0xFFFF8A65), // oranžová
  Color(0xFFF5F5F5), // bílá
];

/// Barva honitby: zvolená, jinak podle pořadí, aby se sousedé lišili.
Color barvaHonitby(Honitba h, List<Honitba> vsechny) {
  if (h.barva != null) return Color(h.barva!);
  final poradi = vsechny.indexWhere((x) => x.id == h.id);
  return barvyHoniteb[(poradi < 0 ? 0 : poradi) % barvyHoniteb.length];
}

String hexBarvy(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

final _tvary = Expando<Polygon>();

extension TvarHonitby on Honitba {
  /// Hranice jako polygon, null = honitba hranici nemá. Hranice mívá tisíce
  /// bodů, proto se z textu rozebere jen jednou a drží se, dokud žije záznam.
  Polygon? get tvar {
    final text = hraniceGeojson;
    return text == null ? null : _tvary[this] ??= Polygon.zGeojson(text);
  }
}
