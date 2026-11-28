# Games component fidelity audit

The live Figma file `fIJ70UuEUkL93YMFsNeket` was inspected read-only.
Metadata and design context were available for the detached Dark nodes.
Corrections below are source-level comparisons. They require a rendered
Flutter comparison before visual acceptance. Component IDs and layers are
recorded in [the inventory](A-component-inventory.md).

| Inventory | Figma node | Reconciled in code | Remaining evidence |
|---|---|---|---|
| GS-01 Games App Bar | `19191:20303` | Bookmark glyph envelope and the separate 16×14 blue count pill with directional offset. | Original Search SVG, exact wallet paint and spacing, complete Games source spec, rendered comparison. |
| GS-06 Section Header | `19218:25168` | Linked the actual header. The title and badge are adjacent, based on text end x=132 and badge start x=132. | Verify caller uses the tonal small badge, and compare the rendered header. |
| GS-14 Sponsored Game Card | `19288:24260` | 276-wide card, 80-square artwork, 12 inset, badge precedes title and metadata. Optional caller-owned badge artwork. | Confirm the exact badge glyph and compare with real artwork. |
| GS-15 Reel Tile | `19346:23884` | 140×248 baseline, poster fade, translucent views pill and caption with 18-square game mark. | Compare actual poster crop and tiny glyph treatment in the Flutter runner. |
| GS-16 Game Action Row | `19295:23479`, `19391:24253`, `19469:26459`, `19218:25085` | Variant-specific insets and game icons, tonal action, outlined Search ad badge. Search identity now cites the individual result. | Compact detached 28-high action and 36-square bookmark designs still use existing accessible controls. Check title/metainfo wrapping and ranking ornament. |
| GS-17 Search Field | `19265:24546`, `19265:24551` | 48 minimum extent, 2 stroke, 16/20 type, inset and artwork envelope. | Original Search art and the Clear control's 32-square visual against the accessible hit box. |
| GS-18 Search Suggestion | `19191:22421` | 42-square image slot, 12 inset, rank type and bottom rule. | Render with caller-supplied artwork. |
| GS-19 Search Category | `19228:25263` | 42-square icon envelope and 12 inset. | Exact category-dependent icon plate and width in the future grid. |
| GS-20 Studio Card | `19249:24727`, `19295:23424`, `19406:24488`, `19310:23433` | 300-wide card and 96-high cover, start-aligned sponsor label, 12 horizontal/4 top content inset, full-width single-game slot. Existing moreBy path remains. | Original fade mask, sponsor glyph, and source-specific preview and footer visual comparison. |
| GS-21 Studio Hero | `19469:26419`, `19469:26509` | 64 logo, source top and bottom insets, equal-width stat columns, source type and optional stat icon. | Logo plate, exact Notify/Follows art and disabled appearance. Notify behavior remains pending. |
| GS-22 Studio Event Card | `19397:24327` | 300-wide card with 140-high full-width art, live-tag slot, game before title, reward/countdown/action in one row. | Original artwork shade, dot treatment, and detached action size. |
| GS-23 Follower Perk | `19397:24399`, `19400:24478` | Separate neutral and amber borders, 40 icon and 28 status envelopes, measured vertical inset and title/meta styles. | Exact icon plate and active check treatment, with rendered Locked/Active comparison. |
| GS-24 Studio News | `19397:24416` | 64-square media and 12 radius, cyan tag beside time above title, source type. | Render with original layout width and long localized title. |
| GS-25 Coming Soon | `19397:24451` | 150-high full-width art, tag and reward-detail slots, source body padding and type. | Render media crop and reward styling. Pre-registered visual has no source. |
| GS-26 Page Intro | `19391:24241`, `19347:23617` | 8 horizontal inset, 2 gap and measured 24/30 title and 14/20 supporting copy. | Render full title/body with locale and 2×. |
| GS-33 Studio Search Result | `19218:24909` | Identity cites an individual result, with studio title style and top-only inset. | Logo pad and source verification glyph with actual inputs. |
| GS-34 Reel Rail | `19347:23861` | 44 visible circles, 24-square art envelope, source opacity and gaps, localized action semantics. | Original Comment and alternate saved artwork, plus gesture/semantic hit testing. |
| GS-35 Reel Overlay | `19347:23882` | Removed unrelated card surface. Added close-to-source spacing, 40 game icon and the measured title, creator and caption type. | Compare the source backdrop with real Reel media at page integration. |
| GS-36 Why Ad? | `19474:27530` | Separate 24-inset title, grouped reasons with 2 separators and 22 art envelope, and 16-inset tonal confirmation. Caller owns copy. | Outer sheet handle belongs to AppSheet. Confirm host padding/handle and source glyphs with rendered integration preview. |

The source SVG URL could be identified from the design response, but the
workspace could not resolve the Figma host for the asset download. The
read-only SVG export through the Figma scripting tool required approval,
and the current approval policy prevented the call. Search and any unverified
artwork remain caller-supplied. No approximation is registered as original art.

Measured geometry, type and source-specific paints are recorded in
`design/engineering/games_components.json` and regenerated into the Design
System. Several Dark source roles have provisional Light mappings under
R-117. The source-level comparison does not establish Light fidelity or
Flutter visual parity.

Targeted Design System static analysis and token regeneration checks passed.
The product widget test runner failed before executing the tests because
Flutter could not connect to its local loopback listener (Windows 10057).
