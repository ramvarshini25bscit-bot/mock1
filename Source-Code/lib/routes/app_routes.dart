import 'package:material_ui/material_ui.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const check = '/check';
  static const history = '/history';
  static const guide = '/guide';
  static const contacts = '/contacts';
  static const profile = '/profile';

  static Future<T?> push<T>(BuildContext context, Widget screen) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(builder: (_) => screen),
    );
  }
}
