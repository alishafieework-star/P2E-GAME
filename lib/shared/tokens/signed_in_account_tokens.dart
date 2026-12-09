/// Master "Signed-in Account" `21056:1607` (file `7P9rKyX2Qketzjwwah4peT`,
/// Dark, read-only snapshot of P5/FAM-32). Hand-maintained until an L2
/// generator exists; see `evidence/p5-signed-in-account-cycle.md`.
library;

abstract final class SignedInAccountTokens {
  static const double radius = 18;
  static const double padding = 10;
  static const double gap = 10;
  static const double avatarCell = 48;
  static const double avatar = 38;
  static const double avatarRadius = 20;
  static const double labelHeight = 20;
  static const double phoneHeight = 24;

  /// FA adds a 4px gap between the label and the phone number.
  static double infoGap({required bool persian}) => persian ? 4 : 0;
  static double phoneSize({required bool persian}) => persian ? 18 : 16;
  static double tracking14({required bool persian}) => persian ? 0 : -0.56;
  static double avatarTracking({required bool persian}) => persian ? 0 : -0.8;
}
