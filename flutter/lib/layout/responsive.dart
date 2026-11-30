import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Shared layout tokens for TV / desktop / mobile web.
class R {
  R._();

  static Size sizeOf(BuildContext context) => MediaQuery.sizeOf(context);

  static bool isPhone(BuildContext context) => sizeOf(context).width < 600;

  static bool isCompact(BuildContext context) => sizeOf(context).width < 900;

  /// Touch-first surfaces (Flutter web on phone/tablet width).
  static bool isMobileWeb(BuildContext context) => kIsWeb && isCompact(context);

  static double pagePad(BuildContext context) {
    final w = sizeOf(context).width;
    if (w < 600) return 16;
    if (w < 900) return 28;
    return 48;
  }

  static double sectionGap(BuildContext context) => isPhone(context) ? 10 : 14;

  static double brandSize(BuildContext context) => isPhone(context) ? 28 : 40;

  static double heroTitleSize(BuildContext context) => isPhone(context) ? 28 : (isCompact(context) ? 34 : 40);

  static double heroHeight(BuildContext context) {
    final h = sizeOf(context).height;
    if (isPhone(context)) return (h * 0.34).clamp(200.0, 280.0);
    if (isCompact(context)) return (h * 0.38).clamp(240.0, 360.0);
    return (h * 0.42).clamp(280.0, 480.0);
  }

  static double posterWidth(BuildContext context) => isPhone(context) ? 112 : (isCompact(context) ? 128 : 140);

  static double posterHeight(BuildContext context) => posterWidth(context) * 1.5;

  static double railHeight(BuildContext context) => posterHeight(context) + (isPhone(context) ? 48 : 58);

  static double galleryExtent(BuildContext context) => isPhone(context) ? 132 : (isCompact(context) ? 148 : 156);

  static double controlHeight(BuildContext context) => isPhone(context) ? 44 : 50;

  static EdgeInsets railPadding(BuildContext context) {
    final pad = pagePad(context);
    return EdgeInsets.symmetric(horizontal: pad);
  }

  static EdgeInsets galleryPadding(BuildContext context) {
    final pad = pagePad(context);
    return EdgeInsets.fromLTRB(pad, 0, pad, 8);
  }
}
