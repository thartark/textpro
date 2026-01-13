// TextCraft Pro - Main Content Script
// Injects toolbar into text fields on any website

let activeTextField = null;
let toolbar = null;
let isToolbarVisible = false;

// Initialize when page loads
window.addEventListener('load', () => {
    setTimeout(() => {
        setupTextFieldListeners();
        loadToolbarPreferences();
    }, 1000);
});

function setupTextFieldListeners() {
    // Listen for focus events on text fields
    document.addEventListener('focusin', handleFocusIn, true);
    document.addEventListener('focusout', handleFocusOut, true);
    
    // Also check for dynamically added elements
    setupMutationObserver();
    
    // Add click listener to hide toolbar when clicking elsewhere
    document.addEventListener('click', handleDocumentClick, true);
    
    // Add keyboard shortcuts
    document.addEventListener('keydown', handleKeyboardShortcuts, true);
}

function handleFocusIn(event) {
    const element = event.target;
    
    if (isTextField(element)) {
        activeTextField = {
            element: element,
            type: element.tagName === 'TEXTAREA' || element.tagName === 'INPUT' ? 'input' : 'contenteditable',
            getText: () => element.value || element.textContent || element.innerText,
            setText: (text) => {
                if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
                    element.value = text;
                    // Trigger input event for React/Vue/Angular
                    element.dispatchEvent(new Event('input', { bubbles: true }));
                    element.dispatchEvent(new Event('change', { bubbles: true }));
                } else {
                    element.textContent = text;
                    element.dispatchEvent(new Event('input', { bubbles: true }));
                }
            }
        };
        
        showToolbar(element);
    }
}

function handleFocusOut(event) {
    if (toolbar && !toolbar.contains(event.relatedTarget)) {
        setTimeout(() => {
            if (document.activeElement !== activeTextField?.element) {
                hideToolbar();
            }
        }, 100);
    }
}

function handleDocumentClick(event) {
    if (toolbar && !toolbar.contains(event.target) && 
        activeTextField && !activeTextField.element.contains(event.target)) {
        hideToolbar();
    }
}

function handleKeyboardShortcuts(event) {
    // Only process if we have an active text field and toolbar
    if (!activeTextField || !isToolbarVisible) return;
    
    // Alt + Shift + Letter shortcuts
    if (event.altKey && event.shiftKey && !event.ctrlKey && !event.metaKey) {
        event.preventDefault();
        event.stopPropagation();
        
        switch(event.key.toLowerCase()) {
            case 'u':
                transformText('uppercase');
                break;
            case 'l':
                transformText('lowercase');
                break;
            case 't':
                transformText('titlecase');
                break;
            case 's':
                transformText('remove-spaces');
                break;
        }
    }
    
    // Escape key hides toolbar
    if (event.key === 'Escape' && isToolbarVisible) {
        hideToolbar();
    }
}

function isTextField(element) {
    if (!element) return false;
    
    // Check for standard text inputs
    if (element.tagName === 'TEXTAREA') return true;
    if (element.tagName === 'INPUT') {
        const type = element.type.toLowerCase();
        return ['text', 'email', 'password', 'search', 'tel', 'url'].includes(type);
    }
    
    // Check for contenteditable
    if (element.contentEditable === 'true' || 
        element.getAttribute('contenteditable') === 'true') {
        return true;
    }
    
    // Check for rich text editors (common patterns)
    if (element.classList?.contains('ProseMirror') || // TipTap/ProseMirror
        element.classList?.contains('ql-editor') || // Quill
        element.classList?.contains('cke_editable') || // CKEditor
        element.classList?.contains('public-DraftEditor-content') || // Draft.js
        element.classList?.contains('notranslate') || // Google Docs
        element.getAttribute('role') === 'textbox') {
        return true;
    }
    
    return false;
}

function showToolbar(element) {
    // Get user preference
    chrome.storage.sync.get(['autoShowToolbar'], (settings) => {
        if (settings.autoShowToolbar === false) return;
        
        if (!toolbar) {
            createToolbar();
        }
        
        positionToolbar(element);
        toolbar.style.display = 'flex';
        isToolbarVisible = true;
    });
}

function hideToolbar() {
    if (toolbar) {
        toolbar.style.display = 'none';
        isToolbarVisible = false;
    }
}

function createToolbar() {
    // Create toolbar container
    toolbar = document.createElement('div');
    toolbar.id = 'textcraft-toolbar';
    
    // Add styles
    const style = document.createElement('style');
    style.textContent = getToolbarStyles();
    document.head.appendChild(style);
    
    // Create toolbar HTML
    toolbar.innerHTML = `
        <div class="toolbar-header">
            <span class="toolbar-title">✏️ TextCraft</span>
            <div class="toolbar-actions">
                <button class="toolbar-btn" title="Move toolbar" id="drag-handle">
                    <span>⠿</span>
                </button>
                <button class="toolbar-btn" title="Hide toolbar" id="close-toolbar">
                    <span>×</span>
                </button>
            </div>
        </div>
        <div class="toolbar-body">
            <div class="toolbar-section">
                <button class="tool-btn" data-action="uppercase" title="UPPERCASE (Alt+Shift+U)">
                    <span>AA</span>
                </button>
                <button class="tool-btn" data-action="lowercase" title="lowercase (Alt+Shift+L)">
                    <span>aa</span>
                </button>
                <button class="tool-btn" data-action="titlecase" title="Title Case (Alt+Shift+T)">
                    <span>Tt</span>
                </button>
                <button class="tool-btn" data-action="remove-spaces" title="Clean Spaces (Alt+Shift+S)">
                    <span>⎵</span>
                </button>
            </div>
            <div class="toolbar-section">
                <button class="tool-btn ai-btn" data-action="improve-tone" title="Improve Tone">
                    <span>✨</span>
                </button>
                <button class="tool-btn ai-btn" data-action="summarize" title="Summarize">
                    <span>📝</span>
                </button>
                <button class="tool-btn ai-btn" data-action="expand" title="Expand Text">
                    <span>↔️</span>
                </button>
                <button class="tool-btn ai-btn" data-action="simplify" title="Simplify">
                    <span>🔤</span>
                </button>
            </div>
        </div>
    `;
    
    // Add event listeners
    toolbar.querySelectorAll('.tool-btn').forEach(btn => {
        btn.addEventListener('click', handleToolbarButtonClick);
    });
    
    document.getElementById('close-toolbar').addEventListener('click', hideToolbar);
    
    // Make toolbar draggable
    makeDraggable(toolbar, toolbar.querySelector('#drag-handle'));
    
    // Add to document
    document.body.appendChild(toolbar);
}

function getToolbarStyles() {
    return `
        #textcraft-toolbar {
            position: fixed;
            z-index: 2147483647;
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.15), 0 1px 3px rgba(0,0,0,0.1);
            min-width: 250px;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            border: 1px solid #e5e7eb;
            display: none;
            flex-direction: column;
            user-select: none;
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
        }
        
        .toolbar-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 16px;
            border-bottom: 1px solid #e5e7eb;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px 12px 0 0;
            color: white;
        }
        
        .toolbar-title {
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .toolbar-actions {
            display: flex;
            gap: 8px;
        }
        
        .toolbar-btn {
            background: rgba(255, 255, 255, 0.2);
            border: none;
            color: white;
            width: 24px;
            height: 24px;
            border-radius: 6px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            transition: background 0.2s;
        }
        
        .toolbar-btn:hover {
            background: rgba(255, 255, 255, 0.3);
        }
        
        .toolbar-body {
            padding: 16px;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }
        
        .toolbar-section {
            display: flex;
            gap: 12px;
            justify-content: center;
        }
        
        .tool-btn {
            width: 40px;
            height: 40px;
            border-radius: 8px;
            border: 2px solid #e5e7eb;
            background: white;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            transition: all 0.2s;
            color: #374151;
        }
        
        .tool-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            border-color: #667eea;
            color: #667eea;
        }
        
        .tool-btn.ai-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
        }
        
        .tool-btn.ai-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 6px rgba(102, 126, 234, 0.3);
        }
        
        /* Dragging state */
        #textcraft-toolbar.dragging {
            opacity: 0.9;
            cursor: move;
        }
    `;
}

function positionToolbar(element) {
    if (!toolbar || !element) return;
    
    const rect = element.getBoundingClientRect();
    const viewportHeight = window.innerHeight;
    const viewportWidth = window.innerWidth;
    
    // Try to position above the element
    let top = rect.top - toolbar.offsetHeight - 10;
    let left = rect.left;
    
    // If not enough space above, position below
    if (top < 10) {
        top = rect.bottom + 10;
    }
    
    // Ensure toolbar stays within viewport
    if (top + toolbar.offsetHeight > viewportHeight - 10) {
        top = viewportHeight - toolbar.offsetHeight - 10;
    }
    
    if (left + toolbar.offsetWidth > viewportWidth - 10) {
        left = viewportWidth - toolbar.offsetWidth - 10;
    }
    
    if (left < 10) left = 10;
    
    toolbar.style.top = `${top}px`;
    toolbar.style.left = `${left}px`;
}

function makeDraggable(element, handle) {
    let isDragging = false;
    let offsetX = 0;
    let offsetY = 0;
    
    handle.addEventListener('mousedown', startDrag);
    
    function startDrag(e) {
        isDragging = true;
        const rect = element.getBoundingClientRect();
        offsetX = e.clientX - rect.left;
        offsetY = e.clientY - rect.top;
        
        element.classList.add('dragging');
        
        document.addEventListener('mousemove', onDrag);
        document.addEventListener('mouseup', stopDrag);
        
        e.preventDefault();
    }
    
    function onDrag(e) {
        if (!isDragging) return;
        
        let newX = e.clientX - offsetX;
        let newY = e.clientY - offsetY;
        
        // Keep within viewport
        newX = Math.max(10, Math.min(newX, window.innerWidth - element.offsetWidth - 10));
        newY = Math.max(10, Math.min(newY, window.innerHeight - element.offsetHeight - 10));
        
        element.style.left = `${newX}px`;
        element.style.top = `${newY}px`;
        
        // Save position
        chrome.storage.sync.set({
            toolbarPosition: { x: newX, y: newY }
        });
    }
    
    function stopDrag() {
        isDragging = false;
        element.classList.remove('dragging');
        document.removeEventListener('mousemove', onDrag);
        document.removeEventListener('mouseup', stopDrag);
    }
}

function loadToolbarPreferences() {
    chrome.storage.sync.get(['toolbarPosition'], (settings) => {
        if (settings.toolbarPosition && toolbar) {
            toolbar.style.left = `${settings.toolbarPosition.x}px`;
            toolbar.style.top = `${settings.toolbarPosition.y}px`;
        }
    });
}

function setupMutationObserver() {
    // Watch for dynamically added elements
    const observer = new MutationObserver((mutations) => {
        for (const mutation of mutations) {
            if (mutation.type === 'childList') {
                mutation.addedNodes.forEach(node => {
                    if (node.nodeType === Node.ELEMENT_NODE) {
                        if (isTextField(node)) {
                            node.addEventListener('focus', (e) => handleFocusIn(e));
                        }
                    }
                });
            }
        }
    });
    
    observer.observe(document.body, {
        childList: true,
        subtree: true
    });
}

function handleToolbarButtonClick(e) {
    const action = e.currentTarget.getAttribute('data-action');
    
    if (!activeTextField) return;
    
    if (['uppercase', 'lowercase', 'titlecase', 'remove-spaces'].includes(action)) {
        transformText(action);
    } else if (['improve-tone', 'summarize', 'expand', 'simplify'].includes(action)) {
        performAIOperation(action);
    }
}

function transformText(transformType) {
    if (!activeTextField) return;
    
    const text = activeTextField.getText();
    let transformed = text;
    
    switch(transformType) {
        case 'uppercase':
            transformed = text.toUpperCase();
            break;
        case 'lowercase':
            transformed = text.toLowerCase();
            break;
        case 'titlecase':
            transformed = text.toLowerCase().replace(/\b\w/g, char => char.toUpperCase());
            break;
        case 'remove-spaces':
            transformed = text.replace(/\s+/g, ' ').trim();
            break;
    }
    
    activeTextField.setText(transformed);
    
    // Show success indicator
    showToolbarNotification('Text transformed!');
}

async function performAIOperation(operation) {
    if (!activeTextField) return;
    
    const text = activeTextField.getText();
    if (!text.trim()) {
        showToolbarNotification('Please enter some text first');
        return;
    }
    
    // Show loading state
    const btn = toolbar.querySelector(`[data-action="${operation}"]`);
    const originalHTML = btn.innerHTML;
    btn.innerHTML = '⏳';
    btn.style.pointerEvents = 'none';
    
    try {
        // Send to background script for AI processing
        const response = await chrome.runtime.sendMessage({
            action: 'callHuggingFace',
            text: text,
            model: 'facebook/bart-large-cnn',
            task: operation
        });
        
        if (response.success) {
            activeTextField.setText(response.result);
            showToolbarNotification('AI processing complete!');
        } else {
            showToolbarNotification(response.error || 'AI operation failed', true);
        }
    } catch (error) {
        console.error('AI operation failed:', error);
        showToolbarNotification('AI service unavailable', true);
    } finally {
        // Restore button
        btn.innerHTML = originalHTML;
        btn.style.pointerEvents = 'auto';
    }
}

function showToolbarNotification(message, isError = false) {
    // Remove existing notification
    const existing = document.querySelector('.textcraft-notification');
    if (existing) existing.remove();
    
    // Create notification
    const notification = document.createElement('div');
    notification.className = 'textcraft-notification';
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: ${isError ? '#ef4444' : '#10b981'};
        color: white;
        padding: 12px 20px;
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        z-index: 2147483646;
        animation: slideIn 0.3s ease;
        font-family: -apple-system, BlinkMacSystemFont, sans-serif;
        font-size: 14px;
    `;
    
    // Add styles for animation
    const style = document.createElement('style');
    style.textContent = `
        @keyframes slideIn {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        @keyframes slideOut {
            from { transform: translateX(0); opacity: 1; }
            to { transform: translateX(100%); opacity: 0; }
        }
    `;
    document.head.appendChild(style);
    
    document.body.appendChild(notification);
    
    // Auto remove
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, 3000);
}

// Handle messages from popup
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    switch(message.action) {
        case 'getTextStats':
            if (activeTextField) {
                const text = activeTextField.getText();
                const words = text.trim() ? text.trim().split(/\s+/).length : 0;
                const chars = text.length;
                
                sendResponse({
                    hasTextField: true,
                    words: words,
                    chars: chars
                });
            } else {
                sendResponse({ hasTextField: false });
            }
            break;
            
        case 'getSelectedText':
            if (activeTextField) {
                sendResponse({ text: activeTextField.getText() });
            } else {
                sendResponse({ text: '' });
            }
            break;
            
        case 'transformText':
            if (activeTextField && message.transform) {
                transformText(message.transform);
                sendResponse({ success: true });
            } else {
                sendResponse({ success: false });
            }
            break;
            
        case 'aiOperation':
            if (activeTextField && message.operation) {
                performAIOperation(message.operation);
                sendResponse({ success: true });
            } else {
                sendResponse({ success: false, error: 'No active text field' });
            }
            break;
    }
    
    return true; // Keep message channel open for async response
});
