import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'package:mygame_p2e/shared/widgets/settings_source_identity.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_account_instances.g.dart';
import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

typedef _M = SettingsProfileInstanceMetrics;
typedef _PreviewPaint = ({Color surface, Color title, Color tile});

class SettingsThemePicker extends StatelessWidget {
  const SettingsThemePicker({
    super.key,
    required this.heading,
    required this.system,
    required this.dark,
    required this.light,
  });

  final String heading, system, dark, light;

  @override
  Widget build(BuildContext context) {
    final skin = SkinTheme.of(context);
    final roles = skin.valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final labelStyle = SettingsProfileInstanceText.inviteSection(
      persian: persian,
    );
    _PreviewPaint previewPaint(Brightness brightness) {
      final colors = skin.valuesFor(brightness);
      return (
        surface: colors.color('Surface/Base'),
        title: colors.color('On Surface/Muted'),
        tile: colors.surfaceContainerHigh,
      );
    }

    final darkPreview = previewPaint(Brightness.dark);
    final lightPreview = previewPaint(Brightness.light);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _M.bioGap,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: _M.inviteLabelInset,
          ),
          child: Semantics(
            header: true,
            child: Text(
              heading,
              style: labelStyle.copyWith(
                color: roles.color('On Surface/Variant'),
              ),
            ),
          ),
        ),
        accountInstanceIdentity(
          context,
          elementId: 'account.appearance.theme',
          componentId: 'account.settings-theme-picker',
          sourceNode: '23168:229434',
          rawName: 'Theme Picker',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _M.inviteStatsGap,
            children: [
              for (final (id, label, selected, first, second) in [
                ('system', system, false, darkPreview, lightPreview),
                ('dark', dark, true, darkPreview, null),
                ('light', light, false, lightPreview, null),
              ])
                Expanded(
                  child: Semantics(
                    checked: selected,
                    enabled: false,
                    inMutuallyExclusiveGroup: true,
                    label: label,
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsetsDirectional.all(
                          _M.inviteStatsGap,
                        ),
                        decoration: BoxDecoration(
                          color: roles.color('Surface Container/Low'),
                          borderRadius: BorderRadiusDirectional.circular(
                            _M.preferenceRadius,
                          ),
                          border: Border.all(
                            color: selected
                                ? SettingsProfileInstanceColors
                                      .appearanceSelected
                                : roles.color('Outline/Variant'),
                            width: selected
                                ? _M.settingsChoiceBorder
                                : SettingsAccountInstanceMetrics.dividerExtent,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: _M.themeOptionGap,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadiusDirectional.circular(
                                _M.settingsChoiceRadius,
                              ),
                              child: CustomPaint(
                                painter: _ThemePreview(
                                  first,
                                  second,
                                  mirrored: persian,
                                ),
                                child: const SizedBox(
                                  height: _M.themePreviewHeight,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: _M.themeOptionLabelBottom,
                              ),
                              child: Wrap(
                                spacing: _M.inviteStatsGap,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  AppRadioMark(
                                    elementId:
                                        'account.appearance.theme.$id.mark',
                                    selected: selected,
                                  ),
                                  Text(
                                    label,
                                    style: labelStyle.copyWith(
                                      color: roles.onSurfaceBase,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The Figma preview is a drawing of simple shapes. Its split is physical.
class _ThemePreview extends CustomPainter {
  const _ThemePreview(this.first, this.second, {required this.mirrored});

  final _PreviewPaint first;
  final _PreviewPaint? second;

  /// The FA frames mirror the whole miniature (title bar, tiles, accent and
  /// the dark/light split) in RTL.
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    // PHYSICAL: the miniature is drawn in absolute coordinates; RTL mirrors
    // the whole drawing explicitly below.
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.scale(size.width / _M.themePreviewWidth, 1);
    final surface = Rect.fromLTWH(0, 0, _M.themePreviewWidth, size.height);
    final paint = Paint();
    void shape(Rect rect, double radius, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint..color = color,
      );
    }

    void layer(_PreviewPaint colors, Rect clip) {
      canvas.save();
      canvas.clipRect(clip);
      canvas.drawRect(surface, paint..color = colors.surface);
      shape(
        const Rect.fromLTWH(
          _M.themePreviewTop,
          _M.themePreviewTop,
          _M.themePreviewTitleWidth,
          _M.themePreviewTitleHeight,
        ),
        _M.themePreviewTitleRadius,
        colors.title,
      );
      shape(
        const Rect.fromLTWH(
          _M.themePreviewTop,
          _M.themePreviewCardTop,
          _M.themePreviewCardWidth,
          _M.themePreviewCardHeight,
        ),
        _M.themePreviewCardRadius,
        colors.tile,
      );
      for (final start in [_M.themePreviewTop, _M.themePreviewTileSecond]) {
        shape(
          Rect.fromLTWH(
            start,
            _M.themePreviewTileTop,
            _M.themePreviewTileWidth,
            _M.themePreviewTileHeight,
          ),
          _M.themePreviewTileRadius,
          colors.tile,
        );
      }
      canvas.restore();
    }

    if (second case final other?) {
      layer(first, Rect.fromLTWH(0, 0, _M.themePreviewHalf, size.height));
      layer(
        other,
        Rect.fromLTWH(_M.themePreviewHalf, 0, _M.themePreviewHalf, size.height),
      );
    } else {
      layer(first, surface);
    }
    const accent = Rect.fromLTWH(
      _M.themePreviewAccentStart,
      _M.themePreviewAccentTop,
      _M.themePreviewAccentWidth,
      _M.themePreviewAccentHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        accent,
        const Radius.circular(_M.themePreviewAccentRadius),
      ),
      Paint()
        ..shader = SettingsProfileInstanceGradients.achievementAggregate
            .createShader(accent, textDirection: TextDirection.ltr),
    );
  }

  @override
  bool shouldRepaint(_ThemePreview oldDelegate) =>
      oldDelegate.first != first ||
      oldDelegate.second != second ||
      oldDelegate.mirrored != mirrored;
}
