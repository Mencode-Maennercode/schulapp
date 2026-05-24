import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 900;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 900;

  static bool isSmartBoard(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  static EdgeInsets horizontalPadding(BuildContext context) {
    final width = screenWidth(context);
    if (width >= 1200) return const EdgeInsets.symmetric(horizontal: 60);
    if (width >= 900) return const EdgeInsets.symmetric(horizontal: 40);
    if (width >= 600) return const EdgeInsets.symmetric(horizontal: 24);
    return const EdgeInsets.symmetric(horizontal: 16);
  }

  static int gridColumns(BuildContext context) {
    final width = screenWidth(context);
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    if (width >= 600) return 3;
    return 2;
  }

  static double fontSize(BuildContext context, {
    double mobile = 14,
    double tablet = 16,
    double desktop = 18,
    double smartBoard = 22,
  }) {
    final width = screenWidth(context);
    if (width >= 1200) return smartBoard;
    if (width >= 900) return desktop;
    if (width >= 600) return tablet;
    return mobile;
  }
}
