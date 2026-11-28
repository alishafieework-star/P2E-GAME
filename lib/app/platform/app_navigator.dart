import 'package:flutter/widgets.dart';

/// The root navigator created with the app router.
abstract final class AppNavigator {
  static GlobalKey<NavigatorState>? root;

  static BuildContext? get current => root?.currentContext;
}
