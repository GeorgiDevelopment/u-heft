import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/domain/time/age.dart';

/// Heutiges Datum – in Tests überschreibbar. Features nutzen nie `DateTime.now()`.
final todayProvider = Provider<DateTime>((ref) => today());
