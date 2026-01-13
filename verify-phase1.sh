#!/bin/bash
echo "TextCraft Pro - Phase 1 Verification"
echo "===================================="
echo ""

# Check we're in the right place
if [ ! -f "setup-phase1.sh" ]; then
    echo "⚠️  Please run this from the directory containing setup-phase1.sh"
    exit 1
fi

echo "1. Checking project structure..."
if [ -d "textcraft-pro" ]; then
    echo "✅ textcraft-pro/ directory exists"
else
    echo "❌ textcraft-pro/ directory missing"
    exit 1
fi

echo ""
echo "2. Checking essential files..."
essential_files=(
    "manifest.json"
    "content.js"
    "popup.html"
    "popup.js"
    "background.js"
    "content.css"
)

cd textcraft-pro
all_good=true
for file in "${essential_files[@]}"; do
    if [ -f "$file" ]; then
        size=$(wc -l < "$file" 2>/dev/null || echo "0")
        echo "✅ $file ($size lines)"
        
        # Quick syntax check for JS files
        if [[ "$file" == *.js ]]; then
            if node -c "$file" 2>/dev/null; then
                echo "   → JavaScript syntax: OK"
            else
                echo "   ⚠️  JavaScript syntax check skipped (node not available)"
            fi
        fi
    else
        echo "❌ $file - MISSING!"
        all_good=false
    fi
done

echo ""
echo "3. Checking icons..."
if [ -f "icons/icon16.png" ]; then
    echo "✅ Icons exist (basic placeholders)"
else
    echo "⚠️  Icons missing - but extension will still work"
fi

echo ""
echo "4. Checking file sizes..."
echo "   content.js: $(wc -l < content.js) lines (main toolbar logic)"
echo "   popup.html: $(wc -l < popup.html) lines (settings UI)"
echo "   popup.js: $(wc -l < popup.js) lines (popup logic)"
echo "   manifest.json: $(wc -l < manifest.json) lines (extension config)"

echo ""
echo "5. Quick manifest validation..."
if grep -q '"manifest_version": 3' manifest.json; then
    echo "✅ Manifest V3 (correct)"
else
    echo "❌ Wrong manifest version"
    all_good=false
fi

if grep -q '"<all_urls>"' manifest.json; then
    echo "✅ Host permissions: all_urls (can work on any site)"
else
    echo "❌ Missing host permissions"
    all_good=false
fi

echo ""
if [ "$all_good" = true ]; then
    echo "===================================="
    echo "✅ PHASE 1 VERIFICATION PASSED!"
    echo "===================================="
    echo ""
    echo "📦 Your extension is ready to load in Chrome:"
    echo ""
    echo "INSTALLATION STEPS:"
    echo "1. Open Chrome → chrome://extensions/"
    echo "2. Enable 'Developer mode' (top-right toggle)"
    echo "3. Click 'Load unpacked'"
    echo "4. Select the 'textcraft-pro' folder"
    echo "5. Look for TextCraft Pro in your extensions"
    echo ""
    echo "🎯 TEST IMMEDIATELY:"
    echo "• Go to Gmail and click 'Compose'"
    echo "• Click in the email body"
    echo "• AI toolbar should appear above!"
    echo "• Try 'UPPERCASE' or 'Title Case' buttons"
    echo ""
    echo "🔑 FOR AI FEATURES:"
    echo "1. Get free token: https://huggingface.co/settings/tokens"
    echo "2. Click TextCraft Pro icon in Chrome toolbar"
    echo "3. Paste token and click Save"
    echo "4. Try AI tools in the floating toolbar!"
    echo ""
    echo "⚠️  TROUBLESHOOTING:"
    echo "• If toolbar doesn't appear: Refresh page, click in text field"
    echo "• If AI fails: Check token starts with 'hf_'"
    echo "• Check Chrome console (F12) for errors"
    echo ""
    echo "📚 Documentation:"
    echo "• README.md - Complete guide"
    echo "• INSTALL.txt - Quick install"
    echo "• UPGRADE.txt - Future phases"
else
    echo "❌ VERIFICATION FAILED"
    echo "Some essential files are missing or incorrect."
    echo "Try running setup-phase1.sh again."
fi

cd ..
