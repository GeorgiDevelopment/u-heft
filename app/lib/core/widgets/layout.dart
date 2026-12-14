import 'package:flutter/widgets.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// Innenabstand scrollender Listen: Seitenrand und unten Platz für Systemleiste/Home-Indikator,
/// damit das letzte Element immer antippbar bleibt.
EdgeInsets listPadding(BuildContext context, {double top = Gap.s, double bottom = Gap.xl}) =>
    EdgeInsets.fromLTRB(Gap.page, top, Gap.page, bottom + MediaQuery.paddingOf(context).bottom);
