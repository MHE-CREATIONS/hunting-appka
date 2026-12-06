import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';
import '../mapa/mapa_stav.dart';

/// Vyhledání honitby v evidenci NLI podle názvu nebo kódu a její uložení.
Future<void> hledatHonitbu(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _HledatHonitbu(),
);

class _HledatHonitbu extends ConsumerStatefulWidget {
  const _HledatHonitbu();

  @override
  ConsumerState<_HledatHonitbu> createState() => _HledatHonitbuState();
}

class _HledatHonitbuState extends ConsumerState<_HledatHonitbu> {
  final _pole = TextEditingController();
  Timer? _odklad;
  List<NavrhHonitby> _vysledky = const [];
  bool _hledam = false;
  String? _ukladam;
  String? _chyba;
  int _dotaz = 0;

  @override
  void dispose() {
    _odklad?.cancel();
    _pole.dispose();
    super.dispose();
  }

  void _zmena(String text) {
    _odklad?.cancel();
    _odklad = Timer(const Duration(milliseconds: 400), () => _hledej(text));
  }

  Future<void> _hledej(String text) async {
    final dotaz = ++_dotaz;
    setState(() {
      _hledam = true;
      _chyba = null;
    });
    try {
      final v = await ref.read(nliKlientProvider).hledej(text);
      if (!mounted || dotaz != _dotaz) return;
      setState(() => _vysledky = v);
    } on Exception {
      if (mounted && dotaz == _dotaz) setState(() => _chyba = 'Vyhledávání NLI teď nefunguje. Zkontrolujte internet.');
    } finally {
      if (mounted && dotaz == _dotaz) setState(() => _hledam = false);
    }
  }

  Future<void> _uloz(NavrhHonitby n) async {
    setState(() {
      _ukladam = n.kod;
      _chyba = null;
    });
    try {
      final d = await ref.read(nliKlientProvider).stahniHonitbu(n.kod, nazev: n.nazev);
      await ref.read(databazeProvider).ulozHonitbuZNli(d);
      if (!mounted) return;
      final zprava = ScaffoldMessenger.of(context);
      ref.read(cilMapyProvider.notifier).ukaz(d.tvar.obalka);
      Navigator.pop(context);
      GoRouter.of(context).go('/mapa');
      zprava.showSnackBar(SnackBar(content: Text('Honitba ${d.nazev} je uložená a bude vidět i bez signálu.')));
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _ukladam = null;
          _chyba = e is ChybaNli ? e.zprava : 'Hranici se nepodařilo stáhnout. Zkontrolujte internet.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Najít honitbu', style: text.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: _pole,
                  autofocus: true,
                  onChanged: _zmena,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _hledej,
                  decoration: InputDecoration(
                    labelText: 'Název nebo kód honitby',
                    hintText: 'např. Ivančice nebo CZ6208110007',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _hledam
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : null,
                  ),
                ),
                if (_chyba != null) ...[
                  const SizedBox(height: 8),
                  Text(_chyba!, style: text.bodyLarge?.copyWith(color: barvy.error)),
                ],
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final n in _vysledky)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          minTileHeight: 64,
                          leading: const Icon(Icons.forest_outlined),
                          title: Text(n.nazev.isEmpty ? n.kod : n.nazev),
                          subtitle: Text(n.kod),
                          trailing: _ukladam == n.kod
                              ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.bookmark_add_outlined),
                          enabled: _ukladam == null,
                          onTap: () => _uloz(n),
                        ),
                      if (!_hledam && _vysledky.isEmpty && _pole.text.trim().length >= 2 && _chyba == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('Nic nenalezeno.', style: text.bodyLarge),
                        ),
                    ],
                  ),
                ),
                Text(
                  'Klepnutím se honitba uloží do telefonu i s přesnou hranicí a údaji uživatele z NLI.',
                  style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
