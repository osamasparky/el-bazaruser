import 'package:material_ui/material_ui.dart';

const AlwaysScrollableScrollPhysics defaultScrollPhysics =
    AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics());

const EdgeInsets defaultPadding = EdgeInsets.symmetric(horizontal: 10);
const EdgeInsets defaultPaddingAll = EdgeInsets.all(10);
const Duration defaultDuration = Duration(milliseconds: 250);
BorderRadius defaultRadius = BorderRadius.circular(Corners.med);
BorderRadius defaultRadiusOnlyTop = const BorderRadius.only(
  topLeft: Radius.circular(5),
  topRight: Radius.circular(5),
);

BorderRadius defaultRadiusPercentage = const BorderRadius.only(
  topRight: Radius.circular(5),
  bottomLeft: Radius.circular(5),
);

class AppDefaults {
  const AppDefaults._();
  static const appName = 'ElBazar';
  static const defErrorMsg = 'Something went wrong';
}

class DefImgSize {
  const DefImgSize._();

  static const Size todaysDeaImgSize = Size(750, 300);
  static const Size featureImgSize = Size(420, 170);
  static const Size sliderImgSize = Size(750, 300);
}

class AppLayout {
  const AppLayout._();

  static const double maxMobile = 600.0;
  static const double maxTab = 1200.0;
}

class Times {
  const Times._();

  static const Duration fastest = Duration(milliseconds: 150);
  static const fast = Duration(milliseconds: 250);
  static const medium = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 700);
  static const slower = Duration(milliseconds: 1000);
}

class Insets {
  const Insets._();

  /// 4 px
  static const double xs = 4;

  /// 8 px
  static const double sm = 8;

  /// 12 px
  static const double med = 10;

  /// 16 px
  static const double lg = 16;

  /// 32 px
  static const double xl = 32;

  /// 40 px
  static const double offset = 40;

  /// uses [med] as default padding (10 px)
  static const padAll = EdgeInsets.all(med);

  /// uses [med] as horizontal padding (10 px)
  static const padH = EdgeInsets.symmetric(horizontal: med);

  /// uses [med] as vertical padding (10 px)
  static const padV = EdgeInsets.symmetric(vertical: med);

  static EdgeInsets padSym([double v = 0, double h = 0]) =>
      EdgeInsets.symmetric(vertical: v, horizontal: h);

  static padOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      );
}

class Corners {
  const Corners._();

  /// 8
  static const BorderRadius smBorder = BorderRadius.all(smRadius);
  static const double sm = 8;
  static const Radius smRadius = Radius.circular(sm);

  /// 14
  static const BorderRadius medBorder = BorderRadius.all(medRadius);
  static const double med = 14;
  static const Radius medRadius = Radius.circular(med);

  /// 22
  static const BorderRadius lgBorder = BorderRadius.all(lgRadius);
  static const double lg = 22;
  static const Radius lgRadius = Radius.circular(lg);
}

class LocalPath {
  const LocalPath._();

  static String androidDownloadDir = '/storage/emulated/0/Download/';
}
