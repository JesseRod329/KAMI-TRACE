# 🔧 Fix: Xcode Target Configuration

## The Problem
Your Xcode project was created as a **macOS** app instead of **iOS**. That's why you're seeing errors like:
- `'UIApplication' is only available in macOS 11.0 or newer`
- `'ARView' is only available in macOS 10.15 or newer`

## The Solution

You have two options:

---

## Option 1: Fix Existing Project (Fastest)

1. **Open your project** in Xcode
2. **Click on the project name** in the left sidebar (blue icon)
3. **Select the target** "NanaTrace"
4. **Go to "General" tab**
5. **Change these settings:**

| Setting | Change To |
|---------|-----------|
| **Deployment Target** | iOS 16.0 |
| **Devices** | iPhone |
| **Supported Destinations** | iPhone |

6. **Go to "Build Settings" tab**
7. **Search for "Supported Platforms"**
8. **Change to:** `iphoneos iphonesimulator`

9. **Clean build:** Cmd+Shift+K
10. **Build:** Cmd+B

---

## Option 2: Create Fresh iOS Project (Recommended)

1. **File → New → Project**
2. **Select "iOS" tab** (not macOS!)
3. **Choose "App"**
4. **Configure:**
   - **Name:** NanaTrace
   - **Team:** Your Apple ID
   - **Organization Identifier:** com.yourname
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Minimum iOS Version:** 16.0

5. **Click "Next" and save**

6. **Copy these files** into your new project:
   - `NanaTraceApp.swift` → Replace existing
   - `ContentView.swift` → Replace existing  
   - `ARViewContainer.swift` → Add new file
   - `PhotosPickerButton.swift` → Add new file
   - `ARViewModel.swift` → Add new file
   - `ScreenshotHelper.swift` → Add new file

7. **Add to Info.plist:**
```xml
<key>NSCameraUsageDescription</key>
<string>NanaTrace uses the camera for AR drawing.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Select images to trace.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Save your artwork.</string>
```

8. **Build and run!**

---

## ✅ Verification

After fixing, you should see:
- Target shows **iOS 16.0** (not macOS)
- Build succeeds with **0 errors**
- Can run on **iPhone** (not Mac)

---

## Common Mistakes

❌ **Wrong:** Creating "App" under macOS tab  
✅ **Right:** Creating "App" under iOS tab

❌ **Wrong:** Deployment target set to macOS  
✅ **Right:** Deployment target set to iOS 16.0

❌ **Wrong:** Supported platforms include "macosx"  
✅ **Right:** Supported platforms only "iphoneos iphonesimulator"

---

Need help? Check that your project icon looks like this:  
📱 (iPhone) not 🖥️ (Mac)
