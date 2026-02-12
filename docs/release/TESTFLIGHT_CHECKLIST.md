# TestFlight Checklist

## Preflight

1. Run `./scripts/verify_local.sh` and confirm all steps pass.
2. Confirm bundle id: `com.kamitrace.app`.
3. Update app version and build number in target settings.
4. Confirm `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, and `NSPhotoLibraryAddUsageDescription` are accurate.

## Archive + Upload

1. Open `KAMITrace.xcodeproj` in Xcode.
2. Select `Any iOS Device (arm64)`.
3. Edit Scheme -> Archive -> Build Configuration = `Beta`.
4. Product -> Archive.
5. In Organizer, select latest archive and click `Distribute App`.
6. Choose `App Store Connect` -> `Upload`.
7. Wait for processing in App Store Connect -> TestFlight.

## Beta Setup

1. Add internal testers.
2. Add external testers if needed.
3. Enter release notes with key test focus:
- Transform behavior
- Lock/unlock world anchoring
- Capture + permissions
- Debug console gating

## Post-upload validation

1. Install TestFlight build on ARKit-capable iPhone.
2. Validate lock precision and tracing workflow.
3. Validate capture/save flows and permission handling.
4. Verify debug console opens via hidden gesture (triple tap hotspot).
