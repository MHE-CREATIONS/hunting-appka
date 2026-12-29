import 'package:material_ui/material_ui.dart';

import 'barvy_stavu.dart';
import 'mhe_barvy.dart';

/// Tři motivy aplikace. Výchozí je tmavý, protože aplikace se hodně používá
/// za šera a v noci.
enum Motiv {
  tmavy('Tmavý', 'Výchozí. Lesní zelená a slonová kost.'),
  nocni('Noční červený', 'Jen červená na černé. Nekazí vidění ve tmě.'),
  denni('Denní', 'Světlý, pro jasné denní světlo.');

  const Motiv(this.nazev, this.popis);

  final String nazev;
  final String popis;
}

abstract final class Pisma {
  static const rozhrani = 'NotoSans';
  static const nadpisy = 'NotoSerifDisplay';

  /// Inter Thin jen pro velká čísla od 48 px, jednou na obrazovce.
  static const velkaCisla = 'InterThin';
}

/// Zaoblení rohů. Vzhled je záměrně hranatý: žádné velké rádiusy ani ovály.
/// Kulaté zůstává jen to, co je kulaté svou podstatou: body v mapě,
/// tlačítko polohy, kompas a fáze měsíce.
abstract final class Zaobleni {
  /// Karty, dialogy a vysouvací panely.
  static const karta = BorderRadius.all(Radius.circular(6));

  /// Horní rohy panelu vysunutého zespodu.
  static const panel = BorderRadius.vertical(top: Radius.circular(6));

  /// Tlačítka, vstupní pole, filtry a přepínače.
  static const prvek = BorderRadius.all(Radius.circular(4));

  /// Věkový štítek zvěře (1. rok, 2. rok, Do 2 let).
  static const stitek = BorderRadius.all(Radius.circular(3));

  /// Drobnosti: štítky, vzorky barev a pruhy grafů.
  static const drobny = BorderRadius.all(Radius.circular(2));

  static const tvarKarty = RoundedRectangleBorder(borderRadius: karta);
  static const tvarPrvku = RoundedRectangleBorder(borderRadius: prvek);
}

/// Minimální velikost dotykového cíle (ovládání v rukavicích).
const double minDotyk = 56;

ThemeData motivPro(Motiv motiv) => switch (motiv) {
  Motiv.tmavy => _postav(
    jas: Brightness.dark,
    stavy: BarvyStavu.tmave,
    barvy: const ColorScheme(
      brightness: Brightness.dark,
      primary: MheBarvy.okerSvetly,
      onPrimary: MheBarvy.pozadiTmave,
      primaryContainer: MheBarvy.zvyraznenaPlocha,
      onPrimaryContainer: MheBarvy.textTmavy,
      secondary: MheBarvy.vedlejsiText,
      onSecondary: MheBarvy.pozadiTmave,
      secondaryContainer: MheBarvy.zvyraznenaPlocha,
      onSecondaryContainer: MheBarvy.textTmavy,
      tertiary: MheBarvy.okerSvetly,
      onTertiary: MheBarvy.pozadiTmave,
      error: MheBarvy.chybaTmava,
      onError: MheBarvy.pozadiTmave,
      surface: MheBarvy.pozadiTmave,
      onSurface: MheBarvy.textTmavy,
      onSurfaceVariant: MheBarvy.vedlejsiText,
      surfaceContainerLowest: MheBarvy.pozadiTmave,
      surfaceContainerLow: MheBarvy.plochaTlumena,
      surfaceContainer: MheBarvy.plochaTmava,
      surfaceContainerHigh: MheBarvy.plochaTmava,
      surfaceContainerHighest: MheBarvy.zvyraznenaPlocha,
      outline: MheBarvy.obrys,
      outlineVariant: MheBarvy.delici,
      inverseSurface: MheBarvy.textTmavy,
      onInverseSurface: MheBarvy.pozadiTmave,
      shadow: Colors.black,
    ),
  ),
  Motiv.nocni => _postav(
    jas: Brightness.dark,
    stavy: BarvyStavu.nocni,
    barvy: const ColorScheme(
      brightness: Brightness.dark,
      primary: NocniBarvy.akcent,
      onPrimary: NocniBarvy.pozadi,
      primaryContainer: NocniBarvy.plochaVyssi,
      onPrimaryContainer: NocniBarvy.text,
      secondary: NocniBarvy.vedlejsiText,
      onSecondary: NocniBarvy.pozadi,
      secondaryContainer: NocniBarvy.plochaVyssi,
      onSecondaryContainer: NocniBarvy.text,
      tertiary: NocniBarvy.akcent,
      onTertiary: NocniBarvy.pozadi,
      error: NocniBarvy.akcent,
      onError: NocniBarvy.pozadi,
      surface: NocniBarvy.pozadi,
      onSurface: NocniBarvy.text,
      onSurfaceVariant: NocniBarvy.vedlejsiText,
      surfaceContainerLowest: NocniBarvy.pozadi,
      surfaceContainerLow: NocniBarvy.plocha,
      surfaceContainer: NocniBarvy.plocha,
      surfaceContainerHigh: NocniBarvy.plocha,
      surfaceContainerHighest: NocniBarvy.plochaVyssi,
      outline: NocniBarvy.okraj,
      outlineVariant: NocniBarvy.okraj,
      inverseSurface: NocniBarvy.plochaVyssi,
      onInverseSurface: NocniBarvy.text,
      shadow: Colors.black,
    ),
  ),
  Motiv.denni => _postav(
    jas: Brightness.light,
    stavy: BarvyStavu.denni,
    barvy: const ColorScheme(
      brightness: Brightness.light,
      primary: MheBarvy.lesniZelena,
      onPrimary: MheBarvy.slonovaKost,
      primaryContainer: MheBarvy.svetlaPlochaVyssi,
      onPrimaryContainer: MheBarvy.lesniZelena,
      secondary: MheBarvy.okerTmavy,
      onSecondary: MheBarvy.slonovaKost,
      secondaryContainer: MheBarvy.svetlaPlochaVyssi,
      onSecondaryContainer: MheBarvy.lesniZelena,
      tertiary: MheBarvy.okerTmavy,
      onTertiary: MheBarvy.slonovaKost,
      error: MheBarvy.chybaSvetla,
      onError: MheBarvy.slonovaKost,
      surface: MheBarvy.slonovaKost,
      onSurface: MheBarvy.lesniZelena,
      onSurfaceVariant: MheBarvy.vedlejsiTextSvetly,
      surfaceContainerLowest: MheBarvy.slonovaKost,
      surfaceContainerLow: MheBarvy.svetlaPlocha,
      surfaceContainer: MheBarvy.svetlaPlocha,
      surfaceContainerHigh: MheBarvy.svetlaPlocha,
      surfaceContainerHighest: MheBarvy.svetlaPlochaVyssi,
      outline: Color(0xFF8C968E),
      outlineVariant: MheBarvy.svetlaPlochaVyssi,
      inverseSurface: MheBarvy.lesniZelena,
      onInverseSurface: MheBarvy.slonovaKost,
      shadow: Colors.black,
    ),
  ),
};

ThemeData _postav({required Brightness jas, required ColorScheme barvy, required BarvyStavu stavy}) {
  final zaklad = ThemeData(useMaterial3: true, brightness: jas, colorScheme: barvy, fontFamily: Pisma.rozhrani);
  final text = zaklad.textTheme;
  TextStyle nadpis(TextStyle? s) =>
      (s ?? const TextStyle()).copyWith(fontFamily: Pisma.nadpisy, fontWeight: FontWeight.w400);

  return zaklad.copyWith(
    extensions: [stavy],
    scaffoldBackgroundColor: barvy.surface,
    // Texty rozhraní 15–17 px (manuál 16–18 px; menší kvůli hustotě obrazovek).
    textTheme: text.copyWith(
      displaySmall: nadpis(text.displaySmall),
      headlineLarge: nadpis(text.headlineLarge),
      headlineMedium: nadpis(text.headlineMedium),
      headlineSmall: nadpis(text.headlineSmall),
      titleLarge: nadpis(text.titleLarge),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 17, height: 1.35),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, height: 1.4),
      titleMedium: text.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      labelLarge: text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: barvy.surface,
      foregroundColor: barvy.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: nadpis(text.titleLarge).copyWith(color: barvy.onSurface, fontSize: 24),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: barvy.surfaceContainer,
      indicatorColor: barvy.surfaceContainerHighest,
      indicatorShape: Zaobleni.tvarPrvku,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) =>
            IconThemeData(size: 28, color: s.contains(WidgetState.selected) ? barvy.primary : barvy.onSurfaceVariant),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: Pisma.rozhrani,
          fontSize: 13,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? barvy.primary : barvy.onSurfaceVariant,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: barvy.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: Zaobleni.tvarKarty,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(minDotyk, minDotyk),
        textStyle: const TextStyle(fontFamily: Pisma.rozhrani, fontSize: 17, fontWeight: FontWeight.w700),
        shape: Zaobleni.tvarPrvku,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(minDotyk, minDotyk),
        foregroundColor: barvy.onSurface,
        side: BorderSide(color: barvy.outline),
        textStyle: const TextStyle(fontFamily: Pisma.rozhrani, fontSize: 17, fontWeight: FontWeight.w600),
        shape: Zaobleni.tvarPrvku,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(minDotyk, minDotyk), shape: Zaobleni.tvarPrvku),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(minDotyk, minDotyk))),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: barvy.primary,
      foregroundColor: barvy.onPrimary,
      shape: Zaobleni.tvarKarty,
      sizeConstraints: const BoxConstraints.tightFor(width: 64, height: 64),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: minDotyk + 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      titleTextStyle: const TextStyle(fontFamily: Pisma.rozhrani, fontSize: 17),
      iconColor: barvy.primary,
      textColor: barvy.onSurface,
      subtitleTextStyle: TextStyle(fontFamily: Pisma.rozhrani, fontSize: 14, color: barvy.onSurfaceVariant),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: barvy.surfaceContainer,
      modalBackgroundColor: barvy.surfaceContainer,
      shape: const RoundedRectangleBorder(borderRadius: Zaobleni.panel),
      showDragHandle: true,
      dragHandleColor: barvy.outline,
    ),
    dialogTheme: DialogThemeData(backgroundColor: barvy.surfaceContainer, shape: Zaobleni.tvarKarty),
    datePickerTheme: const DatePickerThemeData(
      shape: Zaobleni.tvarKarty,
      dayShape: WidgetStatePropertyAll(Zaobleni.tvarPrvku),
      yearShape: WidgetStatePropertyAll(Zaobleni.tvarPrvku),
    ),
    timePickerTheme: const TimePickerThemeData(
      shape: Zaobleni.tvarKarty,
      hourMinuteShape: Zaobleni.tvarPrvku,
      dayPeriodShape: Zaobleni.tvarPrvku,
    ),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(Zaobleni.tvarPrvku)),
    ),
    popupMenuTheme: const PopupMenuThemeData(shape: Zaobleni.tvarKarty),
    progressIndicatorTheme: const ProgressIndicatorThemeData(borderRadius: Zaobleni.drobny),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: Zaobleni.tvarPrvku,
      backgroundColor: barvy.surfaceContainerHighest,
      contentTextStyle: TextStyle(fontFamily: Pisma.rozhrani, fontSize: 16, color: barvy.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      fillColor: barvy.surfaceContainerLow,
      border: const OutlineInputBorder(borderRadius: Zaobleni.prvek),
      enabledBorder: OutlineInputBorder(
        borderRadius: Zaobleni.prvek,
        borderSide: BorderSide(color: barvy.outline),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: Zaobleni.tvarPrvku,
      backgroundColor: barvy.surfaceContainerLow,
      selectedColor: barvy.surfaceContainerHighest,
      labelStyle: TextStyle(fontFamily: Pisma.rozhrani, fontSize: 15, color: barvy.onSurface),
      side: BorderSide(color: barvy.outline),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    ),
    dividerTheme: DividerThemeData(color: barvy.outlineVariant, space: 1),
  );
}
