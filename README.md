# KheangMenu — New Update (standalone interface app)

Standalone iOS interface app with the original KheangZZ crown logo and
purple/black theme. No login required.

Features (all effects are inside this app only):
- Floating menu: draggable by its header, collapsible, Hide Menu button
  with a floating logo button to reopen it
- Main / Settings / Info tabs
- Main: Annotation Labels, Guide Frame, Grid Overlay, Glow Effect toggles;
  Preview Badge selector (Rookie / Elite / Master / Epic / Legend) that
  changes the badge drawn on the app's own preview illustration
- Settings: accent color selector (purple / magenta / cyan / gold),
  Menu Opacity, Font Size and Line Thickness sliders,
  Save Settings and Reset All buttons
- Settings persist in UserDefaults

Unsupported (not in this project, by design):
- Less Recoil, Speed Control and Fast Parachute game settings
- Any dylib / injection build, game memory access, or in-game overlay

Build: GitHub Actions (macos-latest) compiles main.swift with the iPhoneOS
SDK for arm64 and packages an unsigned KheangMenu.ipa artifact.
Installing it requires the user's own certificate with a signer app
(SideStore / ESign), same as the other Kheang apps.
