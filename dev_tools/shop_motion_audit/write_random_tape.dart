// Optional motion-audit input generator. No product dependency.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main(List<String> args) {
  if (args.length != 1) throw ArgumentError('Supply an output JSON path.');
  final random = Random(635306);
  File(args.single).writeAsStringSync(
    jsonEncode({
      'seed': 635306,
      'values': List.generate(3000, (_) => random.nextDouble()),
    }),
  );
}
