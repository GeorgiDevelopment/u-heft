import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// So hoch wird ein Sheet höchstens – darüber bleibt immer sichtbar, dass es über der Seite liegt.
const appSheetMaxHeightFactor = 0.9;

/// Alle Bottom-Sheets der App: mit Griff, nie höher als [appSheetMaxHeightFactor] des Bildschirms und nach unten
/// wegwischbar. Inhalt mit [AppSheetBody] aufbauen.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: BoxConstraints(
    // Die übliche Breite auf Tablets – eigene `constraints` ersetzen sonst auch diese Grenze.
    maxWidth: 640,
    maxHeight: MediaQuery.sizeOf(context).height * appSheetMaxHeightFactor,
  ),
  builder: builder,
);

/// Aufbau eines Sheets: Der Kopf bleibt stehen, nur [child] scrollt, wenn der Platz nicht reicht. So lässt sich das
/// Sheet immer am Griff und am Kopf wegwischen – auch auf kleinen Bildschirmen, mit großer Schrift und Tastatur.
class AppSheetBody extends StatelessWidget {
  const new({required this.child, super.key, this.header, this.edgeToEdge = false});

  final Widget? header;
  final Widget child;

  /// Ohne seitlichen Rand, z. B. für Listen, die ihren Rand selbst mitbringen.
  final bool edgeToEdge;

  @override
  Widget build(BuildContext context) {
    final side = edgeToEdge ? 0.0 : Gap.page;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header case final header?) Padding(padding: EdgeInsets.fromLTRB(side, 0, side, Gap.s), child: header),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(side, 0, side, Gap.l + MediaQuery.viewInsetsOf(context).bottom),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
