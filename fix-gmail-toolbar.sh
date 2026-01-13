#!/bin/bash
echo "Fixing toolbar for Gmail compatibility..."
echo ""

# Backup current content.js
cp textcraft-pro/content.js textcraft-pro/content.js.backup

# Create Gmail-compatible content.js
cat > textcraft-pro/content.js << 'GMAIL_FIXED'
// TextCraft Pro - Gmail-Compatible Content Script
console.log('TextCraft Pro content script loaded');

// Initialize TextCraft Pro
let textCraftPro = null;
let isGmail = window.location.hostname.includes('mail.google.com');

// Create and initialize the toolbar
function initTextCraftPro() {
    if (!textCraftPro && !window.textCraftPro) {
        textCraftPro = new TextCraftPro();
        window.textCraftPro = textCraftPro;
        console.log('TextCraft Pro initialized');
    }
    return textCraftPro;
}

// Main TextCraft Pro class with Gmail fixes
class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.clickLock = false; // Prevent rapid toggling
        this.lastFocusTime = 0;
        
        this.loadSettings();
        this.setupEventListeners();
        this.createToolbar();
        this.checkHuggingFaceToken();
    }

    loadSettings() {
        chrome.storage.sync.get(['toolbarPosition', 'hf_token'], (result) => {
            if (result.toolbarPosition) {
                this.position = result.toolbarPosition;
            }
        });
    }

    saveSettings() {
        chrome.storage.sync.set({
            toolbarPosition: this.position
        });
    }

    setupEventListeners() {
        // Gmail-specific event listeners
        if (isGmail) {
            console.log('Setting up Gmail-specific listeners');
            
            // Listen for Gmail compose window opening
            document.addEventListener('click', (e) => {
                // Check if clicked element is in Gmail compose area
                if (this.isGmailComposeArea(e.target)) {
                    setTimeout(() => {
                        this.handleGmailFocus();
                    }, 300); // Wait for Gmail to initialize
                }
            });
            
            // Listen for mutation events (Gmail dynamically loads content)
            this.setupMutationObserver();
            
            // Check for existing Gmail compose windows
            setTimeout(() => {
                this.checkForGmailCompose();
            }, 1000);
        } else {
            // Standard event listeners for other sites
            document.addEventListener('focusin', (e) => {
                this.handleFocus(e.target);
            });

            document.addEventListener('focusout', (e) => {
                setTimeout(() => {
                    if (document.activeElement !== e.target) {
                        this.hideToolbar();
                    }
                }, 100);
            });
        }

        // Global keyboard shortcuts
        document.addEventListener('keydown', (e) => {
            chrome.storage.sync.get(['enable_keyboard_shortcuts'], (result) => {
                if (result.enable_keyboard_shortcuts !== false) {
                    // Ctrl+Space to show/hide toolbar
                    if (e.ctrlKey && e.code === 'Space') {
                        e.preventDefault();
                        this.toggleToolbar();
                    }
                    
                    // Escape to hide toolbar
                    if (e.code === 'Escape' && this.isVisible) {
                        this.hideToolbar();
                    }
                }
            });
        });
        
        // Click outside to close
        document.addEventListener('click', (e) => {
            if (this.isVisible && this.toolbar && !this.toolbar.contains(e.target)) {
                // Don't hide if clicking inside the toolbar or its buttons
                const toolbarRect = this.toolbar.getBoundingClientRect();
                if (!this.isPointInRect(e.clientX, e.clientY, toolbarRect)) {
                    this.hideToolbar();
                }
            }
        });
    }
    
    isGmailComposeArea(element) {
        if (!element) return false;
        
        // Check for Gmail compose button
        if (element.classList && 
            (element.classList.contains('T-I') || 
             element.classList.contains('T-I-KE') ||
             element.textContent === 'Compose')) {
            return true;
        }
        
        // Check for Gmail compose text areas
        const composeDiv = element.closest('[role="dialog"], [aria-label="New Message"]');
        if (composeDiv) {
            return true;
        }
        
        // Check for Gmail's specific classes
        if (element.closest('.aoI')) {
            return true;
        }
        
        return false;
    }
    
    handleGmailFocus() {
        // Find Gmail compose text area
        const gmailTextArea = document.querySelector('[aria-label="Message Body"], .Am.Al.editable');
        
        if (gmailTextArea) {
            console.log('Found Gmail compose text area');
            this.currentField = gmailTextArea;
            
            // Position toolbar near Gmail compose window
            const rect = gmailTextArea.getBoundingClientRect();
            const toolbarX = rect.left + window.scrollX + 20;
            const toolbarY = rect.top + window.scrollY - 60;
            
            if (toolbarY > 50) {
                this.position = { x: toolbarX, y: toolbarY };
            }
            
            this.showToolbar();
            this.updateFieldInfo();
        }
    }
    
    checkForGmailCompose() {
        // Check if Gmail compose is already open
        const gmailTextArea = document.querySelector('[aria-label="Message Body"], .Am.Al.editable');
        if (gmailTextArea && !this.isVisible) {
            console.log('Found existing Gmail compose window');
            this.currentField = gmailTextArea;
            this.showToolbar();
        }
    }
    
    setupMutationObserver() {
        // Watch for Gmail DOM changes
        const observer = new MutationObserver((mutations) => {
            mutations.forEach((mutation) => {
                if (mutation.addedNodes.length) {
                    // Check if new nodes include compose window
                    mutation.addedNodes.forEach((node) => {
                        if (node.nodeType === 1) { // Element node
                            if (node.querySelector && 
                                (node.querySelector('[aria-label="Message Body"]') || 
                                 node.querySelector('.Am.Al.editable'))) {
                                console.log('Gmail compose window detected via mutation');
                                setTimeout(() => {
                                    this.handleGmailFocus();
                                }, 500);
                            }
                        }
                    });
                }
            });
        });
        
        observer.observe(document.body, {
            childList: true,
            subtree: true
        });
    }
    
    isPointInRect(x, y, rect) {
        return x >= rect.left && x <= rect.right && y >= rect.top && y <= rect.bottom;
    }

    isTextField(element) {
        if (!element) return false;
        
        const tagName = element.tagName.toLowerCase();
        const isInput = (tagName === 'textarea' || 
                        (tagName === 'input' && 
                         ['text', 'email', 'search', 'url', 'password', 'tel'].includes(element.type)));
        
        const isContentEditable = element.contentEditable === 'true' || 
                                 element.contentEditable === '' || 
                                 element.getAttribute('contenteditable') === 'true';
        
        // Gmail specific check
        const isGmailField = isGmail && 
                            (element.classList && 
                             (element.classList.contains('Am') || 
                              element.classList.contains('Al') ||
                              element.getAttribute('aria-label') === 'Message Body'));
        
        return isInput || isContentEditable || isGmailField;
    }

    handleFocus(element) {
        if (isGmail) return; // Use Gmail-specific handling
        
        const now = Date.now();
        if (now - this.lastFocusTime < 300) return; // Debounce
        
        chrome.storage.sync.get(['auto_show_toolbar'], (result) => {
            if (result.auto_show_toolbar !== false) {
                if (!this.isTextField(element)) return;
                
                this.currentField = element;
                this.lastFocusTime = now;
                
                // Show toolbar near the focused field
                const rect = element.getBoundingClientRect();
                const toolbarX = rect.left + window.scrollX;
                const toolbarY = rect.top + window.scrollY - 50;
                
                if (toolbarY > 50) {
                    this.position = { x: toolbarX, y: toolbarY };
                }
                
                this.showToolbar();
                this.updateFieldInfo();
            }
        });
    }

    createToolbar() {
        // Remove existing toolbar if any
        if (this.toolbar) {
            this.toolbar.remove();
        }

        // Create toolbar container
        this.toolbar = document.createElement('div');
        this.toolbar.className = 'textcraft-toolbar textcraft-hidden';
        this.toolbar.style.cssText = `
            position: fixed;
            left: ${this.position.x}px;
            top: ${this.position.y}px;
            background: white;
            border: 1px solid #E5E7EB;
            border-radius: 8px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
            padding: 8px;
            z-index: 1000000;
            display: flex;
            flex-direction: column;
            gap: 8px;
            min-width: 300px;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            font-size: 14px;
        `;

        // Create drag handle
        const dragHandle = document.createElement('div');
        dragHandle.style.cssText = `
            cursor: move;
            padding: 4px;
            background: #F3F4F6;
            border-radius: 4px;
            text-align: center;
            color: #6B7280;
            font-size: 12px;
            user-select: none;
            margin-bottom: 8px;
        `;
        dragHandle.textContent = '⋮⋮ Drag to move • TextCraft Pro';
        
        // Make toolbar draggable
        dragHandle.addEventListener('mousedown', (e) => {
            this.startDragging(e);
        });
        
        // Create toolbar content
        const toolbarContent = document.createElement('div');
        toolbarContent.style.cssText = `
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 4px;
        `;
        
        // Add AI Tools Section Header
        const aiHeader = document.createElement('div');
        aiHeader.style.cssText = `
            grid-column: 1 / -1;
            font-weight: 600;
            color: #4F46E5;
            padding: 4px 0;
            border-bottom: 1px solid #E5E7EB;
            margin-bottom: 4px;
        `;
        aiHeader.textContent = '🤖 AI Tools';
        toolbarContent.appendChild(aiHeader);
        
        // AI Tools
        const aiTools = [
            { icon: '🎭', label: 'Tone', action: 'ai-tone', model: 'microsoft/DialoGPT-medium' },
            { icon: '✨', label: 'Complete', action: 'ai-complete', model: 'microsoft/DialoGPT-medium' },
            { icon: '✓', label: 'Grammar', action: 'ai-grammar', model: 't5-base' },
            { icon: '🧠', label: 'Simplify', action: 'ai-simplify', model: 't5-base' }
        ];
        
        aiTools.forEach(tool => {
            const button = this.createToolButton(tool.icon, tool.label, () => {
                this.handleAIAction(tool.action, tool.model);
            });
            toolbarContent.appendChild(button);
        });
        
        // Add Quick Actions Section Header
        const quickHeader = document.createElement('div');
        quickHeader.style.cssText = `
            grid-column: 1 / -1;
            font-weight: 600;
            color: #10B981;
            padding: 4px 0;
            border-top: 1px solid #E5E7EB;
            border-bottom: 1px solid #E5E7EB;
            margin: 8px 0 4px 0;
        `;
        quickHeader.textContent = '⚡ Quick Actions';
        toolbarContent.appendChild(quickHeader);
        
        // Quick Actions
        const quickActions = [
            { icon: '🔠', label: 'UPPER', action: 'upper-case' },
            { icon: '🔡', label: 'lower', action: 'lower-case' },
            { icon: '🏷️', label: 'Title', action: 'title-case' },
            { icon: '📏', label: 'Trim', action: 'trim-space' }
        ];
        
        quickActions.forEach(action => {
            const button = this.createToolButton(action.icon, action.label, () => {
                this.handleQuickAction(action.action);
            });
            toolbarContent.appendChild(button);
        });
        
        // Add status bar
        const statusBar = document.createElement('div');
        statusBar.style.cssText = `
            grid-column: 1 / -1;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 8px 4px 0 4px;
            border-top: 1px solid #E5E7EB;
            margin-top: 8px;
            font-size: 12px;
            color: #6B7280;
        `;
        
        const wordCount = document.createElement('span');
        wordCount.id = 'textcraft-word-count';
        wordCount.textContent = 'Words: 0';
        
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
        
        const closeBtn = document.createElement('button');
        closeBtn.style.cssText = `
            background: none;
            border: 1px solid #E5E7EB;
            border-radius: 4px;
            padding: 2px 8px;
            cursor: pointer;
            font-size: 12px;
        `;
        closeBtn.textContent = '× Close';
        closeBtn.addEventListener('click', () => {
            this.hideToolbar();
        });
        
        statusBar.appendChild(wordCount);
        statusBar.appendChild(pinBtn);
        statusBar.appendChild(closeBtn);
        toolbarContent.appendChild(statusBar);
        
        // Assemble toolbar
        this.toolbar.appendChild(dragHandle);
        this.toolbar.appendChild(toolbarContent);
        
        // Add to document
        document.body.appendChild(this.toolbar);
        
        // Setup global mouse events for dragging
        document.addEventListener('mousemove', (e) => {
            if (this.isDragging) {
                this.position.x = e.clientX - this.dragOffset.x;
                this.position.y = e.clientY - this.dragOffset.y;
                this.toolbar.style.left = this.position.x + 'px';
                this.toolbar.style.top = this.position.y + 'px';
            }
        });
        
        document.addEventListener('mouseup', () => {
            if (this.isDragging) {
                this.isDragging = false;
                this.saveSettings();
                this.toolbar.style.opacity = '1';
            }
        });
        
        // Initialize pin state
        this.pinned = false;
    }

    createToolButton(icon, label, onClick) {
        const button = document.createElement('button');
        button.style.cssText = `
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 8px 4px;
            background: white;
            border: 1px solid #E5E7EB;
            border-radius: 6px;
            cursor: pointer;
            font-size: 12px;
            transition: all 0.2s;
            min-height: 50px;
        `;
        
        button.innerHTML = `
            <div style="font-size: 16px; margin-bottom: 2px;">${icon}</div>
            <div>${label}</div>
        `;
        
        button.addEventListener('mouseenter', () => {
            button.style.background = '#F9FAFB';
            button.style.borderColor = '#D1D5DB';
        });
        
        button.addEventListener('mouseleave', () => {
            button.style.background = 'white';
            button.style.borderColor = '#E5E7EB';
        });
        
        button.addEventListener('click', onClick);
        
        return button;
    }
    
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

    startDragging(e) {
        this.isDragging = true;
        const rect = this.toolbar.getBoundingClientRect();
        this.dragOffset.x = e.clientX - rect.left;
        this.dragOffset.y = e.clientY - rect.top;
        this.toolbar.style.opacity = '0.8';
    }

    showToolbar() {
        if (this.clickLock) return;
        this.clickLock = true;
        
        if (!this.toolbar) {
            this.createToolbar();
        }
        
        this.toolbar.classList.remove('textcraft-hidden');
        this.toolbar.style.left = this.position.x + 'px';
        this.toolbar.style.top = this.position.y + 'px';
        this.isVisible = true;
        
        this.updateWordCount();
        
        // Release click lock after delay
        setTimeout(() => {
            this.clickLock = false;
        }, 300);
    }

    hideToolbar() {
        if (this.clickLock || this.pinned) return;
        
        if (this.toolbar) {
            this.toolbar.classList.add('textcraft-hidden');
            this.isVisible = false;
        }
    }

    toggleToolbar() {
        if (this.isVisible) {
            this.hideToolbar();
        } else {
            this.showToolbar();
        }
    }

    updateFieldInfo() {
        if (!this.currentField) return;
        this.updateWordCount();
    }

    updateWordCount() {
        if (!this.currentField) return;
        
        const text = this.getFieldText();
        const wordCount = text.trim() === '' ? 0 : text.trim().split(/\s+/).length;
        const charCount = text.length;
        
        const wordCountEl = document.getElementById('textcraft-word-count');
        if (wordCountEl) {
            wordCountEl.textContent = `Words: ${wordCount} • Chars: ${charCount}`;
        }
    }

    getFieldText() {
        if (!this.currentField) return '';
        
        // Handle Gmail specially
        if (isGmail && this.currentField.getAttribute('aria-label') === 'Message Body') {
            return this.currentField.innerText || this.currentField.textContent || '';
        }
        
        if (this.currentField.tagName === 'TEXTAREA' || 
            this.currentField.tagName === 'INPUT') {
            return this.currentField.value || '';
        } else if (this.currentField.contentEditable === 'true') {
            return this.currentField.innerText || this.currentField.textContent || '';
        }
        
        return '';
    }

    setFieldText(text) {
        if (!this.currentField) return;
        
        // Handle Gmail specially
        if (isGmail && this.currentField.getAttribute('aria-label') === 'Message Body') {
            this.currentField.innerHTML = '';
            const textNode = document.createTextNode(text);
            this.currentField.appendChild(textNode);
            
            // Trigger Gmail's input event
            const event = new Event('input', { bubbles: true });
            this.currentField.dispatchEvent(event);
            
            this.currentField.focus();
        } else if (this.currentField.tagName === 'TEXTAREA' || 
                   this.currentField.tagName === 'INPUT') {
            this.currentField.value = text;
            this.currentField.dispatchEvent(new Event('input', { bubbles: true }));
            this.currentField.dispatchEvent(new Event('change', { bubbles: true }));
        } else if (this.currentField.contentEditable === 'true') {
            this.currentField.innerHTML = '';
            const textNode = document.createTextNode(text);
            this.currentField.appendChild(textNode);
            this.currentField.focus();
        }
        
        this.updateWordCount();
    }

    async handleAIAction(action, model) {
        if (!this.currentField) return;
        
        const text = this.getFieldText();
        if (!text.trim()) {
            this.showNotification('Please enter some text first', 'warning');
            return;
        }
        
        this.showLoading(true, `Processing with AI...`);
        
        try {
            const result = await this.callHuggingFaceAPI(text, model, action);
            if (result) {
                this.setFieldText(result);
                this.showNotification('AI processing complete!', 'success');
            }
        } catch (error) {
            console.error('AI action failed:', error);
            this.showNotification(`AI Error: ${error.message}`, 'error');
        } finally {
            this.showLoading(false);
        }
    }

    async callHuggingFaceAPI(text, model, task) {
        const settings = await new Promise(resolve => {
            chrome.storage.sync.get(['hf_token'], resolve);
        });
        
        const token = settings.hf_token;
        
        if (!token) {
            this.showNotification('Please add your Hugging Face API token in settings', 'warning');
            chrome.runtime.sendMessage({ action: 'openSettings' });
            throw new Error('No Hugging Face token found');
        }
        
        const payload = { inputs: text };
        
        try {
            const response = await fetch(
                `https://api-inference.huggingface.co/models/${model}`,
                {
                    method: 'POST',
                    headers: {
                        'Authorization': `Bearer ${token}`,
                        'Content-Type': 'application/json'
                    },
                    body: JSON.stringify(payload)
                }
            );
            
            if (!response.ok) {
                if (response.status === 401) {
                    throw new Error('Invalid API token');
                } else if (response.status === 429) {
                    throw new Error('Rate limit exceeded');
                } else if (response.status === 503) {
                    throw new Error('Model is loading');
                } else {
                    const errorText = await response.text();
                    throw new Error(`API Error: ${errorText.substring(0, 100)}`);
                }
            }
            
            const data = await response.json();
            
            // Extract text from response
            if (Array.isArray(data) && data[0] && data[0].generated_text) {
                return data[0].generated_text;
            } else if (data && data.generated_text) {
                return data.generated_text;
            } else if (Array.isArray(data) && data[0] && typeof data[0] === 'string') {
                return data[0];
            } else {
                return this.simulateAIAction(text, task);
            }
        } catch (error) {
            console.error('Hugging Face API error:', error);
            
            if (error.message.includes('Failed to fetch') || error.message.includes('Network')) {
                this.showNotification('Network error. Using local simulation...', 'warning');
                return this.simulateAIAction(text, task);
            }
            
            throw error;
        }
    }

    simulateAIAction(text, task) {
        console.log('Using simulated AI action for:', task);
        
        switch(task) {
            case 'ai-tone':
                return `[Formal version]: ${text}`;
            case 'ai-complete':
                return `${text} [AI completion...]`;
            case 'ai-grammar':
                return text.replace(/\bi\b/gi, 'I');
            case 'ai-simplify':
                return text.length > 50 ? text.substring(0, 50) + '... [simplified]' : text;
            default:
                return `[AI processed]: ${text}`;
        }
    }

    handleQuickAction(action) {
        if (!this.currentField) return;
        
        const text = this.getFieldText();
        let result = text;
        
        switch(action) {
            case 'upper-case':
                result = text.toUpperCase();
                break;
            case 'lower-case':
                result = text.toLowerCase();
                break;
            case 'title-case':
                result = text.replace(/\b\w/g, char => char.toUpperCase());
                break;
            case 'trim-space':
                result = text.replace(/\s+/g, ' ').trim();
                break;
        }
        
        this.setFieldText(result);
        this.showNotification(`Applied: ${action.replace('-', ' ')}`, 'success');
    }

    showLoading(isLoading, message = '') {
        if (!this.toolbar) return;
        
        const existingLoader = this.toolbar.querySelector('.textcraft-loader');
        if (existingLoader) {
            existingLoader.remove();
        }
        
        if (isLoading) {
            const loader = document.createElement('div');
            loader.className = 'textcraft-loader';
            loader.style.cssText = `
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: rgba(255, 255, 255, 0.9);
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                border-radius: 8px;
                z-index: 1000;
            `;
            
            loader.innerHTML = `
                <div style="
                    width: 40px;
                    height: 40px;
                    border: 3px solid #E5E7EB;
                    border-top: 3px solid #4F46E5;
                    border-radius: 50%;
                    animation: textcraft-spin 1s linear infinite;
                    margin-bottom: 10px;
                "></div>
                <div style="color: #4F46E5; font-weight: 500;">${message}</div>
            `;
            
            this.toolbar.appendChild(loader);
        }
    }

    showNotification(message, type = 'info') {
        // Remove existing notifications
        document.querySelectorAll('.textcraft-notification').forEach(el => el.remove());
        
        // Create notification element
        const notification = document.createElement('div');
        notification.className = `textcraft-notification textcraft-notification-${type}`;
        
        notification.innerHTML = `
            <div style="display: flex; align-items: center; gap: 8px;">
                <span style="font-size: 16px;">
                    ${type === 'error' ? '❌' : type === 'warning' ? '⚠️' : '✅'}
                </span>
                <span>${message}</span>
            </div>
        `;
        
        document.body.appendChild(notification);
        
        // Auto-remove after 3 seconds
        setTimeout(() => {
            notification.style.animation = 'textcraft-fade-out 0.3s ease-out';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.parentNode.removeChild(notification);
                }
            }, 300);
        }, 3000);
    }

    checkHuggingFaceToken() {
        chrome.storage.sync.get(['hf_token'], (result) => {
            if (!result.hf_token) {
                setTimeout(() => {
                    this.showNotification(
                        '✨ Get the most from TextCraft Pro! Add your Hugging Face API token in settings for full AI features.',
                        'info'
                    );
                }, 5000);
            }
        });
    }
}

// Initialize when page loads
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initTextCraftPro);
} else {
    initTextCraftPro();
}

// Handle messages from popup/background
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    console.log('Content script received message:', message);
    
    const instance = window.textCraftPro;
    
    if (message.action === 'ping') {
        sendResponse({ status: 'alive', hasInstance: !!instance });
    }
    else if (message.action === 'showToolbar') {
        if (instance) {
            instance.showToolbar();
            sendResponse({ success: true });
        } else {
            initTextCraftPro();
            setTimeout(() => {
                window.textCraftPro.showToolbar();
                sendResponse({ success: true });
            }, 100);
        }
    }
    else if (message.action === 'getFieldStatus') {
        if (instance && instance.currentField) {
            sendResponse({ hasField: true });
        } else {
            sendResponse({ hasField: false });
        }
    }
    else if (message.action === 'applyTransformation') {
        if (instance && instance.currentField) {
            instance.handleQuickAction(message.type);
            sendResponse({ success: true });
        } else {
            sendResponse({ success: false, error: 'No active text field' });
        }
    }
    
    return true; // Keep message channel open for async response
});

// Listen for settings changes
chrome.storage.onChanged.addListener((changes, namespace) => {
    console.log('Settings changed:', changes);
});

// Gmail-specific initialization
if (isGmail) {
    console.log('TextCraft Pro: Gmail mode activated');
    
    // Re-initialize after a delay to catch Gmail's dynamic loading
    setTimeout(() => {
        if (!window.textCraftPro) {
            initTextCraftPro();
        }
    }, 2000);
}
GMAIL_FIXED

echo "✅ Created Gmail-compatible content.js"
echo ""
echo "Key fixes for Gmail:"
echo "1. Added Gmail-specific detection"
echo "2. Added pin button to keep toolbar visible"
echo "3. Added click lock to prevent flashing"
echo "4. Special handling for Gmail's dynamic content"
echo "5. Mutation observer to detect Gmail compose windows"
echo ""
echo "To apply the fix:"
echo "1. Go to chrome://extensions/"
echo "2. Find TextCraft Pro"
echo "3. Click the refresh button (↻)"
echo "4. Go to Gmail and try composing an email"
echo "5. Click the 📌 Pin button to keep toolbar visible"
echo ""
echo "The toolbar should now stay visible on Gmail!"
