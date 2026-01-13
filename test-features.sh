#!/bin/bash
echo "Testing TextCraft Pro features..."
echo ""

echo "1. Checking files..."
cd textcraft-pro

files=(
    "manifest.json"
    "content.js"
    "content.css"
    "popup.html"
    "popup.js"
    "options.html"
    "options.js"
    "background.js"
)

all_good=true
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        lines=$(wc -l < "$file" 2>/dev/null || echo "0")
        echo "✅ $file ($lines lines)"
    else
        echo "❌ $file - MISSING!"
        all_good=false
    fi
done

echo ""
if [ "$all_good" = true ]; then
    echo "✅ All files present"
    
    echo ""
    echo "2. Quick content.js check..."
    if grep -q "class TextCraftPro" content.js; then
        echo "✅ Main class found"
    else
        echo "❌ Main class missing"
    fi
    
    if grep -q "handleQuickAction" content.js; then
        echo "✅ Quick actions found"
    else
        echo "❌ Quick actions missing"
    fi
    
    if grep -q "callHuggingFaceAPI" content.js; then
        echo "✅ AI integration found"
    else
        echo "❌ AI integration missing"
    fi
    
    echo ""
    echo "3. Feature count..."
    ai_count=$(grep -c "handleAIAction.*case '" content.js 2>/dev/null || echo "0")
    quick_count=$(grep -c "handleQuickAction.*case '" content.js 2>/dev/null || echo "0")
    
    echo "🤖 AI Features: $ai_count/8"
    echo "⚡ Quick Actions: $quick_count/8"
    
    echo ""
    echo "4. Next steps:"
    echo "   • Run: ./complete-fix.sh (if not already done)"
    echo "   • Go to chrome://extensions/ and refresh"
    echo "   • Test on Gmail or any text field"
    echo ""
    echo "5. Expected behavior:"
    echo "   • Toolbar appears on text field focus"
    echo "   • Can drag toolbar by colored header"
    echo "   • Pin button keeps toolbar visible"
    echo "   • Quick actions work immediately"
    echo "   • AI features work with Hugging Face token"
else
    echo "❌ Some files are missing"
    echo "Run ./complete-fix.sh to recreate all files"
fi

cd ..
