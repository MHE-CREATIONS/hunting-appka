import 'dart:io';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Po dobu stahování offline mapy nabízí přibalené styly na adrese
/// `http://127.0.0.1:…` uvnitř telefonu.
///
/// Stahování v MapLibre totiž čte styl jen přes http(s). S adresou `asset://`
/// neohlásí ani chybu a zůstane stát na nule. Mapové dlaždice se dál stahují
/// přímo ze serverů, tudy projde jen malý soubor stylu.
class StylServer {
  StylServer._(this._server);

  final HttpServer _server;

  static Future<StylServer> spust({AssetBundle? balicek}) async {
    // Jen vnitřní adresa telefonu, z Wi-Fi ani z internetu se sem nikdo nepřipojí.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((dotaz) => _odpovez(dotaz, balicek ?? rootBundle));
    return StylServer._(server);
  }

  /// Adresa přibaleného stylu, např. pro `assets/mapy/ztm.json`.
  String adresa(String cesta) => 'http://127.0.0.1:${_server.port}/$cesta';

  static Future<void> _odpovez(HttpRequest dotaz, AssetBundle balicek) async {
    final cesta = dotaz.uri.path.substring(1);
    try {
      // Nic jiného než styly map se ven nedává.
      if (!RegExp(r'^assets/mapy/\w+\.json$').hasMatch(cesta)) throw const FormatException();
      final text = await balicek.loadString(cesta);
      dotaz.response.headers.contentType = ContentType.json;
      dotaz.response.write(text);
    } on Object {
      dotaz.response.statusCode = HttpStatus.notFound;
    }
    await dotaz.response.close();
  }

  Future<void> zavri() => _server.close(force: true);
}
