import 'package:flutter/painting.dart';

/// El-Bazar design tokens, version 3.1. Same file for UserApp and VendorApp.
abstract final class EbColors {
  static const cyan = Color(0xFF1EBCD9);
  static const pink = Color(0xFFF5A3EB);
  static const gold = Color(0xFFF5B000);
  static const ink = Color(0xFF2B2B2B);
  static const inkSoft = Color(0xFF66605C);
  static const ground = Color(0xFFFFFFFF);
  static const ivory = Color(0xFFF9F3E8);
  static const onInk = Color(0xFFFFFFFF);
  static const line = Color(0xFFECE8E6);
  static const controlLine = Color(0xFF8B8683);
  static const cyanTint = Color(0xFFDDF5FA);
  static const pinkTint = Color(0xFFFDE8FB);
  static const goldTint = Color(0xFFFDF3E3);
  static const cyanWash = Color(0xFFF1FBFD);
  static const cyanChart = Color(0xFFBDEAF3);
  static const navOpen = Color(0xFFF3EEE6);
  static const statusOk = Color(0xFFDDF3E4);
  static const statusWait = Color(0xFFFDF0CC);
  static const statusBad = Color(0xFFFBE1DF);
  static const statusOff = Color(0xFFF0ECE6);
  static const danger = Color(0xFFB3261E);
}

abstract final class EbSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s6 = 24;
  static const double s10 = 40;
  static const double s14 = 56;
}

abstract final class EbRadius {
  static const double sm = 14;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 32;
  static const double pill = 999;
}
