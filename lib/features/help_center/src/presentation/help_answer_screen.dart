import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/formatting/dates.dart';
import '../../../../shared/navigation/app_locations.dart';
import '../../../../shared/navigation/open_app_link.dart';
import '../../../../shared/widgets/page_back_app_bar.dart';

import 'package:mygame_p2e/shared/tokens/generated/settings_profile_instances.g.dart';

import '../application/help_content.dart';
import '../application/help_providers.dart';
import 'help_center_screen.dart' show helpDepartmentLabel;
import 'help_tickets.dart';
import 'help_tokens.dart';
import 'widgets/help_parts.dart';

typedef _K = HelpTokens;
typedef _T = SettingsProfileInstanceText;

enum _Vote { none, helpful, notHelpful }

/// Answer page (Figma `20457:180104`): breadcrumb, steps, shortcut, note, the
/// Helpful prompt and related answers. Content comes from the server (D-184).
class HelpAnswerScreen extends ConsumerStatefulWidget {
  const HelpAnswerScreen({super.key, required this.articleId});
  final String articleId;

  @override
  ConsumerState<HelpAnswerScreen> createState() => _HelpAnswerScreenState();
}

class _HelpAnswerScreenState extends ConsumerState<HelpAnswerScreen> {
  _Vote _vote = _Vote.none;

  Future<void> _send(bool helpful) async {
    setState(() => _vote = helpful ? _Vote.helpful : _Vote.notHelpful);
    try {
      await ref
          .read(helpRepositoryProvider)
          ?.sendFeedback(widget.articleId, helpful: helpful);
    } on Object {
      // The vote is a hint, never a business outcome; losing it is harmless.
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final roles = SkinTheme.of(context).valuesFor(Theme.of(context).brightness);
    final persian = Directionality.of(context) == TextDirection.rtl;
    final locale = Localizations.localeOf(context).languageCode;
    final article = ref.watch(
      helpArticleProvider((locale: locale, id: widget.articleId)),
    );
    TextStyle emphasis(TextStyle t) =>
        t.copyWith(color: roles.onSurfaceEmphasis);
    TextStyle variant(TextStyle t) => t.copyWith(color: roles.onSurfaceVariant);
    return Theme(
      data: Theme.of(context)
          .copyWith(scaffoldBackgroundColor: roles.color('Surface/Base')),
      child: PageScaffold(
        elementId: 'help.answer.page',
        layout: PageScaffoldLayout.viewport,
        appBar: PageBackAppBar(
          elementId: 'help.answer.app-bar',
          configuration: BackAppBar.backOnly(
            back: AppBarAction(
              label: s.shellBack,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        child: article.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: _K.sectionGap,
              children: [
                Text(s.helpFailed),
                AppButton(
                  elementId: 'help.answer.retry',
                  label: s.helpRetry,
                  onPressed: () => ref.invalidate(helpArticleProvider),
                ),
              ],
            ),
          ),
          data: (a) => SingleChildScrollView(
            padding: const EdgeInsetsDirectional.only(
              start: _K.pageInset,
              end: _K.pageInset,
              bottom: _K.pageInset * 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _K.sectionGap,
              children: [
                Text(
                  '${s.helpTitle} › '
                  '${helpDepartmentLabel(s, a.summary.department)} › '
                  '${a.summary.topic}',
                  style: variant(_T.inviteNote(persian: persian)),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    a.summary.title,
                    style: emphasis(_T.pageTitle(persian: persian)),
                  ),
                ),
                Text(
                  [
                    s.helpUpdated(
                      formatMediumDate(a.updatedAt, languageCode: locale),
                    ),
                    s.helpMinutesRead(a.minutesToRead),
                    if (a.helpfulCount > 0) s.helpHelpfulCount(a.helpfulCount),
                  ].join(' · '),
                  style: variant(_T.inviteNote(persian: persian)),
                ),
                Text(a.intro, style: emphasis(_T.bioLabel(persian: persian))),
                if (a.steps.isNotEmpty)
                  _card(
                    roles.surfaceContainerBase,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _K.cardPadding,
                      children: [
                        for (var i = 0; i < a.steps.length; i++)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: _K.rowGap,
                            children: [
                              Container(
                                width: _K.stepNumber,
                                height: _K.stepNumber,
                                decoration: BoxDecoration(
                                  color: roles.color('Surface Container/High'),
                                  borderRadius:
                                      BorderRadiusDirectional.circular(
                                        _K.stepNumberRadius,
                                      ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${i + 1}',
                                  style: emphasis(
                                    _T.inviteStepNumber(persian: persian),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 2,
                                  children: [
                                    Text(
                                      a.steps[i].title,
                                      style: emphasis(
                                        _T.bioLabel(persian: persian),
                                      ),
                                    ),
                                    Text(
                                      a.steps[i].body,
                                      style: variant(
                                        _T.inviteNote(persian: persian),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                if (a.shortcut != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppButton(
                      elementId: 'help.answer.shortcut',
                      label: a.shortcut!.label,
                      size: AppButtonSize.small,
                      type: AppButtonType.tonal,
                      onPressed: () =>
                          openAppLink(GoRouter.of(context), a.shortcut!.link),
                    ),
                  ),
                if (a.note != null)
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: _K.cardPadding,
                      vertical: _K.rowPaddingV,
                    ),
                    decoration: BoxDecoration(
                      color: roles.color('Status/Warning Container'),
                      borderRadius: BorderRadiusDirectional.circular(
                        _K.cardRadius,
                      ),
                    ),
                    child: Row(
                      spacing: _K.rowGap,
                      children: [
                        const AssetAppIcon(AppIconId.warning, decorative: true),
                        Expanded(
                          child: Text(
                            a.note!,
                            style: emphasis(_T.inviteNote(persian: persian)),
                          ),
                        ),
                      ],
                    ),
                  ),
                _card(
                  roles.surfaceContainerBase,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _K.rowGap,
                    children: [
                      Text(switch (_vote) {
                        _Vote.none => s.helpHelpfulPrompt,
                        _Vote.helpful => s.helpGlad,
                        _Vote.notHelpful => s.helpSorry,
                      }, style: emphasis(_T.bioLabel(persian: persian))),
                      if (_vote == _Vote.none)
                        Wrap(
                          spacing: _K.chipGap,
                          runSpacing: _K.chipGap,
                          children: [
                            AppButton(
                              elementId: 'help.answer.helpful',
                              label: s.helpYes,
                              size: AppButtonSize.small,
                              iconMode: ButtonIconMode.outline,
                              icon: const AssetAppIcon(
                                AppIconId.thumbUp,
                                decorative: true,
                              ),
                              onPressed: () => _send(true),
                            ),
                            AppButton(
                              elementId: 'help.answer.not-helpful',
                              label: s.helpNo,
                              size: AppButtonSize.small,
                              type: AppButtonType.outlined,
                              iconMode: ButtonIconMode.outline,
                              icon: const AssetAppIcon(
                                AppIconId.thumbDown,
                                decorative: true,
                              ),
                              onPressed: () => _send(false),
                            ),
                          ],
                        ),
                      if (_vote == _Vote.notHelpful)
                        Wrap(
                          spacing: _K.chipGap,
                          runSpacing: _K.chipGap,
                          children: [
                            AppButton(
                              elementId: 'help.answer.send-ticket',
                              label: s.helpSendTicket,
                              size: AppButtonSize.small,
                              onPressed: () => context.push(
                                AppLocations.helpNewTicketFor(
                                  answerId: a.summary.id,
                                ),
                              ),
                            ),
                            AppButton(
                              elementId: 'help.answer.call',
                              label: s.helpCallSupport,
                              size: AppButtonSize.small,
                              type: AppButtonType.outlined,
                              iconMode: ButtonIconMode.outline,
                              icon: const AssetAppIcon(
                                AppIconId.phoneEnabled,
                                decorative: true,
                              ),
                              onPressed: () => showHelpCallSheet(
                                context,
                                ref,
                                answerId: a.summary.id,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                if (a.related.isNotEmpty) ...[
                  Text(
                    s.helpRelated,
                    style: emphasis(_T.bioLabel(persian: persian)),
                  ),
                  Material(
                    color: roles.surfaceContainerBase,
                    borderRadius: BorderRadiusDirectional.circular(
                      _K.listRadius,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (final r in a.related)
                          HelpFaqRow(
                            eyebrow: r.topic,
                            title: r.title,
                            eyebrowStyle: _T
                                .inviteNote(persian: persian)
                                .copyWith(
                                  color: roles.color('Palette/Primary'),
                                ),
                            titleStyle: emphasis(_T.bioLabel(persian: persian)),
                            onPressed: () => context.pushReplacement(
                              AppLocations.helpAnswer(r.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(Color color, Widget child) => Container(
    padding: const EdgeInsetsDirectional.all(_K.cardPadding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadiusDirectional.circular(_K.cardRadius),
    ),
    child: child,
  );
}
