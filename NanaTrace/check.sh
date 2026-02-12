#!/bin/bash

echo "🔧 NanaTrace Build Checker"
echo "=========================="
echo ""

# Check if we're in the right directory
if [ ! -f "NanaTrace/NanaTraceApp.swift" ]; then
    echo "❌ Error: Not in NanaTrace project directory"
    echo "   Run this from: /Users/jesse/clawd/nanatrace/NanaTrace"
    exit 1
fi

echo "✅ Source files found"
echo ""

# List Swift files
echo "📁 Swift Files:"
find . -name "*.swift" -not -path "./.*" | while read file; do
    lines=$(wc -l < "$file" | tr -d ' ')
    echo "   $file ($lines lines)"
done

echo ""
echo "🎯 Next Steps:"
echo "1. Open Xcode"
echo "2. File → New → Project → iOS → App"
echo "3. Name: NanaTrace, iOS 16+, SwiftUI"
echo "4. Copy all .swift files into project"
echo "5. Add camera/photo permissions to Info.plist"
echo "6. Build!"
echo ""
echo "📖 See FIX_TARGET.md for detailed instructions"
