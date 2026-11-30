import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:p2e_design_system/design_system.dart';

import '../domain/home_extras.dart';
import 'home_extras_providers.dart';

/// Full-screen reel. A vertical drag moves one server-ordered item (D-216).
class HomeReelScreen extends ConsumerWidget {
  const HomeReelScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(homeExtrasProvider).value?.reels ?? const [];
    final initial = reels.indexWhere((reel) => reel.id == id);
    if (reels.isEmpty || initial < 0) {
      return Center(child: Text(AppLocalizations.of(context).homeItemMissing));
    }
    return _ReelPager(reels: reels, initial: initial);
  }
}

class _ReelPager extends StatefulWidget {
  const _ReelPager({required this.reels, required this.initial});

  final List<HomeReelItem> reels;
  final int initial;

  @override
  State<_ReelPager> createState() => _ReelPagerState();
}

class _ReelPagerState extends State<_ReelPager> {
  late final PageController _pages = PageController(
    initialPage: widget.initial,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ink = HomeRoles.cardName.resolve(context);
    return ColoredBox(
      color: HomeRoles.featuredSurface.resolve(context),
      child: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: _pages,
        itemCount: widget.reels.length,
        itemBuilder: (context, index) {
          final reel = widget.reels[index];
          return Stack(
            fit: StackFit.expand,
            children: [
              Image(
                image: NetworkImage(reel.poster.toString()),
                fit: BoxFit.cover,
                semanticLabel: reel.caption,
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: SafeArea(
                  child: PressAction(
                    onPressed: () => Navigator.of(context).pop(),
                    style: const ButtonStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                      minimumSize: WidgetStatePropertyAll(Size.zero),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Semantics(
                      button: true,
                      label: strings.shellBack,
                      child: AssetAppIcon(
                        AppIconId.arrowLeft,
                        style: AppIconStyle.fill,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(
                    HomeTokens.v2PageInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reel.gameName,
                        style: HomeText.cardName.copyWith(color: ink),
                      ),
                      Text(
                        reel.caption,
                        style: HomeText.creator.copyWith(color: ink),
                      ),
                      AppButton(
                        elementId: 'home.reel.save',
                        label: strings.gamesReelSave,
                        type: AppButtonType.tonal,
                        onPressed: null,
                      ),
                      AppButton(
                        elementId: 'home.reel.share',
                        label: strings.gamesReelShare,
                        type: AppButtonType.tonal,
                        onPressed: null,
                      ),
                      AppButton(
                        elementId: 'home.reel.cta',
                        label: reel.ctaLabel,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
