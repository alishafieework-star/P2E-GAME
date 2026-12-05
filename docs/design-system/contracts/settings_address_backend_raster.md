# Settings Address backend raster binding

Status: temporary authenticated development contract; D-288, delegated by D-255.
Phase07 remains IN_PROGRESS. Figma access was read-only. New Light is deferred.

## Boundaries and composition

`AddressMapRendering` validates a supported presentation capability, not a tile
URL or service credential. `AccountMapRendering` keeps its last confirmed value
through a same-account loading/error refresh, drops it on account replacement,
and accepts a fresh unavailable/unsupported value as unavailable. Identical
readbacks retain the factory; a changed immutable rendering ID retires its old
source sessions. Every tile is independently server-authorized.

The fake-only composition in `homeBindings` creates `HttpDevAddressRasterSource`
sessions and passes them to the actual D-286 renderer. The ordinary development
server returns unavailable until a trusted host explicitly installs a fixture.
There is no HTTP installation API, default provider endpoint, public tile URL,
service key, sample basemap or geocoder fallback. Remote composition does not
enable this temporary wire contract. Neshan priority, Google fallback, postal
resolution, real tiles/style/attribution policy and production integration stay
with the backend under D-271.

## Temporary wire contract

Authenticated `GET /v1/missions/account-menu` supplies `addressMapRendering`:

```json
{"status":"unavailable"}
```

A ready value has exactly the supported fields `status: ready`,
`variant: raster_xyz_v1`, opaque immutable `id`, `provider: neshan|google`,
`initialZoom`, `minZoom`, `maxZoom`, `tilePixels: 256|512`, and
`attribution: {variant: text, text: <nonempty backend text, up to160 characters>}`.
The existing raster configuration validates zoom bounds; logical tiles stay256.
Unknown ready fields, URL/key input, unsupported variants and invalid dimensions
are rejected. This is a proposed integration shape, not a certified production
provider API or contractual attribution format.

Authenticated `POST /v1/missions/address-map/tile` accepts only
`{renderingId,z,x,y}`. It returns the matching receipt, `mimeType: image/png` and
base64 `data`. It uses the existing central cookie-authenticated JSON transport;
the widget never reads credentials. The source validates receipt, PNG signature,
declared dimensions and4MiB decoded bound, coalesces duplicate in-flight indices,
applies an8s request deadline and aborts/discards work after retirement. It adds
no disk cache. The renderer owns decoded-image pruning under D-286.

The trusted development fixture authorizes rendering IDs by authenticated
account, rejects foreign IDs403 and retired IDs410, and rechecks rotation after
an asynchronous tile load. Public requests fail authentication. Clients cannot
write capability configuration through account-menu updates. A403/410 source
requests one fresh account readback; it never silently adopts another account
or a public provider. A new supported capability may create fresh sessions;
unavailable leaves Map/Confirm inactive with the existing Manual path.

## Public paths and state

Menu Addresses opens the actual family only when both renderer and lookup ports
are present. Add and the existing Shop bridge keep the same capability gate.
Normal unconfigured builds remain inactive; an explicitly configured test host
exercises the real routes. Help/KYC deferrals remain unchanged.

The Map state key follows account/status/edit context, rather than factory
identity. Source changes cancel old work and refresh rendering while retaining
the desired camera point and the outstanding Details/Manual continuation.
Confirmed Save still returns to its original caller; Cancel returns to Map and
resolves the retained point if its source changed. A gesture updates the retained
desired coordinate immediately, without inventing a server selection. Details
retains its form draft and independent preview session on a same-account source
change. Account replacement retires all of this state.

## Provisional attribution

Read-only227330 has no provider attribution design. R-124 requests the final
placement, type, branding/link variants and matching preview behavior. The
temporary text-only layer2 `AddressMapAttribution` composes existing typography,
colors and spacing; its identity is provisional with no fabricated Figma node.
It overlays the free map area and follows the140px preview below, with an
independent bounded scroll for long copy at2x. No logo/link is invented and no
provider licensing compliance is claimed. A provider requiring another variant
must not be released through this text-only contract.

## Evidence and remaining gates

See `settings-phase-07-report.md` for the final run results and evidence paths.
Unit/HTTP tests cover validation, receipts, account ownership, cancellation,
rotation and unavailable behavior. Root route tests cover public activation,
Save/Cancel after rotation, expiry refresh and2x caption scrolling. Android uses
the actual root bindings, cookie-authenticated loopback backend and explicitly
generated diagnostic tiles. These tests do not certify real provider data,
postal lookup, OS permissions, iOS or final whole-frame Figma acceptance. No
product golden baseline or new public Design System widget is introduced.
