import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  static const radiusSm = 12.0;
  static const radiusMd = 20.0;
  static const radiusLg = 28.0;
  static const radiusXl = 36.0;
  static const radiusPill = 999.0;

  static const iconSm = 18.0;
  static const iconMd = 22.0;
  static const iconLg = 26.0;
  static const iconXl = 32.0;

  static const gridGap = 16.0;
  static const bannerHeight = 180.0;
  static const navHeight = 84.0;

  static const pagePadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: lg,
  );
  static const sectionPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
  static const cardPadding = EdgeInsets.all(lg);
  static const chipPadding = EdgeInsets.symmetric(horizontal: md, vertical: sm);
  static const inputPadding = EdgeInsets.symmetric(horizontal: lg, vertical: md);
  static const bottomSheetPadding = EdgeInsets.fromLTRB(lg, lg, lg, xxxl);
}
