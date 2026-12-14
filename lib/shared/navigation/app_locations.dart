/// Product locations shared by features and the app shell.
abstract final class AppLocations {
  static const home = '/home';
  static String homeStory(String id) => '$home/story/$id';
  static String homeReel(String id) => '$home/reel/$id';
  static const missions = '/missions';
  static const profile = '/profile';
  static const accountMenu = '/account';
  static const identityVerification = '$accountMenu/identity-verification';
  static String accountDestination(String destination) =>
      '$accountMenu/$destination';
  static const notifications = '/notifications';

  /// Roots of the shell's tabs. They are switched with `go`: pushing one
  /// over a pushed page duplicates the shell's page keys and breaks the
  /// Navigator.
  static const tabRoots = {home, missions, games, leaderboard, shop};

  /// Opens an in-app [path] from a notification: a tab root switches tabs,
  /// anything else is pushed. Anything that is not an in-app path is ignored.
  static bool isInApp(String path) =>
      path.startsWith('/') && !path.startsWith('//');
  static const notificationSettings = '$notifications/settings';
  static const help = '/help';
  static const helpSearch = '$help/search';
  static const helpNewTicket = '$help/tickets/new';

  /// Help Center opened from a page that knows its area: [tab] is 0 Home,
  /// 1 FAQ, 2 Tickets; [department] is a FAQ filter id (for example "store").
  static String helpFor({int tab = 0, String? department}) {
    final query = <String, String>{
      if (tab != 0) 'tab': '$tab',
      'department': ?department,
    };
    return query.isEmpty
        ? help
        : Uri(path: help, queryParameters: query).toString();
  }

  /// New ticket opened from somewhere that already knows the problem: a
  /// prize order (jumps to the message step), or an answer that did not help.
  static String helpNewTicketFor({
    String? department,
    String? topicId,
    String? orderId,
    String? answerId,
  }) {
    final query = <String, String>{
      'department': ?department,
      'topic': ?topicId,
      'order': ?orderId,
      'answer': ?answerId,
    };
    return query.isEmpty
        ? helpNewTicket
        : Uri(path: helpNewTicket, queryParameters: query).toString();
  }

  static String helpChat(String ticketId) =>
      '$help/tickets/${Uri.encodeComponent(ticketId)}';
  static String helpAnswer(String id) =>
      '$help/answers/${Uri.encodeComponent(id)}';
  static const missionReady = '/missions/ready';
  static const missionWaiting = '/missions/waiting';
  static const missionGames = '/missions/games';
  static const missionApps = '/missions/apps';
  static const missionQa = '/missions/qa';
  static const missionSurveys = '/missions/surveys';
  static const missionPlatform = '/missions/platform';
  static const games = '/games';
  static const gamesBookmarks = '$games/bookmarks';
  static const gamesDownloads = '$games/downloads';
  static const gamesSearch = '$games/search';
  static const gamesCharts = '$games/charts';
  static String gamesReel(String id, {String? moduleId}) =>
      '$games/reels/${Uri.encodeComponent(id)}'
      '${moduleId == null ? '' : '?module=${Uri.encodeQueryComponent(moduleId)}'}';
  static const leaderboard = '/leaderboard';
  static const shop = '/shop';
  static const shopCoins = '/shop/coins';
  static const shopPackages = '/shop/packages';
  static const shopInternet = '/shop/packages/internet';
  static const shopHistory = '/shop/history';
  static const shopPrizes = '/shop/prizes';
  static const shopInventory = '/shop/physical/inventory';
  static String shopPrizeRedeem(String sku, {bool cash = false}) =>
      '/shop/physical/start?sku=${Uri.encodeComponent(sku)}&tender=${cash ? 'cash' : 'points'}';
  static String shopPrize(String id) =>
      '$shopPrizes/${Uri.encodeComponent(id)}';

  /// Coin-pack payment page. [index] is the sample catalog position.
  static String shopBuy(int index) => '/shop/buy/$index';

  /// Shop frames that replace the tab Navigator: Coin Packs, MCI Packages,
  /// History and Buy Coins. Game details on this tab still keep it (D-121).
  static bool shopCoversNavigator(String path) =>
      path == shopCoins ||
      path == shopPackages ||
      path == shopInternet ||
      path == shopHistory ||
      path == shopPrizes ||
      path.startsWith('$shopPrizes/') ||
      path.startsWith('$shop/physical/') ||
      path.startsWith('$shop/buy/');

  /// Tab roots in Navigator order.
  static const tabs = [home, missions, games, leaderboard, shop];

  static String game(String id) => '/game/${Uri.encodeComponent(id)}';
  static String quest(String id) => '/quest/${Uri.encodeComponent(id)}';
  static String missionApp(String id) =>
      '$missionApps/${Uri.encodeComponent(id)}';
  static String missionQaItem(String id) =>
      '$missionQa/${Uri.encodeComponent(id)}';
  static String missionSurveyIntro(String id) =>
      '$missionSurveys/intro/${Uri.encodeComponent(id)}';
  static String missionSurveyAttempt(String id) =>
      '$missionSurveys/attempt/${Uri.encodeComponent(id)}';
  static String campaign(String id) => '/campaign/${Uri.encodeComponent(id)}';

  /// Server category or list id to a Mission route. Unknown ids do not navigate.
  static String? missionChild(String id) => switch (id) {
    'ready' => missionReady,
    'waiting' => missionWaiting,
    'games' => missionGames,
    'apps' => missionApps,
    'qa' => missionQa,
    'surveys' => missionSurveys,
    'platform' => missionPlatform,
    _ => null,
  };

  /// Game details under a tab (D-121) or the full-screen Mission games list.
  static String gameOn(String base, String id) =>
      '$base/game/${Uri.encodeComponent(id)}';

  static String reviewsOn(String tab, String id) =>
      '${gameOn(tab, id)}/reviews';

  static String studioOn(String tab, String studioId) =>
      '$tab/studio/${Uri.encodeComponent(studioId)}';

  static String tabOf(String path) {
    for (final tab in tabs) {
      if (path == tab || path.startsWith('$tab/')) return tab;
    }
    return home;
  }

  static String gameBaseOf(String path) =>
      path.startsWith('$missionGames/game/') ? missionGames : tabOf(path);

  static String gameFrom(String path, String id) =>
      gameOn(gameBaseOf(path), id);
}
