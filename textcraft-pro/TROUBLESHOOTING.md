# TextCraft Pro - Troubleshooting Guide

## Common Issues & Solutions

### 🔍 Problem: Toolbar is invisible/transparent in Gmail
**Solution:**
1. The fix script has been applied - reload the extension
2. Go to `chrome://extensions/`
3. Find TextCraft Pro
4. Click the refresh icon 🔄
5. Refresh Gmail (F5)
6. Click a compose field

**If still invisible:**
1. Right-click on Gmail → "Inspect"
2. Go to Console tab
3. Check for any errors
4. Look for elements with class `textcraft-toolbar`
5. Check if Shadow DOM is being applied

### 🔍 Problem: AI options missing in toolbar (only shows in popup)
**Solution:**
1. The fix ensures all 8 AI options are in the toolbar
2. After reload, click the "🤖 AI" tab in the toolbar
3. You should see all 8 options matching the popup:
   - 🎩 Formal
   - 👕 Casual  
   - 💼 Professional
   - 😊 Friendly
   - 🔤 Simplify
   - 📈 Expand
   - 📝 Summarize
   - ✓ Grammar

### 🔍 Problem: Toolbar not appearing on text fields
**Causes:**
1. Extension not properly loaded
2. Content script not running
3. Website blocking content scripts

**Solutions:**
1. Check extension is enabled in `chrome://extensions/`
2. Try different websites (Twitter, Google Docs, plain textarea)
3. Check browser console for errors
4. Try incognito mode (fewer extensions interfering)

### 🔍 Problem: Hugging Face token not saving
**Solutions:**
1. Click extension icon
2. Enter token in Settings
3. Click Save
4. Check token at: https://huggingface.co/settings/tokens
5. Ensure token has "Read" permission

### 🔍 Problem: AI features not working (fallback mode)
**Causes:**
1. No Hugging Face token
2. Invalid/expired token
3. Rate limiting
4. Model loading

**Solutions:**
1. Add valid Hugging Face token
2. Check token permissions
3. Wait a minute and retry
4. Use local fallback features

## Quick Fix Commands

```bash
# Apply the fixes
./fix-gmail-toolbar.sh

# Test the extension
cd textcraft-pro
./test-extension.sh

# Reload extension
./reload-extension.sh
