import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../core/poloha.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../data/providers.dart';

/// Tlačítko s názvem místa (jako v aplikacích počasí); otevře výběr míst.
class MistoTlacitko extends ConsumerWidget {
  const MistoTlacitko({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
    final barvy = Theme.of(context).colorScheme;
    return Material(
      color: barvy.surfaceContainerHigh,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _vyberMista(context, ref),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(vybrane == null ? Icons.my_location : Icons.place_outlined, size: 20, color: barvy.primary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  vybrane?.nazev ?? 'Moje poloha',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.expand_more, color: barvy.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _vyberMista(BuildContext context, WidgetRef ref) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (c) => Consumer(
    builder: (c, ref, _) {
      final stav = ref.watch(meteoMistaProvider);
      final ovladac = ref.read(meteoMistaProvider.notifier);
      final barvy = Theme.of(c).colorScheme;
      Widget polozka({
        required IconData ikona,
        required String nazev,
        required bool vybrano,
        required VoidCallback onTap,
        VoidCallback? onUprava,
      }) => ListTile(
        leading: Icon(ikona, color: vybrano ? barvy.primary : null),
        title: Text(nazev, style: TextStyle(fontWeight: vybrano ? FontWeight.w700 : null)),
        trailing: onUprava == null
            ? null
            : IconButton(tooltip: 'Upravit', icon: const Icon(Icons.more_vert), onPressed: onUprava),
        selected: vybrano,
        onTap: onTap,
      );
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text('Místo pro počasí', style: Theme.of(c).textTheme.titleLarge)),
              polozka(
                ikona: Icons.my_location,
                nazev: 'Moje poloha',
                vybrano: stav.vybraneId == null,
                onTap: () {
                  ovladac.vyber(null);
                  Navigator.of(c).pop();
                },
              ),
              for (final m in stav.mista)
                polozka(
                  ikona: Icons.place_outlined,
                  nazev: m.nazev,
                  vybrano: stav.vybraneId == m.id,
                  onTap: () {
                    ovladac.vyber(m.id);
                    Navigator.of(c).pop();
                  },
                  onUprava: () => _upravMisto(c, ref, m),
                ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Přidat místo'),
                onTap: () async {
                  Navigator.of(c).pop();
                  await _pridej(context, ref);
                },
              ),
            ],
          ),
        ),
      );
    },
  ),
);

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
