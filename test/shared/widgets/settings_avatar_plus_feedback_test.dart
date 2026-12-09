import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/player_profile/src/presentation/account_reference_pages.dart';
import 'package:mygame_p2e/l10n/generated/app_localizations.dart';
import 'package:mygame_p2e/shared/tokens/generated/games_components.g.dart';
import 'package:mygame_p2e/shared/widgets/account_avatar.dart';
import 'package:mygame_p2e/shared/widgets/player_avatar.dart';
import 'package:mygame_p2e/shared/widgets/settings_request_feedback.dart';
import 'package:mygame_p2e/shared/widgets/confirmation_toast.dart';
import 'package:p2e_design_system/design_system.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppThemeFactory.build(brightness: Brightness.dark, skin: productSkin),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: UiIdentityScope(
    routeName: 'shared.settings',
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets(
    'all initial-avatar consumers use the same uppercase centered renderer',
    (tester) async {
      for (final usage in AccountAvatarUsage.values) {
        await tester.pumpWidget(
          host(
            Center(
              child: AccountAvatar(initial: 'p', usage: usage),
            ),
          ),
        );
        expect(find.text('P'), findsOneWidget);
        expect(
          tester.getCenter(find.byType(Text)),
          tester.getCenter(find.byType(AccountAvatar)),
        );
      }
      for (final size in PlayerAvatarSize.values) {
        await tester.pumpWidget(
          host(
            Center(
              child: PlayerAvatar(letter: 'p', theme: 0, size: size),
            ),
          ),
        );
        expect(find.byType(AccountAvatar), findsOneWidget);
        expect(find.text('P'), findsOneWidget);
      }
    },
  );
  testWidgets(
    'Plus plans interpolate paint while keeping label layout stable',
    (tester) async {
      var selected = 1;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (_, update) => SingleChildScrollView(
              child: AccountPlusBody(
                benefits: const [],
                prices: const [
                  (amount: '10,000', unit: 'IRR'),
                  (amount: '80,000', unit: 'IRR'),
                ],
                selected: selected,
                onChanged: (value) => update(() => selected = value),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final monthly = find.text('Monthly');
      final start = tester.getTopLeft(monthly);
      final plan = find.byType(AnimatedContainer).first;
      BoxDecoration rendered() =>
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: plan,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      final before = rendered().gradient;
      await tester.tap(monthly);
      await tester.pump();
      await tester.pump(GamesComponentMotion.switchChange ~/ 2);
      final halfway = rendered().gradient;
      expect(halfway, isNot(before));
      expect(tester.getTopLeft(monthly), start);
      await tester.pumpAndSettle();
      expect(rendered().gradient, isNot(halfway));
      expect(tester.getTopLeft(monthly), start);
    },
  );
  testWidgets(
    'shared request feedback reports failure without success glyph and is disposed with its page',
    (tester) async {
      await tester.pumpWidget(
        host(
          const SettingsRequestFeedback(
            busy: true,
            loadingLabel: 'Loading',
            failureMessage: 'Please try again',
            child: SizedBox.expand(),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpWidget(
        host(
          const SettingsRequestFeedback(
            busy: false,
            failed: true,
            loadingLabel: 'Loading',
            failureMessage: 'Please try again',
            child: SizedBox.expand(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Please try again'), findsOneWidget);
      expect(
        tester
            .widget<ConfirmationToast>(find.byType(ConfirmationToast))
            .showCheck,
        isFalse,
      );
      await tester.pumpWidget(host(const SizedBox.shrink()));
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(ConfirmationToast), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
