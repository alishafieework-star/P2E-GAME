import 'package:flutter/material.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/formatting/dates.dart';
import 'package:mygame_p2e/shared/formatting/quantities.dart';
import 'package:mygame_p2e/shared/tokens/generated/game_details_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

import '../../domain/game_details.dart';
import '../../domain/models.dart';
import 'widgets/game_about_card.dart';
import 'widgets/game_surface.dart';

class GameAboutPageContent extends StatelessWidget {
  const GameAboutPageContent({super.key, required this.details});

  final GameDetails details;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final about = details.about;
    final release = about.release;
    final size = details.installSizeBytes > 0
        ? formatBytes(details.installSizeBytes, languageCode: language)
        : null;
    return Padding(
      padding: const EdgeInsetsDirectional.all(GameDetailsTokens.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GameDetailsTokens.primaryGap,
        children: [
          Column(
            key: const ValueKey('game.about.introduction'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: GameDetailsTokens.cardGap,
            children: [
              AppSectionHeader(
                elementId: 'game.about.title',
                title: strings.gameAboutPageTitle,
              ),
              Text(details.name, style: GameDetailsText.mutedLabel),
              GameAboutCard(
                elementId: 'game.details.about.copy',
                description: about.description,
                maxLines: null,
              ),
            ],
          ),
          if (about.features.isNotEmpty)
            _AboutGroup(
              key: const ValueKey('game.about.features'),
              elementId: 'game.about.features',
              title: strings.gameAboutFeatures,
              children: [
                for (final feature in about.features) _AboutBullet(feature),
              ],
            ),
          if (release != null)
            _AboutGroup(
              key: const ValueKey('game.about.whats-new'),
              elementId: 'game.about.whats-new',
              title: strings.gameAboutRelease,
              children: [
                _AboutFact(
                  release.version,
                  formatMediumDate(about.updatedOn, languageCode: language),
                ),
                for (final change in release.changes) _AboutBullet(change),
              ],
            ),
          _AboutGroup(
            key: const ValueKey('game.about.information'),
            elementId: 'game.about.information',
            title: strings.gameAboutInformation,
            children: [
              _AboutFact(strings.gameAboutDeveloper, details.studio.name),
              if (size != null)
                _AboutFact(
                  strings.gameAboutSize,
                  '${size.amount} ${size.unit}',
                ),
              if (about.platforms.isNotEmpty)
                _AboutFact(
                  strings.gameAvailableOn,
                  [
                    for (final platform in about.platforms)
                      switch (platform) {
                        GamePlatform.android => strings.gamePlatformAndroid,
                        GamePlatform.ios => strings.gamePlatformIos,
                      },
                  ].join(', '),
                ),
              _AboutFact(
                strings.gameAboutPurchases,
                details.access == GameAccess.inAppPurchases
                    ? strings.gameAboutYes
                    : strings.gameAboutNo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutGroup extends StatelessWidget {
  const _AboutGroup({
    super.key,
    required this.elementId,
    required this.title,
    required this.children,
  });

  final String elementId, title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: GameDetailsTokens.cardGap,
    children: [
      AppSectionHeader(elementId: '$elementId.header', title: title),
      GameSurface(
        padding: const EdgeInsetsDirectional.all(GameDetailsTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GameDetailsTokens.cardGap,
          children: children,
        ),
      ),
    ],
  );
}

class _AboutBullet extends StatelessWidget {
  const _AboutBullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: GameDetailsTokens.mediaPadVertical,
    children: [
      const ExcludeSemantics(
        child: AssetAppIcon(
          AppIconId.check,
          size: GameDetailsTokens.summaryIcon,
        ),
      ),
      Expanded(child: Text(text, style: GameDetailsText.body)),
    ],
  );
}

class _AboutFact extends StatelessWidget {
  const _AboutFact(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: GameDetailsTokens.cardGap,
    children: [
      Expanded(child: Text(label, style: GameDetailsText.mutedLabel)),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: GameDetailsText.labelSmall,
        ),
      ),
    ],
  );
}

/// Shared About content for the preview and full page.
class GameAboutSection extends StatelessWidget {
  const GameAboutSection({
    super.key,
    required this.name,
    required this.about,
    this.onReadMore,
  });

  final String name;
  final GameAbout about;

  final VoidCallback? onReadMore;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final platforms = about.platforms;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: GameDetailsTokens.pagePadding,
      ),
      child: Column(
        children: [
          AppSectionHeader(
            elementId: 'game.details.about.header',
            lead: strings.gameAboutLead,
            subject: name,
            actionLabel: onReadMore == null ? null : strings.gameReadMore,
            actionChevron: false,
            onAction: onReadMore,
          ),
          const SizedBox(height: GameDetailsTokens.cardGap),
          GameAboutCard(
            elementId: 'game.details.about.copy',
            description: about.description,
            maxLines: onReadMore == null
                ? null
                : GameDetailsEngineering.aboutCollapsedLines,
          ),
          const SizedBox(height: GameDetailsTokens.cardGap),
          Row(
            children: [
              Expanded(
                child: GameFactCard(
                  elementId: 'game.details.about.updated',
                  label: strings.gameUpdatedOn,
                  value: formatMediumDate(
                    about.updatedOn,
                    languageCode: language,
                  ),
                ),
              ),
              if (platforms.isNotEmpty) ...[
                const SizedBox(width: GameDetailsTokens.factGap),
                Expanded(
                  child: GameFactCard(
                    elementId: 'game.details.about.platforms',
                    label: strings.gameAvailableOn,
                    value: platforms
                        .map(
                          (platform) => switch (platform) {
                            GamePlatform.android => strings.gamePlatformAndroid,
                            GamePlatform.ios => strings.gamePlatformIos,
                          },
                        )
                        .join(', '),
                    platform: platforms.contains(GamePlatform.android)
                        ? GameFactPlatform.android
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
