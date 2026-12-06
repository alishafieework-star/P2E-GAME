import 'dart:convert';

import '../domain/shop_catalog.dart';
import '../domain/shop_physical.dart';
import 'shop_api.dart';

/// Development-only server state. Outcomes and inventory are never fabricated
/// in presentation. Each authenticated cookie has its own independent records.
abstract final class DevPhysicalShopApi {
  static final _accounts = <String, _Account>{};
  static int _serial = 0;

  /// Test/backend control, deliberately absent from the product interface.
  static void configure(
    String account, {
    bool rejectIdentity = false,
    int points = 45325,
    List<Map<String, String>> media = const [
      {'kind': 'video', 'url': ''},
    ],
  }) {
    _accounts[account] = _Account(
      rejectIdentity: rejectIdentity,
      points: points,
      media: media,
    );
  }

  static ShopApiResponse handle(ShopApiRequest request) {
    final account = request.accountKey;
    if (account == null || account.isEmpty) {
      return const ShopApiResponse(401, '{"error":"unauthorized"}');
    }
    try {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final action = ShopPhysicalAction.values.byName(body['action'] as String);
      final fields = Map<String, String>.from(body['fields'] as Map? ?? {});
      final actor = _accounts.putIfAbsent(account, _Account.new);
      final identityVerified = request.verifiedIdentity || actor.verified;
      final requestedRef = body['reference'] as String?;
      _Redemption? flow = requestedRef == null
          ? null
          : actor.flows[requestedRef];
      if (requestedRef != null && flow == null) return _invalid();
      if (request.verifiedIdentity &&
          action == ShopPhysicalAction.read &&
          flow != null &&
          !flow.confirmed &&
          (flow.step == ShopPhysicalStep.identity ||
              flow.step == ShopPhysicalStep.rejected)) {
        flow.step = ShopPhysicalStep.verified;
      }
      if (action == ShopPhysicalAction.uploadIdentityPhoto) {
        if (flow == null ||
            flow.confirmed ||
            !{
              ShopPhysicalStep.identity,
              ShopPhysicalStep.rejected,
            }.contains(flow.step)) {
          return _invalid();
        }
        final raw = fields['bytes'];
        if (raw == null || raw.length > 6990508) return _invalid();
        final bytes = base64Decode(raw);
        final png =
            bytes.length >= 8 &&
            bytes[0] == 137 &&
            bytes[1] == 80 &&
            bytes[2] == 78 &&
            bytes[3] == 71;
        final jpeg =
            bytes.length >= 3 &&
            bytes[0] == 255 &&
            bytes[1] == 216 &&
            bytes[2] == 255;
        final name = fields['fileName']?.split(RegExp(r'[/\\]')).last;
        if ((!png && !jpeg) ||
            bytes.length > 5 * 1024 * 1024 ||
            name == null ||
            name.isEmpty) {
          return _invalid();
        }
        final photo = 'photo-${++_serial}';
        flow.photoReferences.add(photo);
        flow.photoReference = photo;
        flow.photoName = name;
        // The temporary backend validates content then retains metadata only.
        return ShopApiResponse(
          200,
          jsonEncode({'photoReference': photo, 'fileName': name}),
        );
      }
      if (action == ShopPhysicalAction.start) {
        actor.selected = 'physical';
        final prize = ShopCatalog.sample.prizes
            .where((p) => p.key == body['sku'])
            .firstOrNull;
        if (prize == null) return _invalid();
        flow = _Redemption(
          'R-${++_serial}',
          prize,
          identityVerified
              ? ShopPhysicalStep.address
              : ShopPhysicalStep.identity,
        );
        flow.cash = fields['tender'] == 'cash';
        actor.flows[flow.reference] = flow;
      }
      if (action == ShopPhysicalAction.read && fields['view'] != null) {
        final view = ShopPhysicalStep.values.byName(fields['view']!);
        if ({
          ShopPhysicalStep.inventory,
          ShopPhysicalStep.delivery,
          ShopPhysicalStep.voucher,
          ShopPhysicalStep.discount,
          ShopPhysicalStep.howTo,
          ShopPhysicalStep.support,
          ShopPhysicalStep.ticket,
          ShopPhysicalStep.ticketSent,
        }.contains(view)) {
          if ({
                ShopPhysicalStep.ticket,
                ShopPhysicalStep.ticketSent,
              }.contains(view) &&
              actor.ticket.isEmpty) {
            return _invalid();
          }
          if (view == ShopPhysicalStep.delivery) actor.selected = 'physical';
          if (view == ShopPhysicalStep.voucher ||
              view == ShopPhysicalStep.howTo) {
            actor.selected = 'voucher';
          }
          if (view == ShopPhysicalStep.discount) actor.selected = 'discount';
          return _snapshot(flow, actor, view);
        }
      }
      if (action == ShopPhysicalAction.inventory) {
        return _snapshot(flow, actor, ShopPhysicalStep.inventory);
      }
      if (action == ShopPhysicalAction.item) {
        final id = fields['id'];
        if (!{'physical', 'voucher', 'discount'}.contains(id)) {
          return _invalid();
        }
        actor.selected = id!;
        return _snapshot(flow, actor, switch (id) {
          'physical' => ShopPhysicalStep.delivery,
          'voucher' => ShopPhysicalStep.voucher,
          _ => ShopPhysicalStep.discount,
        });
      }
      if (action == ShopPhysicalAction.howTo) {
        return _snapshot(flow, actor, ShopPhysicalStep.howTo);
      }
      if (action == ShopPhysicalAction.support) {
        actor.ticketContext = fields['context'] ?? actor.selected;
        if (!{
          'physical',
          'voucher',
          'discount',
        }.contains(actor.ticketContext)) {
          return _invalid();
        }
        return _snapshot(flow, actor, ShopPhysicalStep.support);
      }
      if (action == ShopPhysicalAction.sendTicket) {
        if ([
          'topic',
          'description',
          'phone',
        ].any((k) => (fields[k] ?? '').trim().isEmpty)) {
          return _invalid();
        }
        final context = fields['context'] ?? actor.ticketContext;
        final item = _inventory(flow?.prize ?? ShopCatalog.sample.prizes.first)
            .where((item) => item['id'] == context)
            .firstOrNull;
        if (item == null) return _invalid();
        actor.ticketContext = context;
        actor.ticket = {
          ...fields,
          'status': 'Open',
          'id': '#T-${++_serial}',
          'related':
              '${item['title']} · ${context == 'voucher' ? 'R-4410 0087' : flow?.reference ?? 'R-5601 0042'}',
        };
        actor.messages = [
          {
            'author': 'You',
            'initials': 'A',
            'time': '11:05',
            'text': fields['description']!,
          },
          {
            'author': 'MyGame Support',
            'initials': 'M',
            'time': '11:40',
            'text': 'Hi! Tracking codes start working within 24 hours of sending. Please try again tomorrow, and reply here if it still doesn’t work.',
          },
        ];
        return _snapshot(flow, actor, ShopPhysicalStep.ticketSent);
      }
      if ({
        ShopPhysicalAction.ticket,
        ShopPhysicalAction.reply,
        ShopPhysicalAction.resolve,
      }.contains(action)) {
        if (actor.ticket.isEmpty) return _invalid();
        if (actor.ticket['status'] == 'Closed' &&
            action == ShopPhysicalAction.reply) {
          return _invalid();
        }
        if (action == ShopPhysicalAction.reply) {
          if ((fields['reply'] ?? '').trim().isEmpty) return _invalid();
          actor.messages.add({
            'author': 'You',
            'initials': 'A',
            'time': '11:42',
            'text': fields['reply']!,
          });
        }
        if (action == ShopPhysicalAction.resolve) {
          actor.ticket['status'] = 'Closed';
        } else if (actor.ticket['status'] != 'Closed') {
          actor.ticket['status'] = 'Answered';
        }
        return _snapshot(flow, actor, ShopPhysicalStep.ticket);
      }
      if (flow == null) return _invalid();
      switch (action) {
        case ShopPhysicalAction.retryIdentity:
          if (flow.step != ShopPhysicalStep.rejected &&
              flow.step != ShopPhysicalStep.identity) {
            return _invalid();
          }
          flow.step = ShopPhysicalStep.identity;
        case ShopPhysicalAction.submitIdentity:
          if (!flow.photoReferences.contains(fields['idPhoto'])) {
            return _invalid();
          }
          if (flow.step != ShopPhysicalStep.identity &&
              flow.step != ShopPhysicalStep.rejected) {
            return _invalid();
          }
          if ([
            'name',
            'nationalId',
            'birthDate',
            'idPhoto',
            'phone',
          ].any((k) => (fields[k] ?? '').trim().isEmpty)) {
            return _invalid();
          }
          if (!RegExp(r'^\d{10}$').hasMatch(fields['nationalId']!)) {
            return _invalid();
          }
          actor.identity = fields;
          flow.step = ShopPhysicalStep.reviewing;
        case ShopPhysicalAction.refreshIdentity:
          if (flow.step != ShopPhysicalStep.reviewing) return _invalid();
          actor.verified = !actor.rejectIdentity;
          flow.step = actor.verified
              ? ShopPhysicalStep.verified
              : ShopPhysicalStep.rejected;
        case ShopPhysicalAction.address:
          if (!identityVerified) return _invalid();
          flow.step = ShopPhysicalStep.address;
        case ShopPhysicalAction.saveAddress:
          if (!identityVerified || flow.confirmed) return _invalid();
          if (fields.containsKey('addressId')) {
            if (fields.length != 1 ||
                !{
                  ShopPhysicalStep.verified,
                  ShopPhysicalStep.address,
                  ShopPhysicalStep.review,
                }.contains(flow.step)) {
              return _invalid();
            }
            final address = request.resolveDeliveryAddress?.call(
              fields['addressId']!,
            );
            if (address == null ||
                address['addressId'] != fields['addressId'] ||
                !RegExp(r'^\d{10}$').hasMatch(address['postalCode'] ?? '') ||
                [
                  'address',
                  'plaque',
                  'unit',
                ].any((key) => (address[key] ?? '').trim().isEmpty)) {
              return _invalid();
            }
            final phone = (address['phone'] ?? actor.identity['phone'] ?? '')
                .trim();
            if (phone.isEmpty) return _invalid();
            // Backend formatting of the saved address, never inferred geography.
            flow.address = {
              ...address,
              'address':
                  '${address['address']}, Plaque ${address['plaque']}, Unit ${address['unit']}',
              'province': '',
              'city': '',
              'phone': phone,
            };
            flow.step = ShopPhysicalStep.review;
            break;
          }
          if ([
            'province',
            'city',
            'address',
            'postalCode',
            'phone',
          ].any((k) => (fields[k] ?? '').trim().isEmpty)) {
            return _invalid();
          }
          if (!RegExp(r'^\d{10}$').hasMatch(fields['postalCode']!)) {
            return _invalid();
          }
          flow.address = fields;
          flow.step = ShopPhysicalStep.review;
        case ShopPhysicalAction.confirm:
          if (!identityVerified || flow.address.isEmpty) return _invalid();
          if (!flow.confirmed) {
            if (!flow.cash) {
              if (actor.points < flow.prize.points) return _invalid();
              actor.points -= flow.prize.points;
            }
            flow.confirmed = true;
          }
          flow.step = ShopPhysicalStep.received;
        default:
          break;
      }
      return _snapshot(flow, actor, flow.step);
    } on Object {
      return _invalid();
    }
  }

  static ShopApiResponse _invalid() =>
      const ShopApiResponse(400, '{"error":"invalid_physical_request"}');

  static ShopApiResponse _snapshot(
    _Redemption? flow,
    _Account actor,
    ShopPhysicalStep step,
  ) {
    final p = flow?.prize ?? ShopCatalog.sample.prizes.first;
    final items = _inventory(p);
    final address = flow?.address ?? const <String, String>{};
    return ShopApiResponse(
      200,
      jsonEncode({
        'reference': flow?.reference ?? 'inventory',
        'step': step.name,
        'media': actor.media,
        'values': {
          'title': p.title,
          'ownedTitle': items
              .where((item) => item['id'] == actor.selected)
              .first['title'],
          'ownedItemId': actor.selected,
          'ownedReference': actor.selected == 'voucher'
              ? 'R-4410 0087'
              : flow?.reference ?? 'R-5601 0042',
          'supportContext': actor.ticketContext,
          'daysLeft': '2',
          'activeCount':
              '${items.where((item) => item['used'] != true).length}',
          'expiringCount':
              '${items.where((item) => item['used'] != true && item['status'] == 'Expiring').length}',
          'photoMaxBytes': '${5 * 1024 * 1024}',
          'photoReference': flow?.photoReference ?? '',
          'photoName': flow?.photoName ?? '',
          'reference': flow?.reference ?? 'R-5601 0042',
          'model': '${p.title} · ${p.details}',
          'points': '${p.points}',
          'tender': flow?.cash == true ? 'cash' : 'points',
          'cash': '${p.cash}',
          'balance': '${actor.points}',
          'balanceAfter':
              '${flow?.confirmed == true || flow?.cash == true ? actor.points : actor.points - p.points}',
          'name': actor.identity['name'] ?? 'Ali Rezaei',
          'nationalId': actor.identity['nationalId'] == null
              ? '001 ••• 5678'
              : '${actor.identity['nationalId']!.substring(0, 3)} ••• ${actor.identity['nationalId']!.substring(6)}',
          'city': address['city'] ?? 'Tehran',
          'addressId': address['addressId'] ?? '',
          'plaque': address['plaque'] ?? '',
          'unit': address['unit'] ?? '',
          'province': address['province'] ?? 'Tehran',
          'address': address['address'] ?? 'Valiasr St, No. 12, Unit 3',
          'postalCode': address['postalCode'] ?? '1234567890',
          'phone': address['phone'] ?? '0912 ••• 4567',
          'sent': '17 Nov 2026 · 10:42',
          'email': 'support@mygame.ir',
          'supportPhone': '021 0000 0000',
          'tracking': '2100 4455 8891',
          'receivedDate': '14 Nov 2026',
          'preparedDate': '15 Nov 2026',
          'postedDate': '17 Nov 2026',
          'code': actor.selected == 'discount'
              ? 'COIN20-8F3Q'
              : 'PRTN-7K2M-99XA',
          'voucherValue': '100,000 T',
          'partner': 'Partner store, site and app',
          'partnerUrl': 'https://example.com/',
          'validUntil': '13 Jan 2027',
          'discount': '20%',
          'discountUntil': '16 Nov 2026',
          'discountTime': '23:59',
          'ticketId': actor.ticket['id'] ?? '#T-20418',
          'ticketTopic': actor.ticket['topic'] ?? 'Prize not delivered',
          'ticketStatus': actor.ticket['status'] ?? 'Open',
          'ticketOpened': '17 Nov 2026 · 11:05',
          'section': 'Shop',
          'related': step == ShopPhysicalStep.support
              ? '${items.where((item) => item['id'] == actor.ticketContext).first['title']} · ${actor.ticketContext == 'voucher' ? 'R-4410 0087' : flow?.reference ?? 'R-5601 0042'}'
              : actor.ticket['related'] ??
                    '${p.title} · ${flow?.reference ?? 'R-5601 0042'}',
        },
        'items': items,
        'messages': actor.messages,
      }),
    );
  }

  static List<Map<String, Object?>> _inventory(ShopPrize p) => [
    {
      'id': 'physical',
      'kind': 'physical',
      'title': p.title,
      'subtitle': 'Sent to your address · tracking code ready',
      'status': 'On the way',
      'imageUrl': p.key == 'iphone-18-pro'
          ? 'shop/physical_inventory_phone.png'
          : p.imageUrl,
    },
    {
      'id': 'voucher',
      'kind': 'voucher',
      'title': 'Partner store voucher',
      'subtitle': 'Until 13 Jan 2027 · code and QR ready',
      'status': 'Active',
    },
    {
      'id': 'discount',
      'kind': 'discount',
      'title': '20% off a Coin pack',
      'subtitle': '2 days left · use at Coin checkout',
      'status': 'Expiring',
    },
    {
      'id': 'used-discount',
      'kind': 'discount',
      'title': '10% off a Coin pack',
      'subtitle': 'Discount code · used on 600 Coins',
      'status': 'Used · 2 Nov',
      'used': true,
    },
    {
      'id': 'expired-voucher',
      'kind': 'voucher',
      'title': 'Partner store voucher',
      'subtitle': 'Voucher · 50,000 T',
      'status': 'Expired · 30 Oct',
      'used': true,
    },
    {
      'id': 'used-internet',
      'kind': 'internet',
      'title': '3 GB Internet',
      'subtitle': 'MCI package',
      'status': 'Activated · 17 Oct',
      'used': true,
    },
  ];
}

final class _Account {
  _Account({
    this.rejectIdentity = false,
    this.points = 45325,
    this.media = const [
      {'kind': 'video', 'url': ''},
    ],
  });
  final bool rejectIdentity;
  final List<Map<String, String>> media;
  int points;
  bool verified = false;
  String selected = 'physical', ticketContext = 'physical';
  Map<String, String> identity = {}, ticket = {};
  List<Map<String, String>> messages = [];
  final flows = <String, _Redemption>{};
}

final class _Redemption {
  _Redemption(this.reference, this.prize, this.step);
  final String reference;
  final ShopPrize prize;
  ShopPhysicalStep step;
  bool confirmed = false;
  bool cash = false;
  final photoReferences = <String>{};
  String photoReference = '', photoName = '';
  Map<String, String> address = {};
}
