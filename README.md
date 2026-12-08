# E-ink Minimal Launcher

A fork of Eink minimal launcher by bc1qwerty, made with the primary goal of optimizing the launcher for Viwoods devices. 

Android launcher for e-ink devices and tablets (Boox Palma, Leaf 3).

<p align="center">
  <img src="assets/photo.jpg" width="400" alt="Launcher on Device" />
</p>

Target device: viwoods AiPaper Reader (6.13", 824×1648, Android 16). The panel resolution matches the Boox Palma the upstream launcher was built for.

## Changes from upstream

Viwoods
- **Refresh corner removed.** Upstream had an invisible 60dp tap target in the bottom-right corner that sent Onyx's `ONYX_GC_ANYWAY` broadcast. Nothing on Viwoods firmware listens for it; use the system's own refresh.
- **Page-turn buttons.** On Favorites, page forward opens All Apps. In All Apps, the buttons jump a screen at a time, and page back at the top returns to Favorites. Handles `PAGE_UP`/`PAGE_DOWN` and D-pad up/down; the codes the Reader actually sends are still to be confirmed on the device.
- **Android Settings in the launcher menu.** The stock Viwoods launcher has no entry point to standard Android Settings.
- **Default Launcher no longer crashes.** It falls back to Default Apps, then to Settings, when a screen is missing.

E-ink
- **No toasts.** Upstream showed fading toasts for adding and removing favorites and more. Success messages are gone; errors and "Favorites full" use a dialog with no animation.
- **No ripples.** Tap feedback is an instant grey pressed state.
- **Lighter index bar.** Dragging only redraws the letter that changes, shown inverted (white on black), instead of resizing every letter on each move.

Other
- **Language follows the system** until you choose one. Upstream defaulted to Korean.
- **Clock follows the system 12/24-hour setting.** Upstream was fixed at 24-hour.
- **Favorites survive a smaller grid.** Upstream saved only the visible favorites, so reducing the columns deleted the rest on the next save.
- **All Apps padding uses dp.** App names no longer run under the index bar.
- **Fewer permissions.** `QUERY_ALL_PACKAGES` and `SET_WALLPAPER` are gone; the launcher-intent `<queries>` entry covers the app list.
- **Own package ID** (`io.github.drkm.einkminimal_viwoods`) and **own signing key**. Upstream signed releases with a debug keystore committed to the repo. That keystore, the prebuilt APKs and `local.properties` are removed here.

## Moving from the upstream launcher

The package ID differs, so Android treats this as a separate app. `tools/migrate-favorites.sh` copies your favorites, grid, language and animation settings from an upstream install (`com.palma.minimal.launcher` or `io.github.bc1qwerty.minimal.launcher`). It needs root in `adb shell`; on Viwoods, run `viwoods-unlock.sh` first.

```bash
adb install einkminimal_viwoods.apk          # don't open it or set it as home yet
tools/migrate-favorites.sh
adb shell cmd package set-home-activity io.github.drkm.einkminimal_viwoods/io.github.bc1qwerty.minimal.launcher.MainActivity
adb uninstall com.palma.minimal.launcher     # or io.github.bc1qwerty.minimal.launcher
```

## Build

Put the key details in `keystore.properties` at the repo root (git-ignored), with an absolute `storeFile` path:

```
storeFile=/absolute/path/to/your.jks
storePassword=...
keyAlias=...
keyPassword=...
```

Or set `KEYSTORE_FILE`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` instead. Then build with JDK 17:

```bash
./gradlew assembleRelease
adb install -r app/build/outputs/apk/release/app-release.apk
adb shell cmd package set-home-activity io.github.drkm.einkminimal_viwoods/io.github.bc1qwerty.minimal.launcher.MainActivity
```

Without a key, `assembleRelease` produces an unsigned APK.

## Features

- Light mode only: white high-contrast theme, no shadows, animations off by default (toggle in settings). Less ghosting on e-ink.
- Favorites grid with 1 to 5 columns (4 to 20 apps).
- Niagara-style index bar with a "wave" pop-out, large bold letters and high-contrast selection markers.
- Korean consonants (ㄱ, ㄴ, ㄷ...) in the index bar.
- UI and date format in Korean, English or Japanese.
- 48dp settings button.
- Long press a favorite to drag and reorder.

## Versioning

- v1.5.0:
    - Package ID changed from `com.palma.minimal.launcher` to `io.github.bc1qwerty.minimal.launcher`. Android treats it as a new app: uninstall the old one and set favorites again.
- v1.4.1:
    - Clock and battery text redraw only when the text changes, and only while the launcher is visible. Fewer e-ink refreshes, especially while charging.
    - App list follows installs, removals and enable/disable without a restart.
    - Back and Home from All Apps return to Favorites.
    - Removed the toasts on the settings and refresh buttons.
- v1.4.0:
    - E-ink UI pass (forced light mode, high-contrast white theme for all dialogs).
    - Removed dialog shadows, frames, and animations to eliminate ghosting and black artifacts.
    - Settings button touch target raised to 48dp.
    - Higher-contrast index bar colors.
- v1.3.9: Initial internal test for settings button fixes.
- v1.3.7: Fixed an issue where the scrolling app list overlapped with the top header in the "All Apps" view.
- v1.3.6: Fully localized the UI and settings menu based on the selected date language (Korean, English, Japanese).
- v1.3.5: Added a setting to choose the date language/format (Korean, English, Japanese).
- v1.3.4: Fixed a bug where the day of the week was displayed in English on some devices (e.g., Leaf 3) by forcing the Korean locale for date formatting.
- v1.3.3: Added a star (★) index to the top of the index bar in the "All Apps" view for quick access to favorite apps.
- v1.3.2: Changed default animation setting to 'off' for better compatibility with low-spec E-ink devices. Added option to enable it in settings.
- v1.3.1: Fixed an issue where certain manufacturer-specific apps (like Onyx Launcher) would not open.
- v1.3.0: Expanded column layout up to 5 columns (for tablets like Y700) and added an animation toggle setting for E-ink optimization (e.g., Boox Leaf 3).
- v1.2.1: Reduced index pop-out intensity and minor UI refinements.
- v1.2: Fixed index bar layering (always on top), refined "wave" pop-out visibility.
- v1.1: Added column selection (1/2/3), improved index bar aesthetics, and centered favorites layout.
- v1.0: Initial stable release.

## License

MIT License - Copyright (c) 2026 bc1qwerty
