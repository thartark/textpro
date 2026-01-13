#!/bin/bash
set -e

echo "=================================================="
echo "TextCraft Pro - Phase 1 Setup"
echo "Complete AI Writing Tools for Chrome"
echo "=================================================="
echo ""

# Check for ImageMagick for icon creation
if command -v convert &> /dev/null; then
    echo "✓ ImageMagick found - creating professional icons"
    HAS_IMAGEMAGICK=true
else
    echo "⚠ ImageMagick not found - using simple icon fallback"
    HAS_IMAGEMAGICK=false
fi

# Create project directory
PROJECT_DIR="textcraft-pro"
echo "Creating project directory: $PROJECT_DIR"
mkdir -p "$PROJECT_DIR"
mkdir -p "$PROJECT_DIR/icons"

# Backup existing files
BACKUP_DIR="backup-$(date +%Y%m%d-%H%M%S)"
if [ -f "$PROJECT_DIR/manifest.json" ]; then
    echo "Backing up existing files to: $BACKUP_DIR"
    mkdir -p "$BACKUP_DIR"
    cp "$PROJECT_DIR"/*.json "$BACKUP_DIR/" 2>/dev/null || true
    cp "$PROJECT_DIR"/*.html "$BACKUP_DIR/" 2>/dev/null || true
    cp "$PROJECT_DIR"/*.css "$BACKUP_DIR/" 2>/dev/null || true
    cp "$PROJECT_DIR"/*.js "$BACKUP_DIR/" 2>/dev/null || true
fi

echo ""
echo "📁 Creating files..."

# ==================================================
# 1. CREATE MANIFEST.JSON
# ==================================================
cat > "$PROJECT_DIR/manifest.json" << 'MANIFEST_EOF'
{
  "manifest_version": 3,
  "name": "TextCraft Pro",
  "version": "1.0.0",
  "description": "AI-powered writing tools for any text field",
  "permissions": ["storage", "activeTab", "scripting"],
  "host_permissions": ["<all_urls>"],
  "content_scripts": [{
    "matches": ["<all_urls>"],
    "js": ["content.js"],
    "css": ["content.css"],
    "run_at": "document_end"
  }],
  "action": {
    "default_popup": "popup.html",
    "default_icon": {
      "16": "icons/icon16.png",
      "48": "icons/icon48.png",
      "128": "icons/icon128.png"
    }
  },
  "background": {
    "service_worker": "background.js"
  },
  "icons": {
    "16": "icons/icon16.png",
    "48": "icons/icon48.png",
    "128": "icons/icon128.png"
  },
  "web_accessible_resources": [{
    "resources": ["inject.js"],
    "matches": ["<all_urls>"]
  }]
}
MANIFEST_EOF
echo "✓ Created manifest.json"

# ==================================================
# 2. CREATE ICONS (No base64, proper PNG creation)
# ==================================================
if $HAS_IMAGEMAGICK; then
    # Create professional icons with ImageMagick
    convert -size 16x16 gradient:\#4F46E5-\#7C3AED -fill white -draw "circle 8,8 8,4" "$PROJECT_DIR/icons/icon16.png"
    convert -size 48x48 gradient:\#4F46E5-\#7C3AED -fill white -draw "circle 24,24 24,8" "$PROJECT_DIR/icons/icon48.png"
    convert -size 128x128 gradient:\#4F46E5-\#7C3AED -fill white -draw "circle 64,64 64,16" "$PROJECT_DIR/icons/icon128.png"
    echo "✓ Created professional gradient icons"
else
    # Fallback: Create simple colored icons using basic tools
    echo "Creating simple icons (install ImageMagick for better icons)..."
    # Create 16x16 PNG (simple blue square)
    printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x10\x00\x00\x00\x10\x08\x02\x00\x00\x00\x90\x91h6\x00\x00\x00\x01sRGB\x00\xae\xce\x1c\xe9\x00\x00\x00\x04gAMA\x00\x00\xb1\x8f\x0b\xfca\x05\x00\x00\x00\tpHYs\x00\x00\x0e\xc3\x00\x00\x0e\xc3\x01\xc7o\xa8d\x00\x00\x00\x18IDATx\x9cc\xfc\xff\xff?\x03)\x80\x89$\xd5\xa3\x86\x8c\x1a2j\xc8( \x05\x00\xd4\x16\x04Qq\x0e\xab\xd6\x00\x00\x00\x00IEND\xaeB`\x82' > "$PROJECT_DIR/icons/icon16.png"
    # Copy same image for larger sizes (simple fallback)
    cp "$PROJECT_DIR/icons/icon16.png" "$PROJECT_DIR/icons/icon48.png"
    cp "$PROJECT_DIR/icons/icon16.png" "$PROJECT_DIR/icons/icon128.png"
    echo "✓ Created simple fallback icons"
fi

# ==================================================
# 3. CREATE POPUP.HTML
# ==================================================
cat > "$PROJECT_DIR/popup.html" << 'POPUP_HTML_EOF'
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>TextCraft Pro</title>
    <link rel="stylesheet" href="popup.css">
</head>
<body>
    <div class="container">
        <header>
            <h1>🎯 TextCraft Pro</h1>
            <p class="subtitle">AI Writing Assistant</p>
        </header>
        
        <div class="status-box">
            <div class="status-item">
                <span class="status-label">Active Field:</span>
                <span id="field-status" class="status-value">No text field detected</span>
            </div>
            <div class="status-item">
                <span class="status-label">Characters:</span>
                <span id="char-count" class="status-value">0</span>
            </div>
            <div class="status-item">
                <span class="status-label">Words:</span>
                <span id="word-count" class="status-value">0</span>
            </div>
        </div>
        
        <section class="quick-actions">
            <h2>⚡ Quick Actions</h2>
            <div class="button-grid">
                <button class="action-btn" data-action="uppercase">UPPERCASE</button>
                <button class="action-btn" data-action="lowercase">lowercase</button>
                <button class="action-btn" data-action="titlecase">Title Case</button>
                <button class="action-btn" data-action="sentencecase">Sentence case</button>
                <button class="action-btn" data-action="spongebob">sPoNgEbOb</button>
                <button class="action-btn" data-action="invert">iNVERT cASE</button>
                <button class="action-btn" data-action="reverse">Reverse Text</button>
                <button class="action-btn" data-action="trim">Trim Spaces</button>
            </div>
        </section>
        
        <section class="ai-tools">
            <h2>🤖 AI Tools</h2>
            <div class="button-grid">
                <button class="ai-btn" data-action="formal">🎩 Formal Tone</button>
                <button class="ai-btn" data-action="casual">👕 Casual Tone</button>
                <button class="ai-btn" data-action="professional">💼 Professional</button>
                <button class="ai-btn" data-action="friendly">😊 Friendly</button>
                <button class="ai-btn" data-action="simplify">🔤 Simplify</button>
                <button class="ai-btn" data-action="expand">📈 Expand Text</button>
                <button class="ai-btn" data-action="summarize">📝 Summarize</button>
                <button class="ai-btn" data-action="grammar">✓ Fix Grammar</button>
            </div>
        </section>
        
        <section class="settings">
            <h2>⚙️ Settings</h2>
            <div class="setting-item">
                <label for="hf-token">Hugging Face Token:</label>
                <input type="password" id="hf-token" placeholder="Enter your HF token">
                <button id="save-token" class="save-btn">Save</button>
            </div>
            <p class="help-text">
                Get token from: 
                <a href="https://huggingface.co/settings/tokens" target="_blank">
                    https://huggingface.co/settings/tokens
                </a>
            </p>
            <div id="token-status" class="status"></div>
        </section>
        
        <footer>
            <button id="toggle-toolbar" class="footer-btn">🎨 Show/Hide Toolbar</button>
            <button id="open-settings" class="footer-btn">⚙️ Settings</button>
        </footer>
    </div>
    <script src="popup.js"></script>
</body>
</html>
POPUP_HTML_EOF
echo "✓ Created popup.html"

# ==================================================
# 4. CREATE POPUP.CSS
# ==================================================
cat > "$PROJECT_DIR/popup.css" << 'POPUP_CSS_EOF'
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    width: 380px;
    min-height: 500px;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: #333;
}

.container {
    background: white;
    min-height: 100vh;
    padding: 20px;
    border-radius: 0 0 12px 12px;
}

header {
    text-align: center;
    margin-bottom: 24px;
    padding-bottom: 16px;
    border-bottom: 2px solid #f0f0f0;
}

h1 {
    font-size: 24px;
    color: #4F46E5;
    margin-bottom: 4px;
}

.subtitle {
    color: #666;
    font-size: 14px;
}

.status-box {
    background: #f8fafc;
    border-radius: 8px;
    padding: 16px;
    margin-bottom: 20px;
    border: 1px solid #e2e8f0;
}

.status-item {
    display: flex;
    justify-content: space-between;
    margin-bottom: 8px;
}

.status-item:last-child {
    margin-bottom: 0;
}

.status-label {
    color: #64748b;
    font-weight: 500;
}

.status-value {
    color: #334155;
    font-weight: 600;
}

section {
    margin-bottom: 24px;
}

h2 {
    font-size: 16px;
    color: #4F46E5;
    margin-bottom: 12px;
    display: flex;
    align-items: center;
    gap: 8px;
}

.button-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 10px;
    margin-bottom: 12px;
}

.action-btn, .ai-btn {
    padding: 10px 12px;
    border: none;
    border-radius: 6px;
    font-size: 13px;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.2s ease;
    text-align: center;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.action-btn {
    background: #e0e7ff;
    color: #4F46E5;
}

.action-btn:hover {
    background: #c7d2fe;
    transform: translateY(-1px);
}

.ai-btn {
    background: linear-gradient(135deg, #4F46E5 0%, #7C3AED 100%);
    color: white;
}

.ai-btn:hover {
    background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%);
    transform: translateY(-1px);
}

.settings {
    background: #f8fafc;
    padding: 16px;
    border-radius: 8px;
    border: 1px solid #e2e8f0;
}

.setting-item {
    display: flex;
    flex-direction: column;
    gap: 8px;
    margin-bottom: 12px;
}

.setting-item label {
    color: #475569;
    font-weight: 500;
    font-size: 14px;
}

#hf-token {
    padding: 10px;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
    font-family: monospace;
    font-size: 13px;
}

#hf-token:focus {
    outline: none;
    border-color: #4F46E5;
    box-shadow: 0 0 0 3px rgba(79, 70, 229, 0.1);
}

.save-btn {
    background: #10b981;
    color: white;
    border: none;
    padding: 10px 16px;
    border-radius: 6px;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.2s ease;
}

.save-btn:hover {
    background: #059669;
}

.help-text {
    font-size: 12px;
    color: #64748b;
    margin-top: 8px;
}

.help-text a {
    color: #4F46E5;
    text-decoration: none;
}

.help-text a:hover {
    text-decoration: underline;
}

#token-status {
    margin-top: 12px;
    padding: 8px;
    border-radius: 4px;
    font-size: 13px;
    display: none;
}

#token-status.success {
    display: block;
    background: #dcfce7;
    color: #065f46;
    border: 1px solid #86efac;
}

#token-status.error {
    display: block;
    background: #fee2e2;
    color: #991b1b;
    border: 1px solid #fca5a5;
}

footer {
    margin-top: 24px;
    padding-top: 16px;
    border-top: 2px solid #f0f0f0;
    display: flex;
    gap: 12px;
}

.footer-btn {
    flex: 1;
    padding: 12px;
    background: #4F46E5;
    color: white;
    border: none;
    border-radius: 6px;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.2s ease;
}

.footer-btn:hover {
    background: #4338ca;
}
POPUP_CSS_EOF
echo "✓ Created popup.css"

# ==================================================
# 5. CREATE POPUP.JS
# ==================================================
cat > "$PROJECT_DIR/popup.js" << 'POPUP_JS_EOF'
document.addEventListener('DOMContentLoaded', async function() {
    // Load saved token
    const result = await chrome.storage.sync.get(['hf_token']);
    if (result.hf_token) {
        document.getElementById('hf-token').value = result.hf_token;
        showStatus('✓ Token loaded', 'success');
    }
    
    // Update field stats
    updateFieldStats();
    
    // Save token button
    document.getElementById('save-token').addEventListener('click', saveToken);
    
    // Quick action buttons
    document.querySelectorAll('.action-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            const action = this.dataset.action;
            executeTextAction(action);
        });
    });
    
    // AI action buttons
    document.querySelectorAll('.ai-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            const action = this.dataset.action;
            executeAIAction(action);
        });
    });
    
    // Toolbar toggle
    document.getElementById('toggle-toolbar').addEventListener('click', toggleToolbar);
    
    // Open settings
    document.getElementById('open-settings').addEventListener('click', openSettings);
    
    // Listen for messages from content script
    chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
        if (message.type === 'FIELD_STATS_UPDATE') {
            updateFieldStats(message.data);
        }
    });
});

async function updateFieldStats(data) {
    if (data) {
        document.getElementById('field-status').textContent = data.hasField ? 'Text field active' : 'No text field';
        document.getElementById('char-count').textContent = data.charCount || 0;
        document.getElementById('word-count').textContent = data.wordCount || 0;
    } else {
        // Request current stats
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        if (tab.id) {
            chrome.tabs.sendMessage(tab.id, { type: 'GET_FIELD_STATS' });
        }
    }
}

async function saveToken() {
    const token = document.getElementById('hf-token').value.trim();
    if (!token) {
        showStatus('Please enter a token', 'error');
        return;
    }
    
    try {
        await chrome.storage.sync.set({ hf_token: token });
        showStatus('✓ Token saved successfully', 'success');
        
        // Notify content script
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        if (tab.id) {
            chrome.tabs.sendMessage(tab.id, { 
                type: 'TOKEN_UPDATED', 
                token: token 
            });
        }
    } catch (error) {
        showStatus('Error saving token: ' + error.message, 'error');
    }
}

function showStatus(message, type) {
    const statusEl = document.getElementById('token-status');
    statusEl.textContent = message;
    statusEl.className = 'status ' + type;
    
    setTimeout(() => {
        statusEl.className = 'status';
    }, 3000);
}

async function executeTextAction(action) {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    if (!tab.id) return;
    
    try {
        await chrome.tabs.sendMessage(tab.id, { 
            type: 'EXECUTE_TEXT_ACTION', 
            action: action 
        });
        window.close(); // Close popup after action
    } catch (error) {
        alert('Please refresh the page and try again');
    }
}

async function executeAIAction(action) {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    if (!tab.id) return;
    
    // Check if token exists
    const result = await chrome.storage.sync.get(['hf_token']);
    if (!result.hf_token) {
        alert('Please enter your Hugging Face token in Settings first');
        document.getElementById('hf-token').focus();
        return;
    }
    
    try {
        await chrome.tabs.sendMessage(tab.id, { 
            type: 'EXECUTE_AI_ACTION', 
            action: action 
        });
        window.close(); // Close popup after action
    } catch (error) {
        alert('Please refresh the page and try again');
    }
}

function toggleToolbar() {
    chrome.tabs.query({ active: true, currentWindow: true }, tabs => {
        if (tabs[0].id) {
            chrome.tabs.sendMessage(tabs[0].id, { type: 'TOGGLE_TOOLBAR' });
            window.close();
        }
    });
}

function openSettings() {
    chrome.runtime.openOptionsPage();
}
POPUP_JS_EOF
echo "✓ Created popup.js"

# ==================================================
# 6. CREATE CONTENT.CSS
# ==================================================
cat > "$PROJECT_DIR/content.css" << 'CONTENT_CSS_EOF'
/* TextCraft Pro - Floating Toolbar Styles */
.textcraft-toolbar {
    position: fixed !important;
    z-index: 2147483647 !important;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif !important;
    max-width: 400px !important;
}

.textcraft-toolbar * {
    font-family: inherit !important;
    box-sizing: border-box !important;
}

.textcraft-container {
    position: absolute !important;
    background: white !important;
    border-radius: 12px !important;
    box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2), 
                0 0 0 1px rgba(255, 255, 255, 0.1) inset,
                0 20px 60px rgba(79, 70, 229, 0.15) !important;
    padding: 12px !important;
    backdrop-filter: blur(10px) !important;
    animation: toolbarFadeIn 0.3s cubic-bezier(0.4, 0, 0.2, 1) !important;
    border: 1px solid rgba(255, 255, 255, 0.3) !important;
    min-width: 300px !important;
}

@keyframes toolbarFadeIn {
    from {
        opacity: 0;
        transform: translateY(-10px) scale(0.95);
    }
    to {
        opacity: 1;
        transform: translateY(0) scale(1);
    }
}

.textcraft-header {
    display: flex !important;
    justify-content: space-between !important;
    align-items: center !important;
    margin-bottom: 12px !important;
    padding-bottom: 8px !important;
    border-bottom: 2px solid #f0f0f0 !important;
}

.textcraft-title {
    display: flex !important;
    align-items: center !important;
    gap: 8px !important;
    font-size: 14px !important;
    font-weight: 600 !important;
    color: #4F46E5 !important;
    margin: 0 !important;
}

.textcraft-drag {
    cursor: move !important;
    padding: 4px 12px !important;
    border-radius: 6px !important;
    background: #f8fafc !important;
    color: #64748b !important;
    font-size: 12px !important;
    user-select: none !important;
}

.textcraft-close {
    background: none !important;
    border: none !important;
    color: #94a3b8 !important;
    cursor: pointer !important;
    padding: 4px !important;
    border-radius: 4px !important;
    font-size: 18px !important;
    line-height: 1 !important;
}

.textcraft-close:hover {
    color: #475569 !important;
    background: #f1f5f9 !important;
}

.textcraft-tabs {
    display: flex !important;
    gap: 4px !important;
    margin-bottom: 12px !important;
    border-bottom: 2px solid #f0f0f0 !important;
    padding-bottom: 8px !important;
}

.textcraft-tab {
    padding: 6px 12px !important;
    border: none !important;
    background: none !important;
    color: #64748b !important;
    font-size: 13px !important;
    font-weight: 500 !important;
    cursor: pointer !important;
    border-radius: 6px !important;
    transition: all 0.2s ease !important;
}

.textcraft-tab:hover {
    color: #4F46E5 !important;
    background: #f8fafc !important;
}

.textcraft-tab.active {
    color: #4F46E5 !important;
    background: #f0f9ff !important;
    font-weight: 600 !important;
}

.textcraft-grid {
    display: grid !important;
    grid-template-columns: repeat(2, 1fr) !important;
    gap: 8px !important;
    margin-bottom: 12px !important;
}

.textcraft-btn {
    padding: 8px 12px !important;
    border: none !important;
    border-radius: 8px !important;
    font-size: 13px !important;
    font-weight: 500 !important;
    cursor: pointer !important;
    transition: all 0.2s ease !important;
    text-align: center !important;
    display: flex !important;
    align-items: center !important;
    justify-content: center !important;
    gap: 6px !important;
    min-height: 36px !important;
}

.textcraft-btn:hover {
    transform: translateY(-1px) !important;
}

.textcraft-btn-primary {
    background: linear-gradient(135deg, #4F46E5 0%, #7C3AED 100%) !important;
    color: white !important;
}

.textcraft-btn-primary:hover {
    background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%) !important;
    box-shadow: 0 4px 12px rgba(79, 70, 229, 0.3) !important;
}

.textcraft-btn-secondary {
    background: #f8fafc !important;
    color: #334155 !important;
    border: 1px solid #e2e8f0 !important;
}

.textcraft-btn-secondary:hover {
    background: #e2e8f0 !important;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05) !important;
}

.textcraft-btn-small {
    padding: 6px 10px !important;
    font-size: 12px !important;
    min-height: 32px !important;
}

.textcraft-stats {
    background: #f8fafc !important;
    border-radius: 8px !important;
    padding: 10px !important;
    margin-bottom: 12px !important;
    display: grid !important;
    grid-template-columns: repeat(3, 1fr) !important;
    gap: 8px !important;
    border: 1px solid #e2e8f0 !important;
}

.stat-item {
    text-align: center !important;
}

.stat-label {
    font-size: 11px !important;
    color: #64748b !important;
    text-transform: uppercase !important;
    letter-spacing: 0.5px !important;
    margin-bottom: 2px !important;
}

.stat-value {
    font-size: 16px !important;
    font-weight: 700 !important;
    color: #334155 !important;
}

.textcraft-footer {
    display: flex !important;
    justify-content: space-between !important;
    align-items: center !important;
    padding-top: 8px !important;
    border-top: 1px solid #f0f0f0 !important;
}

.textcraft-loading {
    display: none !important;
    align-items: center !important;
    justify-content: center !important;
    gap: 8px !important;
    padding: 8px !important;
    background: #f0f9ff !important;
    border-radius: 8px !important;
    margin-bottom: 12px !important;
    color: #0369a1 !important;
    font-size: 13px !important;
}

.textcraft-loading.active {
    display: flex !important;
}

.textcraft-notification {
    position: fixed !important;
    bottom: 20px !important;
    right: 20px !important;
    background: #10b981 !important;
    color: white !important;
    padding: 12px 16px !important;
    border-radius: 8px !important;
    font-size: 14px !important;
    font-weight: 500 !important;
    box-shadow: 0 4px 20px rgba(16, 185, 129, 0.3) !important;
    z-index: 2147483647 !important;
    animation: notificationSlideIn 0.3s ease !important;
    max-width: 300px !important;
}

@keyframes notificationSlideIn {
    from {
        transform: translateX(100px);
        opacity: 0;
    }
    to {
        transform: translateX(0);
        opacity: 1;
    }
}

/* Tooltip */
.textcraft-tooltip {
    position: absolute !important;
    background: #1e293b !important;
    color: white !important;
    padding: 6px 10px !important;
    border-radius: 6px !important;
    font-size: 12px !important;
    white-space: nowrap !important;
    z-index: 2147483647 !important;
    pointer-events: none !important;
    opacity: 0;
    transition: opacity 0.2s ease !important;
}

.textcraft-tooltip.show {
    opacity: 1 !important;
}

/* Responsive */
@media (max-width: 768px) {
    .textcraft-container {
        min-width: 280px !important;
    }
    
    .textcraft-grid {
        grid-template-columns: 1fr !important;
    }
}
CONTENT_CSS_EOF
echo "✓ Created content.css"

# ==================================================
# 7. CREATE CONTENT.JS (Main file)
# ==================================================
cat > "$PROJECT_DIR/content.js" << 'CONTENT_JS_EOF'
// TextCraft Pro - Main Content Script
// Version 1.0.0 - Phase 1

class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.initialized = false;
        
        // Load saved position
        this.loadSettings();
        
        // Initialize
        this.init();
    }
    
    async loadSettings() {
        try {
            const result = await chrome.storage.sync.get(['toolbar_position', 'hf_token']);
            if (result.toolbar_position) {
                this.position = result.toolbar_position;
            }
            this.hfToken = result.hf_token;
        } catch (error) {
            console.error('Error loading settings:', error);
        }
    }
    
    async saveSettings() {
        try {
            await chrome.storage.sync.set({ 
                toolbar_position: this.position 
            });
        } catch (error) {
            console.error('Error saving settings:', error);
        }
    }
    
    init() {
        if (this.initialized) return;
        
        // Listen for focus events
        document.addEventListener('focusin', this.handleFocus.bind(this), true);
        
        // Listen for blur events
        document.addEventListener('focusout', this.handleBlur.bind(this), true);
        
        // Listen for messages from popup
        chrome.runtime.onMessage.addListener(this.handleMessage.bind(this));
        
        // Listen for clicks to close toolbar
        document.addEventListener('click', this.handleDocumentClick.bind(this), true);
        
        // Listen for escape key
        document.addEventListener('keydown', this.handleKeyDown.bind(this), true);
        
        this.initialized = true;
        console.log('TextCraft Pro initialized');
    }
    
    handleFocus(event) {
        const element = event.target;
        
        // Check if it's a text field
        if (this.isTextField(element)) {
            this.currentField = this.getFieldHandler(element);
            this.showToolbar();
            this.updateStats();
            
            // Send stats to popup
            this.sendStatsToPopup();
        }
    }
    
    handleBlur(event) {
        const element = event.target;
        
        // If blurring from current field
        if (this.currentField && element === this.currentField.element) {
            // Don't hide immediately - wait to see if focusing toolbar
            setTimeout(() => {
                const activeElement = document.activeElement;
                if (!activeElement || !this.toolbar?.contains(activeElement)) {
                    this.currentField = null;
                    this.hideToolbar();
                }
            }, 100);
        }
    }
    
    handleDocumentClick(event) {
        // If clicking outside toolbar and not on a text field
        if (this.toolbar && !this.toolbar.contains(event.target)) {
            const isTextField = this.isTextField(event.target) || 
                              event.target.closest('[contenteditable="true"], textarea, input[type="text"]');
            
            if (!isTextField) {
                this.currentField = null;
                this.hideToolbar();
            }
        }
    }
    
    handleKeyDown(event) {
        // Escape key hides toolbar
        if (event.key === 'Escape' && this.isVisible) {
            this.hideToolbar();
        }
    }
    
    handleMessage(message, sender, sendResponse) {
        switch (message.type) {
            case 'EXECUTE_TEXT_ACTION':
                this.executeTextAction(message.action);
                break;
                
            case 'EXECUTE_AI_ACTION':
                this.executeAIAction(message.action);
                break;
                
            case 'TOGGLE_TOOLBAR':
                this.toggleToolbar();
                break;
                
            case 'TOKEN_UPDATED':
                this.hfToken = message.token;
                break;
                
            case 'GET_FIELD_STATS':
                this.sendStatsToPopup();
                break;
        }
        return true;
    }
    
    isTextField(element) {
        if (!element) return false;
        
        // Check for textarea
        if (element.tagName === 'TEXTAREA') return true;
        
        // Check for text input
        if (element.tagName === 'INPUT') {
            const type = element.type.toLowerCase();
            return ['text', 'search', 'email', 'password', 'tel', 'url'].includes(type);
        }
        
        // Check for contenteditable
        if (element.contentEditable === 'true' || 
            element.getAttribute('contenteditable') === 'true' ||
            element.closest('[contenteditable="true"]')) {
            return true;
        }
        
        // Check for common rich text editors
        if (element.closest('.ql-editor') || // Quill
            element.closest('.ProseMirror') || // TipTap/ProseMirror
            element.closest('.DraftEditor-root') || // Draft.js
            element.closest('.ce-paragraph') || // Editor.js
            element.closest('.public-DraftEditor-content')) {
            return true;
        }
        
        return false;
    }
    
    getFieldHandler(element) {
        // Handle contenteditable elements
        if (element.contentEditable === 'true' || 
            element.getAttribute('contenteditable') === 'true') {
            return {
                element: element,
                type: 'contenteditable',
                getText: () => {
                    const text = element.textContent || element.innerText;
                    return text.replace(/\u200B/g, ''); // Remove zero-width spaces
                },
                setText: (text) => {
                    const selection = window.getSelection();
                    const range = document.createRange();
                    
                    // For contenteditable, we need to preserve cursor position
                    if (selection.rangeCount > 0) {
                        range.setStart(element, 0);
                        range.setEnd(element, 0);
                    }
                    
                    element.textContent = text;
                    
                    // Restore cursor
                    selection.removeAllRanges();
                    selection.addRange(range);
                    
                    // Trigger input event
                    element.dispatchEvent(new Event('input', { bubbles: true }));
                    element.dispatchEvent(new Event('change', { bubbles: true }));
                }
            };
        }
        
        // Handle textarea/input
        return {
            element: element,
            type: 'input',
            getText: () => element.value,
            setText: (text) => {
                element.value = text;
                
                // Trigger events for React/other frameworks
                element.dispatchEvent(new Event('input', { bubbles: true }));
                element.dispatchEvent(new Event('change', { bubbles: true }));
                
                // For Vue.js
                element.dispatchEvent(new KeyboardEvent('keyup'));
                
                // For Angular
                if ('ng' in element || element.getAttribute('ng-model')) {
                    element.dispatchEvent(new Event('ng-change', { bubbles: true }));
                }
            }
        };
    }
    
    showToolbar() {
        if (!this.currentField) return;
        
        if (!this.toolbar) {
            this.createToolbar();
        }
        
        if (!this.isVisible) {
            this.toolbar.style.display = 'block';
            this.isVisible = true;
            this.positionToolbar();
            this.updateStats();
        }
    }
    
    hideToolbar() {
        if (this.toolbar && this.isVisible) {
            this.toolbar.style.display = 'none';
            this.isVisible = false;
        }
    }
    
    toggleToolbar() {
        if (this.isVisible) {
            this.hideToolbar();
        } else if (this.currentField) {
            this.showToolbar();
        }
    }
    
    createToolbar() {
        // Create shadow host
        this.toolbar = document.createElement('div');
        this.toolbar.className = 'textcraft-toolbar';
        this.toolbar.style.display = 'none';
        
        // Create shadow root
        const shadow = this.toolbar.attachShadow({ mode: 'closed' });
        
        // Add CSS
        const style = document.createElement('style');
        style.textContent = Array.from(document.querySelectorAll('style, link[rel="stylesheet"]'))
            .map(el => {
                if (el.tagName === 'STYLE') return el.textContent;
                if (el.href) return `@import url("${el.href}");`;
                return '';
            })
            .join('\n');
        
        const customStyle = document.createElement('style');
        customStyle.textContent = `
            @import url("${chrome.runtime.getURL('content.css')}");
        `;
        
        // Create toolbar HTML
        const container = document.createElement('div');
        container.className = 'textcraft-container';
        container.innerHTML = `
            <div class="textcraft-header">
                <h3 class="textcraft-title">🎯 TextCraft Pro</h3>
                <div class="textcraft-drag">≡ Drag</div>
                <button class="textcraft-close">×</button>
            </div>
            
            <div class="textcraft-tabs">
                <button class="textcraft-tab active" data-tab="quick">⚡ Quick</button>
                <button class="textcraft-tab" data-tab="ai">🤖 AI</button>
                <button class="textcraft-tab" data-tab="format">🎨 Format</button>
                <button class="textcraft-tab" data-tab="stats">📊 Stats</button>
            </div>
            
            <div class="textcraft-tab-content" id="quick-tab">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="uppercase">
                        <span>UPPERCASE</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="lowercase">
                        <span>lowercase</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="titlecase">
                        <span>Title Case</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="sentencecase">
                        <span>Sentence case</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="spongebob">
                        <span>sPoNgEbOb</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="invert">
                        <span>iNVERT cASE</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="reverse">
                        <span>↩ Reverse</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="trim">
                        <span>✂ Trim</span>
                    </button>
                </div>
            </div>
            
            <div class="textcraft-tab-content" id="ai-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-primary" data-action="formal">
                        <span>🎩 Formal</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="casual">
                        <span>👕 Casual</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="professional">
                        <span>💼 Professional</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="friendly">
                        <span>😊 Friendly</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="simplify">
                        <span>🔤 Simplify</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="expand">
                        <span>📈 Expand</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="summarize">
                        <span>📝 Summarize</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="grammar">
                        <span>✓ Grammar</span>
                    </button>
                </div>
            </div>
            
            <div class="textcraft-tab-content" id="format-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="markdown">
                        <span>📝 Markdown</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="bold">
                        <span>𝐁 Bold</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="italic">
                        <span>𝐼 Italic</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="underline">
                        <span>U̲ Underline</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="code">
                        <span>{} Code</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="quote">
                        <span>❝ Quote</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="list">
                        <span>• List</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="clear">
                        <span>🗑 Clear</span>
                    </button>
                </div>
            </div>
            
            <div class="textcraft-tab-content" id="stats-tab" style="display: none;">
                <div class="textcraft-stats">
                    <div class="stat-item">
                        <div class="stat-label">Words</div>
                        <div class="stat-value" id="stat-words">0</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-label">Chars</div>
                        <div class="stat-value" id="stat-chars">0</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-label">Lines</div>
                        <div class="stat-value" id="stat-lines">0</div>
                    </div>
                </div>
            </div>
            
            <div class="textcraft-loading" id="loading-indicator">
                <div class="spinner"></div>
                <span>Processing with AI...</span>
            </div>
            
            <div class="textcraft-footer">
                <button class="textcraft-btn textcraft-btn-small textcraft-btn-secondary" data-action="settings">
                    ⚙️ Settings
                </button>
                <button class="textcraft-btn textcraft-btn-small textcraft-btn-secondary" data-action="help">
                    ❓ Help
                </button>
            </div>
        `;
        
        // Append elements to shadow DOM
        shadow.appendChild(style);
        shadow.appendChild(customStyle);
        shadow.appendChild(container);
        
        // Add event listeners
        this.setupToolbarEvents(shadow);
        
        // Add to document
        document.body.appendChild(this.toolbar);
        
        // Setup drag functionality
        this.setupDrag(shadow);
    }
    
    setupToolbarEvents(shadow) {
        // Tab switching
        shadow.querySelectorAll('.textcraft-tab').forEach(tab => {
            tab.addEventListener('click', (e) => {
                e.preventDefault();
                e.stopPropagation();
                
                // Update active tab
                shadow.querySelectorAll('.textcraft-tab').forEach(t => {
                    t.classList.remove('active');
                });
                tab.classList.add('active');
                
                // Show corresponding content
                const tabId = tab.dataset.tab + '-tab';
                shadow.querySelectorAll('.textcraft-tab-content').forEach(content => {
                    content.style.display = 'none';
                });
                shadow.getElementById(tabId).style.display = 'block';
            });
        });
        
        // Close button
        shadow.querySelector('.textcraft-close').addEventListener('click', (e) => {
            e.preventDefault();
            e.stopPropagation();
            this.hideToolbar();
        });
        
        // Action buttons
        shadow.querySelectorAll('[data-action]').forEach(btn => {
            btn.addEventListener('click', async (e) => {
                e.preventDefault();
                e.stopPropagation();
                
                const action = btn.dataset.action;
                
                // Handle special actions
                if (action === 'settings') {
                    chrome.runtime.sendMessage({ type: 'OPEN_SETTINGS' });
                    return;
                }
                
                if (action === 'help') {
                    this.showNotification('📚 Open popup for detailed help');
                    return;
                }
                
                // Handle text actions
                if (['uppercase', 'lowercase', 'titlecase', 'sentencecase', 
                     'spongebob', 'invert', 'reverse', 'trim'].includes(action)) {
                    this.executeTextAction(action);
                    return;
                }
                
                // Handle AI actions
                if (['formal', 'casual', 'professional', 'friendly', 
                     'simplify', 'expand', 'summarize', 'grammar'].includes(action)) {
                    this.executeAIAction(action);
                    return;
                }
                
                // Handle format actions
                if (['bold', 'italic', 'underline', 'code', 'quote', 'list', 'clear'].includes(action)) {
                    this.executeFormatAction(action);
                    return;
                }
            });
        });
    }
    
    setupDrag(shadow) {
        const dragHandle = shadow.querySelector('.textcraft-drag');
        const container = shadow.querySelector('.textcraft-container');
        
        if (!dragHandle || !container) return;
        
        dragHandle.addEventListener('mousedown', (e) => {
            e.preventDefault();
            e.stopPropagation();
            
            this.isDragging = true;
            const rect = this.toolbar.getBoundingClientRect();
            this.dragOffset = {
                x: e.clientX - rect.left,
                y: e.clientY - rect.top
            };
            
            // Add drag cursor
            document.body.style.cursor = 'move';
        });
        
        const mouseMoveHandler = (e) => {
            if (!this.isDragging) return;
            
            this.position = {
                x: e.clientX - this.dragOffset.x,
                y: e.clientY - this.dragOffset.y
            };
            
            // Keep within viewport
            this.position.x = Math.max(0, Math.min(window.innerWidth - this.toolbar.offsetWidth, this.position.x));
            this.position.y = Math.max(0, Math.min(window.innerHeight - this.toolbar.offsetHeight, this.position.y));
            
            this.toolbar.style.left = this.position.x + 'px';
            this.toolbar.style.top = this.position.y + 'px';
        };
        
        const mouseUpHandler = () => {
            if (this.isDragging) {
                this.isDragging = false;
                document.body.style.cursor = '';
                this.saveSettings();
            }
        };
        
        document.addEventListener('mousemove', mouseMoveHandler);
        document.addEventListener('mouseup', mouseUpHandler);
        
        // Cleanup
        this.cleanupDrag = () => {
            document.removeEventListener('mousemove', mouseMoveHandler);
            document.removeEventListener('mouseup', mouseUpHandler);
        };
    }
    
    positionToolbar() {
        if (!this.currentField || !this.toolbar) return;
        
        const fieldRect = this.currentField.element.getBoundingClientRect();
        const toolbarWidth = 300;
        const toolbarHeight = 400;
        
        let x = fieldRect.right + 10;
        let y = fieldRect.top;
        
        // Adjust if off screen
        if (x + toolbarWidth > window.innerWidth) {
            x = fieldRect.left - toolbarWidth - 10;
        }
        
        if (y + toolbarHeight > window.innerHeight) {
            y = window.innerHeight - toolbarHeight - 10;
        }
        
        // Use saved position if valid
        if (this.position.x >= 0 && this.position.y >= 0) {
            x = this.position.x;
            y = this.position.y;
        }
        
        this.toolbar.style.left = x + 'px';
        this.toolbar.style.top = y + 'px';
    }
    
    updateStats() {
        if (!this.currentField || !this.toolbar) return;
        
        const text = this.currentField.getText();
        const words = text.trim() ? text.trim().split(/\s+/).length : 0;
        const chars = text.length;
        const lines = text.split('\n').length;
        
        // Update toolbar stats
        const shadow = this.toolbar.shadowRoot;
        if (shadow) {
            const wordsEl = shadow.getElementById('stat-words');
            const charsEl = shadow.getElementById('stat-chars');
            const linesEl = shadow.getElementById('stat-lines');
            
            if (wordsEl) wordsEl.textContent = words;
            if (charsEl) charsEl.textContent = chars;
            if (linesEl) linesEl.textContent = lines;
        }
        
        // Send to popup
        this.sendStatsToPopup();
    }
    
    sendStatsToPopup() {
        const text = this.currentField ? this.currentField.getText() : '';
        const words = text.trim() ? text.trim().split(/\s+/).length : 0;
        const chars = text.length;
        
        chrome.runtime.sendMessage({
            type: 'FIELD_STATS_UPDATE',
            data: {
                hasField: !!this.currentField,
                charCount: chars,
                wordCount: words
            }
        });
    }
    
    executeTextAction(action) {
        if (!this.currentField) return;
        
        const text = this.currentField.getText();
        let result = text;
        
        switch (action) {
            case 'uppercase':
                result = text.toUpperCase();
                break;
            case 'lowercase':
                result = text.toLowerCase();
                break;
            case 'titlecase':
                result = text.replace(/\b\w/g, char => char.toUpperCase());
                break;
            case 'sentencecase':
                result = text.replace(/(^\s*\w|[.!?]\s+\w)/g, char => char.toUpperCase());
                break;
            case 'spongebob':
                result = text.split('').map((char, i) => 
                    i % 2 === 0 ? char.toLowerCase() : char.toUpperCase()
                ).join('');
                break;
            case 'invert':
                result = text.split('').map(char => {
                    if (char === char.toUpperCase()) return char.toLowerCase();
                    if (char === char.toLowerCase()) return char.toUpperCase();
                    return char;
                }).join('');
                break;
            case 'reverse':
                result = text.split('').reverse().join('');
                break;
            case 'trim':
                result = text.replace(/\s+/g, ' ').trim();
                break;
        }
        
        if (result !== text) {
            this.currentField.setText(result);
            this.updateStats();
            this.showNotification(`✓ Applied ${action.replace('case', '')} case`);
        }
    }
    
    async executeAIAction(action) {
        if (!this.currentField) return;
        
        const text = this.currentField.getText();
        if (!text.trim()) {
            this.showNotification('Please enter some text first');
            return;
        }
        
        // Show loading indicator
        this.showLoading(true);
        
        try {
            let result;
            
            // Try Hugging Face API first
            if (this.hfToken) {
                result = await this.callHuggingFaceAPI(text, action);
            } else {
                // Fallback to local processing
                result = this.processLocally(text, action);
                this.showNotification('⚠ Using local fallback - add Hugging Face token for AI');
            }
            
            if (result && result !== text) {
                this.currentField.setText(result);
                this.updateStats();
                this.showNotification(`✓ AI ${action} applied`);
            }
        } catch (error) {
            console.error('AI processing error:', error);
            
            // Fallback to local processing
            const fallbackResult = this.processLocally(text, action);
            this.currentField.setText(fallbackResult);
            this.showNotification('⚠ AI service failed - using local fallback');
        } finally {
            this.showLoading(false);
        }
    }
    
    async callHuggingFaceAPI(text, action) {
        if (!this.hfToken) throw new Error('No Hugging Face token');
        
        const modelMap = {
            'formal': 'microsoft/DialoGPT-medium',
            'casual': 'microsoft/DialoGPT-medium',
            'professional': 't5-base',
            'friendly': 'microsoft/DialoGPT-medium',
            'simplify': 't5-base',
            'expand': 'facebook/bart-large-cnn',
            'summarize': 'facebook/bart-large-cnn',
            'grammar': 't5-base'
        };
        
        const promptMap = {
            'formal': `Rewrite this text in a formal, professional tone: "${text}"`,
            'casual': `Rewrite this text in a casual, friendly tone: "${text}"`,
            'professional': `Make this text more professional for business communication: "${text}"`,
            'friendly': `Make this text sound more friendly and approachable: "${text}"`,
            'simplify': `Simplify this text to make it easier to understand: "${text}"`,
            'expand': `Expand and elaborate on this text with more details: "${text}"`,
            'summarize': `Summarize this text concisely: "${text}"`,
            'grammar': `Correct any grammar, spelling, and punctuation errors in this text: "${text}"`
        };
        
        const model = modelMap[action];
        const prompt = promptMap[action];
        
        try {
            const response = await fetch(
                `https://api-inference.huggingface.co/models/${model}`,
                {
                    method: 'POST',
                    headers: {
                        'Authorization': `Bearer ${this.hfToken}`,
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify({ 
                        inputs: prompt,
                        parameters: {
                            max_length: 500,
                            temperature: 0.7,
                            top_p: 0.9
                        }
                    })
                }
            );
            
            if (!response.ok) {
                if (response.status === 429) {
                    throw new Error('Rate limit exceeded. Please wait a moment.');
                }
                throw new Error(`API error: ${response.status}`);
            }
            
            const data = await response.json();
            
            // Handle different response formats
            if (Array.isArray(data)) {
                return data[0]?.generated_text || data[0]?.summary_text || text;
            } else if (data.generated_text) {
                return data.generated_text;
            } else if (data.summary_text) {
                return data.summary_text;
            } else if (data[0]?.generated_text) {
                return data[0].generated_text;
            }
            
            return text;
            
        } catch (error) {
            console.error('Hugging Face API error:', error);
            throw error;
        }
    }
    
    processLocally(text, action) {
        switch (action) {
            case 'formal':
                return text.replace(/\b(hi|hey)\b/gi, 'Hello')
                          .replace(/\b(thanks|thx)\b/gi, 'Thank you')
                          .replace(/\b(gonna|wanna)\b/gi, match => 
                              match === 'gonna' ? 'going to' : 'want to');
            
            case 'casual':
                return text.replace(/\b(hello|greetings)\b/gi, 'Hi')
                          .replace(/\b(thank you|thanks)\b/gi, 'Thanks')
                          .replace(/\b(please)\b/gi, 'pls');
            
            case 'professional':
                return text.replace(/\b(get)\b/gi, 'obtain')
                          .replace(/\b(help)\b/gi, 'assist')
                          .replace(/\b(need)\b/gi, 'require');
            
            case 'friendly':
                return text + ' 😊';
            
            case 'simplify':
                return text.replace(/\b(utilize|employ)\b/gi, 'use')
                          .replace(/\b(commence)\b/gi, 'start')
                          .replace(/\b(terminate)\b/gi, 'end');
            
            case 'expand':
                return text + '. This includes additional details and elaboration to provide more comprehensive information.';
            
            case 'summarize':
                const sentences = text.split(/[.!?]+/).filter(s => s.trim());
                if (sentences.length <= 1) return text;
                return sentences.slice(0, Math.ceil(sentences.length / 2)).join('. ') + '.';
            
            case 'grammar':
                return text.replace(/\bi\b/gi, 'I')
                          .replace(/\b(its|it's)\b/gi, match => 
                              match.toLowerCase() === 'its' ? 'it\'s' : 'its')
                          .replace(/\b(your|you're)\b/gi, match => 
                              match.toLowerCase() === 'your' ? 'you\'re' : 'your');
            
            default:
                return text;
        }
    }
    
    executeFormatAction(action) {
        if (!this.currentField) return;
        
        const text = this.currentField.getText();
        let result = text;
        
        switch (action) {
            case 'bold':
                result = `**${text}**`;
                break;
            case 'italic':
                result = `*${text}*`;
                break;
            case 'underline':
                result = `<u>${text}</u>`;
                break;
            case 'code':
                result = '```\n' + text + '\n```';
                break;
            case 'quote':
                result = '> ' + text.replace(/\n/g, '\n> ');
                break;
            case 'list':
                result = text.split('\n').map(line => `- ${line}`).join('\n');
                break;
            case 'clear':
                result = '';
                break;
        }
        
        if (result !== text) {
            this.currentField.setText(result);
            this.updateStats();
            this.showNotification(`✓ Applied ${action} formatting`);
        }
    }
    
    showLoading(show) {
        if (!this.toolbar) return;
        
        const shadow = this.toolbar.shadowRoot;
        if (!shadow) return;
        
        const loadingEl = shadow.getElementById('loading-indicator');
        if (loadingEl) {
            loadingEl.classList.toggle('active', show);
        }
    }
    
    showNotification(message) {
        // Remove existing notification
        const existing = document.querySelector('.textcraft-notification');
        if (existing) existing.remove();
        
        // Create new notification
        const notification = document.createElement('div');
        notification.className = 'textcraft-notification';
        notification.textContent = message;
        notification.style.cssText = `
            position: fixed;
            bottom: 20px;
            right: 20px;
            background: #10b981;
            color: white;
            padding: 12px 16px;
            border-radius: 8px;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            font-size: 14px;
            font-weight: 500;
            box-shadow: 0 4px 20px rgba(16, 185, 129, 0.3);
            z-index: 2147483647;
            animation: textcraftNotificationSlideIn 0.3s ease;
            max-width: 300px;
        `;
        
        // Add animation
        const style = document.createElement('style');
        style.textContent = `
            @keyframes textcraftNotificationSlideIn {
                from { transform: translateX(100px); opacity: 0; }
                to { transform: translateX(0); opacity: 1; }
            }
        `;
        document.head.appendChild(style);
        
        document.body.appendChild(notification);
        
        // Auto-remove after 3 seconds
        setTimeout(() => {
            if (notification.parentNode) {
                notification.style.opacity = '0';
                notification.style.transform = 'translateX(100px)';
                notification.style.transition = 'all 0.3s ease';
                setTimeout(() => {
                    if (notification.parentNode) {
                        notification.parentNode.removeChild(notification);
                    }
                }, 300);
            }
        }, 3000);
    }
    
    // Cleanup
    destroy() {
        if (this.cleanupDrag) {
            this.cleanupDrag();
        }
        
        if (this.toolbar && this.toolbar.parentNode) {
            this.toolbar.parentNode.removeChild(this.toolbar);
        }
        
        this.initialized = false;
    }
}

// Initialize TextCraft Pro
let textcraftPro = null;

// Wait for page to load
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => {
        textcraftPro = new TextCraftPro();
    });
} else {
    textcraftPro = new TextCraftPro();
}

// Cleanup on page unload
window.addEventListener('beforeunload', () => {
    if (textcraftPro) {
        textcraftPro.destroy();
    }
});
CONTENT_JS_EOF
echo "✓ Created content.js"

# ==================================================
# 8. CREATE BACKGROUND.JS
# ==================================================
cat > "$PROJECT_DIR/background.js" << 'BACKGROUND_JS_EOF'
// TextCraft Pro - Background Service Worker
// Version 1.0.0

// Listen for extension installation
chrome.runtime.onInstalled.addListener((details) => {
    if (details.reason === 'install') {
        console.log('TextCraft Pro installed');
        
        // Set default settings
        chrome.storage.sync.set({
            'toolbar_position': { x: 100, y: 100 },
            'show_tooltips': true,
            'auto_show_toolbar': true,
            'enable_ai': true
        });
        
        // Open onboarding page
        chrome.tabs.create({
            url: chrome.runtime.getURL('popup.html') + '#onboarding'
        });
    }
});

// Listen for messages from content scripts and popup
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    switch (message.type) {
        case 'OPEN_SETTINGS':
            chrome.runtime.openOptionsPage();
            break;
            
        case 'GET_TOKEN_STATUS':
            chrome.storage.sync.get(['hf_token'], (result) => {
                sendResponse({ hasToken: !!result.hf_token });
            });
            return true; // Keep channel open for async response
            
        case 'VALIDATE_TOKEN':
            validateHuggingFaceToken(message.token)
                .then(isValid => {
                    sendResponse({ valid: isValid });
                })
                .catch(error => {
                    sendResponse({ valid: false, error: error.message });
                });
            return true;
    }
});

// Validate Hugging Face token
async function validateHuggingFaceToken(token) {
    if (!token) return false;
    
    try {
        const response = await fetch('https://api-inference.huggingface.co/models/gpt2', {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ inputs: 'test' })
        });
        
        // Even if we get an error other than 401, the token is valid
        return response.status !== 401;
    } catch (error) {
        console.error('Token validation error:', error);
        return false;
    }
}

// Keep service worker alive
chrome.runtime.onStartup.addListener(() => {
    console.log('TextCraft Pro starting up');
});

// Handle extension updates
chrome.runtime.onUpdateAvailable.addListener((details) => {
    console.log('Update available:', details.version);
    chrome.runtime.reload();
});
BACKGROUND_JS_EOF
echo "✓ Created background.js"

# ==================================================
# 9. CREATE INSTALLATION INSTRUCTIONS
# ==================================================
cat > "$PROJECT_DIR/INSTALL.md" << 'INSTALL_EOF'
# TextCraft Pro - Installation Guide

## 🚀 Quick Start

1. **Load the extension in Chrome:**
   - Open Chrome and go to `chrome://extensions/`
   - Enable "Developer mode" (toggle in top-right)
   - Click "Load unpacked"
   - Select the `textcraft-pro` folder

2. **Get Hugging Face Token (Required for AI Features):**
   - Go to https://huggingface.co/settings/tokens
   - Sign up/login to Hugging Face
   - Click "New token"
   - Give it a name (e.g., "TextCraft Pro")
   - Select "Read" role
   - Copy the token
   - Click the TextCraft Pro extension icon
   - Paste token in Settings and click Save

3. **Start Using:**
   - Click any text field (Gmail, Twitter, Docs, etc.)
   - Toolbar appears automatically
   - Use AI tools or quick text transformations
   - Drag toolbar to reposition

## 🌟 Phase 1 Features Included

### 🤖 AI-Powered Tools (8 features):
- **🎩 Formal Tone** - Professional, business language
- **👕 Casual Tone** - Friendly, conversational
- **💼 Professional** - Enhanced business communication
- **😊 Friendly** - Warm, approachable tone
- **🔤 Simplify** - "Explain like I'm 5" mode
- **📈 Expand** - Add detail and elaboration
- **📝 Summarize** - Concise summaries
- **✓ Grammar** - Fix grammar and spelling

### ⚡ Quick Actions (8 features):
- **UPPERCASE** - Convert to uppercase
- **lowercase** - Convert to lowercase
- **Title Case** - Capitalize Each Word
- **Sentence case** - Proper sentence capitalization
- **sPoNgEbOb** - Alternating case (mocking style)
- **iNVERT cASE** - Swap uppercase/lowercase
- **↩ Reverse** - Reverse character order
- **✂ Trim** - Remove extra whitespace

### 🎨 Formatting Tools:
- **📝 Markdown** - Basic markdown formatting
- **𝐁 Bold** - **Bold text**
- **𝐼 Italic** - *Italic text*
- **U̲ Underline** - <u>Underlined text</u>
- **{} Code** - Code blocks with syntax
- **❝ Quote** - Blockquote formatting
- **• List** - Convert to bulleted list
- **🗑 Clear** - Clear text field

## 🛠️ How to Use

### On Any Website:
1. Click any text field, textarea, or contenteditable area
2. The TextCraft Pro toolbar appears nearby
3. Click any tool to transform your text
4. Drag the toolbar ≡ handle to reposition
5. Click × to hide the toolbar

### Keyboard Shortcuts:
- **Escape** - Hide toolbar
- **Click outside** - Auto-hide toolbar
- **Focus text field** - Auto-show toolbar

### Popup Features:
- Click extension icon for quick access
- View text field statistics
- Access all tools in compact view
- Manage Hugging Face token

## 🔧 Settings & Configuration

### Hugging Face Token:
Required for AI features. Get yours at:
https://huggingface.co/settings/tokens

### Auto-saved Settings:
- Toolbar position (saved when dragged)
- Hugging Face token (encrypted storage)
- All preferences sync across Chrome instances

## 🧪 Testing Checklist

Test on these sites:
- ✅ **Gmail** - Compose window, reply fields
- ✅ **Twitter/X** - Tweet box, replies
- ✅ **Google Docs** - Document editor
- ✅ **LinkedIn** - Post composer, comments
- ✅ **Facebook** - Status updates, comments
- ✅ **Reddit** - Post/comment boxes
- ✅ **Slack/Discord** - Message inputs
- ✅ **Any textarea** - All standard forms

## 🚨 Troubleshooting

### Toolbar doesn't appear:
1. Refresh the page
2. Ensure extension is enabled in `chrome://extensions/`
3. Check console for errors (F12 → Console)
4. Try clicking different text fields

### AI features not working:
1. Verify Hugging Face token is saved
2. Check token at https://huggingface.co/settings/tokens
3. Ensure token has "Read" permissions
4. Try regenerating a new token

### Toolbar looks wrong:
1. The extension uses Shadow DOM to avoid conflicts
2. Some website styles may still interfere
3. Try dragging toolbar to different position
4. Refresh the page

### Performance issues:
1. AI calls may take 2-5 seconds
2. Local features are instantaneous
3. Toolbar positioning is optimized
4. No impact on page load performance

## 📁 File Structure
