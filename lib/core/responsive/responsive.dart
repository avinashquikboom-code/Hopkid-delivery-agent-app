import 'package:material_ui/material_ui.dart';

class Responsive {
  Responsive._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 768;

  static double horizontalPadding(double width) {
    if (width >= 768) return 24;
    if (width < 360) return 12;
    return 16;
  }

  /// Single readable column on tablets and large screens.
  static double maxContentWidth(double width) => width > 680 ? 680 : width;
}
