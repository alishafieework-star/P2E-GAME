// W5 T3 pixel parity for the L1 families beyond Button (ADR-DS-10): Badge,
// Switch, Radio, Pager Dots, Divider, Progress Bar and Chip against read-only
// Master renders in design/figma/2026-12-08_l1-renders/ (Dark, scale 1x).
// Regenerate the ratchet baseline with
// `flutter test --dart-define=PARITY_WRITE=true test/figma_parity/l1_master_pixel_test.dart`.
import 'package:flutter/widgets.dart';
import 'package:p2e_design_system/design_system.dart';

import 'parity_harness.dart';

const _locator = UiRuntimeLocator(routeName: 'parity', routeInstanceId: 'p1');

List<ParityCase> _badges() {
  const sets = {
    BadgeSize.small: (
      'FIG-010',
      Size(65, 18),
      ['16448:1664', '16448:1670', '16448:1676', '16448:1682', '16448:1688'],
    ),
    BadgeSize.medium: (
      'FIG-011',
      Size(75, 20),
      ['18437:2202', '18437:2208', '18437:2214', '18437:2220', '18437:2226'],
    ),
    BadgeSize.large: (
      'FIG-012',
      Size(86, 22),
      ['18437:2276', '18437:2282', '18437:2288', '18437:2294', '18437:2300'],
    ),
  };
  return [
    for (final MapEntry(key: size, value: (fig, frame, nodes)) in sets.entries)
      for (final (i, appearance) in BadgeAppearance.values.indexed)
        ParityCase(
          family: '$fig AppBadge',
          nodeId: nodes[i],
          name: '${size.name} ${appearance.name}',
          size: frame,
          build: () => AppBadge(
            elementId: 'parity.badge',
            runtimeLocator: _locator,
            label: 'Text Label',
            size: size,
            appearance: appearance,
            iconMode: BadgeIconMode.fill,
          ),
        ),
  ];
}

List<ParityCase> _switches() {
  ParityCase c(String node, bool on, bool enabled, String lang) => ParityCase(
    family: 'FIG-027 AppSwitch',
    nodeId: node,
    name: '${on ? 'on' : 'off'}${enabled ? '' : ' disabled'}',
    lang: lang,
    size: const Size(48, 28),
    frameKey: const ValueKey('parity.switch.track'),
    build: () => AppSwitch(
      elementId: 'parity.switch',
      runtimeLocator: _locator,
      label: 'Switch',
      state: on ? AppSwitchState.on : AppSwitchState.off,
      onChanged: enabled ? (_) {} : null,
    ),
  );
  return [
    c('19875:23', true, true, 'en'),
    c('19875:26', false, true, 'en'),
    c('19907:58376', true, false, 'en'),
    c('19907:58379', false, false, 'en'),
    c('21056:1636', true, true, 'fa'),
    c('21056:1639', false, true, 'fa'),
  ];
}

List<ParityCase> _radios() => [
  for (final (node, name, selected, enabled) in const [
    ('19875:15', 'selected', true, true),
    ('19875:18', 'default', false, true),
    ('20303:6', 'disabled', false, false),
  ])
    ParityCase(
      family: 'FIG-026 AppRadioMark',
      nodeId: node,
      name: name,
      size: const Size(24, 24),
      frameKey: const ValueKey('radio-master-mark'),
      build: () => AppRadioMark(
        elementId: 'parity.radio',
        runtimeLocator: _locator,
        selected: selected,
        enabled: enabled,
      ),
    ),
];

List<ParityCase> _pager() => [
  for (final (i, node) in const ['20490:31', '20490:35', '20490:39'].indexed)
    ParityCase(
      family: 'FIG-151 AppPageIndicator.pager',
      nodeId: node,
      name: 'active ${i + 1}',
      size: const Size(44, 6),
      build: () => AppPageIndicator(
        elementId: 'parity.pager',
        runtimeLocator: _locator,
        count: 3,
        index: i,
        style: AppPageIndicatorStyle.pager,
      ),
    ),
];

List<ParityCase> _progress() => [
  for (final (node, value, lang) in const [
    ('19882:20', 0.0, 'en'),
    ('19882:40', 0.5, 'en'),
    ('19882:60', 1.0, 'en'),
    ('21032:113473', 0.5, 'fa'),
  ])
    ParityCase(
      family: 'FIG-031 AppProgressBar.brand',
      nodeId: node,
      name: 'value ${(value * 100).round()}',
      lang: lang,
      size: const Size(306, 6),
      width: 306,
      build: () => AppProgressBar(
        elementId: 'parity.progress',
        runtimeLocator: _locator,
        value: value,
        tone: AppProgressTone.brand,
        animated: false,
      ),
    ),
];

List<ParityCase> _chips() => [
  for (final (node, selected) in const [
    ('19858:37010', true),
    ('19862:42702', false),
  ])
    ParityCase(
      family: 'FIG-025 AppFilterChip.master',
      nodeId: node,
      name: selected ? 'selected' : 'default',
      size: const Size(135, 36),
      // Master copy is the placeholder "None · Count"; code takes an int count.
      hugWidth: true,
      frameKey: const ValueKey('chip-master-frame'),
      build: () => AppFilterChip(
        elementId: 'parity.chip',
        runtimeLocator: _locator,
        label: 'None',
        count: 12,
        selected: selected,
        onSelected: (_) {},
        leadingIcon: const AssetAppIcon(AppIconId.check),
        presentation: AppFilterChipPresentation.master,
      ),
    ),
];

List<ParityCase> _tabs() => [
  for (final (node, labels, selected, lang) in const [
    ('19875:104', ['Active', 'History'], 0, 'en'),
    ('19875:119', ['Overview', 'Missions', 'Reviews'], 0, 'en'),
    ('19875:140', ['All', 'Rewards', 'Social', 'Games'], 0, 'en'),
    (
      '19875:167',
      ['Community', 'Ranks', 'Clan', 'Friends', 'Campaigns'],
      0,
      'en',
    ),
    // FA twin: Master keeps the EN labels and mirrors the order (RTL).
    ('21059:3379', ['Overview', 'Missions', 'Reviews'], 0, 'fa'),
  ])
    ParityCase(
      family: 'FIG-022 AppSegmentedTabs.master',
      nodeId: node,
      name: '${labels.length} items',
      lang: lang,
      size: const Size(370, 44),
      width: 370,
      build: () => AppSegmentedTabs(
        elementId: 'parity.tabs',
        runtimeLocator: _locator,
        tabs: [for (final l in labels) AppSegmentedTabItem(label: l)],
        selectedIndex: selected,
        onChanged: (_) {},
        style: AppSegmentedTabsStyle.master,
      ),
    ),
];

void main() {
  parityGroup(
    rendersDir: '../../design/figma/2026-12-08_l1-renders',
    baselineName: 'l1_pixel_baseline',
    cases: [
      ..._badges(),
      ..._switches(),
      ..._radios(),
      ..._pager(),
      ParityCase(
        family: 'FIG-052 AppDivider',
        nodeId: '20246:140050',
        name: 'divider',
        size: const Size(370, 1),
        width: 370,
        build: () => const AppDivider(
          elementId: 'parity.divider',
          runtimeLocator: _locator,
        ),
      ),
      ..._progress(),
      ..._chips(),
      ..._tabs(),
    ],
  );
}
