import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';

ThemeData buildTheme(Brightness brightness) {
  // Hell: „fidelity“ hält das Heftgelb kräftig. Dunkel würde es damit grelle
  // gelbe Flächen neben dunklen Standardfarben geben (schlecht lesbar) –
  // „tonalSpot“ liefert dort ein stimmiges, kontrastreiches Schema.
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.heftYellow,
    brightness: brightness,
    dynamicSchemeVariant: brightness == Brightness.dark
        ? DynamicSchemeVariant.tonalSpot
        : DynamicSchemeVariant.fidelity,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: brightness);
  // Feste Rollen – Bildschirme wählen nur die Rolle, nie Größe oder Gewicht.
  final text = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
    titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    labelMedium: base.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
  );
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      // Seitentitel überall gleich groß – neben dem Zurück-Pfeil wie auf Startseiten der Tabs.
      titleTextStyle: text.headlineSmall?.copyWith(fontSize: 26, fontWeight: FontWeight.w700, color: scheme.onSurface),
      toolbarHeight: 64,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      // Unterstrich statt Rahmen: Das schwebende Label bleibt in der Fläche statt auf der Kante.
      border: const UnderlineInputBorder(borderRadius: AppRadius.control, borderSide: BorderSide.none),
      focusedBorder: UnderlineInputBorder(
        borderRadius: AppRadius.control,
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
    ),
  );
}

/// Radien – Bildschirme nutzen nur diese Werte.
abstract final class AppRadius {
  static const card = BorderRadius.all(Radius.circular(20));
  static const button = BorderRadius.all(Radius.circular(16));
  static const control = BorderRadius.all(Radius.circular(14));
  static const small = BorderRadius.all(Radius.circular(8));
  static const pill = BorderRadius.all(Radius.circular(999));
}

/// Abstände – Seitenrand 16, sonst 4/8/12/16/24.
abstract final class Gap {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const page = 16.0;
}

extension AppThemeText on ThemeData {
  /// Nebentext (Datum, Erläuterung in einer Zeile).
  TextStyle? get muted => textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant);
}

/// Farben und Texte für den Untersuchungsstatus – nie nur Farbe, immer
/// auch Icon und Text (Barrierefreiheit).
class StatusStyle {
  const new(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static StatusStyle of(ExamStatus s, ColorScheme scheme) {
    final dark = scheme.brightness == Brightness.dark;
    Color c(int light, int darkVal) => Color(dark ? darkVal : light);
    return switch (s) {
      ExamStatus.done => StatusStyle('Erledigt', Icons.check_circle_rounded, c(0xFF2E7D32, 0xFF81C784)),
      ExamStatus.declined => StatusStyle('Nicht gewünscht', Icons.do_not_disturb_on_outlined, scheme.outline),
      ExamStatus.planned => StatusStyle('Termin geplant', Icons.event_available_rounded, c(0xFF1565C0, 0xFF90CAF9)),
      ExamStatus.due => StatusStyle('Jetzt fällig', Icons.notifications_active_rounded, c(0xFFE65100, 0xFFFFB74D)),
      ExamStatus.overdue => StatusStyle('Überfällig', Icons.error_rounded, c(0xFFC62828, 0xFFEF9A9A)),
      // Ob sie wirklich ausgefallen ist, wissen wir nicht – nur dass nichts eingetragen ist.
      ExamStatus.missed => StatusStyle('Nicht eingetragen', Icons.remove_circle_outline_rounded, scheme.outline),
      ExamStatus.upcoming => StatusStyle('Demnächst', Icons.schedule_rounded, c(0xFF6A5300, 0xFFE8C34A)),
      ExamStatus.later => StatusStyle('Später', Icons.more_horiz_rounded, scheme.outline),
    };
  }
}
