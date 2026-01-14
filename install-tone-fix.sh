#!/bin/bash

# TextCraft Pro - Tone Transformation Fix Installer

echo "Installing tone transformation fixes..."

# Backup existing files
mkdir -p backup-tone-fix
cp content.js popup.js backup-tone-fix/ 2>/dev/null

# Append the fixes to content.js
echo "" >> content.js
echo "// ==========================================" >> content.js
echo "// TextCraft Pro Tone Transformation Fixes" >> content.js
echo "// Added on $(date)" >> content.js
echo "// ==========================================" >> content.js

cat gmail-tone-fix.js >> content.js
echo "" >> content.js
cat ai-tone-fix.js >> content.js

# Append popup fixes
echo "" >> popup.js
echo "// ==========================================" >> popup.js
echo "// Tone Button Fixes" >> popup.js
echo "// Added on $(date)" >> popup.js
echo "// ==========================================" >> popup.js
cat popup-tone-fix.js >> popup.js

echo ""
echo "✅ Tone transformation fixes installed!"
echo ""
echo "Changes made:"
echo "1. Added Gmail editor detection and handling"
echo "2. Enhanced tone application for all editor types"
echo "3. Improved popup tone button functionality"
echo "4. Added fallback options when auto-insert fails"
echo ""
echo "To test:"
echo "1. Reload the extension in chrome://extensions/"
echo "2. Open Gmail and compose a message"
echo "3. Type some text and click a tone button"
echo "4. The text should now change properly"
echo ""
echo "If issues persist, check the browser console (F12) for errors."
