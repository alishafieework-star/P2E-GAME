import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p2e_design_system/design_system.dart';

void main() {
  test('every legacy Button variant resolves to a Master variant', () {
    expect(ComponentSource.legacyToMaster, hasLength(90));
    for (final entry in ComponentSource.legacyToMaster.entries) {
      final ref = entry.value;
      expect(ref.nodeId, matches(RegExp(r'^\d+:\d+$')), reason: entry.key);
      expect(ref.setId, matches(RegExp(r'^\d+:\d+$')), reason: entry.key);
      expect(ref.variantName, startsWith('Button='), reason: entry.key);
    }
  });

  test('Dark and Light legacy twins share one Master variant', () {
    // 18436:1612 is Small Fill Button Dark "Filled"; 18436:1643 is its Light twin.
    final dark = ComponentSource.resolveLegacy('18436:1612')!;
    final light = ComponentSource.resolveLegacy('18436:1643')!;
    expect(light.nodeId, dark.nodeId);
    expect(dark.setId, '18436:1611');
    expect(dark.setName, 'Small Fill Button');
  });

  test('Persian Master twins exist only where Master has them', () {
    expect(ComponentSource.legacyToMasterFa, hasLength(60));
    for (final e in ComponentSource.legacyToMasterFa.entries) {
      final en = ComponentSource.resolveLegacy(e.key)!;
      expect(e.value.variantName, endsWith('Language=FA'), reason: e.key);
      expect(e.value.setId, en.setId, reason: e.key);
      expect(e.value.nodeId, isNot(en.nodeId), reason: e.key);
    }
    // Small Fill Button Dark "Filled" has a Persian twin; Large Fill does not.
    expect(
      ComponentSource.resolveLegacyFa('18436:1612')!.nodeId,
      '21032:103962',
    );
    final large = ButtonSpec.all.firstWhere(
      (b) =>
          b.family == AppButtonFamily.fill &&
          b.size == AppButtonSize.large &&
          b.brightness == Brightness.dark,
    );
    expect(ComponentSource.resolveLegacyFa(large.id), isNull);
  });

  test('an unknown legacy id is not resolved', () {
    expect(ComponentSource.resolveLegacy('0:0'), isNull);
    expect(ComponentSource.resolveLegacyFa('0:0'), isNull);
  });

  testWidgets('ElementIdentity.resolved points at Master or keeps legacy', (
    tester,
  ) async {
    late ElementIdentity known;
    late ElementIdentity unknown;
    const locator = UiRuntimeLocator(routeName: 'test', routeInstanceId: 'r1');
    ElementIdentity build(String legacyVariantId) => ElementIdentity.resolved(
      elementId: 'test.button.control',
      runtimeLocator: locator,
      componentId: 'button.base',
      structureRef: 'button.hug.base',
      legacyFileKey: DesignSource.legacyDevelopmentFileKey,
      legacyVariantId: legacyVariantId,
      legacySetId: '1:1',
      legacySetName: 'Legacy set',
      legacyVariantName: 'Button=Filled',
      variants: const {},
      resolved: const {},
      declared: const {},
      child: const SizedBox(),
    );
    final fa = ElementIdentity.resolved(
      elementId: 'test.button.control',
      runtimeLocator: locator,
      componentId: 'button.base',
      structureRef: 'button.hug.base',
      legacyFileKey: DesignSource.legacyDevelopmentFileKey,
      legacyVariantId: '18436:1612',
      legacySetId: '1:1',
      legacySetName: 'Legacy set',
      legacyVariantName: 'Button=Filled',
      persian: true,
      variants: const {},
      resolved: const {},
      declared: const {},
      child: const SizedBox(),
    );
    expect(fa.variantId, '21032:103962');
    expect(fa.rawVariantName, endsWith('Language=FA'));
    known = build('18436:1612');
    unknown = build('1:2');
    expect(known.fileKey, DesignSource.masterFileKey);
    expect(known.variantId, '18436:1612');
    expect(known.resolved.containsKey('figmaLegacyVariantId'), isTrue);
    expect(unknown.fileKey, DesignSource.legacyDevelopmentFileKey);
    expect(unknown.variantId, '1:2');
    expect(unknown.componentSetId, '1:1');
    expect(unknown.resolved.containsKey('figmaLegacyVariantId'), isFalse);
  });
}
