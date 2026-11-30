import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

enum GamesTourProgressSize { compact, regular, mission }

/// Display-ready Tour-Tip content. The tour coordinator owns copy and motion.
class GamesTourMessage extends StatelessWidget {
  const GamesTourMessage({
    super.key,
    required this.title,
    required this.body,
    required this.step,
    required this.count,
    required this.progressSize,
    required this.skipLabel,
    required this.nextLabel,
    required this.onSkip,
    required this.onNext,
    this.elementPrefix = 'tour.games',
    this.sourceNodeId,
  });

  final String title, body, skipLabel, nextLabel;
  final int step, count;
  final GamesTourProgressSize progressSize;
  final VoidCallback onSkip;
  final VoidCallback? onNext;
  final String elementPrefix;
  final String? sourceNodeId;

  @override
  Widget build(BuildContext context) {
    final compactDots = progressSize == GamesTourProgressSize.compact;
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    Widget action(Widget button) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.textScalerOf(context)
            .scale(GamesComponentMetrics.tourActionHeight),
      ),
      child: button,
    );
    return ElementIdentity(
      elementId: '$elementPrefix.message',
      runtimeLocator: UiIdentityScope.resolve(context),
      componentId: 'tour.message',
      structureRef: 'tour.message',
      fileKey: 'fIJ70UuEUkL93YMFsNeket',
      variantId: sourceNodeId ?? (compactDots ? '23115:80785' : '23115:85077'),
      componentSetId: null,
      rawSetName: 'Tour-Tip',
      rawVariantName: compactDots ? 'Games' : 'Game',
      variants: {'progressSize': progressSize.name},
      declared: {'step': step, 'count': count},
      resolved: const {'padding': GamesComponentMetrics.tourTipPadding},
      child: Material(
        color: roles.surfaceContainerBase,
        borderRadius: BorderRadiusDirectional.circular(
          GamesComponentMetrics.tourTipRadius,
        ),
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsetsDirectional.all(
            GamesComponentMetrics.tourTipPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  style: GamesComponentText.tourTitle.copyWith(
                    color: roles.onSurfaceEmphasis,
                  ),
                ),
              ),
              const SizedBox(height: GamesComponentMetrics.tourBodyGap),
              Text(
                body,
                style: GamesComponentText.tourBody.copyWith(
                  color: roles.onSurfaceBase,
                ),
              ),
              const SizedBox(height: GamesComponentMetrics.tourFooterGap),
              LayoutBuilder(
                builder: (context, constraints) => Row(
                  key: ValueKey('$elementPrefix.footer'),
                  children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Row(
                              key: ValueKey('$elementPrefix.progress'),
                              mainAxisSize: MainAxisSize.min,
                              spacing: GamesComponentMetrics.tourDotGap,
                              children: [
                                for (var index = 0; index < count; index++)
                                  SizedBox(
                                    width: index == step
                                        ? GamesComponentMetrics.tourDotActive
                                        : compactDots
                                        ? GamesComponentMetrics.tourDotCompact
                                        : GamesComponentMetrics.tourDotRegular,
                                    height: GamesComponentMetrics.tourDotHeight,
                                    child: CustomPaint(
                                      painter: _ProgressPaint(
                                        color: index <= step
                                            ? roles.actionAccent
                                            : roles.surfaceContainerHigh,
                                        outset:
                                            progressSize ==
                                                GamesTourProgressSize.mission
                                            ? MissionTourSources.dotPaintOutset
                                            : 0,
                                      ),
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: GamesComponentMetrics.tourDotGap),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            constraints.maxWidth -
                            GamesComponentMetrics.tourDotActive -
                            GamesComponentMetrics.tourDotGap,
                      ),
                      child: Wrap(
                        key: ValueKey('$elementPrefix.actions'),
                        alignment: WrapAlignment.end,
                        spacing: GamesComponentMetrics.tourDotGap,
                        runSpacing: GamesComponentMetrics.tourDotGap,
                        children: [
                          action(
                            AppButton(
                              elementId: '$elementPrefix.skip',
                              label: skipLabel,
                              size: AppButtonSize.small,
                              backgroundColor: roles.surfaceContainerLow,
                              foregroundColor: roles.onSurfaceBase,
                              onPressed: onSkip,
                            ),
                          ),
                          action(
                            AppButton(
                              elementId: '$elementPrefix.next',
                              label: nextLabel,
                              size: AppButtonSize.small,
                              tone: AppButtonTone.accent,
                              onPressed: onNext,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressPaint extends CustomPainter {
  const _ProgressPaint({required this.color, required this.outset});
  final Color color;
  final double outset;

  @override
  void paint(Canvas canvas, Size size) {
    // Source strokes extend horizontally beyond their auto-layout slots.
    final bounds = Rect.fromLTRB(-outset, 0, size.width + outset, size.height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bounds,
        Radius.circular(GamesComponentMetrics.tourDotHeight / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ProgressPaint oldDelegate) =>
      oldDelegate.color != color || oldDelegate.outset != outset;
}
