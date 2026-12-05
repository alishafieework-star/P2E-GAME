# Address canvas and geographic marker projection — D-287

Updated2026-12-03; source reads and first Android verification2026-12-02. This extends the D-286 raster adapter and D-277/D-282 feature compositions, without a new public Design System widget. New Settings Light remains deferred. Figma was strictly read-only.

## Source geometry and layers

Map227330 fills the entire viewport beneath status/search chrome and the pinned footer. The measured visible region includes the exposed rounded footer corners; covered tiles below the opaque footer do not determine readiness. Existing Back/search/controls/footer retain their components, tokens and layout contracts.

AddressMapPin is a fixed64x67 original-artwork box. The callout floats above it and cannot shift the selected point when its text, visibility or scale changes. Source Disc centre357 is2px above the centre359 of the source map area110..608. Its original40x59 layout includes a5px Ground. Two bounded source-derived metrics, mapPinDiscCenterOffset2 and mapPinGroundExtent5, are generated from the retained source snapshot; no raw feature styling or global override is introduced. The geographic anchor is Ground centre, not Disc centre or the transparent shadow boundary. Callout becomes visible only for a normalized backend selection; the generic Pin remains available for movement when no address matches.

Layer3 measures the Pin ground and visible map region using RenderBox coordinate conversion. globalToLocal removes the shared page transition's scale/translation before passing AddressMapViewport to the renderer. This avoids offset drift during animated push/pop, keyboard resize, adaptive layout and RTL. Camera moves, zoom and resize keep the chosen coordinate at that measured anchor. Details owns an independent preview with source ground at71.5px in its140px slot. Its source marker/clip/Edit geometry is unchanged.

## Current location

Me reuses the existing original48x48 source SVG for227340 through AccountSourceArtwork/AppIcon. No new icon or raster exception is needed; all142 canonical original SVGs remain. The current design-context child SVG has different serialized bytes from the retained whole-instance SVG. Two pixel comparisons at1x/3x prove identical nonempty RGBA painting; source SVG bytes were not rewritten. The newly downloaded child export is retained only as comparison evidence. The generator now rejects duplicate artwork identities before emitting output.

AddressMapPointOverlay carries an actual point and the original decorative artwork to the renderer's geographic MarkerLayer. Its position follows map projection and movement, never the wireframe's sample x/y. It is absent at construction and appears only after an explicit location result. A new request clears the previous point. Background clears Me, cancels owned location work and advances a location epoch; a late successful callback cannot publish Me or confirm an address after cancellation. Account/session retirement clears it as before. No continuous/background tracking, location cache, provider key or extra permission request was added. Out-of-coverage points are not drawn at invented/clamped coordinates.

Retained AsyncValue data cannot initialize a new map while account data is loading or failed. Only this scope's mounted lastPoint can preserve an existing surface during same-account readback. Generic Pin visibility never certifies a server selection; the selection/readback/Save guards remain unchanged.

## Evidence boundaries

Tests cover full-viewport geometry, Pin and preview ground projection, Me movement, RTL, viewport resize, explicit-only location, background/account clearing, late callbacks and animated resource ownership. The actual Android scenario uses real rendering and authenticated loopback HTTP with a declared test tile grid and test location port. It does not certify an OS fix, permission decision or provider data. D-279 separately records pre-authorized OS acquisition; permission UI/coarse/services-off/iOS acceptance remain open.

Diagnostic screenshots are review artifacts, not approved product golden baselines. Provider map style/data, backend source binding and attribution, public activation and final whole-frame/native/iOS acceptance remain open. No Figma street raster is used as a working map.

Source: [Pick on map227330](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227330), [Me227340](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227340), [Details227356](https://www.figma.com/design/fIJ70UuEUkL93YMFsNeket?node-id=23168-227356). Bounded source facts: docs/reports/setting/evidence/phase-07/source/map-projection-facts.json.
