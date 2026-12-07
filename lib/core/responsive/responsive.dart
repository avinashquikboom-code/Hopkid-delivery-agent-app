import 'package:material_ui/material_ui.dart';

class Responsive {
  Responsive._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 768;

  static double horizontalPadding(double width) {
    if (width >= 1024) return 32;
    if (width >= 768) return 24;
    if (width < 360) return 12;
    return 16;
  }

  static double maxContentWidth(double width) {
    if (width >= 1100) return 960;
    return width;
  }
}
