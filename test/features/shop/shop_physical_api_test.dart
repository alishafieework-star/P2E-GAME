import 'dart:convert';

import '../../support/shop_identity_image.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mygame_p2e/features/shop/src/data/dev_physical_shop_api.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_api.dart';
import 'package:mygame_p2e/features/shop/src/data/shop_physical_codec.dart';
import 'package:mygame_p2e/features/shop/src/domain/shop_physical.dart';

void main() {
  test('physical HTTP payload resolves original inventory and help media to the media server', () {
    const account = 'physical-media-origin';
    DevPhysicalShopApi.configure(
      account,
      media: [
        {'kind': 'image', 'url': 'shop/prize_iphone_detail.png'},
        {'kind': 'video', 'url': '', 'posterUrl': 'shop/prize_iphone.png'},
      ],
    );
    final response = DevShopApi.handle(
      ShopApiRequest(
        method: 'POST',
        path: '/v1/shop/physical',
        accountKey: account,
        mediaBase: 'http://127.0.0.1:8788',
        body: jsonEncode({'action': 'inventory'}),
      ),
    );
    expect(response.status, 200);
    final snapshot = ShopPhysicalCodec.read(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    expect(
      snapshot.items.first.imageUrl,
      'http://127.0.0.1:8788/shop/physical_inventory_phone.png',
    );
    expect(
      snapshot.media.first.url,
      'http://127.0.0.1:8788/shop/prize_iphone_detail.png',
    );
    expect(snapshot.media.last.url, isEmpty);
    expect(
      snapshot.media.last.posterUrl,
      'http://127.0.0.1:8788/shop/prize_iphone.png',
    );
  });
  ShopApiResponse send(
    String? account,
    ShopPhysicalAction action, {
    String? reference,
    String? sku,
    Map<String, String> fields = const {},
  }) {
    // Valid identity fixtures first upload their PNG through the real mock contract.
    if (action == ShopPhysicalAction.submitIdentity &&
        fields['idPhoto'] == 'development-upload-reference') {
      final uploaded = send(
        account,
        ShopPhysicalAction.uploadIdentityPhoto,
        reference: reference,
        fields: {'fileName': 'identity.png', 'bytes': shopIdentityImageBase64},
      );
      expect(uploaded.status, 200);
      fields = {
        ...fields,
        'idPhoto':
            (jsonDecode(uploaded.body) as Map)['photoReference'] as String,
      };
    }
    return DevShopApi.handle(
      ShopApiRequest(
        method: 'POST',
        path: '/v1/shop/physical',
        accountKey: account,
        body: jsonEncode({
          'action': action.name,
          'reference': ?reference,
          'sku': ?sku,
          'fields': fields,
        }),
      ),
    );
  }

  ShopPhysicalSnapshot read(ShopApiResponse r) {
    expect(r.status, 200, reason: r.body);
    return ShopPhysicalCodec.read(jsonDecode(r.body) as Map<String, dynamic>);
  }

  const identity = {
    'name': 'Ali Rezaei',
    'nationalId': '0012345678',
    'birthDate': '1990-01-01',
    'idPhoto': 'development-upload-reference',
    'phone': '09123456789',
  };
  const address = {
    'province': 'Tehran',
    'city': 'Tehran',
    'address': 'Valiasr St, No. 12, Unit 3',
    'postalCode': '1234567890',
    'phone': '09123456789',
  };

  test('physical requests require a user credential', () {
    expect(send(null, ShopPhysicalAction.inventory).status, 401);
  });

  test('owned page reloads preserve their server view and cannot advance a purchase', () {
    const account = 'physical-reentry';
    DevPhysicalShopApi.configure(account);
    final ref = read(
      send(account, ShopPhysicalAction.start, sku: 'iphone-18-pro'),
    ).reference;
    expect(
      read(
        send(
          account,
          ShopPhysicalAction.read,
          reference: ref,
          fields: {'view': 'review'},
        ),
      ).step,
      ShopPhysicalStep.identity,
    );
    for (final view in [
      ShopPhysicalStep.inventory,
      ShopPhysicalStep.delivery,
      ShopPhysicalStep.voucher,
      ShopPhysicalStep.discount,
      ShopPhysicalStep.howTo,
      ShopPhysicalStep.support,
    ]) {
      expect(
        read(
          send(account, ShopPhysicalAction.read, fields: {'view': view.name}),
        ).step,
        view,
      );
    }
    expect(
      send(account, ShopPhysicalAction.read, fields: {'view': 'ticket'}).status,
      400,
    );
    expect(
      read(send(account, ShopPhysicalAction.read, reference: ref))
          .value('balance'),
      '45325',
    );
  });

  test(
    'mock cash redemption never subtracts points and remains idempotent',
    () {
      const account = 'physical-cash';
      DevPhysicalShopApi.configure(account, points: 0);
      final ref = read(
        send(
          account,
          ShopPhysicalAction.start,
          sku: 'iphone-18-pro',
          fields: {'tender': 'cash'},
        ),
      ).reference;
      read(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: ref,
          fields: identity,
        ),
      );
      read(send(account, ShopPhysicalAction.refreshIdentity, reference: ref));
      read(
        send(
          account,
          ShopPhysicalAction.saveAddress,
          reference: ref,
          fields: address,
        ),
      );
      final confirmed = read(
        send(account, ShopPhysicalAction.confirm, reference: ref),
      );
      expect(confirmed.step, ShopPhysicalStep.received);
      expect(confirmed.value('tender'), 'cash');
      expect(confirmed.value('balance'), '0');
      expect(confirmed.value('balanceAfter'), '0');
      expect(
        read(send(account, ShopPhysicalAction.confirm, reference: ref))
            .value('balance'),
        '0',
      );
    },
  );

  test(
    'image references are issued by the server and scoped to the redemption',
    () {
      const account = 'physical-photo';
      DevPhysicalShopApi.configure(account);
      final first = read(
        send(account, ShopPhysicalAction.start, sku: 'iphone-18-pro'),
      ).reference;
      final second = read(
        send(account, ShopPhysicalAction.start, sku: 'ps5-pro'),
      ).reference;
      final photo = send(
        account,
        ShopPhysicalAction.uploadIdentityPhoto,
        reference: first,
        fields: {'fileName': 'identity.png', 'bytes': shopIdentityImageBase64},
      );
      expect(photo.status, 200);
      final id = (jsonDecode(photo.body) as Map)['photoReference'] as String;
      expect(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: second,
          fields: {...identity, 'idPhoto': id},
        ).status,
        400,
      );
      expect(
        send(
          'other-photo-user',
          ShopPhysicalAction.uploadIdentityPhoto,
          reference: first,
          fields: {
            'fileName': 'identity.png',
            'bytes': shopIdentityImageBase64,
          },
        ).status,
        400,
      );
      expect(
        send(
          account,
          ShopPhysicalAction.uploadIdentityPhoto,
          reference: first,
          fields: {
            'fileName': 'bad.txt',
            'bytes': base64Encode(utf8.encode('not an image')),
          },
        ).status,
        400,
      );
      expect(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: first,
          fields: {...identity, 'idPhoto': 'typed-url-is-not-an-upload'},
        ).status,
        400,
      );
      final accepted = read(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: first,
          fields: {...identity, 'idPhoto': id},
        ),
      );
      expect(accepted.step, ShopPhysicalStep.reviewing);
    },
  );

  test('identity approval, address, review, redemption and retry are server-authoritative', () {
    const account = 'physical-success';
    DevPhysicalShopApi.configure(account);
    var d = read(send(account, ShopPhysicalAction.start, sku: 'iphone-18-pro'));
    expect(d.step, ShopPhysicalStep.identity);
    final ref = d.reference;
    expect(
      send(account, ShopPhysicalAction.confirm, reference: ref).status,
      400,
    );
    d = read(
      send(
        account,
        ShopPhysicalAction.submitIdentity,
        reference: ref,
        fields: identity,
      ),
    );
    expect(d.step, ShopPhysicalStep.reviewing);
    expect(d.value('balance'), '45325');
    d = read(send(account, ShopPhysicalAction.refreshIdentity, reference: ref));
    expect(d.step, ShopPhysicalStep.verified);
    read(send(account, ShopPhysicalAction.address, reference: ref));
    d = read(
      send(
        account,
        ShopPhysicalAction.saveAddress,
        reference: ref,
        fields: address,
      ),
    );
    expect(d.step, ShopPhysicalStep.review);
    expect(d.value('balanceAfter'), '4825');
    d = read(send(account, ShopPhysicalAction.confirm, reference: ref));
    expect(d.step, ShopPhysicalStep.received);
    expect(d.value('balance'), '4825');
    final repeated = read(
      send(account, ShopPhysicalAction.confirm, reference: ref),
    );
    expect(repeated.reference, ref);
    expect(repeated.value('balance'), '4825');
    expect(
      send('another-user', ShopPhysicalAction.read, reference: ref).status,
      400,
    );
  });

  test('identity rejection retains balance and allows resubmission', () {
    const account = 'physical-rejected';
    DevPhysicalShopApi.configure(account, rejectIdentity: true);
    final ref = read(send(account, ShopPhysicalAction.start, sku: 'ps5-pro'))
        .reference;
    read(
      send(
        account,
        ShopPhysicalAction.submitIdentity,
        reference: ref,
        fields: identity,
      ),
    );
    final d = read(
      send(account, ShopPhysicalAction.refreshIdentity, reference: ref),
    );
    expect(d.step, ShopPhysicalStep.rejected);
    expect(d.value('balance'), '45325');
    expect(
      read(send(account, ShopPhysicalAction.retryIdentity, reference: ref))
          .step,
      ShopPhysicalStep.identity,
    );
    expect(
      read(send(account, ShopPhysicalAction.read, reference: ref)).step,
      ShopPhysicalStep.identity,
      reason:
          'Resuming the correction form must retain server-authoritative state',
    );
    expect(
      send(account, ShopPhysicalAction.address, reference: ref).status,
      400,
    );
    expect(
      read(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: ref,
          fields: identity,
        ),
      ).step,
      ShopPhysicalStep.reviewing,
    );
  });

  test(
    'invalid identity and address are rejected without advancing the flow',
    () {
      const account = 'physical-validation';
      DevPhysicalShopApi.configure(account);
      final ref = read(
        send(account, ShopPhysicalAction.start, sku: 'iphone-18-pro'),
      ).reference;
      expect(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: ref,
          fields: {...identity, 'nationalId': 'x'},
        ).status,
        400,
      );
      expect(
        read(send(account, ShopPhysicalAction.read, reference: ref)).step,
        ShopPhysicalStep.identity,
      );
      read(
        send(
          account,
          ShopPhysicalAction.submitIdentity,
          reference: ref,
          fields: identity,
        ),
      );
      read(send(account, ShopPhysicalAction.refreshIdentity, reference: ref));
      expect(
        send(
          account,
          ShopPhysicalAction.saveAddress,
          reference: ref,
          fields: {...address, 'postalCode': ''},
        ).status,
        400,
      );
    },
  );

  test('inventory, delivery, voucher, discount and help branches use server results', () {
    const account = 'physical-inventory';
    DevPhysicalShopApi.configure(account);
    final inventory = read(send(account, ShopPhysicalAction.inventory));
    expect(inventory.items.where((i) => !i.used).length, 3);
    expect(inventory.items.where((i) => i.used).length, 3);
    for (final (id, step) in [
      ('physical', ShopPhysicalStep.delivery),
      ('voucher', ShopPhysicalStep.voucher),
      ('discount', ShopPhysicalStep.discount),
    ]) {
      final d = read(
        send(account, ShopPhysicalAction.item, fields: {'id': id}),
      );
      expect(d.step, step);
      if (id == 'voucher') {
        expect(
          read(send(account, ShopPhysicalAction.howTo)).step,
          ShopPhysicalStep.howTo,
        );
      }
    }
    expect(
      send(account, ShopPhysicalAction.item, fields: {'id': 'unknown'}).status,
      400,
    );
  });

  test('ticket submission, response, reply and close are account scoped', () {
    const account = 'physical-ticket';
    DevPhysicalShopApi.configure(account);
    expect(
      read(send(account, ShopPhysicalAction.support)).step,
      ShopPhysicalStep.support,
    );
    final sent = read(
      send(
        account,
        ShopPhysicalAction.sendTicket,
        fields: {
          'topic': 'Prize not delivered',
          'description': 'Tracking is unavailable',
          'phone': '09123456789',
        },
      ),
    );
    expect(sent.step, ShopPhysicalStep.ticketSent);
    expect(sent.value('ticketStatus'), 'Open');
    expect(read(send(account, ShopPhysicalAction.ticket)).messages.length, 2);
    final reply = read(
      send(account, ShopPhysicalAction.reply, fields: {'reply': 'Thank you'}),
    );
    expect(reply.messages.last.text, 'Thank you');
    expect(
      read(send(account, ShopPhysicalAction.resolve)).value('ticketStatus'),
      'Closed',
    );
    expect(
      read(send(account, ShopPhysicalAction.ticket)).value('ticketStatus'),
      'Closed',
    );
    expect(
      send(
        account,
        ShopPhysicalAction.reply,
        fields: {'reply': 'After close'},
      ).status,
      400,
    );
    expect(send('ticket-other-user', ShopPhysicalAction.ticket).status, 400);
  });
}
