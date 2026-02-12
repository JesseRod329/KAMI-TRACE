# Privacy Disclosure (KAMI TRACE)

KAMI TRACE is privacy-first by design.

## Data handling

- Reference photos are selected from the user's photo library.
- Captured traced images are saved to the user's photo library.
- Session settings (opacity, transform, guide preferences) are stored locally using SwiftData.
- No third-party analytics or crash reporting SDK is included.
- No user image data is uploaded to external servers.

## Permissions used

- Camera: required for AR projection and tracing view.
- Photo Library (read): required to select tracing images.
- Photo Library (add): required to save captures.

## Logging

- Diagnostics are local-only via OSLog and optional in-app debug console.
- Debug console is available in Debug/TestFlight builds and disabled for release builds.
