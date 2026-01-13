#!/bin/bash
echo "Quick Gmail fix - Add pin functionality..."
echo ""

# Create a simple patch to add pin button
patch_file() {
    sed -i '' 's/const closeBtn = document.createElement/const pinBtn = document.createElement("button");\
pinBtn.id = "textcraft-pin-btn";\
pinBtn.style.cssText = `\
    background: none;\
    border: 1px solid #E5E7EB;\
    border-radius: 4px;\
    padding: 2px 8px;\
    cursor: pointer;\
    font-size: 12px;\
    margin-right: 5px;\
`;\
pinBtn.textContent = "📌 Pin";\
pinBtn.title = "Keep toolbar visible";\
pinBtn.addEventListener("click", () => {\
    this.togglePin();\
});\
\
const closeBtn = document.createElement/g' textcraft-pro/content.js
    
    sed -i '' 's/statusBar.appendChild(wordCount);/statusBar.appendChild(wordCount);\
statusBar.appendChild(pinBtn);/g' textcraft-pro/content.js
    
    sed -i '' '/createToolbar() {/a\
        this.pinned = false;' textcraft-pro/content.js
    
    sed -i '' '/startDragging(e) {/i\
    togglePin() {\
        this.pinned = !this.pinned;\
        const pinBtn = document.getElementById("textcraft-pin-btn");\
        \
        if (this.pinned) {\
            pinBtn.textContent = "📌 Pinned";\
            pinBtn.style.background = "#E5E7EB";\
            pinBtn.style.fontWeight = "bold";\
        } else {\
            pinBtn.textContent = "📌 Pin";\
            pinBtn.style.background = "none";\
            pinBtn.style.fontWeight = "normal";\
        }\
    }' textcraft-pro/content.js
    
    sed -i '' 's/hideToolbar() {/hideToolbar() {\
        if (this.pinned) return;/g' textcraft-pro/content.js
}

if patch_file; then
    echo "✅ Added pin button to toolbar"
    echo ""
    echo "Now reload the extension:"
    echo "1. Go to chrome://extensions/"
    echo "2. Find TextCraft Pro"
    echo "3. Click refresh (↻)"
    echo "4. Go to Gmail"
    echo "5. Click the 📌 Pin button to keep toolbar visible"
else
    echo "❌ Could not apply patch"
    echo "Trying alternative method..."
    
    # Create a new content.js with pin functionality
    cat > textcraft-pro/content-pin.js << 'PIN_FIX'
// ADD THIS CODE to your existing content.js:

// 1. Add this method to your TextCraftPro class:
togglePin() {
    this.pinned = !this.pinned;
    const pinBtn = document.getElementById('textcraft-pin-btn');
    
    if (this.pinned) {
        pinBtn.textContent = '📌 Pinned';
        pinBtn.style.background = '#E5E7EB';
        pinBtn.style.fontWeight = 'bold';
    } else {
        pinBtn.textContent = '📌 Pin';
        pinBtn.style.background = 'none';
        pinBtn.style.fontWeight = 'normal';
    }
}

// 2. Add this line in the constructor:
this.pinned = false;

// 3. Modify hideToolbar() method to check for pinned:
hideToolbar() {
    if (this.pinned) return; // Don't hide if pinned
    // ... rest of your code
}

// 4. Add pin button in createToolbar() method after wordCount:
const pinBtn = document.createElement('button');
pinBtn.id = 'textcraft-pin-btn';
pinBtn.style.cssText = `
    background: none;
    border: 1px solid #E5E7EB;
    border-radius: 4px;
    padding: 2px 8px;
    cursor: pointer;
    font-size: 12px;
    margin-right: 5px;
`;
pinBtn.textContent = '📌 Pin';
pinBtn.title = 'Keep toolbar visible';
pinBtn.addEventListener('click', () => {
    this.togglePin();
});

// 5. Add pinBtn to statusBar:
statusBar.appendChild(wordCount);
statusBar.appendChild(pinBtn); // Add this line
statusBar.appendChild(closeBtn);
PIN_FIX
    
    echo "✅ Created content-pin.js with instructions"
    echo "Manually add these changes to your content.js"
fi
