import 'package:flutter/painting.dart';

/// Status colours for chips and amounts, El-Bazar style. Each is dark enough
/// to be read as text, and is also used at 10% opacity as the chip background,
/// which gives the light tints of the design (statusOk, statusWait, ...).
abstract final class EbStatus {
  /// Done, delivered, paid, money in.
  static const ok = Color(0xFF1E7B45);

  /// Waiting, in progress, medium priority.
  static const wait = Color(0xFF8A5A00);

  /// Failed, cancelled, high priority, money out.
  static const bad = Color(0xFFB3261E);

  /// Information, new, replied.
  static const info = Color(0xFF0E7C90);

  /// Closed, unknown, everything else.
  static const off = Color(0xFF66605C);
}
