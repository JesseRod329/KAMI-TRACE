# NanaTrace — AR Drawing App

🎨 **Simple AR tracing for iPhone**

Select any photo, project it onto paper through your camera, and trace!

## Features

| Feature | Description |
|---------|-------------|
| 📸 Photo Picker | Choose any image from camera roll |
| 👻 Ghost Overlay | Adjustable opacity slider |
| 🔒 Lock Position | Freeze image while drawing |
| 📷 Save Artwork | One-tap capture to Photos |
| ✨ No Ads/Subs | Just a simple app for Nana |

## Quick Start

```bash
cd /Users/jesse/clawd/nanatrace/NanaTrace
```

### Option 1: Create Fresh Xcode Project (Recommended)

1. Open **Xcode 15+**
2. **File → New → Project → iOS App**
3. Configure:
   - **Name:** NanaTrace
   - **Team:** Your Apple ID
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Minimum iOS Version:** 16.0
4. Click **Create**
5. Copy these files into your project:
   - `NanaTrace/NanaTraceApp.swift` → Replace existing
   - `NanaTrace/Views/ContentView.swift`
   - `NanaTrace/Views/ARViewContainer.swift`
   - `NanaTrace/Views/PhotosPickerButton.swift`
   - `NanaTrace/ViewModels/ARViewModel.swift`
   - `NanaTrace/Utils/CaptureExtension.swift`

6. Add **Info.plist** entries:
   - `NSCameraUsageDescription` → "NanaTrace uses the camera for AR drawing."
   - `NSPhotoLibraryUsageDescription` → "NanaTrace needs photo access to select images."
   - `NSPhotoLibraryAddUsageDescription` → "NanaTrace saves your artwork."

7. **Build & Run** 🚀

### Option 2: Swift Package Manager

```bash
cd /Users/jesse/clawd/nanatrace/NanaTrace
swift build
```

Note: For device testing, use Xcode.

## How Nana Uses It

1. **Tap photo button** → Select image
2. **Point at paper** → Ghost image appears
3. **Adjust slider** → Make it fainter/easier to trace
4. **Tap lock** → Image stays put
5. **Trace** with pencil/pen
6. **Tap white button** → Saves to Photos!

## File Structure

```
NanaTrace/
├── NanaTraceApp.swift           # App entry
├── Views/
│   ├── ContentView.swift        # Main UI
│   ├── ARViewContainer.swift    # AR camera + ghost image
│   └── PhotosPickerButton.swift # Photo picker
├── ViewModels/
│   └── ARViewModel.swift        # State + capture logic
├── Utils/
│   └── CaptureExtension.swift   # Helpers
└── Info.plist                   # Permissions
```

## Requirements

- iOS 16.0+
- iPhone 6s or newer (ARKit support)
- Camera & Photo Library permissions

## Tech Stack

- **SwiftUI** — UI layer
- **ARKit** — Camera + world tracking
- **RealityKit** — 3D plane with texture
- **PhotosUI** — Native photo picker

## Privacy

✅ No cloud uploads  
✅ No tracking  
✅ No ads  
✅ Everything stays on device

---

Made with ❤️ for Nana by Kate
