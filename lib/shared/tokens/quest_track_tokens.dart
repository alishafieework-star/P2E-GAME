/// Master "Quest Node" `19882:108` and "Quest Segment" `19882:118` (file
/// `7P9rKyX2Qketzjwwah4peT`, Dark, read-only, P6 W2 row 23, D-427), as
/// placed in Mission Item Type=Quest `19882:149`. Hand-maintained Master
/// values for the L2 `QuestProgress`; the Home snapshot tokens keep the
/// rest of the track (28 plate, radius 8, 12 segment, 12 reward gap).
library;

import 'package:mygame_p2e/shared/tokens/generated/home_tokens.g.dart';
import 'package:p2e_design_system/design_system.dart';

abstract final class QuestTrackTokens {
  /// Node `Fill` glyph: 14 inside the 28 Mission Status plate.
  static const double nodeIcon = 14;

  /// Plate inset that centers the 14 glyph in the 28 plate.
  static const double nodeInset = (HomeTokens.progressMarker - nodeIcon) / 2;

  /// Segment State=Pending is solid Surface Container/Highest in Master Dark.
  /// Master has no Light Quest Segment, so Light keeps the Home snapshot.
  static final ThemedPaint segmentPending = ThemedPaint(
    dark: const RolePaint('Surface Container/Highest'),
    light: HomePaints.progressSegmentPending.light,
  );
}
