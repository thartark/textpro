# TextCraft Pro - Button Function Test

## Quick Test in Gmail:
1. Open Gmail and click "Compose"
2. Type some text in the email body
3. Click the TextCraft Pro toolbar
4. Click "⚡ Quick" tab
5. Click "UPPERCASE" button
6. Text should convert to uppercase instantly

## If buttons don't work:

### Step 1: Check Console for Errors
1. Right-click on Gmail page → "Inspect"
2. Go to Console tab
3. Look for errors starting with "[TextCraft Pro]"
4. Check if content script is loaded

### Step 2: Test with Debug Page
1. Run the test: `./test-buttons.sh`
2. Open `debug-buttons.html` in Chrome
3. Follow instructions on the page
4. Check console for debug output

### Step 3: Manual Debug Commands
Open Console (F12) and try:
```javascript
// Check if TextCraft Pro is loaded
console.log('TextCraft Pro loaded:', !!window.textcraftProInstance);

// Check current field
if (window.textcraftProInstance) {
    console.log('Current field:', window.textcraftProInstance.currentField);
}

// Manually trigger an action
if (window.textcraftProInstance && window.textcraftProInstance.currentField) {
    window.textcraftProInstance.executeTextAction('uppercase');
}
