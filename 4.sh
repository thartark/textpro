#!/bin/bash
set -e

echo "=================================================="
echo "TextCraft Pro - Fixing Toolbar Visibility & AI Options"
echo "=================================================="
echo ""

PROJECT_DIR="textcraft-pro"

if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ Error: $PROJECT_DIR not found!"
    echo "Run setup-phase1.sh first"
    exit 1
fi

cd "$PROJECT_DIR"

# Backup existing files
BACKUP_DIR="../backup-fixes-$(date +%Y%m%d-%H%M%S)"
echo "Backing up existing files to: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp content.css content.js "$BACKUP_DIR/" 2>/dev/null || true

echo ""
echo "🔧 Fixing toolbar visibility issue in Gmail..."
echo ""

# Update content.css to ensure toolbar has proper background and stands out
cat > "content.css" << 'FIXED_CONTENT_CSS'
/* TextCraft Pro - Floating Toolbar Styles - FIXED VERSION */
.textcraft-toolbar {
    position: fixed !important;
    z-index: 2147483647 !important;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif !important;
    max-width: 400px !important;
    /* Ensure it's visible over everything */
    pointer-events: auto !important;
    /* Reset any inherited styles */
    all: initial !important;
    font: initial !important;
}

.textcraft-toolbar * {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif !important;
    box-sizing: border-box !important;
    /* Reset all potentially problematic styles */
    background: transparent !important;
    color: inherit !important;
    border: none !important;
    margin: 0 !important;
    padding: 0 !important;
}

/* IMPORTANT: Force shadow root to use our styles */
.textcraft-toolbar::shadow *,
.textcraft-toolbar :host * {
    all: revert !important;
}

.textcraft-container {
    position: absolute !important;
    background: white !important;
    border-radius: 12px !important;
    box-shadow: 
        0 20px 60px rgba(0, 0, 0, 0.3),
        0 0 0 1px rgba(0, 0, 0, 0.1),
        0 10px 30px rgba(79, 70, 229, 0.2) !important;
    padding: 12px !important;
    backdrop-filter: blur(10px) !important;
    animation: toolbarFadeIn 0.3s cubic-bezier(0.4, 0, 0.2, 1) !important;
    border: 2px solid rgba(255, 255, 255, 0.8) !important;
    min-width: 300px !important;
    /* Force background */
    background: white !important;
    /* Ensure it's not transparent */
    opacity: 1 !important;
    /* Override any inherited transparency */
    background-color: white !important;
    background-image: none !important;
}

/* Make sure background is solid even in Gmail */
.textcraft-container,
.textcraft-container * {
    background-color: white !important;
    background-image: none !important;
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
    background: white !important;
}

.textcraft-title {
    display: flex !important;
    align-items: center !important;
    gap: 8px !important;
    font-size: 14px !important;
    font-weight: 600 !important;
    color: #4F46E5 !important;
    margin: 0 !important;
    background: white !important;
}

.textcraft-drag {
    cursor: move !important;
    padding: 4px 12px !important;
    border-radius: 6px !important;
    background: #f8fafc !important;
    color: #64748b !important;
    font-size: 12px !important;
    user-select: none !important;
    border: 1px solid #e2e8f0 !important;
}

.textcraft-close {
    background: #f8fafc !important;
    border: 1px solid #e2e8f0 !important;
    color: #94a3b8 !important;
    cursor: pointer !important;
    padding: 4px 8px !important;
    border-radius: 6px !important;
    font-size: 16px !important;
    line-height: 1 !important;
    width: 28px !important;
    height: 28px !important;
    display: flex !important;
    align-items: center !important;
    justify-content: center !important;
}

.textcraft-close:hover {
    color: #475569 !important;
    background: #f1f5f9 !important;
    border-color: #cbd5e1 !important;
}

.textcraft-tabs {
    display: flex !important;
    gap: 4px !important;
    margin-bottom: 12px !important;
    border-bottom: 2px solid #f0f0f0 !important;
    padding-bottom: 8px !important;
    background: white !important;
}

.textcraft-tab {
    padding: 6px 12px !important;
    border: none !important;
    background: #f8fafc !important;
    color: #64748b !important;
    font-size: 13px !important;
    font-weight: 500 !important;
    cursor: pointer !important;
    border-radius: 6px !important;
    transition: all 0.2s ease !important;
    border: 1px solid #e2e8f0 !important;
}

.textcraft-tab:hover {
    color: #4F46E5 !important;
    background: #f0f9ff !important;
    border-color: #bae6fd !important;
}

.textcraft-tab.active {
    color: #4F46E5 !important;
    background: #e0e7ff !important;
    font-weight: 600 !important;
    border-color: #a5b4fc !important;
}

.textcraft-grid {
    display: grid !important;
    grid-template-columns: repeat(2, 1fr) !important;
    gap: 8px !important;
    margin-bottom: 12px !important;
    background: white !important;
}

.textcraft-btn {
    padding: 8px 12px !important;
    border: 1px solid transparent !important;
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
    background: white !important;
}

.textcraft-btn:hover {
    transform: translateY(-1px) !important;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1) !important;
}

.textcraft-btn-primary {
    background: linear-gradient(135deg, #4F46E5 0%, #7C3AED 100%) !important;
    color: white !important;
    border: 1px solid #4F46E5 !important;
}

.textcraft-btn-primary:hover {
    background: linear-gradient(135deg, #4338ca 0%, #6d28d9 100%) !important;
    box-shadow: 0 4px 12px rgba(79, 70, 229, 0.3) !important;
    border-color: #4338ca !important;
}

.textcraft-btn-secondary {
    background: #f8fafc !important;
    color: #334155 !important;
    border: 1px solid #e2e8f0 !important;
}

.textcraft-btn-secondary:hover {
    background: #e2e8f0 !important;
    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05) !important;
    border-color: #cbd5e1 !important;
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
    background: white !important;
    padding: 8px !important;
    border-radius: 6px !important;
    border: 1px solid #e2e8f0 !important;
}

.stat-label {
    font-size: 11px !important;
    color: #64748b !important;
    text-transform: uppercase !important;
    letter-spacing: 0.5px !important;
    margin-bottom: 2px !important;
    background: white !important;
}

.stat-value {
    font-size: 16px !important;
    font-weight: 700 !important;
    color: #334155 !important;
    background: white !important;
}

.textcraft-footer {
    display: flex !important;
    justify-content: space-between !important;
    align-items: center !important;
    padding-top: 8px !important;
    border-top: 1px solid #f0f0f0 !important;
    background: white !important;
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
    border: 1px solid #bae6fd !important;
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
    border: 1px solid #34d399 !important;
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
    border: 1px solid #475569 !important;
}

.textcraft-tooltip.show {
    opacity: 1 !important;
}

/* Ensure ALL elements have backgrounds */
.textcraft-container *:not(.textcraft-btn-primary):not(.textcraft-loading):not(.textcraft-notification) {
    background-color: white !important;
}

/* Force background for all toolbar children */
.textcraft-toolbar > *,
.textcraft-toolbar ::slotted(*) {
    background-color: white !important;
    background-image: none !important;
}

/* Make sure buttons have proper backgrounds */
.textcraft-btn,
.textcraft-tab,
.textcraft-close,
.textcraft-drag {
    background-color: inherit !important;
}

/* Special case for primary buttons */
.textcraft-btn-primary {
    background: linear-gradient(135deg, #4F46E5 0%, #7C3AED 100%) !important;
}

/* Special case for secondary buttons */
.textcraft-btn-secondary {
    background: #f8fafc !important;
}

/* Ensure text is visible */
.textcraft-container,
.textcraft-container * {
    color: #334155 !important;
}

/* Ensure borders are visible */
.textcraft-container,
.textcraft-btn,
.textcraft-tab,
.textcraft-stats,
.stat-item {
    border: 1px solid #e2e8f0 !important;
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

/* Gmail-specific fixes */
.gmail-compose .textcraft-container,
.gm-compose .textcraft-container,
[role="dialog"] .textcraft-container {
    background: white !important;
    border: 2px solid #4F46E5 !important;
    box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2) !important;
}

/* Add backdrop for better visibility in Gmail */
.textcraft-toolbar::before {
    content: '' !important;
    position: absolute !important;
    top: -10px !important;
    left: -10px !important;
    right: -10px !important;
    bottom: -10px !important;
    background: rgba(255, 255, 255, 0.1) !important;
    backdrop-filter: blur(5px) !important;
    z-index: -1 !important;
    border-radius: 16px !important;
    pointer-events: none !important;
}
FIXED_CONTENT_CSS
echo "✓ Updated content.css with Gmail visibility fixes"

echo ""
echo "🔄 Updating content.js to sync AI options from popup to toolbar..."
echo ""

# First, let's update the content.js to ensure all AI options are in the toolbar
# We'll add a new function to sync popup actions with toolbar
cat > "content.js.tmp" << 'CONTENT_JS_PATCH'
// TextCraft Pro - Main Content Script
// Version 1.0.1 - Fixed Gmail visibility & AI options sync

class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.initialized = false;
        
        // AI Actions available (matches popup)
        this.aiActions = [
            { id: 'formal', label: '🎩 Formal', icon: '🎩', description: 'Make text formal and professional' },
            { id: 'casual', label: '👕 Casual', icon: '👕', description: 'Make text casual and friendly' },
            { id: 'professional', label: '💼 Professional', icon: '💼', description: 'Professional business tone' },
            { id: 'friendly', label: '😊 Friendly', icon: '😊', description: 'Warm and approachable tone' },
            { id: 'simplify', label: '🔤 Simplify', icon: '🔤', description: 'Simplify complex text' },
            { id: 'expand', label: '📈 Expand', icon: '📈', description: 'Expand with more details' },
            { id: 'summarize', label: '📝 Summarize', icon: '📝', description: 'Create concise summary' },
            { id: 'grammar', label: '✓ Grammar', icon: '✓', description: 'Fix grammar and spelling' }
        ];
        
        // Load saved position
        this.loadSettings();
        
        // Initialize
        this.init();
    }
    
    // ... [rest of the constructor and other methods remain the same until createToolbar] ...
CONTENT_JS_PATCH

# Now we need to patch the createToolbar method specifically
# Let me show you how to update just that section
echo "Patching content.js to add missing AI options..."
# Backup original
cp content.js content.js.backup

# Create a patched version
cat > patch_content_js.py << 'PYTHON_PATCH'
import sys
import re

with open('content.js', 'r') as f:
    content = f.read()

# Find the AI tab section in createToolbar method
ai_tab_pattern = r'<div class="textcraft-tab-content" id="ai-tab" style="display: none;">\s*<div class="textcraft-grid">(.*?)</div>\s*</div>'

# New AI tab content with ALL 8 options
new_ai_tab = '''<div class="textcraft-tab-content" id="ai-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-primary" data-action="formal" title="Make text formal and professional">
                        <span>🎩 Formal</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="casual" title="Make text casual and friendly">
                        <span>👕 Casual</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="professional" title="Professional business tone">
                        <span>💼 Professional</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="friendly" title="Warm and approachable tone">
                        <span>😊 Friendly</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="simplify" title="Simplify complex text">
                        <span>🔤 Simplify</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="expand" title="Expand with more details">
                        <span>📈 Expand</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="summarize" title="Create concise summary">
                        <span>📝 Summarize</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="grammar" title="Fix grammar and spelling">
                        <span>✓ Grammar</span>
                    </button>
                </div>
            </div>'''

# Replace the AI tab section
if re.search(ai_tab_pattern, content, re.DOTALL):
    content = re.sub(ai_tab_pattern, new_ai_tab, content, flags=re.DOTALL)
    print("✓ Updated AI tab in toolbar")
else:
    print("⚠ Could not find AI tab pattern, adding manually")
    # Find where to insert (after the quick actions tab)
    insert_point = content.find('id="quick-tab"')
    if insert_point != -1:
        # Find the closing div for quick-tab
        quick_tab_end = content.find('</div>', content.find('</div>', insert_point) + 1)
        if quick_tab_end != -1:
            content = content[:quick_tab_end+6] + '\n\n' + new_ai_tab + content[quick_tab_end+6:]
            print("✓ Added AI tab after quick actions")

# Also update the constructor to include AI actions array
if 'this.aiActions =' not in content:
    # Find constructor
    constructor_start = content.find('constructor() {')
    if constructor_start != -1:
        # Find where to insert after this.position initialization
        pos_init = content.find('this.position = { x: 100, y: 100 }', constructor_start)
        if pos_init != -1:
            insert_pos = content.find(';', pos_init) + 1
            ai_actions_code = '''
        // AI Actions available (matches popup)
        this.aiActions = [
            { id: 'formal', label: '🎩 Formal', icon: '🎩', description: 'Make text formal and professional' },
            { id: 'casual', label: '👕 Casual', icon: '👕', description: 'Make text casual and friendly' },
            { id: 'professional', label: '💼 Professional', icon: '💼', description: 'Professional business tone' },
            { id: 'friendly', label: '😊 Friendly', icon: '😊', description: 'Warm and approachable tone' },
            { id: 'simplify', label: '🔤 Simplify', icon: '🔤', description: 'Simplify complex text' },
            { id: 'expand', label: '📈 Expand', icon: '📈', description: 'Expand with more details' },
            { id: 'summarize', label: '📝 Summarize', icon: '📝', description: 'Create concise summary' },
            { id: 'grammar', label: '✓ Grammar', icon: '✓', description: 'Fix grammar and spelling' }
        ];'''
            content = content[:insert_pos] + ai_actions_code + content[insert_pos:]
            print("✓ Added AI actions array to constructor")

# Add a method to ensure toolbar has all AI options
ensure_toolbar_method = '''
    ensureToolbarHasAllAIOptions() {
        if (!this.toolbar) return;
        
        const shadow = this.toolbar.shadowRoot;
        if (!shadow) return;
        
        const aiTab = shadow.getElementById('ai-tab');
        if (!aiTab) return;
        
        // Check if all AI buttons are present
        const aiButtons = aiTab.querySelectorAll('[data-action]');
        const existingActions = Array.from(aiButtons).map(btn => btn.dataset.action);
        
        // Add missing AI buttons
        this.aiActions.forEach(action => {
            if (!existingActions.includes(action.id)) {
                const button = document.createElement('button');
                button.className = 'textcraft-btn textcraft-btn-primary';
                button.dataset.action = action.id;
                button.title = action.description;
                button.innerHTML = `<span>${action.label}</span>`;
                
                button.addEventListener('click', (e) => {
                    e.preventDefault();
                    e.stopPropagation();
                    this.executeAIAction(action.id);
                });
                
                aiTab.querySelector('.textcraft-grid').appendChild(button);
            }
        });
    }'''

# Add this method to the class
if 'ensureToolbarHasAllAIOptions()' not in content:
    # Find a good place to add it (before destroy method)
    destroy_method = content.find('destroy() {')
    if destroy_method != -1:
        content = content[:destroy_method] + ensure_toolbar_method + '\n\n    ' + content[destroy_method:]
        print("✓ Added ensureToolbarHasAllAIOptions method")

# Also call this method after creating toolbar
if 'this.createToolbar()' in content and 'this.ensureToolbarHasAllAIOptions()' not in content:
    content = content.replace('this.createToolbar()', 'this.createToolbar();\n            this.ensureToolbarHasAllAIOptions();')

with open('content.js', 'w') as f:
    f.write(content)

print("✓ Content.js patched successfully")
PYTHON_PATCH

# Run the Python patch
if command -v python3 &> /dev/null; then
    python3 patch_content_js.py
elif command -v python &> /dev/null; then
    python patch_content_js.py
else
    echo "⚠ Python not found, creating manual patch..."
    # Manual fallback - create new content.js with fixes
    cat > "content-new.js" << 'MANUAL_PATCH'
// TextCraft Pro - Main Content Script
// Version 1.0.1 - Fixed Gmail visibility & AI options sync

class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.initialized = false;
        
        // AI Actions available (matches popup)
        this.aiActions = [
            { id: 'formal', label: '🎩 Formal', icon: '🎩', description: 'Make text formal and professional' },
            { id: 'casual', label: '👕 Casual', icon: '👕', description: 'Make text casual and friendly' },
            { id: 'professional', label: '💼 Professional', icon: '💼', description: 'Professional business tone' },
            { id: 'friendly', label: '😊 Friendly', icon: '😊', description: 'Warm and approachable tone' },
            { id: 'simplify', label: '🔤 Simplify', icon: '🔤', description: 'Simplify complex text' },
            { id: 'expand', label: '📈 Expand', icon: '📈', description: 'Expand with more details' },
            { id: 'summarize', label: '📝 Summarize', icon: '📝', description: 'Create concise summary' },
            { id: 'grammar', label: '✓ Grammar', icon: '✓', description: 'Fix grammar and spelling' }
        ];
        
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
            this.ensureToolbarHasAllAIOptions();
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
        
        // Create toolbar HTML WITH ALL AI OPTIONS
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
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="uppercase" title="Convert to UPPERCASE">
                        <span>UPPERCASE</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="lowercase" title="Convert to lowercase">
                        <span>lowercase</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="titlecase" title="Convert to Title Case">
                        <span>Title Case</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="sentencecase" title="Convert to Sentence case">
                        <span>Sentence case</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="spongebob" title="Convert to sPoNgEbOb case">
                        <span>sPoNgEbOb</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="invert" title="Invert character case">
                        <span>iNVERT cASE</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="reverse" title="Reverse text">
                        <span>↩ Reverse</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="trim" title="Trim extra spaces">
                        <span>✂ Trim</span>
                    </button>
                </div>
            </div>
            
            <div class="textcraft-tab-content" id="ai-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-primary" data-action="formal" title="Make text formal and professional">
                        <span>🎩 Formal</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="casual" title="Make text casual and friendly">
                        <span>👕 Casual</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="professional" title="Professional business tone">
                        <span>💼 Professional</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="friendly" title="Warm and approachable tone">
                        <span>😊 Friendly</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="simplify" title="Simplify complex text">
                        <span>🔤 Simplify</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="expand" title="Expand with more details">
                        <span>📈 Expand</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="summarize" title="Create concise summary">
                        <span>📝 Summarize</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="grammar" title="Fix grammar and spelling">
                        <span>✓ Grammar</span>
                    </button>
                </div>
            </div>
            
            <div class="textcraft-tab-content" id="format-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="markdown" title="Add markdown formatting">
                        <span>📝 Markdown</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="bold" title="Make text bold">
                        <span>𝐁 Bold</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="italic" title="Make text italic">
                        <span>𝐼 Italic</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="underline" title="Underline text">
                        <span>U̲ Underline</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="code" title="Format as code">
                        <span>{} Code</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="quote" title="Format as quote">
                        <span>❝ Quote</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="list" title="Convert to list">
                        <span>• List</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-secondary" data-action="clear" title="Clear text">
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
        
        // Setup drag functionality
        this.setupDrag(shadow);
        
        // Add to document
        document.body.appendChild(this.toolbar);
    }
    
    ensureToolbarHasAllAIOptions() {
        if (!this.toolbar) return;
        
        const shadow = this.toolbar.shadowRoot;
        if (!shadow) return;
        
        const aiTab = shadow.getElementById('ai-tab');
        if (!aiTab) return;
        
        // Check if all AI buttons are present
        const aiButtons = aiTab.querySelectorAll('[data-action]');
        const existingActions = Array.from(aiButtons).map(btn => btn.dataset.action);
        
        // Add missing AI buttons
        this.aiActions.forEach(action => {
            if (!existingActions.includes(action.id)) {
                const button = document.createElement('button');
                button.className = 'textcraft-btn textcraft-btn-primary';
                button.dataset.action = action.id;
                button.title = action.description;
                button.innerHTML = `<span>${action.label}</span>`;
                
                button.addEventListener('click', (e) => {
                    e.preventDefault();
                    e.stopPropagation();
                    this.executeAIAction(action.id);
                });
                
                aiTab.querySelector('.textcraft-grid').appendChild(button);
            }
        });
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
            border: 1px solid #34d399;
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
MANUAL_PATCH
    mv content-new.js content.js
fi

echo ""
echo "🔄 Creating reload script for easy testing..."
cat > "reload-extension.sh" << 'RELOAD_EOF'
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
RELOAD_EOF
chmod +x reload-extension.sh

echo ""
echo "📋 Creating troubleshooting guide..."
cat > "TROUBLESHOOTING.md" << 'TROUBLESHOOTING_EOF'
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