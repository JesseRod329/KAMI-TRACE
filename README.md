# KAMI TRACE

AR-assisted tracing app for iPhone.

KAMI TRACE lets you select a reference photo, place it over paper through AR, adjust position/scale/rotation, lock it in world space, and trace confidently.

## Highlights

- Camera-follow overlay while unlocked
- World-locked overlay while tracing
- Pinch, drag, and rotate transform controls
- Crosshair and grid alignment guides
- Privacy-first local behavior (no third-party analytics)
- Live local debug console (Debug/TestFlight builds)
- Session persistence with SwiftData

## Tech Stack

- SwiftUI
- ARKit + RealityKit
- SwiftData
- XcodeGen
- XCTest + XCUITest
- GitHub Actions

## Requirements

- Xcode 16+
- iOS 18+
- ARKit-capable iPhone

## Local Development

```bash
# Generate project
xcodegen generate

# Open in Xcode
open KAMITrace.xcodeproj

# Run local verification
./scripts/verify_local.sh
```

## Project Structure

```text
KAMITrace/
  App/
  Features/
    Tracing/
    Debug/
  Services/
    AR/
    Capture/
    Diagnostics/
  Persistence/
  Models/
  DesignSystem/
```

## Privacy

- No external analytics SDKs
- No cloud upload of user images
- All tracing data is stored locally on device

## License

MIT. See `LICENSE`.
