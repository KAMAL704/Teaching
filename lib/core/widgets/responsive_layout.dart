import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

enum ScreenSizeClass { mobile, tablet, desktop }

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  static ScreenSizeClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.tabletBreakpoint) return ScreenSizeClass.desktop;
    if (width >= AppConstants.mobileBreakpoint) return ScreenSizeClass.tablet;
    return ScreenSizeClass.mobile;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppConstants.mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    final sizeClass = of(context);
    switch (sizeClass) {
      case ScreenSizeClass.desktop:
        return desktop;
      case ScreenSizeClass.tablet:
        return tablet ?? desktop;
      case ScreenSizeClass.mobile:
        return mobile;
    }
  }
}

