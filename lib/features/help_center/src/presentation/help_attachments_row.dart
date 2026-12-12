import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/help_attachments.dart';
import '../domain/help_models.dart';
import 'help_tokens.dart';
import 'widgets/help_parts.dart';

typedef _K = HelpTokens;
typedef _T = SettingsProfileInstanceText;

/// The picked pictures plus the Add tile (Master `20862:203181`). Used by the
/// New Ticket message step and the chat composer. Pictures only (D-477).
class HelpAttachmentsRow extends StatelessWidget {
  const HelpAttachmentsRow({
    super.key,
    required this.idPrefix,
    required this.picked,
    required this.onAdd,
    required this.onRemove,
  });

  final String idPrefix;
  final List<HelpPickedImage> picked;
  final VoidCallback? onAdd;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final surface = roles.color('Surface Container/High');
    return Wrap(
      spacing: _K.attachGap,
      runSpacing: _K.attachGap,
      children: [
        for (final (i, p) in picked.indexed)
          HelpAttachmentTile(
            key: ValueKey('$idPrefix.file.${p.attachment.id}'),
            bytes: p.bytes,
            name: p.attachment.name,
            removeLabel: s.helpAttachRemove,
            removeGlyph: const AssetAppIcon(AppIconId.close, decorative: true),
            surface: surface,
            onRemove: () => onRemove(i),
          ),
        if (picked.length < HelpAttachmentLimits.maxFiles)
          HelpAttachmentAdd(
            key: ValueKey('$idPrefix.add'),
            label: s.helpAttachAdd,
            glyph: const AssetAppIcon(AppIconId.attachFile, decorative: true),
            surface: surface,
            labelStyle: _T
                .inviteNote(persian: persian)
                .copyWith(color: roles.onSurfaceVariant),
            onPressed: onAdd,
          ),
      ],
    );
  }
}
