// W5 T3 pixel parity, L1 slice 2 (ADR-DS-10): Base Text Field, OTP Field,
// Navigator Bar, Vertical Navigation Item, Thumbnail and the Back App Bar
// against read-only Master renders in design/figma/2026-12-08_l1-renders/
// (Dark, scale 1x). Regenerate the ratchet baseline with
// `flutter test --dart-define=PARITY_WRITE=true test/figma_parity/l1b_master_pixel_test.dart`.
import 'package:flutter/material.dart';
import 'package:p2e_design_system/design_system.dart';

import 'parity_harness.dart';

const _locator = UiRuntimeLocator(routeName: 'parity', routeInstanceId: 'p2');

const _requirement = FieldRequirementLabels(
  required: '(Required)',
  optional: '(Optional)',
);

ParityCase _field(
  String node,
  String name, {
  String lang = 'en',
  String text = '',
  FieldFeedback feedback = const FieldFeedback.neutral(),
  AppFieldStatusTone? status,
  double height = 102,
}) => ParityCase(
  family: 'FIG-013 AppTextField',
  nodeId: node,
  name: name,
  lang: lang,
  size: Size(370, height),
  width: 370,
  build: () => AppTextField(
    elementId: 'parity.field',
    runtimeLocator: _locator,
    label: 'Text Field Label',
    options: FieldInputOptions(
      controller: TextEditingController(text: text),
      hint: 'Place Holder',
      supportingText: 'Supporting text.',
      showRequirement: true,
      requirementLabels: _requirement,
      feedback: feedback,
      trailing: status == null
          ? null
          : AppFieldStatus(
              elementId: 'parity.field.status',
              runtimeLocator: _locator,
              label: 'Not available',
              tone: status,
            ),
    ),
  ),
);

ParityCase _otp(
  String node,
  String name, {
  String text = '',
  bool error = false,
}) => ParityCase(
  family: 'FIG-016 AppOtpField',
  nodeId: node,
  name: name,
  size: const Size(370, 104),
  width: 370,
  build: () => AppOtpField(
    elementId: 'parity.otp',
    runtimeLocator: _locator,
    label: 'Code',
    controller: TextEditingController(text: text),
    sourceDivider: true,
    supportingText: "That Code doesn't match.",
    feedback: error
        ? FieldFeedback.error("That Code doesn't match.")
        : const FieldFeedback.neutral(),
  ),
);

const _faLabels = {
  'home': 'خانه',
  'mission': 'ماموریت',
  'games': 'بازی‌ها',
  'leaderboard': 'اجتماعی',
  'shop': 'فروشگاه',
};

List<AppNavigationDestination> _destinations(bool persian) => [
  for (final d in NavigationBarSpec.lookup(
    Brightness.dark,
  ).referenceDestinations)
    AppNavigationDestination(
      id: d.id,
      label: persian ? _faLabels[d.id]! : d.label,
      icon: d.icon,
      badge: d.badge == null
          ? null
          : AppNavigationBadge(label: d.badge!, semanticLabel: d.id),
    ),
];

ParityCase _bar(String node, String lang) => ParityCase(
  family: 'FIG-036 AppNavigationBar',
  nodeId: node,
  name: 'home selected',
  lang: lang,
  size: const Size(402, 68),
  width: 402,
  build: () => AppNavigationBar(
    elementId: 'parity.nav',
    runtimeLocator: _locator,
    destinations: _destinations(lang == 'fa'),
    selectedDestinationId: 'home',
    onDestinationSelected: (_) {},
  ),
);

ParityCase _item(String node, AppNavigationItemState state) => ParityCase(
  family: 'FIG-037 AppNavigationItem',
  nodeId: node,
  name: state.name,
  size: const Size(80, 68),
  // Master renders the standalone item over the Navigator surface (#171717).
  backdrop: 23,
  width: 80,
  build: () => AppNavigationItem(
    elementId: 'parity.nav.item',
    runtimeLocator: _locator,
    destination: AppNavigationDestination(
      id: 'home',
      label: 'Home',
      icon: AppIconId.home,
      badge: AppNavigationBadge(label: '2', semanticLabel: 'home'),
    ),
    state: state,
    onPressed: () {},
  ),
);

ParityCase _appBar(String node, String lang) => ParityCase(
  family: 'FIG-035 AppBarContent',
  nodeId: node,
  name: 'back + notifications',
  lang: lang,
  size: const Size(402, 64),
  // The FA Back variant (no fill of its own) renders over #171717 in Master.
  backdrop: lang == 'fa' ? 23 : 10,
  width: 402,
  build: () => AppBarContent(
    elementId: 'parity.app-bar',
    runtimeLocator: _locator,
    configuration: BackAppBar.notifications(
      back: AppBarAction(label: 'Back', onPressed: () {}),
      notifications: const AppBarAction(
        label: 'Notifications',
        onPressed: null,
      ),
      artwork: const AssetAppIcon(
        AppIconId.notifications,
        style: AppIconStyle.outline,
        decorative: true,
      ),
    ),
  ),
);

void main() {
  parityGroup(
    rendersDir: '../../design/figma/2026-12-08_l1-renders',
    baselineName: 'l1b_pixel_baseline',
    cases: [
      _field('18562:5888', 'default'),
      _field('21056:710', 'default', lang: 'fa'),
      _field(
        '18563:6478',
        'success written',
        text: 'Written Text',
        feedback: const FieldFeedback.success(),
        status: AppFieldStatusTone.success,
        height: 106,
      ),
      _field(
        '18563:6508',
        'error written',
        text: 'Written Text',
        feedback: FieldFeedback.error('Supporting text.'),
        status: AppFieldStatusTone.error,
        height: 106,
      ),
      _otp('18832:8032', 'default'),
      _otp('18832:8109', 'error filled', text: 'P46883', error: true),
      _bar('18422:11474', 'en'),
      _bar('21033:127242', 'fa'),
      _item('18422:11156', AppNavigationItemState.inactive),
      _item('18422:11154', AppNavigationItemState.active),
      ParityCase(
        family: 'FIG-062 AppThumbnail',
        nodeId: '20119:658',
        name: 'icon',
        size: const Size(46, 46),
        // The Master glyph (a Fill bolt) is not in the 104-icon registry;
        // the icon box is masked, so any registered glyph measures the tile.
        build: () => const AppThumbnail.icon(
          elementId: 'parity.thumbnail',
          runtimeLocator: _locator,
          icon: AssetAppIcon(AppIconId.add),
        ),
      ),
      _appBar('18618:13169', 'en'),
      _appBar('21035:142', 'fa'),
      for (final (node, lang, h) in [
        ('18994:23695', 'en', 164.0),
        ('21056:1383', 'fa', 168.0),
      ])
        ParityCase(
          family: 'FIG-014 AppTextField.labeled',
          // The Master input stroke sits 1px outside the 370 frame.
          masterBleed: 1,
          nodeId: node,
          name: 'default multiline',
          lang: lang,
          size: Size(370, h),
          width: 370,
          build: () => AppTextField(
            elementId: 'parity.labeled',
            runtimeLocator: _locator,
            label: 'Text Field Label',
            options: FieldInputOptions(
              controller: TextEditingController(),
              presentation: FieldInputPresentation.labeled,
              leading: const AssetAppIcon(AppIconId.person, decorative: true),
              hint: 'Text Field Place Holder',
              supportingText: 'Supporting text.',
              multiline: true,
              showRequirement: true,
              requirementLabels: _requirement,
            ),
          ),
        ),
      ParityCase(
        family: 'FIG-015 AppPasswordField',
        nodeId: '18675:14622',
        name: 'default visibility on',
        size: const Size(370, 102),
        width: 370,
        build: () => AppPasswordField(
          elementId: 'parity.password',
          runtimeLocator: _locator,
          label: 'Password Field Label',
          showPasswordLabel: 'Show password',
          hidePasswordLabel: 'Hide password',
          options: FieldInputOptions(
            controller: TextEditingController(),
            hint: 'Place Holder',
            supportingText: "That password doesn't match.",
            showRequirement: true,
            requirementLabels: _requirement,
          ),
        ),
      ),
    ],
  );
}
