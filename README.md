# Keyless کوردی (Kurdish Sorani Edition)

بە کوردیی سۆرانی (و کورمانجی) قسە بکە لە بری نووسین، لە هەموو ئەپێکی ئەندرۆیددا (تێلیگرام، واتساپ، فەیسبووک و هەمووان). دوگمەیەکی بچووکی مایک لەسەر کیبۆردەکەت دەردەکەوێت هەرکاتێک کیبۆرد بکرێتەوە. هەموو شتێک بە تەواوی **ئۆفلاین** لەسەر مۆبایلەکەت کاردەکات بە مۆدێلی [TinyASR](https://github.com/dkaraush/tinyasr)ی تێلیگرام.

This is a Kurdish Sorani (Central Kurdish) fork of [inclinedadarsh/keyless](https://github.com/inclinedadarsh/keyless), pre-bundled with Telegram's Apache-2.0 **TinyASR Kurdish checkpoint (`ku.tzf`)** covering both **Kurdish Sorani (`کوردیی سۆرانی`)** and **Kurdish Kurmanji (`Kurmancî`)** offline out of the box.

## What's new in the Kurdish Sorani edition

- **Bundled Kurdish offline model (`ku.tzf.packed`)**: Pinned to Apache-2.0 Hugging Face revision `0b8ad96c026b90e3d47e20fa2b3d7b0c87a68239` (SHA-256 `142e1985f19571e75761fecd7d40d27d67f6c21090e4245cdebbb28205b08ae8`, 35.1 MiB). Both **Sorani (`ku-Sorani`)** and **Kurmanji (`ku-Kurmanji`)** work immediately with zero download.
- **Instant dialect switcher**: One-tap segmented switch right on the Home screen — `سۆرانی` (Sorani) | `Kurmancî` (Kurmanji) | `هەردووکیان` (Auto-detect offline via TinyLID).
- **Full Kurdish Sorani RTL UI + English toggle**: Localized UI in Sorani (`ckb`, RTL) using **Vazirmatn** variable font (SIL OFL 1.1) paired with Instrument Sans for Latin glyphs, with a 1-tap toggle to English in Settings.
- **Kurdish Sorani text normalization (`Polish.kt`)**: Converts Arabic `ي`/`ى` → Kurdish `ی`, Arabic `ك` → Kurdish `ک`, removes stray tatweel/BOM, turns ASCII `,`/`?`/`;` into Kurdish `،`/`؟`/`؛` next to Arabic-script characters (while preserving English/number punctuation), cleans spaces before punctuation, and supports RTL spacing in `fit()`.
- **Dynamic RTL live preview & history**: The floating bubble preview card, Try It field, custom vocabulary screen, and history list automatically render Sorani RTL and Kurmanji/English LTR.
- **Side-by-side installable**: Uses `applicationId = "dev.keyless.sorani"` so it installs alongside upstream Keyless without conflict.
- **Downloadable extra languages**: English, Arabic, Persian, Turkish, and 70+ other languages remain 1-tap downloadable from the pinned Hugging Face revision and SHA-256 verified against `packs.json`.

## Setup on Android

Requires Android 11 (API 30) or newer on a 64-bit ARM (`arm64-v8a`) phone.

1. Install the APK (`dist/keyless-kurdish-sorani.apk`).
2. Allow **Microphone** permission.
3. Enable **Keyless کوردی** in **Accessibility** settings (if sideloaded on Android 13+, tap the three dots in App Info → **Allow restricted settings** first).
4. Open Telegram, WhatsApp, Facebook, or any app with a keyboard, tap the floating mic button above your keyboard, speak Kurdish, and tap the checkmark.

## Tests

```bash
flutter analyze
flutter test                                    # UI, RTL, dialect switcher, words, downloads
cd android && ./gradlew :app:testDebugUnitTest  # Kurdish Sorani normalization, spacing, fields
cd native && cargo test --release               # TinyASR Rust wrapper
```

## Build

Requires Flutter, Android SDK + NDK, and Rust with `aarch64-linux-android` target (or Docker via `tool/build`):

```bash
cd native
cargo build --release --lib --target aarch64-linux-android --target-dir target/android
mkdir -p ../android/app/src/main/jniLibs/arm64-v8a
cp target/android/aarch64-linux-android/release/libkeyless_engine.so ../android/app/src/main/jniLibs/arm64-v8a/
cd ..
flutter build apk --release --target-platform android-arm64
```

## Attribution & Licence

- Upstream app: [inclinedadarsh/keyless](https://github.com/inclinedadarsh/keyless) (MIT License)
- Speech recognition & Kurdish model: [dkaraush/tinyasr](https://github.com/dkaraush/tinyasr) / [TelegramMessenger/TinyASR](https://huggingface.co/TelegramMessenger/TinyASR) (Apache-2.0)
- Voice activity detection: [Silero VAD](https://github.com/snakers4/silero-vad) (MIT)
- Fonts: [Vazirmatn](https://github.com/rastikerdar/vazirmatn) (SIL OFL 1.1) and Instrument Sans (SIL OFL 1.1)

This fork is licensed under the [MIT License](LICENSE).
