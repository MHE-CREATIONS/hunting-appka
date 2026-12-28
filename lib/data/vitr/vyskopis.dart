/// Výška terénu a porostu z výškopisu ČÚZK: DMR 5G (holý terén) a DMP 1G
/// (povrch i s lesem a stavbami). Rozdíl obou je výška porostu.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'oblast.dart';

const _n = OblastVetru.bodu;

/// Výšky v mřížce území po řádcích od severu, v metrech.
class Vyskopis {
  const Vyskopis(this.teren, this.porost);

  final Float32List teren;
  final Float32List porost;

  /// Úsporný zápis do souboru: terén na decimetry, porost na metry (196 kB).
  Uint8List doBajtu() {
    final b = ByteData(_n * _n * 3);
    for (var i = 0; i < _n * _n; i++) {
      b.setInt16(i * 2, (teren[i] * 10).round(), Endian.little);
      b.setUint8(_n * _n * 2 + i, porost[i].round());
    }
    return b.buffer.asUint8List();
  }

  static Vyskopis? zBajtu(Uint8List bajty) {
    if (bajty.length != _n * _n * 3) return null;
    final b = ByteData.sublistView(bajty);
    final teren = Float32List(_n * _n), porost = Float32List(_n * _n);
    for (var i = 0; i < _n * _n; i++) {
      teren[i] = b.getInt16(i * 2, Endian.little) / 10;
      porost[i] = b.getUint8(_n * _n * 2 + i).toDouble();
    }
    return Vyskopis(teren, porost);
  }
}

class VyskopisKlient {
  VyskopisKlient({http.Client? klient}) : _http = klient ?? http.Client();

  final http.Client _http;

  static Uri adresa(OblastVetru o, String model) =>
      Uri.https('ags.cuzk.gov.cz', '/arcgis2/rest/services/$model/ImageServer/exportImage', {
        'bbox': '${o.zapadX},${o.severY - o.strana},${o.zapadX + o.strana},${o.severY}',
        'bboxSR': '3857',
        'imageSR': '3857',
        'size': '$_n,$_n',
        'format': 'tiff',
        'pixelType': 'F32',
        // Komprese ČÚZK (LZW) tahle data nezmenší, naopak.
        'compression': 'None',
        'interpolation': 'RSP_BilinearInterpolation',
        'f': 'image',
      });

  /// Null = území leží mimo Českou republiku a výškopis pro něj není.
  Future<Vyskopis?> stahni(OblastVetru o) async {
    final (dmr, dmp) = await (_model(o, 'dmr5g'), _model(o, 'dmp1g')).wait;
    return zModelu(dmr, dmp);
  }

  Future<Float32List> _model(OblastVetru o, String model) async {
    final r = await _http.get(adresa(o, model)).timeout(const Duration(seconds: 40));
    if (r.statusCode != 200) throw http.ClientException('ČÚZK: HTTP ${r.statusCode}');
    return ctiTiff(r.bodyBytes);
  }

  /// Za hranicí státu má výškopis nulu. Když chybí víc než polovina území,
  /// vrací null, menší část doplní nejbližší známou výškou.
  static Vyskopis? zModelu(Float32List dmr, Float32List dmp) {
    bool chybi(double v) => !(v > 50 && v < 2000);
    if (dmr.where(chybi).length > dmr.length / 2) return null;
    final teren = Float32List.fromList(dmr), porost = Float32List(_n * _n);
    for (var i = 0; i < teren.length; i++) {
      // Vyšší než 45 m bývají stožáry a dráty, ne stromy.
      if (!chybi(dmr[i]) && !chybi(dmp[i])) porost[i] = math.min(math.max(dmp[i] - dmr[i], 0), 45);
    }
    _dopln(teren, chybi);
    return Vyskopis(teren, porost);
  }

  /// Projde mřížku tam a zpátky a prázdným buňkám dá průměr známých sousedů.
  static void _dopln(Float32List h, bool Function(double) chybi) {
    while (h.any(chybi)) {
      for (final pozpatku in [false, true]) {
        for (var k = 0; k < h.length; k++) {
          final i = pozpatku ? h.length - 1 - k : k;
          if (!chybi(h[i])) continue;
          final x = i % _n;
          var soucet = 0.0, pocet = 0;
          for (final s in [if (x > 0) i - 1, if (x < _n - 1) i + 1, i - _n, i + _n]) {
            if (s < 0 || s >= h.length || chybi(h[s])) continue;
            soucet += h[s];
            pocet++;
          }
          if (pocet > 0) h[i] = soucet / pocet;
        }
      }
    }
  }
}

/// Přečte jednokanálový TIFF s 32bitovými desetinnými čísly, jak ho posílá
/// ČÚZK: bez komprese, po dlaždicích nebo pruzích.
Float32List ctiTiff(Uint8List soubor) {
  final b = ByteData.sublistView(soubor);
  if (soubor.length < 8 || b.getUint16(0) != 0x4949 || b.getUint16(2, Endian.little) != 42) {
    throw const FormatException('ČÚZK neposlal výškopis.');
  }
  int u16(int p) => b.getUint16(p, Endian.little);
  int u32(int p) => b.getUint32(p, Endian.little);

  // Značky souboru: číslo → hodnoty (typ 3 = 16 bitů, 4 = 32 bitů).
  final znacky = <int, List<int>>{};
  final adresar = u32(4);
  for (var i = 0; i < u16(adresar); i++) {
    final p = adresar + 2 + i * 12;
    final typ = u16(p + 2), pocet = u32(p + 4);
    if (typ != 3 && typ != 4) continue;
    final velikost = typ == 3 ? 2 : 4;
    final data = pocet * velikost <= 4 ? p + 8 : u32(p + 8);
    znacky[u16(p)] = [for (var k = 0; k < pocet; k++) typ == 3 ? u16(data + k * 2) : u32(data + k * 4)];
  }
  int hodnota(int znacka, int vychozi) => znacky[znacka]?.first ?? vychozi;

  final sirka = hodnota(256, 0), vyska = hodnota(257, 0);
  final podporovany = hodnota(258, 0) == 32 && hodnota(339, 1) == 3 && hodnota(277, 1) == 1 && hodnota(259, 1) == 1;
  if (sirka != _n || vyska != _n || !podporovany) throw const FormatException('Nečekaný formát výškopisu.');

  final dlazdiceS = hodnota(322, sirka), dlazdiceV = hodnota(323, hodnota(278, vyska));
  final zacatky = znacky[324] ?? znacky[273]!;
  final naRadek = (sirka / dlazdiceS).ceil();
  final vysledek = Float32List(sirka * vyska);
  for (var d = 0; d < zacatky.length; d++) {
    final x0 = d % naRadek * dlazdiceS, y0 = d ~/ naRadek * dlazdiceV;
    for (var y = 0; y < dlazdiceV && y0 + y < vyska; y++) {
      for (var x = 0; x < dlazdiceS && x0 + x < sirka; x++) {
        vysledek[(y0 + y) * sirka + x0 + x] = b.getFloat32(zacatky[d] + (y * dlazdiceS + x) * 4, Endian.little);
      }
    }
  }
  return vysledek;
}
