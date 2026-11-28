import 'package:flutter/material.dart';
import 'package:mygame_p2e/features/games/games_widgets.dart';
import 'package:p2e_design_system/design_system.dart';

ImageProvider _homeAsset(String file) => AssetImage(
  'docs/snapshots/2026-10-24_home/assets/$file',
  package: 'mygame_p2e',
);

ImageProvider _detailAsset(String file) => AssetImage(
  'docs/snapshots/2026-10-25_game-details/assets/$file',
  package: 'mygame_p2e',
);

final _poster = _homeAsset('sifu.jpg');
final _icon = _homeAsset('featured_icon.png');
final _logo = _homeAsset('monopoly_icon.png');
final _chess = _homeAsset('chess.jpg');
final _pool = _homeAsset('poker.jpg');
final _cover = _homeAsset('hero_background.jpg');
final _event = _detailAsset('event_electro.jpg');
final _news = _detailAsset('media_1.jpg');
final _soon = _detailAsset('media_2.jpg');

/// Isolated samples of the Games families. This is not the Games page.
class GamesGallery extends StatelessWidget {
  const GamesGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final persian = Directionality.of(context) == TextDirection.rtl;
    String text(String en, String fa) => persian ? fa : en;
    Widget frame(Widget child, [double width = 370]) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(width: width, child: child),
    );
    Widget heading(String label) => Padding(
      padding: const EdgeInsetsDirectional.only(top: 20, bottom: 8),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
    ReelRailAction rail(String label) => ReelRailAction(
      semanticLabel: label,
      caption: label,
      icon: const AssetAppIcon(AppIconId.bookmark),
      onPressed: () {},
    );

    return UiIdentityScope(
      routeName: 'gallery.games',
      child: ListView(
        padding: const EdgeInsetsDirectional.all(12),
        children: [
          Text(text('Games components', 'کامپوننت‌های Games')),
          heading(
            text(
              'Wi-Fi update switch (provisional)',
              'کلید به‌روزرسانی وای‌فای (موقت)',
            ),
          ),
          for (final state in AppSwitchState.values)
            for (final enabled in [true, false])
              AppSwitch(
                elementId:
                    'gallery.games.switch:${state.name}_${enabled ? 'enabled' : 'disabled'}',
                label: text(
                  'Auto-update on Wi-Fi',
                  'به‌روزرسانی خودکار با وای‌فای',
                ),
                state: state,
                onChanged: enabled ? (_) {} : null,
              ),
          DownloadPreferenceRow(
            elementId: 'gallery.games.download-preference',
            label: text(
              'Auto-update on Wi-Fi',
              'به‌روزرسانی خودکار با وای‌فای',
            ),
            description: text(
              'Updates download only on Wi-Fi, so they never use your mobile data.',
              'به‌روزرسانی‌ها فقط با وای‌فای دانلود می‌شن.',
            ),
            value: true,
            onChanged: (_) {},
          ),
          heading(text('Sponsored game', 'بازی تبلیغاتی')),
          frame(
            SponsoredGameCard(
              elementId: 'gallery.games.sponsored',
              image: _chess,
              title: 'Chess',
              detail: 'Chess.com · 4.9',
              adLabel: 'AD',
              onPressed: () {},
            ),
          ),
          heading(text('Reel tile', 'تایل Reels')),
          ReelTile(
            elementId: 'gallery.games.reel',
            poster: _poster,
            gameIcon: _icon,
            gameName: 'Sifu',
            caption: 'Sifu: 12-hit combo without a scratch',
            title: 'SIFU',
            viewCount: '31.2K',
            onPressed: () {},
          ),
          heading(text('Reel actions and overlay', 'کنترل و پوشش Reels')),
          frame(
            ReelHeader(
              title: text('Game reels', 'ریلز بازی‌ها'),
              backLabel: text('Back', 'بازگشت'),
              onBack: () {},
            ),
          ),
          frame(
            const AppProgressBar(
              elementId: 'gallery.games.reel.progress',
              presentation: AppProgressPresentation.reel,
              value: 0.38,
              animated: false,
            ),
          ),
          frame(
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: ReelGameOverlay(
                    elementId: 'gallery.games.overlay',
                    gameIcon: _icon,
                    gameName: 'Sifu',
                    creator: 'Kepler',
                    caption: '12-hit combo',
                    actionLabel: text('Play', 'بازی'),
                    onGameAction: () {},
                  ),
                ),
                ReelActionRail(
                  elementId: 'gallery.games.rail',
                  isSaved: true,
                  like: rail('12'),
                  comment: rail('3'),
                  save: rail(text('Save', 'ذخیره')),
                  share: rail(text('Share', 'اشتراک')),
                ),
              ],
            ),
          ),
          heading(text('Game action rows', 'ردیف‌های بازی')),
          frame(
            AppFilterBar(
              elementId: 'gallery.games.chart.filters',
              chips: [
                AppFilterChip(
                  elementId: 'gallery.games.chart.filters.popular',
                  label: text('Popular', 'محبوب'),
                  selected: true,
                  presentation: AppFilterChipPresentation.gamesChart,
                  onSelected: (_) {},
                ),
                AppFilterChip(
                  elementId: 'gallery.games.chart.filters.trending',
                  label: text('Trending', 'پرطرفدار'),
                  presentation: AppFilterChipPresentation.gamesChart,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
          frame(
            GameActionRow(
              elementId: 'gallery.games.row.chart',
              presentation: GameActionRowPresentation.chart,
              image: _chess,
              title: 'Chess',
              detail: 'Chess.com',
              rank: '1',
              actionLabel: text('Play', 'بازی'),
              onAction: () {},
            ),
          ),
          frame(
            GameActionRow(
              elementId: 'gallery.games.row.bookmark',
              presentation: GameActionRowPresentation.bookmark,
              image: _poster,
              title: 'Sifu',
              detail: 'Kepler · Action · 4.4',
              actionLabel: text('Get', 'دریافت'),
              bookmarkLabel: text('Bookmark', 'نشان'),
              isBookmarked: true,
              onAction: () {},
              onBookmark: () {},
            ),
          ),
          frame(
            GameActionRow(
              elementId: 'gallery.games.row.catalog',
              presentation: GameActionRowPresentation.studioCatalog,
              image: _icon,
              title: 'Clash of Clans',
              detail: 'Strategy · 4.5',
              rank: '1',
              actionLabel: text('Open', 'باز کردن'),
              actionCaption: text('Installed', 'نصب‌شده'),
              onAction: () {},
            ),
          ),
          frame(
            GameActionRow(
              elementId: 'gallery.games.row.search',
              presentation: GameActionRowPresentation.searchResult,
              image: _chess,
              title: 'Chess',
              detail: 'Chess.com',
              adLabel: 'AD',
              onAction: () {},
            ),
          ),
          heading(text('Search', 'جست‌وجو')),
          AppFilterBar(
            elementId: 'gallery.games.recents.source',
            chips: [
              AppFilterChip(
                elementId: 'gallery.games.recents.source.query',
                label: text('Chess', 'شطرنج'),
                presentation: AppFilterChipPresentation.gamesRecent,
                onSelected: (_) {},
              ),
              AppFilterChip(
                elementId: 'gallery.games.recents.source.disabled',
                label: text('Clash Royale', 'کلش رویال'),
                presentation: AppFilterChipPresentation.gamesRecent,
                enabled: false,
              ),
            ],
          ),
          AppFilterBar(
            elementId: 'gallery.games.recents',
            chips: [
              AppFilterChip(
                elementId: 'gallery.games.recents.query',
                label: text('Recent query', 'جست‌وجوی اخیر'),
                dismissLabel: text('Remove search', 'حذف جست‌وجو'),
                dismissPlacement: AppFilterChipDismissPlacement.inline,
                onSelected: (_) {},
                onDismiss: () {},
              ),
            ],
          ),
          frame(
            SearchSuggestionRow(
              elementId: 'gallery.games.suggestion',
              rank: '1',
              title: 'Chess',
              image: _chess,
              onPressed: () {},
            ),
          ),
          frame(
            SearchCategoryTile(
              elementId: 'gallery.games.category',
              title: text('Board', 'تخته‌ای'),
              countLabel: text('3 games', '۳ بازی'),
              icon: const AssetAppIcon(AppIconId.sportsEsports),
              onPressed: () {},
            ),
          ),
          frame(
            StudioSearchResultRow(
              elementId: 'gallery.games.studio-result',
              logo: _logo,
              name: 'Supercell',
              summary: text('5 games', '۵ بازی'),
              onPressed: () {},
            ),
          ),
          heading(text('Page intros', 'عنوان صفحه‌ها')),
          frame(
            GamesPageIntro(
              elementId: 'gallery.games.intro.bookmarks',
              presentation: GamesPageIntroPresentation.bookmarks,
              title: text('Bookmarks', 'نشان‌شده‌ها'),
              description: text(
                'Games you saved for later',
                'بازی‌هایی که برای بعد نگه داشتی',
              ),
            ),
          ),
          frame(
            GamesPageIntro(
              elementId: 'gallery.games.intro.charts',
              presentation: GamesPageIntroPresentation.topCharts,
              title: text('Top charts', 'جدول‌ها'),
              description: text('Updated every day', 'هر روز به‌روز می‌شود'),
            ),
          ),
          heading(text('Studio cards', 'کارت‌های استودیو')),
          StudioCard(
            elementId: 'gallery.games.studio.icons',
            presentation: StudioCardPresentation.iconRow,
            cover: _cover,
            logo: _logo,
            name: 'Supercell',
            tagline: text('5 games', '۵ بازی'),
            actionLabel: text('See studio', 'استودیو'),
            onAction: () {},
            games: [
              for (final (name, file) in [
                ('Chess', 'chess.jpg'),
                ('Backgammon', 'backgammon.jpg'),
                ('Sifu', 'sifu.jpg'),
                ('Dome Keeper', 'dome_keeper.jpg'),
                ('Hokm', 'hokm.jpg'),
              ])
                StudioCard.gamePreview(
                  name: name,
                  image: _homeAsset(file),
                  showName: false,
                ),
            ],
          ),
          const SizedBox(height: 12),
          StudioCard(
            elementId: 'gallery.games.studio.labeled',
            presentation: StudioCardPresentation.labeledRow,
            cover: _cover,
            logo: _logo,
            name: 'Tepes Ovidiu',
            tagline: text('3 games', '۳ بازی'),
            actionLabel: text('See studio', 'استودیو'),
            onAction: () {},
            games: [
              for (final item in [
                ('Snack', 'oh_snack.jpg'),
                ('Crab', 'backgammon.jpg'),
                ('Burp', 'hokm.jpg'),
              ])
                StudioCard.gamePreview(
                  name: item.$1,
                  image: _homeAsset(item.$2),
                  showName: true,
                ),
            ],
          ),
          const SizedBox(height: 12),
          StudioCard(
            elementId: 'gallery.games.studio.single',
            presentation: StudioCardPresentation.singleGame,
            cover: _cover,
            logo: _logo,
            name: 'Miniclip',
            tagline: '8 Ball Pool',
            actionLabel: text('See studio', 'استودیو'),
            onAction: () {},
            games: [
              GameActionRow(
                elementId: 'gallery.games.studio.single.game',
                presentation: GameActionRowPresentation.playIcon,
                image: _pool,
                title: '8 Ball Pool',
                detail: 'Sports · 4.6',
                onAction: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),
          StudioCard(
            elementId: 'gallery.games.studio.sponsored',
            presentation: StudioCardPresentation.sponsored,
            cover: _poster,
            logo: _icon,
            name: 'Kepler',
            tagline: 'Publisher of Sifu',
            sponsorLabel: 'AD',
            games: [
              GameActionRow(
                elementId: 'gallery.games.studio.sponsored.game',
                presentation: GameActionRowPresentation.playIcon,
                image: _poster,
                title: 'Sifu',
                detail: 'Action · 4.4',
                onAction: () {},
              ),
            ],
          ),
          heading(text('Studio page', 'صفحه استودیو')),
          frame(
            StudioHero(
              elementId: 'gallery.games.hero-off',
              logo: _logo,
              name: 'Supercell',
              tagline: 'Mobile Game Development Company',
              stats: [
                StudioStat(label: text('Games', 'بازی'), value: '5'),
                StudioStat(
                  label: text('Followers', 'دنبال‌کننده'),
                  value: '2.4M',
                ),
                StudioStat(label: text('Rating', 'امتیاز'), value: '4.4'),
              ],
              isFollowing: false,
              followLabel: text('Follow', 'دنبال کردن'),
              notifyLabel: text('Notify', 'اعلان'),
              onFollow: () {},
            ),
          ),
          frame(
            StudioHero(
              elementId: 'gallery.games.hero-on',
              logo: _logo,
              name: 'Supercell',
              tagline: 'Mobile Game Development Company',
              stats: [
                StudioStat(label: text('Games', 'بازی'), value: '5'),
                StudioStat(
                  label: text('Followers', 'دنبال‌کننده'),
                  value: '2.4M',
                ),
                StudioStat(label: text('Rating', 'امتیاز'), value: '4.4'),
              ],
              isFollowing: true,
              followLabel: text('Following', 'دنبال می‌کنی'),
              notifyLabel: text('Notify', 'اعلان'),
              onFollow: () {},
            ),
          ),
          frame(
            StudioEventCard(
              elementId: 'gallery.games.event',
              artwork: _event,
              title: 'Clan War Weekend',
              countdown: '2d 14h',
              gameIcon: _icon,
              gameName: 'Clash of Clans',
              rewardAmount: '+1,500',
              rewardUnit: 'pts',
              actionLabel: text('Join', 'پیوستن'),
              onAction: () {},
            ),
          ),
          frame(
            FollowerPerk(
              elementId: 'gallery.games.perk-locked',
              state: FollowerPerkState.locked,
              title: '+10% points',
              description: text('Follow to unlock', 'با دنبال کردن باز می‌شود'),
              icon: const AssetAppIcon(AppIconId.star),
              followLabel: text('Follow', 'دنبال کردن'),
              onFollow: () {},
            ),
          ),
          frame(
            FollowerPerk(
              elementId: 'gallery.games.perk-active',
              state: FollowerPerkState.active,
              title: '+10% points',
              description: text('Active', 'فعال'),
              icon: const AssetAppIcon(AppIconId.star),
            ),
          ),
          frame(
            StudioNewsRow(
              elementId: 'gallery.games.news',
              thumbnail: _news,
              title: 'Season 3 is live',
              timeLabel: '2h',
              tag: text('Update', 'به‌روزرسانی'),
              onPressed: () {},
            ),
          ),
          frame(
            ComingSoonCard(
              elementId: 'gallery.games.soon',
              artwork: _soon,
              title: 'Squad Busters 2',
              dateLabel: 'Dec 12',
              rewardAmount: '+200',
              rewardUnit: 'pts',
              actionLabel: text('Pre-register', 'پیش‌ثبت‌نام'),
              onAction: () {},
            ),
          ),
          heading(text('Why this ad?', 'چرا این تبلیغ؟')),
          frame(
            AdExplanationContent(
              elementId: 'gallery.games.ad',
              title: text(
                'Why am I seeing this ad?',
                'چرا این تبلیغ را می‌بینم؟',
              ),
              rows: [
                AdExplanationRow(
                  icon: const AssetAppIcon(AppIconId.help),
                  text: text(
                    'This placement is sponsored.',
                    'این جایگاه تبلیغاتی است.',
                  ),
                ),
              ],
              confirmLabel: text('Got it', 'متوجه شدم'),
              onConfirm: () {},
            ),
          ),
        ],
      ),
    );
  }
}
