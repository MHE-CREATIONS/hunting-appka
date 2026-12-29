import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/doby_lovu.dart';
import 'package:lovecka_appka/features/doby_lovu/osa_roku.dart';

List<DobaLovu> _lzeLovit(DateTime d) => dobyLovu.where((p) => p.lzeLovit(d)).toList();
List<String> _dnes(DateTime d) => _lzeLovit(d).map((p) => p.nazev).toList();

void main() {
  setUpAll(() => initializeDateFormatting('cs'));

  test('srnec 1. 5. – 30. 9.', () {
    final srnec = dobyLovu.firstWhere((p) => p.nazev == 'Srnec obecný, srnec');
    expect(srnec.lzeLovit(DateTime(2026, 4, 30)), isFalse);
    expect(srnec.lzeLovit(DateTime(2026, 5, 1)), isTrue);
    expect(srnec.lzeLovit(DateTime(2026, 9, 30, 23)), isTrue);
    expect(srnec.lzeLovit(DateTime(2026, 10, 1)), isFalse);
  });

  test('období přes Nový rok (jelen 1. 7. – 31. 1.)', () {
    final jelen = dobyLovu.firstWhere((p) => p.nazev == 'Jelen evropský, jelen');
    expect(jelen.lzeLovit(DateTime(2027, 1, 31)), isTrue);
    expect(jelen.lzeLovit(DateTime(2027, 2, 1)), isFalse);
    expect(jelen.lzeLovit(DateTime(2026, 7, 1)), isTrue);
    expect(jelen.obdobiK(DateTime(2026, 11, 28))!.konecPro(DateTime(2026, 11, 28)), DateTime(2027, 1, 31));
  });

  test('konec února včetně přestupného roku', () {
    final liska = dobyLovu.firstWhere((p) => p.druh == 'Liška obecná');
    expect(liska.lzeLovit(DateTime(2027, 2, 28)), isTrue);
    expect(liska.lzeLovit(DateTime(2027, 3, 1)), isFalse);
    expect(liska.lzeLovit(DateTime(2028, 2, 29)), isTrue);
    expect(liska.obdobi.first.text, '1. 7. – konec února');
  });

  test('dočasná pravidla § 2a končí 31. 3. 2030', () {
    expect(_dnes(DateTime(2030, 3, 31)), contains('Srnec obecný, zvěř do 2 let'));
    expect(_dnes(DateTime(2030, 4, 1)), isNot(contains('Srnec obecný, zvěř do 2 let')));
    final kamzik2029 = _lzeLovit(DateTime(2029, 12, 15)).where((p) => p.druh == 'Kamzík horský');
    final kamzik2030 = _lzeLovit(DateTime(2030, 12, 15)).where((p) => p.druh == 'Kamzík horský');
    expect(kamzik2029, hasLength(1));
    expect(kamzik2030, isEmpty);
    expect(_lzeLovit(DateTime(2030, 11, 15)).where((p) => p.druh == 'Kamzík horský'), hasLength(1));
  });

  test('krocan má dvě období', () {
    final krocan = dobyLovu.firstWhere((p) => p.nazev == 'Krocan divoký, krocan');
    expect(krocan.lzeLovit(DateTime(2027, 4, 1)), isTrue);
    expect(krocan.lzeLovit(DateTime(2027, 5, 1)), isFalse);
    expect(krocan.textObdobi, '1. 10. – 31. 12. a 15. 3. – 15. 4.');
  });

  test('28. 11. 2026: přehled dneška', () {
    final dnes = _dnes(DateTime(2026, 11, 28));
    expect(
      dnes,
      containsAll(['Prase divoké, všechny kategorie', 'Zajíc polní', 'Kachna divoká', 'Srnec obecný, srna']),
    );
    expect(dnes, isNot(contains('Srnec obecný, srnec')));
    expect(dnes, isNot(contains('Holub hřivnáč')));
  });

  test('ikony kategorií místo slov', () {
    List<KategorieLovu> ikony(String druh) => dobyLovu.firstWhere((p) => p.druh == druh).ikonyKategorii;
    const vsechny = [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade];
    for (final druh in ['Jelenec běloocasý', 'Kamzík horský', 'Koza bezoárová', 'Prase divoké']) {
      expect(ikony(druh), vsechny, reason: druh);
    }
    expect(ikony('Liška obecná'), isEmpty);
    // Žádná kategorie z tabulky nesmí zůstat bez ikony.
    for (final p in dobyLovu.where((p) => p.kategorie != null)) {
      expect(p.ikonyKategorii, isNotEmpty, reason: p.nazev);
      expect(p.ikonyKategorii, isNot(contains(KategorieLovu.vse)), reason: p.nazev);
    }
  });

  test('pruh na ose mysliveckého roku', () {
    // Zimní období je v jednom kuse, celoroční přes celou osu.
    expect(usekyRoku(const Obdobi(1, 7, 31, 1)), [(3 / 12, 10 / 12)]);
    expect(usekyRoku(const Obdobi.celorocne()), [(0.0, 1.0)]);
    // Krocan 15. 3. – 15. 4. přechází přes 1. duben.
    expect(usekyRoku(const Obdobi(15, 3, 15, 4)), hasLength(2));
  });
}
