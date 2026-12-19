import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../core/poloha.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../data/providers.dart';

/// Řádek čipů nad předpovědí: aktuální poloha, uložená místa a „+“.
class MeteoMistaVyber extends ConsumerWidget {
  const MeteoMistaVyber({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(meteoMistaProvider);
    final ovladac = ref.read(meteoMistaProvider.notifier);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ChoiceChip(
            avatar: const Icon(Icons.my_location, size: 18),
            label: const Text('Poloha'),
            selected: stav.vybraneId == null,
            showCheckmark: false,
            onSelected: (_) => ovladac.vyber(null),
          ),
          for (final m in stav.mista) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onLongPress: () => _upravMisto(context, ref, m),
              child: ChoiceChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(m.nazev),
                selected: stav.vybraneId == m.id,
                showCheckmark: false,
                onSelected: (_) => ovladac.vyber(m.id),
              ),
            ),
          ],
          const SizedBox(width: 8),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('Místo'),
            tooltip: 'Přidat místo pro počasí',
            onPressed: () => _pridej(context, ref),
          ),
        ],
      ),
    );
  }
}

/// Zeptá se na název a uloží místo pro počasí. Vrací true, když se uložilo.
Future<bool> ulozMistoProPocasi(
  BuildContext context,
  WidgetRef ref, {
  required double lat,
  required double lon,
  String? navrh,
}) async {
  final nazev = await _zadejNazev(
    context,
    nadpis: 'Místo pro počasí',
    vychozi: navrh ?? 'Místo ${ref.read(meteoMistaProvider).mista.length + 1}',
  );
  if (nazev == null) return false;
  ref.read(meteoMistaProvider.notifier).pridej(nazev, lat, lon);
  return true;
}

Future<String?> _zadejNazev(BuildContext context, {required String nadpis, required String vychozi}) async {
  final ovladac = TextEditingController(text: vychozi);
  final vysledek = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(nadpis),
      content: TextField(
        controller: ovladac,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Název'),
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.of(c).pop(v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Zrušit')),
        FilledButton(onPressed: () => Navigator.of(c).pop(ovladac.text), child: const Text('Uložit')),
      ],
    ),
  );
  ovladac.dispose();
  final t = vysledek?.trim();
  return t == null || t.isEmpty ? null : t;
}

Future<void> _upravMisto(BuildContext context, WidgetRef ref, MeteoMisto m) async {
  final akce = await showModalBottomSheet<String>(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(m.nazev, style: Theme.of(c).textTheme.titleLarge)),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Přejmenovat'),
            onTap: () => Navigator.of(c).pop('prejmenovat'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Smazat'),
            onTap: () => Navigator.of(c).pop('smazat'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (akce) {
    case 'prejmenovat':
      final novy = await _zadejNazev(context, nadpis: 'Přejmenovat místo', vychozi: m.nazev);
      if (novy != null) ref.read(meteoMistaProvider.notifier).prejmenuj(m.id, novy);
    case 'smazat':
      ref.read(meteoMistaProvider.notifier).smaz(m.id);
  }
}

enum _Zdroj { poloha, zarizeni, honitba, mapa }

Future<void> _pridej(BuildContext context, WidgetRef ref) async {
  final zdroj = await showModalBottomSheet<_Zdroj>(
    context: context,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text('Přidat místo pro počasí', style: Theme.of(c).textTheme.titleLarge)),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Kde právě stojím'),
            onTap: () => Navigator.of(c).pop(_Zdroj.poloha),
          ),
          ListTile(
            leading: const Icon(Icons.chair_alt_outlined),
            title: const Text('Posed nebo jiné zařízení'),
            onTap: () => Navigator.of(c).pop(_Zdroj.zarizeni),
          ),
          ListTile(
            leading: const Icon(Icons.forest_outlined),
            title: const Text('Střed honitby'),
            onTap: () => Navigator.of(c).pop(_Zdroj.honitba),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Bod na mapě'),
            subtitle: const Text('Na mapě podržte prst a zvolte Místo pro počasí'),
            onTap: () => Navigator.of(c).pop(_Zdroj.mapa),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted || zdroj == null) return;
  switch (zdroj) {
    case _Zdroj.poloha:
      if (ref.read(stavPolohyProvider) != StavPolohy.povoleno &&
          !await ref.read(stavPolohyProvider.notifier).pozadej()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Poloha není povolená')));
        }
        return;
      }
      ref.invalidate(posledniPolohaProvider);
      final p = await ref.read(posledniPolohaProvider.future);
      if (!context.mounted) return;
      if (p == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Polohu se nepodařilo zjistit')));
        return;
      }
      await ulozMistoProPocasi(context, ref, lat: p.lat, lon: p.lon);
    case _Zdroj.zarizeni:
      final seznam = ref.read(zarizeniProvider).value ?? const [];
      final z = await _vyberZeSeznamu(context, 'Zařízení', [
        for (final z in seznam) (nazev: z.nazev, popis: z.typ.nazev, ikona: z.typ.ikona, lat: z.lat, lon: z.lon),
      ]);
      if (z != null && context.mounted) await ulozMistoProPocasi(context, ref, lat: z.lat, lon: z.lon, navrh: z.nazev);
    case _Zdroj.honitba:
      final seznam = ref.read(honitbyProvider).value ?? const [];
      final h = await _vyberZeSeznamu(context, 'Honitba', [
        for (final h in seznam)
          if (h.hraniceGeojson != null)
            if (Polygon.zGeojson(h.hraniceGeojson!).obalka case final o)
              (
                nazev: h.nazev,
                popis: h.typ.nazev,
                ikona: Icons.forest_outlined,
                lat: (o.jih + o.sever) / 2,
                lon: (o.zapad + o.vychod) / 2,
              ),
      ]);
      if (h != null && context.mounted) await ulozMistoProPocasi(context, ref, lat: h.lat, lon: h.lon, navrh: h.nazev);
    case _Zdroj.mapa:
      context.go('/mapa');
  }
}

typedef _Polozka = ({String nazev, String popis, IconData ikona, double lat, double lon});

Future<_Polozka?> _vyberZeSeznamu(BuildContext context, String nadpis, List<_Polozka> polozky) {
  if (polozky.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(nadpis == 'Honitba' ? 'Žádná honitba s hranicí' : 'Žádné uložené zařízení')));
    return Future.value();
  }
  return showModalBottomSheet<_Polozka>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: Text(nadpis, style: Theme.of(c).textTheme.titleLarge)),
            for (final p in polozky)
              ListTile(
                leading: Icon(p.ikona),
                title: Text(p.nazev),
                subtitle: Text(p.popis),
                onTap: () => Navigator.of(c).pop(p),
              ),
          ],
        ),
      ),
    ),
  );
}
