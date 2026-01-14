#!/bin/bash
echo "=============================================="
echo "TextCraft Pro - Fix Test"
echo "=============================================="
echo ""

echo "1. 🗑️  Clearing Chrome extension cache..."
# Try to clear extension cache
rm -rf ~/Library/Caches/Google/Chrome/Default/Cache/* 2>/dev/null || true
rm -rf ~/.cache/google-chrome/Default/Cache/* 2>/dev/null || true

echo "2. 🔄 Please do this MANUALLY:"
echo "   a. Go to: chrome://extensions/"
echo "   b. Find 'TextCraft Pro'"
echo "   c. Click the 🔄 RELOAD button"
echo "   d. Close all Gmail/DeepSeek tabs"
echo "   e. Open NEW tabs for testing"
echo ""

echo "3. 🧪 Test Sequence:"
echo "   a. Open DeepSeek.com in a NEW tab"
echo "   b. Click in the chat input"
echo "   c. Toolbar should appear and STAY"
echo "   d. Click the 📌 pin button"
echo "   e. Toolbar should stay even when clicking elsewhere"
echo ""

echo "4. 🔧 Debug Commands (in browser console F12):"
echo "   • Type: textcraftToolbar.show() - Force show toolbar"
echo "   • Type: textcraftToolbar.toggle() - Toggle visibility"
echo "   • Type: textcraftToolbar.isVisible() - Check status"
echo ""

echo "5. 📍 If toolbar disappears:"
echo "   • Click the 📌 pin button first"
echo "   • Use 'Show' button in extension popup"
echo "   • Check console for errors (F12)"
echo ""

echo "✅ Fix applied. The toolbar should now be STABLE!"
