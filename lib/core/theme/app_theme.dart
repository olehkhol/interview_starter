import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final light = ThemeData(colorSchemeSeed: Colors.indigo);
  static final dark = ThemeData(
    colorSchemeSeed: Colors.indigo,
    brightness: Brightness.dark,
  );
}
