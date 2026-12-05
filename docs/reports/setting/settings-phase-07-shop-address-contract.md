# Phase07 Shop Delivery and saved-address bridge — D-280/D-281

The navigation audit flow238234 starts at the actual EN/Dark Delivery host218188. Its Add new address218208 enters shared Map directly rather than going through the address list. D-281 corrects D-280's initial over-broad immediate-Map entry: the source Delivery selection page must remain first. Map/Details/Manual remain sourced from227330/227356/227388. All Figma access is read-only; new Light remains deferred.

## Client boundary

Shop receives pure ShopDeliveryBook/ShopDeliveryAddress values through app-root adaptation of authenticated account data. The actual Delivery page shows server default/available saved addresses, Me recipient identity, source Add and Continue. Selecting an existing record changes a page draft only and works without a map renderer. Someone else remains explicitly disabled pending its recipient form and backend contract; this external host increment does not invent identity requirements.

Only Add invokes shopDeliveryAddressPickerProvider. The app-root shop_address_bridge pushes /account/address-map and translates a confirmed AccountAddress into ShopDeliveryAddressReference containing only its saved ID. Shop never imports player_profile. D-286–D-288 now install actual Dark rendering and a supported authenticated backend binding; Add activates with rendering and lookup capabilities. The ordinary unconfigured backend still leaves Add disabled while saved-address selection remains available in the fake composition. Production still has no configured address backend. Existing Light/legacy routes remain intact.

Map Cancel preserves the caller's selected draft. Details or Manual Save returns through Map, refreshes the account book and selects the confirmed ID on Delivery. It does not silently advance to Review. Explicit Continue sends only addressId with the redemption reference, then requires the matching reference, Review step and addressId in the authenticated response. Selecting/saving never confirms redemption or deducts points. Back restores the page that opened Delivery, including an already-verified new redemption's parent.

Scope replacement discards late results and clears old private delivery state. Return-triggered/background refresh is suspended during picker/save or unresolved Save Retry, so a committed-but-lost response cannot hide the error. Retry repeats the unchanged saved ID. Unavailable rendering never opens a fabricated map; no provider credential/client geocoder is installed. Loading, empty and error/Retry reuse provisional existing patterns under delegated D-255.

## Development server boundary

Both fake hosts resolve the authentication token to the account ID before supplying a trusted address resolver on ShopApiRequest. This callback cannot come from client JSON. DevMissionsApi exposes a bounded host-only copy of the account's saved record; deleted/unknown/foreign records return null.

The existing saveAddress action accepts either its legacy full draft or exactly one addressId. The ID path requires a verified, unconfirmed redemption in Verified/Address/Review. Extra/tampered client fields, foreign IDs/references and missing required saved fields/phone are rejected. Server copies plaque/unit/postal, takes the receiver phone from the saved record or authenticated account's submitted identity, and formats delivery address. Missing province/city remain absent; neither backend nor client invents Tehran. The Review omits its empty geography row.

This temporary resolver is not a production endpoint commitment. Backend owns address ownership, provider/geocoding/postal lookup, credentials/failover, recipient requirements and fulfillment. Neshan remains preferred under D-271. No live provider service or financial operation is implemented by this bridge.

## Evidence and limits

phase07-delivery-regression.log passes71 actual-router/real-HTTP cases, including four Delivery scenarios and eight compact320/402 EN/RTL1x/2x cases. It verifies entry/Back, no-renderer existing selection, Add Cancel/Save return, explicit Continue, committed-response loss/unchanged-ID Retry, strict ownership/foreign reference/tamper/401 rejection and stale account outcomes. The test renderer is explicitly a readiness fixture and proves no real tile/gesture/provider behavior.

The source host comparison now uses actual218188, four exact original SVG exports and its source geometry. Shared card/choice promotion and typography are specified in docs/design-system/contracts/settings_delivery_instances.md. The low heavier text raster remains unaccepted. Native OS chrome and dynamic backend identity differ intentionally. Full regression, build and evidence are in the Phase07 report.

D-282/D-286–D-288 resolve the client renderer/Add binding and independent Details preview/Edit paths with diagnostic backend tiles. Real provider data/style and production delivery, Someone else recipient contract, remaining native permission scenarios, iOS and final visual acceptance remain open. Phase07 remains IN_PROGRESS. Inventory stays89 frames/78 flows; the external host is recorded without adding a synthetic inventory frame. Actual Android Shop-map execution is recorded separately in the current Phase07 report; the older injected-renderer evidence above is not relabelled as native or real provider data.
