import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

class MissionTapSurface extends StatelessWidget {
  const MissionTapSurface({super.key, required this.child, this.onPressed});
  final Widget child;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => PressAction(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: child,
  );
}
