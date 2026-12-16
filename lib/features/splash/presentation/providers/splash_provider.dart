import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Configurable splash duration so production uses an unhurried brand reveal
/// while automated widget tests can override it cleanly.
final splashDurationProvider = Provider<Duration>((ref) {
  return const Duration(milliseconds: 2600);
});
