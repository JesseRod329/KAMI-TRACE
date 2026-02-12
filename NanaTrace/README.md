# NanaTrace

🎨 **AR Drawing App for Nana**

Simple, beautiful AR tracing app. Select any photo from your camera roll, project it onto paper through your iPhone camera, and trace away!

## Features

- 📸 **Photo Picker** — Choose any image from your camera roll
- 👻 **Ghost Overlay** — Adjustable opacity for easy tracing
- 🔒 **Lock Position** — Freeze the image in place while you draw
- 📷 **Save Artwork** — Capture and save your finished drawings
- 🎯 **Simple UI** — No ads, no subscriptions, just tracing

## Requirements

- iOS 16.0+
- iPhone with ARKit support (iPhone 6s+)
- Camera access
- Photo library access

## How to Use

1. **Tap the photo button** to select an image
2. **Point your camera at paper** — the image appears as a ghost overlay
3. **Adjust opacity** with the slider if needed
4. **Tap the lock** to freeze the image position
5. **Trace** with pencil or pen
6. **Tap the big white button** to save your artwork!

## Building

### Requirements
- Xcode 15.0+
- iOS 16.0+ deployment target
- iPhone with ARKit support

### Steps
1. **Open the project:**
   ```bash
   cd /Users/jesse/clawd/nanatrace
   open NanaTrace.xcodeproj
   ```

2. **Configure signing:**
   - Select the "NanaTrace" target
   - Go to "Signing & Capabilities"
   - Select your Apple ID team

3. **Build and run:**
   - Select your iOS device or simulator
   - Press Cmd+R or click the play button

### Troubleshooting
- **"No such module ARKit"** → Ensure iOS deployment target is 16.0+
- **"UIApplication not available"** → Verify target is set to iOS (not macOS)
- **Camera permissions** → Grant camera access when prompted on device

### Project Structure
```
NanaTrace/
├── NanaTraceApp.swift          # App entry point
├── Views/
│   ├── ContentView.swift       # Main UI
│   ├── ARViewContainer.swift   # AR camera view
│   └── PhotosPickerButton.swift # Photo selection
├── ViewModels/
│   └── ARViewModel.swift       # App logic
├── Utils/
│   ├── ScreenshotHelper.swift  # Photo capture
│   └── CaptureExtension.swift  # Extensions
└── Info.plist                 # Permissions & config
```

## Privacy

- All photos stay on your device
- No cloud uploads
- No tracking
- No ads

Made with ❤️ for Nana
