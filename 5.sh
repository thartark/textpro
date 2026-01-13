#!/bin/bash
set -e

echo "=================================================="
echo "TextCraft Pro - Fixing Button Functionality"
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
BACKUP_DIR="../backup-button-fix-$(date +%Y%m%d-%H%M%S)"
echo "Backing up existing files to: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp content.js content.css manifest.json "$BACKUP_DIR/" 2>/dev/null || true

echo ""
echo "🔧 Creating fixed content.js with event delegation..."
echo ""

# Create the complete fixed content.js file
cat > "content.js" << 'CONTENT_JS_FIXED'
// TextCraft Pro - Main Content Script
// Version 1.0.2 - Fixed button functionality with event delegation

class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.initialized = false;
        this.debugMode = true; // Enable debug logging
        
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
        
        console.log('[TextCraft Pro] Initialized');
    }
    
    async loadSettings() {
        try {
            const result = await chrome.storage.sync.get(['toolbar_position', 'hf_token']);
            if (result.toolbar_position) {
                this.position = result.toolbar_position;
            }
            this.hfToken = result.hf_token;
        } catch (error) {
            console.error('[TextCraft Pro] Error loading settings:', error);
        }
    }
    
    async saveSettings() {
        try {
            await chrome.storage.sync.set({ 
                toolbar_position: this.position 
            });
        } catch (error) {
            console.error('[TextCraft Pro] Error saving settings:', error);
        }
    }
    
    init() {
        if (this.initialized) return;
        
        console.log('[TextCraft Pro] Initializing event listeners');
        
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
        console.log('[TextCraft Pro] Initialization complete');
    }
    
    handleFocus(event) {
        const element = event.target;
        console.log('[TextCraft Pro] Focus event:', element.tagName, element.className);
        
        // Check if it's a text field
        if (this.isTextField(element)) {
            console.log('[TextCraft Pro] Text field focused');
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
        console.log('[TextCraft Pro] Message received:', message.type);
        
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
        if (element.tagName === 'TEXTAREA') {
            return true;
        }
        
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
                    console.log('[TextCraft Pro] Setting contenteditable text');
                    
                    // Save selection
                    const selection = window.getSelection();
                    const range = document.createRange();
                    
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
                console.log('[TextCraft Pro] Setting input text');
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
        if (!this.currentField) {
            console.log('[TextCraft Pro] No current field, cannot show toolbar');
            return;
        }
        
        console.log('[TextCraft Pro] Showing toolbar');
        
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
            console.log('[TextCraft Pro] Hiding toolbar');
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
        console.log('[TextCraft Pro] Creating toolbar');
        
        // Create shadow host
        this.toolbar = document.createElement('div');
        this.toolbar.className = 'textcraft-toolbar';
        this.toolbar.style.display = 'none';
        
        // Create shadow root
        const shadow = this.toolbar.attachShadow({ mode: 'closed' });
        
        // Add CSS
        const style = document.createElement('style');
        style.textContent = `
            @import url("${chrome.runtime.getURL('content.css')}");
        `;
        
        // Create toolbar HTML WITH ALL AI OPTIONS
        const container = document.createElement('div');
        container.className = 'textcraft-container';
        container.innerHTML = `
            <div class="textcraft-header">
                <h3 class="textcraft-title">🎯 TextCraft Pro</h3>
                <div class="textcraft-drag">≡ Drag</div>
                <button class="textcraft-close" id="close-btn">×</button>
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
                <button class="textcraft-btn textcraft-btn-small textcraft-btn-secondary" id="settings-btn">
                    ⚙️ Settings
                </button>
                <button class="textcraft-btn textcraft-btn-small textcraft-btn-secondary" id="help-btn">
                    ❓ Help
                </button>
            </div>
        `;
        
        // Append elements to shadow DOM
        shadow.appendChild(style);
        shadow.appendChild(container);
        
        // Set up event delegation - THIS IS THE KEY FIX!
        this.setupEventDelegation(shadow);
        
        // Setup drag functionality
        this.setupDrag(shadow);
        
        // Add to document
        document.body.appendChild(this.toolbar);
        
        console.log('[TextCraft Pro] Toolbar created and added to DOM');
    }
    
    // KEY FIX: Event delegation for all buttons
    setupEventDelegation(shadow) {
        console.log('[TextCraft Pro] Setting up event delegation');
        
        // Listen for all clicks in the shadow DOM
        shadow.addEventListener('click', (event) => {
            event.preventDefault();
            event.stopPropagation();
            
            console.log('[TextCraft Pro] Click event in shadow DOM:', event.target);
            
            // Handle close button
            if (event.target.id === 'close-btn' || event.target.closest('#close-btn')) {
                console.log('[TextCraft Pro] Close button clicked');
                this.hideToolbar();
                return;
            }
            
            // Handle tab buttons
            if (event.target.classList.contains('textcraft-tab') || event.target.closest('.textcraft-tab')) {
                const tab = event.target.closest('.textcraft-tab');
                const tabId = tab.dataset.tab;
                console.log('[TextCraft Pro] Tab clicked:', tabId);
                
                // Update active tab
                shadow.querySelectorAll('.textcraft-tab').forEach(t => {
                    t.classList.remove('active');
                });
                tab.classList.add('active');
                
                // Show corresponding content
                shadow.querySelectorAll('.textcraft-tab-content').forEach(content => {
                    content.style.display = 'none';
                });
                const targetTab = shadow.getElementById(tabId + '-tab');
                if (targetTab) {
                    targetTab.style.display = 'block';
                }
                return;
            }
            
            // Handle action buttons (data-action attribute)
            const actionButton = event.target.closest('[data-action]');
            if (actionButton) {
                const action = actionButton.dataset.action;
                console.log('[TextCraft Pro] Action button clicked:', action);
                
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
                if (['bold', 'italic', 'underline', 'code', 'quote', 'list', 'clear', 'markdown'].includes(action)) {
                    this.executeFormatAction(action);
                    return;
                }
            }
        });
        
        // Also handle settings and help buttons by ID
        const settingsBtn = shadow.getElementById('settings-btn');
        if (settingsBtn) {
            settingsBtn.addEventListener('click', () => {
                chrome.runtime.sendMessage({ type: 'OPEN_SETTINGS' });
            });
        }
        
        const helpBtn = shadow.getElementById('help-btn');
        if (helpBtn) {
            helpBtn.addEventListener('click', () => {
                this.showNotification('📚 Open popup for detailed help');
            });
        }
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
        
        console.log('[TextCraft Pro] Toolbar positioned at:', { x, y });
    }
    
    updateStats() {
        if (!this.currentField || !this.toolbar) return;
        
        try {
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
        } catch (error) {
            console.error('[TextCraft Pro] Error updating stats:', error);
        }
    }
    
    sendStatsToPopup() {
        try {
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
        } catch (error) {
            console.error('[TextCraft Pro] Error sending stats to popup:', error);
        }
    }
    
    executeTextAction(action) {
        if (!this.currentField) {
            console.error('[TextCraft Pro] No current field for action:', action);
            this.showNotification('⚠ No text field selected');
            return;
        }
        
        try {
            console.log('[TextCraft Pro] Executing text action:', action);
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
                default:
                    console.error('[TextCraft Pro] Unknown text action:', action);
                    return;
            }
            
            if (result !== text) {
                this.currentField.setText(result);
                this.updateStats();
                this.showNotification(`✓ Applied ${action.replace('case', '')} case`);
                console.log('[TextCraft Pro] Action completed:', action);
            }
        } catch (error) {
            console.error('[TextCraft Pro] Error executing text action:', error);
            this.showNotification(`❌ Error: ${error.message}`);
        }
    }
    
    async executeAIAction(action) {
        if (!this.currentField) {
            this.showNotification('⚠ No text field selected');
            return;
        }
        
        const text = this.currentField.getText();
        if (!text.trim()) {
            this.showNotification('Please enter some text first');
            return;
        }
        
        console.log('[TextCraft Pro] Executing AI action:', action);
        
        // Show loading indicator
        this.showLoading(true);
        
        try {
            let result;
            
            // Try Hugging Face API first
            if (this.hfToken) {
                console.log('[TextCraft Pro] Using Hugging Face API');
                result = await this.callHuggingFaceAPI(text, action);
            } else {
                // Fallback to local processing
                console.log('[TextCraft Pro] Using local fallback');
                result = this.processLocally(text, action);
                this.showNotification('⚠ Using local fallback - add Hugging Face token for AI');
            }
            
            if (result && result !== text) {
                this.currentField.setText(result);
                this.updateStats();
                this.showNotification(`✓ AI ${action} applied`);
                console.log('[TextCraft Pro] AI action completed:', action);
            }
        } catch (error) {
            console.error('[TextCraft Pro] AI processing error:', error);
            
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
        
        if (!model || !prompt) {
            throw new Error(`No model/prompt configured for action: ${action}`);
        }
        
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
            console.error('[TextCraft Pro] Hugging Face API error:', error);
            throw error;
        }
    }
    
    processLocally(text, action) {
        console.log('[TextCraft Pro] Processing locally:', action);
        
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
        if (!this.currentField) {
            this.showNotification('⚠ No text field selected');
            return;
        }
        
        try {
            console.log('[TextCraft Pro] Executing format action:', action);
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
                case 'markdown':
                    result = `# ${text}`;
                    break;
            }
            
            if (result !== text) {
                this.currentField.setText(result);
                this.updateStats();
                this.showNotification(`✓ Applied ${action} formatting`);
            }
        } catch (error) {
            console.error('[TextCraft Pro] Error executing format action:', error);
            this.showNotification(`❌ Error: ${error.message}`);
        }
    }
    
    showLoading(show) {
        if (!this.toolbar) return;
        
        const shadow = this.toolbar.shadowRoot;
        if (!shadow) return;
        
        const loadingEl = shadow.getElementById('loading-indicator');
        if (loadingEl) {
            if (show) {
                loadingEl.classList.add('active');
                loadingEl.innerHTML = `
                    <div style="width:16px;height:16px;border:2px solid #0369a1;border-top-color:transparent;border-radius:50%;animation:spin 1s linear infinite;"></div>
                    <span>Processing with AI...</span>
                    <style>
                        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
                    </style>
                `;
            } else {
                loadingEl.classList.remove('active');
            }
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

// Export for debugging
window.TextCraftPro = TextCraftPro;
window.textcraftProInstance = textcraftPro;

console.log('[TextCraft Pro] Content script loaded successfully');
CONTENT_JS_FIXED

echo "✓ Created fixed content.js with event delegation"

echo ""
echo "🔄 Creating simple test page..."
cat > "test-simple.html" << 'TEST_SIMPLE'
<!DOCTYPE html>
<html>
<head>
    <title>TextCraft Pro Simple Test</title>
    <style>
        body { padding: 20px; font-family: Arial; }
        textarea { width: 100%; height: 150px; margin: 20px 0; padding: 10px; }
        button { padding: 10px; margin: 5px; }
    </style>
</head>
<body>
    <h1>TextCraft Pro Simple Test</h1>
    <p>Click in the textarea below, then try the toolbar buttons.</p>
    
    <textarea id="test-field">Test text for TextCraft Pro. Try uppercase, lowercase, or reverse!</textarea>
    
    <div>
        <h3>Manual Test (run in Console F12):</h3>
        <pre>
// Check if loaded
console.log('Loaded:', !!window.textcraftProInstance);

// Test uppercase
if (window.textcraftProInstance && window.textcraftProInstance.currentField) {
    window.textcraftProInstance.executeTextAction('uppercase');
}
        </pre>
    </div>
    
    <script>
        // Focus the textarea automatically
        document.getElementById('test-field').focus();
    </script>
</body>
</html>
TEST_SIMPLE

echo ""
echo "📋 Creating quick test script..."
cat > "quick-test.sh" << 'QUICK_TEST'
#!/bin/bash
echo "TextCraft Pro Quick Test"
echo "========================"
echo ""
echo "1. Reload the extension:"
echo "   - Open chrome://extensions/"
echo "   - Find TextCraft Pro"
echo "   - Click the refresh icon 🔄"
echo ""
echo "2. Test on this simple page:"
echo "   Open: file://$(pwd)/test-simple.html"
echo ""
echo "3. Test in Gmail:"
echo "   - Open Gmail"
echo "   - Click Compose"
echo "   - Type some text"
echo "   - Click UPPERCASE button"
echo ""
echo "4. Debug if not working:"
echo "   - Open Console (F12)"
echo "   - Look for '[TextCraft Pro]' messages"
echo "   - Check for errors in red"
echo ""
echo "5. Manual test commands (in Console):"
echo "   // Check if loaded"
echo "   console.log('TextCraft Pro loaded:', !!window.textcraftProInstance);"
echo ""
echo "   // Check current field"
echo "   console.log('Current field:', window.textcraftProInstance?.currentField);"
echo ""
echo "   // Manually trigger uppercase"
echo "   if (window.textcraftProInstance && window.textcraftProInstance.currentField) {"
echo "       window.textcraftProInstance.executeTextAction('uppercase');"
echo "   }"
echo ""
echo "The main fix is EVENT DELEGATION - buttons should now work!"
QUICK_TEST
chmod +x quick-test.sh

echo ""
echo "🔄 Updating manifest version..."
sed -i 's/"version": "1.0.1"/"version": "1.0.2"/' manifest.json

echo ""
echo "🎉 Fix Applied Successfully!"
echo "============================"
echo ""
echo "✅ Key Fix: EVENT DELEGATION"
echo "   - Buttons now use event delegation (listens at container level)"
echo "   - No more individual button event listener issues"
echo "   - Works with Shadow DOM correctly"
echo ""
echo "✅ Also Added:"
echo "   - Comprehensive debug logging"
echo "   - Better error handling"
echo "   - Simple test page"
echo "   - Quick test script"
echo ""
echo "🔧 Next Steps:"
echo "   1. Run: ./quick-test.sh"
echo "   2. Reload extension in chrome://extensions/"
echo "   3. Test on simple page first"
echo "   4. Then test in Gmail"
echo ""
echo "📊 Debugging Tips:"
echo "   - Open Console (F12) to see '[TextCraft Pro]' logs"
echo "   - Look for 'Click event in shadow DOM' messages"
echo "   - Check if 'executeTextAction' is being called"
echo ""
echo "✨ Buttons should now work immediately when clicked!"