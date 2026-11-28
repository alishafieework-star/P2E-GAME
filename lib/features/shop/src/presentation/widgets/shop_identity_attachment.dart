import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

/// Source field appearance with a native-file action instead of an editable URL.
class ShopIdentityAttachment extends StatelessWidget {
  const ShopIdentityAttachment({
    super.key,
    required this.label,
    required this.controller,
    this.onChoose,
  });
  final String label;
  final TextEditingController controller;
  final VoidCallback? onChoose;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    value: controller.text,
    enabled: onChoose != null,
    child: PressAction(
      onPressed: onChoose,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: ExcludeFocus(
            child: AppTextField(
              elementId: 'shop.physical.field.idphoto',
              label: label,
              options: FieldInputOptions(
                controller: controller,
                readOnly: true,
                enabled: onChoose != null,
                showSupporting: false,
                wrapHint: true,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
