import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/features/dnes/astro_grafy.dart';

void main() {
  test('průběh slunce: 145 hodnot, v poledne nad obzorem, o půlnoci pod', () {
    final v = prubehVyskySlunce(DateTime(2026, 6, 21), 50.08, 14.42);
    expect(v, hasLength(145));
    expect(v.reduce((a, b) => a > b ? a : b), closeTo(63.4, 1.0));
    expect(v.first, lessThan(0));
  });

  test('osvětlená část měsíce: nov prázdný, úplněk celý, dorůstající vpravo', () {
    const vpravo = Offset(5, 0);
    const vlevo = Offset(-5, 0);
    expect(cestaOsvetleni(10, 0, dorusta: true).contains(vpravo), isFalse);
    expect(cestaOsvetleni(10, 1, dorusta: true).contains(vlevo), isTrue);
    final ctvrt = cestaOsvetleni(10, 0.5, dorusta: true);
    expect(ctvrt.contains(vpravo), isTrue);
    expect(ctvrt.contains(vlevo), isFalse);
    final ubyvajici = cestaOsvetleni(10, 0.5, dorusta: false);
    expect(ubyvajici.contains(vlevo), isTrue);
    expect(ubyvajici.contains(vpravo), isFalse);
  });
}
