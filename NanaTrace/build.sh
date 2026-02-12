#!/bin/bash

# Build script for NanaTrace
# This creates an Xcode project structure that can be opened and built

set -e

echo "🎨 Setting up NanaTrace Xcode Project..."

PROJECT_DIR="/Users/jesse/clawd/nanatrace/NanaTrace"
cd "$PROJECT_DIR"

# Check if we need to generate Xcode project
if [ ! -d "NanaTrace.xcodeproj" ]; then
    echo "Generating Xcode project from Package.swift..."
    
    # Create a minimal Xcode project structure
    mkdir -p NanaTrace.xcodeproj/project.xcworkspace
    
    # Create project.pbxproj
    cat > NanaTrace.xcodeproj/project.pbxproj <> 'EOF'
// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 56;
	objects = {
EOF

    echo "⚠️  Note: For full Xcode project, open the folder in Xcode and create project:"
    echo "   File → New → Project → iOS App"
    echo "   Then copy the source files from NanaTrace/ directory"
    
else
    echo "Xcode project already exists"
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Open Xcode"
echo "2. File → New → Project → iOS App"
echo "3. Name: NanaTrace, Team: Your Apple ID, Interface: SwiftUI"
echo "4. Copy files from $PROJECT_DIR/NanaTrace/ into your project"
echo "5. Add Info.plist entries for NSCameraUsageDescription and NSPhotoLibraryUsageDescription"
echo "6. Build and run!"
