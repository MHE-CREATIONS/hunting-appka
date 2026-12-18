import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Pojistka pro spodní lištu: když Flutter nedostane od systému výšku
/// navigační lišty Androidu (stalo se na Samsungu S25), zeptá se na ni přímo
/// a doplní okraj, aby se lišta aplikace nepřekrývala se systémovými tlačítky.
class SpodniOkraj extends StatefulWidget {
  const SpodniOkraj({super.key, required this.child});

  final Widget child;

  @override
  State<SpodniOkraj> createState() => _SpodniOkrajState();
}

class _SpodniOkrajState extends State<SpodniOkraj> with WidgetsBindingObserver {
  static const _kanal = MethodChannel('huntxp/okno');
  double _systemovy = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _zjisti();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _zjisti();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _zjisti();
  }

  Future<void> _zjisti() async {
    try {
      final dp = await _kanal.invokeMethod<double>('spodniOkraj');
      if (mounted && dp != null && dp != _systemovy) setState(() => _systemovy = dp);
    } on MissingPluginException {
      // Testy a jiné platformy než Android.
    } on PlatformException {
      // Necháme okraj, který hlásí Flutter.
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.viewPadding.bottom + 1 >= _systemovy) return widget.child;
    return MediaQuery(
      data: mq.copyWith(
        padding: mq.padding.copyWith(bottom: _systemovy),
        viewPadding: mq.viewPadding.copyWith(bottom: _systemovy),
      ),
      child: widget.child,
    );
  }
}
