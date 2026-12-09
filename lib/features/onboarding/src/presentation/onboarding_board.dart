import 'package:mygame_p2e/shared/widgets/leaderboard_board.dart';
import 'package:mygame_p2e/shared/tokens/generated/html_journey_tokens.g.dart';

/// One leaderboard person from the HTML climb (`LB_P`).
class LbPerson {
  const LbPerson({
    required this.letter,
    required this.theme,
    required this.skeleton,
    required this.points,
    this.hoverPhase = 0,
  });

  final String letter;
  final int theme;
  final double skeleton;
  final int points;

  /// Podium bobbing offset, in turns. The intro scene owns this.
  final double hoverPhase;

  LeaderboardEntry get entry =>
      LeaderboardEntry(letter: letter, theme: theme, nameWidth: skeleton);
}

const lbPeople = <String, LbPerson>{
  'Z': LbPerson(
    letter: 'Z',
    theme: 3,
    skeleton: HtmlJourneyTokens.obSkelZ,
    points: 4263,
    hoverPhase: 1.1 / 3.4,
  ),
  'M': LbPerson(
    letter: 'M',
    theme: 4,
    skeleton: HtmlJourneyTokens.obSkelM,
    points: 3856,
    hoverPhase: 2.3 / 3.4,
  ),
  'N': LbPerson(
    letter: 'N',
    theme: 1,
    skeleton: HtmlJourneyTokens.obSkelN,
    points: 3567,
    hoverPhase: 1.7 / 3.4,
  ),
  'H': LbPerson(
    letter: 'H',
    theme: 4,
    skeleton: HtmlJourneyTokens.obSkelH,
    points: 2412,
  ),
  'F': LbPerson(
    letter: 'F',
    theme: 2,
    skeleton: HtmlJourneyTokens.obSkelF,
    points: 2166,
  ),
  'A': LbPerson(
    letter: 'A',
    theme: 0,
    skeleton: HtmlJourneyTokens.obSkelA,
    points: HtmlJourneyTokens.climbScoreEnd,
  ),
};
