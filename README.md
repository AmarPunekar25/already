# Already

A native iPhone app for a quiet, SATS-inspired nightly visualization practice. Built with SwiftUI, with a dark indigo and lavender interface. No account, network connection, paid API, or third-party package is required.

## Open the app

Open **Already.xcodeproj** in Xcode, choose the **Already** scheme and an iPhone simulator, then press the Run triangle. The first simulator startup can take several minutes. For a physical iPhone, select your Apple development team in Signing & Capabilities; this prototype does not contain credentials.

## Try it

1. Open the sample ₹1 crore desire on Home.
2. Tap **Edit** to personalize its first-person scene, then save.
3. Choose **Begin tonight’s session**. Use pause/resume or the close button to end early.
4. Back on Home, choose **Create a desire**, describe a wish, select a feeling, and edit the generated draft before saving.

The default session lasts 12 minutes: 2 minutes for relaxation, 90 seconds for the scene introduction, 7½ minutes of rain-only imagination, and a 1-minute rain fade. Spoken guidance uses an installed Apple voice; the opening narration occupies only part of its stage, leaving quiet breathing room. Speech is stopped at stage boundaries. Longer edited scenes may be cut off at 3:30, so 40–100 words is recommended. During imagination, repeat the scene mentally; the app does not repeatedly narrate it.

Desires, scenes, and completed-session counts are saved as an atomic JSON file in the app’s Application Support directory. An interrupted or manually ended session does not count as completed. Audio interruptions pause the practice. Background audio is enabled, but locked-device behavior and audio quality should be evaluated on a physical iPhone before release.

## MVP scope

Includes Home, Create Desire, Edit Scene, Prepare Session, and Night Player; a seeded example; deterministic mock scene generation; local persistence; bundled synthesized rain; device speech; pause/resume; completion tracking; and an app icon. No cloud generation, subscriptions, analytics, user accounts, or purchases are integrated. The draft generator is a local template, not an AI model. Rain is synthesized noise, not a field recording. This is an imagination practice and makes no promise of financial or other outcomes.

## Developer notes

- Minimum iOS: 17; Swift 5 language mode; no external dependencies.
- `AlreadyApp.swift`: screens and shared visual components.
- `Models.swift`: desires, session timing, and local storage.
- `SessionPlayer.swift`: audio lifecycle, elapsed time, phase changes, and interruptions.
- `Tests/main.swift`: executable checks for timing boundaries, fade volume, mock generation, and JSON round-trip.
- `Already/Audio/Rain.wav`: original generated stereo rain texture.

Build with `xcodebuild -project Already.xcodeproj -scheme Already -destination 'generic/platform=iOS Simulator' -derivedDataPath BuildLocal -jobs 2 CODE_SIGNING_ALLOWED=NO build`.

Run model checks on the Mac with `xcrun --sdk macosx swiftc Already/Models.swift Tests/main.swift -o /tmp/already-tests` then `/tmp/already-tests`.
