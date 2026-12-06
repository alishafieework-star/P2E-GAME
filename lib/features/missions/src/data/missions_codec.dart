import '../domain/mission_flow.dart';
import '../domain/models.dart';

/// Wire JSON for the temporary missions contract. Unknown kinds and states
/// fail closed; they are never rewritten as a nearby supported value.
abstract final class MissionCodec {
  static MissionPage page(Map<String, dynamic> json) => MissionPage(
    title: _copy(json['title']),
    subtitle: _copy(json['subtitle']),
    accountId: _string(json['accountId']),
    placement: _string(json['placement']),
    wallet: wallet(json['wallet']),
    modules: [for (final raw in _list(json['modules'])) module(_map(raw))],
    quests: json['quests'] == null
        ? const QuestBoard(quests: [], attentionCount: 0)
        : board(json['quests']),
  );

  static MissionWallet wallet(Object? raw) {
    final json = _map(raw);
    return MissionWallet(
      revision: json['revision'] == null ? null : _int(json['revision']),
      points: _int(json['points']),
      coins: _int(json['coins']),
    );
  }

  static QuestBoard board(Object? raw) {
    final json = _map(raw);
    return QuestBoard(
      attentionCount: _int(json['attentionCount']),
      quests: [for (final item in _list(json['quests'])) quest(_map(item))],
    );
  }

  static MissionModule module(Map<String, dynamic> json) {
    final id = _string(json['id']);
    final variant = _variant(json['variant']);
    if (json['kind'] != 'tasks' && variant != 'hero') {
      throw const FormatException('unsupported_variant');
    }
    switch (json['kind']) {
      case 'slider':
        return MissionSliderModule(id, variant, [
          for (final raw in _list(json['slides'])) slide(_map(raw)),
        ]);
      case 'categories':
        return MissionCategoryModule(id, variant, [
          for (final raw in _list(json['categories'])) category(_map(raw)),
        ]);
      case 'sponsoredQuest':
        final launch = action(_map(json['action']));
        final gameId = _string(json['gameId']);
        if (launch.intent != MissionIntent.launch ||
            launch.targetId != gameId) {
          throw const FormatException('invalid_sponsored_launch');
        }
        final explanation = _map(json['explanation']);
        return MissionSponsoredQuestModule(
          id,
          variant,
          title: _string(json['title']),
          gameId: gameId,
          content: cardContent(json),
          action: launch,
          rewards: [
            for (final raw in _list(json['rewards']))
              MissionReward(
                kind: _named(
                  MissionRewardKind.values,
                  _map(raw)['kind'],
                  'unsupported_reward',
                ),
                amount: _int(_map(raw)['amount']),
              ),
          ],
          explanation: MissionAdExplanation(
            title: _string(explanation['title']),
            reasons: [
              for (final reason in _list(explanation['reasons']))
                _string(reason),
            ],
          ),
        );
      case 'tasks':
        return MissionTaskModule(id, variant, [
          for (final raw in _list(json['tasks'])) task(_map(raw)),
        ], title: _copy(json['title']));
      case 'apps':
        return MissionAppModule(id, variant, _string(json['title']), [
          for (final raw in _list(json['apps'])) partnerApp(_map(raw)),
        ]);
      case 'qa':
        return MissionQaModule(id, variant, [
          for (final raw in _list(json['items']))
            QaItem(
              actionAppearance: _named(
                MissionActionAppearance.values,
                _map(raw)['actionAppearance'] ?? 'accent',
                'unsupported_variant',
              ),
              content: cardContent(_map(raw)),
              id: _string(_map(raw)['id']),
              title: _string(_map(raw)['title']),
              availability: _named(
                QaAvailability.values,
                _map(raw)['availability'],
                'unsupported_state',
              ),
            ),
        ], title: _copy(json['title']));
      case 'surveys':
        return MissionSurveyModule(id, variant, _string(json['title']), [
          for (final raw in _list(json['items']))
            SurveyItem(
              actionAppearance: _named(
                MissionActionAppearance.values,
                _map(raw)['actionAppearance'] ?? 'accent',
                'unsupported_variant',
              ),
              content: cardContent(_map(raw)),
              id: _string(_map(raw)['id']),
              title: _string(_map(raw)['title']),
              listing: _named(
                SurveyListing.values,
                _map(raw)['listing'],
                'unsupported_state',
              ),
            ),
        ]);
      case 'platform':
        return MissionPlatformModule(id, variant, _string(json['title']), [
          for (final raw in _list(json['entries']))
            PlatformEntry(
              quest: _map(raw)['quest'] == null
                  ? null
                  : quest(_map(_map(raw)['quest'])),
              content: cardContent(_map(raw)),
              id: _string(_map(raw)['id']),
              title: _string(_map(raw)['title']),
              intent: _named(
                PlatformIntent.values,
                _map(raw)['intent'],
                'unsupported_variant',
              ),
              targetId: _string(_map(raw)['targetId']),
            ),
        ]);
      default:
        throw const FormatException('unsupported_variant');
    }
  }

  static MissionCardContent cardContent(Map<String, dynamic> json) {
    final raw = json['presentation'];
    if (raw is! Map) return const MissionCardContent();
    final data = Map<String, dynamic>.from(raw);
    return MissionCardContent(
      badgeLabel: _copy(data['badgeLabel']),
      badgeKind: data['badgeKind'] == null
          ? MissionBadgeKind.timer
          : _named(
              MissionBadgeKind.values,
              data['badgeKind'],
              'unsupported_variant',
            ),
      pageSubtitle: _copy(data['pageSubtitle']),
      subtitle: _copy(data['subtitle']),
      subtitleMark: _copy(data['subtitleMark']),
      stepRewardFormats: [
        for (final value in _list(data['stepRewardFormats'] ?? const []))
          _named(
            MissionRewardAmountFormat.values,
            value,
            'unsupported_reward_format',
          ),
      ],
      description: _copy(data['description']),
      note: _copy(data['note']),
      heading: _copy(data['heading']),
      rewardPoints: data['rewardPoints'] is int
          ? data['rewardPoints'] as int
          : 0,
      progress: data['progress'] is num ? _double(data['progress']) : null,
      panels: [
        for (final raw in _list(data['panels'] ?? const []))
          MissionPanelContent(
            action: _map(raw)['action'] == null
                ? null
                : action(_map(_map(raw)['action'])),
            title: _string(_map(raw)['title']),
            description: _copy(_map(raw)['description']),
            note: _copy(_map(raw)['note']),
            progress: _map(raw)['progress'] is num
                ? _double(_map(raw)['progress'])
                : null,
            rewardPoints: _int(_map(raw)['rewardPoints'] ?? 0),
            rewardTokens: _int(_map(raw)['rewardTokens'] ?? 0),
          ),
      ],
      sections: [
        for (final raw in _list(data['sections'] ?? const []))
          MissionSectionContent(
            rewardLabel: _copy(_map(raw)['rewardLabel']),
            reward: _copy(_map(raw)['reward']),
            rewardCashIrr: _map(raw)['rewardCashIrr'] == null
                ? null
                : _int(_map(raw)['rewardCashIrr']),
            instructions: [
              for (final item in _list(_map(raw)['instructions'] ?? const []))
                MissionInstruction(
                  kind: _named(
                    MissionInstructionKind.values,
                    _map(item)['kind'],
                    'unsupported_variant',
                  ),
                  text: _string(_map(item)['text']),
                ),
            ],
            presentation: _map(raw)['presentation'] == null
                ? MissionSectionPresentation.plain
                : _named(
                    MissionSectionPresentation.values,
                    _map(raw)['presentation'],
                    'unsupported_variant',
                  ),
            title: _copy(_map(raw)['title']),
            rows: [
              for (final row in _list(_map(raw)['rows'] ?? const []))
                MissionDetailRow(
                  label: _string(_map(row)['label']),
                  value: _string(_map(row)['value']),
                ),
            ],
            paragraphs: [
              for (final text in _list(_map(raw)['paragraphs'] ?? const []))
                _string(text),
            ],
          ),
      ],
      iconUrl: data['iconUrl'] is String
          ? Uri.tryParse(data['iconUrl'] as String)
          : null,
      rewardTokens: data['rewardTokens'] is int
          ? data['rewardTokens'] as int
          : 0,
      rows: [
        for (final row in _list(data['rows'] ?? const []))
          MissionDetailRow(
            label: _string(_map(row)['label']),
            value: _string(_map(row)['value']),
          ),
      ],
    );
  }

  static MissionSlide slide(Map<String, dynamic> json) => MissionSlide(
    caption: _copy(json['caption']),
    description: _copy(json['description']),
    id: _string(json['id']),
    title: _copy(json['title']),
    imageUrl: Uri.parse(_copy(json['imageUrl'])),
    action: action(_map(json['action'])),
  );

  static MissionAction action(Map<String, dynamic> json) => MissionAction(
    intent: _named(MissionIntent.values, json['intent'], 'unsupported_variant'),
    targetId: _string(json['targetId']),
  );

  static MissionCategory category(Map<String, dynamic> json) {
    if (!const {
      'games',
      'apps',
      'platform',
      'qa',
      'surveys',
    }.contains(json['id'])) {
      throw const FormatException('unsupported_variant');
    }
    return MissionCategory(
      completedCount: json['completedCount'] == null
          ? null
          : _int(json['completedCount']),
      totalCount: json['totalCount'] == null ? null : _int(json['totalCount']),
      id: _string(json['id']),
      title: _string(json['title']),
      badge: _int(json['badge']),
      progress: _double(json['progress']),
      summary: json['summary'] is String ? json['summary'] as String : '',
      rewardPoints: json['rewardPoints'] is int
          ? json['rewardPoints'] as int
          : 0,
      rewardTokens: json['rewardTokens'] is int
          ? json['rewardTokens'] as int
          : 0,
      wide: json['wide'] == true,
    );
  }

  static MissionTask task(Map<String, dynamic> json) => MissionTask(
    content: cardContent(json),
    id: _string(json['id']),
    title: _string(json['title']),
    state: _named(MissionTaskState.values, json['state'], 'unsupported_state'),
    rewardId: _string(json['rewardId']),
    rewardPoints: _int(json['rewardPoints']),
    progress: _double(json['progress']),
    questId: json['questId'] == null ? null : _string(json['questId']),
    gameId: json['gameId'] == null ? null : _string(json['gameId']),
  );

  static MissionTaskDetail taskDetail(Map<String, dynamic> json) =>
      MissionTaskDetail(
        id: _string(json['id']),
        title: _string(json['title']),
        state: _named(
          MissionTaskState.values,
          json['state'],
          'unsupported_state',
        ),
        rewardId: _string(json['rewardId']),
        rewardPoints: _int(json['rewardPoints']),
        rows: [
          for (final raw in _list(json['rows']))
            MissionDetailRow(
              label: _string(_map(raw)['label']),
              value: _string(_map(raw)['value']),
            ),
        ],
        steps: [
          for (final raw in _list(json['steps']))
            MissionStatusStep(
              title: _string(_map(raw)['title']),
              done: _map(raw)['done'] == true,
            ),
        ],
      );

  static Quest quest(Map<String, dynamic> json) {
    final game = _map(json['game']);
    return Quest(
      id: _string(json['id']),
      started: json['started'] == true,
      deadline: DateTime.parse(_string(json['deadline'])),
      game: QuestGame(
        gameId: _string(game['gameId']),
        name: _string(game['name']),
        creator: _string(game['creator']),
        icon: Uri.parse(_string(game['icon'])),
        banner: game['banner'] == null
            ? null
            : Uri.parse(_string(game['banner'])),
        offerTitle: game['offerTitle'] as String?,
        offerSummary: game['offerSummary'] as String?,
        access: _named(
          QuestGameAccess.values,
          game['access'],
          'unsupported_state',
        ),
      ),
      steps: [
        for (final raw in _list(json['steps']))
          QuestStep(
            rewardPoints: _int(_map(raw)['rewardPoints']),
            completed: _map(raw)['completed'] == true,
          ),
      ],
    );
  }

  static MissionQuestDetail questDetail(Map<String, dynamic> json) =>
      MissionQuestDetail(
        checklist: [
          for (final raw in _list(json['checklist'] ?? const []))
            MissionStatusStep(
              title: _string(_map(raw)['title']),
              done: _map(raw)['done'] == true,
            ),
        ],
        content: cardContent(json),
        quest: quest(_map(json['quest'])),
        state: _named(
          MissionQuestState.values,
          json['state'],
          'unsupported_state',
        ),
        rewardClaimed: json['rewardClaimed'] == true,
        rewardId: json['rewardId'] == null ? null : _string(json['rewardId']),
      );

  static PartnerApp partnerApp(Map<String, dynamic> json) => PartnerApp(
    primaryAction: json['primaryAction'] == null
        ? PartnerAppAction.automatic
        : _named(
            PartnerAppAction.values,
            json['primaryAction'],
            'unsupported_variant',
          ),
    content: cardContent(json),
    id: _string(json['id']),
    title: _string(json['title']),
    state: _named(PartnerAppState.values, json['state'], 'unsupported_state'),
    progress: json['progress'] == null ? null : _double(json['progress']),
    rewardId: json['rewardId'] == null ? null : _string(json['rewardId']),
    rewardPoints: json['rewardPoints'] == null ? 0 : _int(json['rewardPoints']),
    rewardClaimed: json['rewardClaimed'] == true,
  );

  static QaDetail qa(Map<String, dynamic> json) => QaDetail(
    content: cardContent(json),
    id: _string(json['id']),
    title: _string(json['title']),
    availability: _named(
      QaAvailability.values,
      json['availability'],
      'unsupported_state',
    ),
  );

  static CampaignDetail campaign(Map<String, dynamic> json) => CampaignDetail(
    content: cardContent(json),
    id: _string(json['id']),
    title: _string(json['title']),
    joined: json['joined'] == true,
    launchTargetId: _string(json['launchTargetId']),
  );

  static MissionOperation operation(Map<String, dynamic> json) =>
      MissionOperation(
        requestId: _string(json['requestId']),
        status: _named(
          MissionOperationStatus.values,
          json['status'],
          'unsupported_state',
        ),
        fresh: json['fresh'] == true,
        wallet: wallet(json['wallet']),
        rewardPoints: _int(json['rewardPoints']),
        code: json['code'] as String?,
      );

  static MissionFilterSchema filterSchema(Map<String, dynamic> json) =>
      MissionFilterSchema(
        surface: _string(json['surface']),
        groups: [
          for (final raw in _list(json['groups']))
            MissionFilterGroup(
              id: _string(_map(raw)['id']),
              title: _string(_map(raw)['title']),
              mode: _named(
                MissionSelectionMode.values,
                _map(raw)['mode'],
                'unsupported_variant',
              ),
              defaultOptionIds: [
                for (final id in _list(_map(raw)['defaultOptionIds']))
                  _string(id),
              ],
              options: [
                for (final option in _list(_map(raw)['options']))
                  MissionFilterOption(
                    id: _string(_map(option)['id']),
                    title: _string(_map(option)['title']),
                    resetsGroup: _map(option)['resetsGroup'] == true,
                    iconId: _map(option)['icon'] as String?,
                  ),
              ],
            ),
        ],
      );

  static MissionFilterResult filterResult(Map<String, dynamic> json) {
    final selection = <String, List<String>>{};
    final rawSelection = _map(json['selection']);
    for (final entry in rawSelection.entries) {
      selection[entry.key] = [for (final id in _list(entry.value)) _string(id)];
    }
    return MissionFilterResult(
      surface: _string(json['surface']),
      selection: selection,
      itemIds: [for (final id in _list(json['itemIds'])) _string(id)],
    );
  }

  static InviteDetail invite(Map<String, dynamic> json) => InviteDetail(
    code: _string(json['code']),
    description: _string(json['description']),
    progressLabel: _string(json['progressLabel']),
    timing: _string(json['timing']),
  );

  static SurveyAttempt attempt(Map<String, dynamic> json) => SurveyAttempt(
    content: cardContent(json),
    id: _string(json['id']),
    surveyId: _string(json['surveyId']),
    questionCount: _int(json['questionCount']),
    index: _int(json['index']),
    fresh: json['fresh'] == true,
    answers: [
      for (final raw in _list(json['answers']))
        SurveyAnswer(
          question: question(_map(_map(raw)['question'])),
          optionId: _string(_map(raw)['optionId']),
        ),
    ],
    question: json['question'] == null
        ? null
        : question(_map(json['question'])),
    outcome: json['outcome'] == null
        ? null
        : _named(SurveyOutcome.values, json['outcome'], 'unsupported_state'),
  );

  static SurveyQuestion question(Map<String, dynamic> json) => SurveyQuestion(
    title: _copy(json['title']),
    subtitle: _copy(json['subtitle']),
    id: _string(json['id']),
    kind: _named(
      SurveyQuestionKind.values,
      json['kind'],
      'unsupported_variant',
    ),
    options: [
      for (final raw in _list(json['options']))
        SurveyOption(
          id: _string(_map(raw)['id']),
          title: _string(_map(raw)['title']),
        ),
    ],
  );

  static String _variant(Object? raw) {
    if (raw == 'hero' || raw == 'compact') return raw! as String;
    throw const FormatException('unsupported_variant');
  }

  static T _named<T extends Enum>(List<T> values, Object? raw, String code) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    throw FormatException(code);
  }

  static Map<String, dynamic> _map(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    throw const FormatException('invalid');
  }

  static List<Object?> _list(Object? raw) {
    if (raw is List) return raw;
    throw const FormatException('invalid');
  }

  static String _copy(Object? raw) {
    if (raw == null) return '';
    if (raw is String) return raw;
    throw const FormatException('invalid');
  }

  static String _string(Object? raw) {
    if (raw is String && raw.isNotEmpty) return raw;
    throw const FormatException('invalid');
  }

  static int _int(Object? raw) {
    if (raw is int) return raw;
    throw const FormatException('invalid');
  }

  static double _double(Object? raw) {
    if (raw is num && raw.isFinite) return raw.toDouble();
    throw const FormatException('invalid');
  }
}
