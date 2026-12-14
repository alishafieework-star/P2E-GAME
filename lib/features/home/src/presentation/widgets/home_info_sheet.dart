import 'package:flutter/material.dart';
import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

/// One row of a server info sheet. [icon] and [color] are server values that
/// the caller already mapped and validated (D-494).
final class HomeInfoRow {
  const HomeInfoRow({required this.text, this.icon, this.color});

  final String text;
  final AppIconId? icon;
  final Color? color;
}

class HomeInfoSheetContent extends StatelessWidget {
  const HomeInfoSheetContent({
    super.key,
    required this.title,
    required this.rows,
    required this.confirmLabel,
    required this.onConfirm,
  });

  final String title, confirmLabel;
  final List<HomeInfoRow> rows;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ink = HomeRoles.cardName.resolve(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CollectionTokens.sectionContentGap,
      children: [
        Text(title, style: HomeText.cardName.copyWith(color: ink)),
        for (final row in rows)
          Row(
            spacing: CollectionTokens.sectionContentGap,
            children: [
              if (row.icon case final icon?)
                AssetAppIcon(icon, color: row.color ?? ink, decorative: true),
              Expanded(
                child: Text(
                  row.text,
                  textAlign: TextAlign.start,
                  style: HomeText.creator.copyWith(color: ink),
                ),
              ),
            ],
          ),
        AppButton(
          elementId: 'home.info-sheet.confirm',
          label: confirmLabel,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
