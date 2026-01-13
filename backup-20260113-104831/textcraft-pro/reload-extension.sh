#!/bin/bash
echo "Reloading TextCraft Pro extension..."
echo "===================================="

# Find the extension ID
EXTENSION_ID=$(curl -s "http://localhost:9222/json" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -z "$EXTENSION_ID" ]; then
    echo "⚠ Could not find extension ID"
    echo "Please reload manually:"
    echo "1. Go to chrome://extensions/"
    echo "2. Find TextCraft Pro"
    echo "3. Click the refresh icon 🔄"
    echo "4. Refresh your Gmail/Twitter tab"
else
    echo "✓ Extension ID: $EXTENSION_ID"
    # Try to reload via Chrome DevTools Protocol
    curl -s -X PUT "http://localhost:9222/json/reload/$EXTENSION_ID" && echo "✓ Extension reloaded" || echo "⚠ Could not reload automatically"
fi

echo ""
echo "Manual reload steps:"
echo "1. Open Chrome and go to: chrome://extensions/"
echo "2. Find 'TextCraft Pro'"
echo "3. Click the refresh icon 🔄 (next to the extension)"
echo "4. Go back to Gmail/Twitter and refresh the page (F5)"
echo "5. Click a text field - toolbar should now be visible!"
echo ""
echo "If toolbar is still invisible in Gmail:"
echo "1. Right-click on the page"
echo "2. Select 'Inspect'"
echo "3. Go to Console tab"
echo "4. Look for any errors from TextCraft Pro"
echo "5. Refresh page and try again"
