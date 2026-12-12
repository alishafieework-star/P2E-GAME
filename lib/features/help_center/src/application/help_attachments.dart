import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mygame_p2e/core/errors/app_failure.dart';
import 'package:mygame_p2e/shared/platform/image_selection.dart';

import '../domain/help_models.dart';
import 'help_providers.dart';

/// Picture bytes of attachments sent from this device, kept in memory only so
/// a bubble can show the picture it just sent. The server copy is the record
/// (D-184); this resets with the account's cache (see [helpCacheProvider]).
class HelpAttachmentBytes extends Notifier<Map<String, Uint8List>> {
  @override
  Map<String, Uint8List> build() {
    ref.watch(helpCacheProvider);
    return const {};
  }

  void put(Map<String, Uint8List> more) {
    if (more.isEmpty) return;
    state = {...state, ...more};
  }
}

final helpAttachmentBytesProvider =
    NotifierProvider<HelpAttachmentBytes, Map<String, Uint8List>>(
      HelpAttachmentBytes.new,
    );

/// A picture chosen on this device and not yet sent.
final class HelpPickedImage {
  const HelpPickedImage(this.attachment, this.bytes);
  final HelpAttachment attachment;
  final Uint8List bytes;
}

enum HelpPickOutcome { picked, cancelled, full, failed }

final class HelpPickResult {
  const HelpPickResult(this.outcome, [this.image]);
  final HelpPickOutcome outcome;
  final HelpPickedImage? image;
}

int _counter = 0;

/// Opens the system picture chooser (the shared port, PE-007) for one more
/// attachment. Images only (D-477): the port itself offers PNG and JPEG.
Future<HelpPickResult> pickHelpImage(
  WidgetRef ref, {
  required int alreadyPicked,
  required String typeLabel,
}) async {
  if (alreadyPicked >= HelpAttachmentLimits.maxFiles) {
    return const HelpPickResult(HelpPickOutcome.full);
  }
  final chosen = await ref
      .read(imageSelectionPortProvider)
      .choose(maxBytes: HelpAttachmentLimits.maxBytes, typeLabel: typeLabel);
  switch (chosen) {
    case Failure<SelectedImage?>():
      return const HelpPickResult(HelpPickOutcome.failed);
    case Success<SelectedImage?>(value: null):
      return const HelpPickResult(HelpPickOutcome.cancelled);
    case Success<SelectedImage?>(:final value):
      final image = value!;
      return HelpPickResult(
        HelpPickOutcome.picked,
        HelpPickedImage(
          HelpAttachment(
            id: 'a-${DateTime.now().microsecondsSinceEpoch}-${_counter++}',
            name: image.name,
            kind: HelpAttachmentKind.image,
            sizeBytes: image.bytes.length,
          ),
          image.bytes,
        ),
      );
  }
}
