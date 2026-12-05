# Settings Sound & haptics instances

The EN/Dark sources are viewport 23168:227906 and Expand 23168:227803. Figma access is read-only. These are feature-owned layer 2 compositions under player_profile. New Light matching awaits its corresponding source under D-231.

SettingsGroup supplies the source title, 26 px surface radius and dividers. It accepts prepared row widgets. SettingsVolumeRow owns each source slider instance, with 18 px inline and 14 px block padding, a 24 px icon, 14 px title spacing, 12 px vertical gap and a 338 × 20 px visual track slot at the 402 px reference viewport. The slider has a 4 px track and a 10 px thumb radius. Its 48 px interactive area retains the source track center.

Volume title text uses source Outfit Medium 16/20 with normal tracking. Values use Outfit Regular 14/18 with normal tracking. The active track and value bind Primary. The inactive track binds Surface Container/Highest and the thumb binds On Surface/Emphasis. Values and callbacks are prepared by the caller. The row stores its current drag draft and persists on release. It restores the confirmed value after a failed write. Directional layout and Flutter Slider keyboard and accessibility controls are retained.

The source icons are exact 24 px SVG exports, retained byte for byte in the settings-hub snapshot and emitted by the existing Account artwork generator. AccountSourceArtwork renders them through AppIcon. Source instance identities are 23168:227814, 227824, 227834, 227844 and 227854. The caller retains the actual row identity and the slider exposes its formatted percentage.

The Sound, Voice chat, Haptics and Per game groups use the existing SettingsRow. Rows with a switch reserve its full 48 × 28 visual extent. Their additional capability integration is still pending. Current source switch values remain visible with inactive controls.

D-258 governs device persistence and supported HTML5 channel acknowledgement. Volume defaults come from the source. Game override counts and account data remain server-owned. The renderer supplies no sample override count.

The route, capture and persistence regression is in test/app/router/settings_phase03_routes_test.dart. Device gain acknowledgement is exercised by integration_test/settings_phase04_audio_test.dart. Product captures support source comparison and remain outside the Design System golden suite.
