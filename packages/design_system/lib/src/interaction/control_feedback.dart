import 'package:flutter/material.dart';

enum ControlFeedbackEvent { activation, textEdit }

/// Host-owned physical feedback for the shared interaction contract (D-260).
class ControlFeedback extends ThemeExtension<ControlFeedback> {
  const ControlFeedback(this.onEvent);

  final ValueChanged<ControlFeedbackEvent> onEvent;

  static void emit(BuildContext context, ControlFeedbackEvent event) =>
      Theme.of(context).extension<ControlFeedback>()?.onEvent(event);

  @override
  ControlFeedback copyWith({ValueChanged<ControlFeedbackEvent>? onEvent}) =>
      ControlFeedback(onEvent ?? this.onEvent);

  @override
  ControlFeedback lerp(covariant ControlFeedback? other, double t) => this;
}
