import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/core/hranice.dart';

Polygon _ctverec(double x0, double y0, double x1, double y1, {bool bodNaHrane = false}) => Polygon([
  [
    (lat: y0, lon: x0),
    (lat: y0, lon: x1),
    // Soused může mít na společné hraně lomový bod navíc.
    if (bodNaHrane) (lat: (y0 + y1) / 2, lon: x1),
    (lat: y1, lon: x1),
    (lat: y1, lon: x0),
  ],
]);

void main() {
  test('společná hranice sousedních honiteb se najde jednou', () {
    final useky = rozdelHranice({
      1: _ctverec(15.00, 49.00, 15.01, 49.01, bodNaHrane: true),
      2: _ctverec(15.01, 49.00, 15.02, 49.01),
    });
    final spolecne = useky.where((u) => u.spolecna).toList();
    expect(spolecne, hasLength(1));
    expect(spolecne.single.honitbaA, 1);
    expect(spolecne.single.honitbaB, 2);
    expect(spolecne.single.body.every((b) => (b.lon - 15.01).abs() < 1e-9), isTrue);
    // Vlastní hranice mají obě honitby.
    expect(useky.where((u) => !u.spolecna).map((u) => u.honitbaA).toSet(), {1, 2});
  });

  test('honitby bez dotyku nemají společnou hranici', () {
    final useky = rozdelHranice({1: _ctverec(15.00, 49.00, 15.01, 49.01), 2: _ctverec(15.03, 49.00, 15.04, 49.01)});
    expect(useky.any((u) => u.spolecna), isFalse);
  });
}
