/// Rychlá Fourierova transformace čtvercové mřížky (strana je mocnina dvou).
/// Potřebuje ji výpočet proudění větru přes terén.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Transformuje mřížku [re] + i·[im] o straně [n] na místě. Při [zpet] počítá
/// inverzní transformaci včetně dělení počtem bodů.
void fourier2d(Float64List re, Float64List im, int n, {bool zpet = false}) {
  assert(n > 0 && n & (n - 1) == 0, 'Strana mřížky musí být mocnina dvou.');
  final radekRe = Float64List(n), radekIm = Float64List(n);
  // Nejdřív řádky (krok 1), pak sloupce (krok n).
  for (final (krok, skok) in [(1, n), (n, 1)]) {
    for (var r = 0; r < n; r++) {
      for (var i = 0, p = r * skok; i < n; i++, p += krok) {
        radekRe[i] = re[p];
        radekIm[i] = im[p];
      }
      _fourier1d(radekRe, radekIm, zpet);
      for (var i = 0, p = r * skok; i < n; i++, p += krok) {
        re[p] = radekRe[i];
        im[p] = radekIm[i];
      }
    }
  }
}

/// Cooleyho–Tukeyho algoritmus.
void _fourier1d(Float64List re, Float64List im, bool zpet) {
  final n = re.length;
  // Přeházení prvků podle obráceného pořadí bitů v indexu.
  for (var i = 1, j = 0; i < n; i++) {
    var bit = n >> 1;
    for (; j & bit != 0; bit >>= 1) {
      j ^= bit;
    }
    j ^= bit;
    if (i < j) {
      final a = re[i], b = im[i];
      re[i] = re[j];
      im[i] = im[j];
      re[j] = a;
      im[j] = b;
    }
  }
  for (var delka = 2; delka <= n; delka <<= 1) {
    final uhel = (zpet ? 2 : -2) * math.pi / delka;
    final krokRe = math.cos(uhel), krokIm = math.sin(uhel);
    final pul = delka >> 1;
    for (var zacatek = 0; zacatek < n; zacatek += delka) {
      var wRe = 1.0, wIm = 0.0;
      for (var k = zacatek; k < zacatek + pul; k++) {
        final bRe = re[k + pul] * wRe - im[k + pul] * wIm;
        final bIm = re[k + pul] * wIm + im[k + pul] * wRe;
        re[k + pul] = re[k] - bRe;
        im[k + pul] = im[k] - bIm;
        re[k] += bRe;
        im[k] += bIm;
        final dalsi = wRe * krokRe - wIm * krokIm;
        wIm = wRe * krokIm + wIm * krokRe;
        wRe = dalsi;
      }
    }
  }
  if (zpet) {
    for (var i = 0; i < n; i++) {
      re[i] /= n;
      im[i] /= n;
    }
  }
}
