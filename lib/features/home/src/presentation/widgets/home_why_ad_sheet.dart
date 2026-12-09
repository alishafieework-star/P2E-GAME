import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';

class HomeWhyAdSheet extends StatelessWidget {
  const HomeWhyAdSheet({
    super.key,
    required this.title,
    required this.paragraphs,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title, confirmLabel;
  final List<String> paragraphs;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: HomeText.cardName.copyWith(color: ink)),
        for (final paragraph in paragraphs)
          Text(paragraph, style: HomeText.creator.copyWith(color: ink)),
        AppButton(
          elementId: 'home.why-ad.confirm',
          label: confirmLabel,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
