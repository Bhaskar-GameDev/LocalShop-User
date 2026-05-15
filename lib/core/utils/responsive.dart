import 'package:flutter/widgets.dart';

class Responsive {
  const Responsive._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double referenceWidth = 375.0;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isMobile(BuildContext context) => width(context) < mobileBreakpoint;
  static bool isTablet(BuildContext context) =>
      width(context) >= mobileBreakpoint && width(context) < tabletBreakpoint;
  static bool isDesktop(BuildContext context) => width(context) >= tabletBreakpoint;

  static double scale(BuildContext context, double size) {
    return (width(context) / referenceWidth) * size;
  }

  static double sw(BuildContext context, double percent) {
    return width(context) * percent;
  }

  static double sh(BuildContext context, double percent) {
    return height(context) * percent;
  }

  static int productColumns(BuildContext context) {
    final w = width(context);
    if (w >= 1200) return 5;
    if (w >= 900) return 4;
    if (w >= 600) return 3;
    return 2;
  }

  static double productCardWidth(BuildContext context) {
    final w = width(context);
    if (w >= 600) return 220;
    return 165;
  }
}
