# TextCraft Pro - Installation Guide

## Quick Start

1. **Load the extension in Chrome:**
   - Open Chrome and go to `chrome://extensions/`
   - Enable "Developer mode" (toggle in top-right)
   - Click "Load unpacked"
   - Select the `textcraft-pro` folder

2. **Get your free AI token:**
   - Click the TextCraft Pro extension icon
   - Click the link to get a free Hugging Face token
   - Create account if needed
   - Generate a token with "read" access
   - Copy and paste into the extension settings

3. **Start using it:**
   - Go to Gmail, Twitter, Google Docs, etc.
   - Click any text field
   - The AI toolbar appears!
   - Use AI tools or quick transformations

## Features Available in Phase 1

### 🚀 AI-Powered Tools
- Improve tone (professional, casual, etc.)
- Summarize long text
- Expand text with more detail
- Simplify complex text

### ⚡ Quick Actions
- UPPERCASE / lowercase / Title Case
- Clean extra whitespace
- Keyboard shortcuts (Alt+Shift+U/L/T/S)

### 📊 Basic Stats
- Real-time word count
- Character count
- Field detection status

## Keyboard Shortcuts

- **Alt + Shift + U**: Convert to UPPERCASE
- **Alt + Shift + L**: Convert to lowercase
- **Alt + Shift + T**: Convert to Title Case
- **Alt + Shift + S**: Clean extra spaces
- **Esc**: Hide toolbar

## Supported Websites

✅ Gmail (compose, reply)
✅ Twitter/X (tweets, replies)
✅ Google Docs
✅ LinkedIn (posts, comments)
✅ Facebook (status, comments)
✅ Reddit (posts, comments)
✅ Slack (messages)
✅ Discord (messages)
✅ Any website with text fields!

## Troubleshooting

### Toolbar doesn't appear?
- Make sure "Auto-show toolbar" is enabled in settings
- Try clicking the text field again
- Check if the website uses iframes (may need page refresh)

### AI tools not working?
- Verify your Hugging Face token is saved
- Check token has proper permissions
- Try refreshing the page

### Extension not loading?
- Make sure you loaded the correct folder
- Check Chrome console for errors (`Ctrl+Shift+J`)
- Try removing and re-adding the extension

## Getting Help

1. Check the extension popup for status
2. Use browser console for debugging
3. Make sure all files are present:
   - manifest.json
   - content.js
   - popup.html, popup.css, popup.js
   - background.js
   - icons/ folder with PNG files

## Next Phase Preview

Phase 2 will add:
- Advanced analytics dashboard
- Readability scores (Flesch-Kincaid, etc.)
- Markdown live preview
- Code syntax highlighting
- 16+ new features

## Development

To modify the extension:
1. Edit files in `textcraft-pro/` folder
2. Go to `chrome://extensions/`
3. Click refresh button on TextCraft Pro
4. Test on a new page

## Privacy

- All AI processing requires your own Hugging Face token
- No data is sent to our servers
- Settings stored locally in Chrome storage
- Works offline for local transformations

Enjoy TextCraft Pro! ✨
