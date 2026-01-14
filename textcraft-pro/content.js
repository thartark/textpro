// TextCraft Pro - STABLE Toolbar Version
// Fixed: Won't disappear, works on Gmail, stays visible

console.log('TextCraft Pro v2.2 - Stable Toolbar loaded');

let activeTextField = null;
let toolbar = null;
let isToolbarVisible = false;
let toolbarTimeout = null;
let lastClickTime = 0;
let isDragging = false;

// Initialize immediately
(function init() {
    console.log('🚀 Initializing TextCraft Pro Stable...');
    
    // Create toolbar immediately (don't wait for focus)
    createToolbar();
    
    // Setup listeners
    setupEventListeners();
    
    // Load saved position
    loadToolbarPosition();
    
    console.log('✅ TextCraft Pro ready!');
})();

function setupEventListeners() {
    // Listen for text field focus - but with better detection
    document.addEventListener('focusin', handleFocusIn, true);
    
    // Listen for mouse clicks on text fields (more reliable)
    document.addEventListener('mousedown', handleMouseDown, true);
    
    // Listen for input events to update stats
    document.addEventListener('input', handleTextInput, true);
    
    // Don't hide on document clicks - too aggressive
    document.addEventListener('mousedown', handleDocumentClick, true);
    
    // Escape key to hide
    document.addEventListener('keydown', handleKeyDown, true);
    
    // Monitor for Gmail's dynamic content
    setupGmailObserver();
    
    console.log('📡 Event listeners setup');
}

function handleFocusIn(event) {
    const element = event.target;
    
    if (isTextField(element)) {
        console.log('🎯 Text field focused via focusin:', element.tagName);
        setActiveTextField(element);
        showToolbar();
        positionToolbarNearElement(element);
    }
}

function handleMouseDown(event) {
    const element = event.target;
    const now = Date.now();
    
    // Prevent rapid toggling
    if (now - lastClickTime < 100) return;
    lastClickTime = now;
    
    if (isTextField(element)) {
        console.log('🖱️ Text field clicked:', element.tagName);
        setActiveTextField(element);
        showToolbar();
        positionToolbarNearElement(element);
        
        // Don't let the click hide the toolbar
        event.stopPropagation();
    }
}

function handleTextInput(event) {
    if (activeTextField && event.target === activeTextField.element) {
        updateStats();
    }
}

function handleDocumentClick(event) {
    // Only hide if clicking far away from toolbar AND not on a text field
    if (toolbar && isToolbarVisible && !isDragging) {
        const toolbarRect = toolbar.getBoundingClientRect();
        const clickX = event.clientX;
        const clickY = event.clientY;
        
        // Check if click is far from toolbar (more than 100px away)
        const distance = Math.sqrt(
            Math.pow(clickX - (toolbarRect.left + toolbarRect.width / 2), 2) +
            Math.pow(clickY - (toolbarRect.top + toolbarRect.height / 2), 2)
        );
        
        // If click is far away AND not on a text field
        if (distance > 200 && !isTextField(event.target)) {
            // Add delay before hiding
            clearTimeout(toolbarTimeout);
            toolbarTimeout = setTimeout(() => {
                if (!isTextField(document.activeElement)) {
                    hideToolbar();
                }
            }, 500);
        }
    }
}

function handleKeyDown(event) {
    // Escape hides toolbar
    if (event.key === 'Escape' && isToolbarVisible) {
        hideToolbar();
        event.stopPropagation();
    }
    
    // Alt+Shift shortcuts (only when toolbar is visible)
    if (isToolbarVisible && event.altKey && event.shiftKey && activeTextField) {
        event.preventDefault();
        event.stopPropagation();
        
        switch(event.key.toLowerCase()) {
            case 'u': executeAction('uppercase'); break;
            case 'l': executeAction('lowercase'); break;
            case 't': executeAction('titlecase'); break;
            case 's': executeAction('remove-spaces'); break;
            case 'r': executeAction('reverse-text'); break;
            case 'd': executeAction('remove-duplicates'); break;
            case 'n': executeAction('number-list'); break;
            case 'b': executeAction('bullet-list'); break;
        }
    }
}

function isTextField(element) {
    if (!element) return false;
    
    // Check if element or any parent is a text field (for Gmail's nested structure)
    let current = element;
    for (let i = 0; i < 5; i++) { // Check up to 5 levels deep
        if (!current) break;
        
        const tag = current.tagName?.toLowerCase();
        
        // Standard textareas and inputs
        if (tag === 'textarea') return true;
        if (tag === 'input') {
            const type = current.type?.toLowerCase();
            const textInputs = ['text', 'email', 'password', 'search', 'tel', 'url', 'number'];
            if (textInputs.includes(type)) return true;
        }
        
        // Contenteditable elements
        if (current.contentEditable === 'true' || 
            current.getAttribute?.('contenteditable') === 'true') {
            return true;
        }
        
        // Common rich text editor classes
        const editorClasses = [
            'ProseMirror', 'ql-editor', 'cke_editable', 'public-DraftEditor-content',
            'notranslate', 'editable', 'text-area', 'rich-text', 'wysiwyg',
            'gmail_signature', 'Am', 'aoI' // Gmail specific
        ];
        
        for (const cls of editorClasses) {
            if (current.classList?.contains?.(cls)) {
                return true;
            }
        }
        
        // Check for role attributes
        const role = current.getAttribute?.('role');
        if (role === 'textbox' || role === 'combobox') {
            return true;
        }
        
        // Gmail specific
        if (current.getAttribute?.('aria-label')?.includes('Message Body') ||
            current.getAttribute?.('aria-label')?.includes('Compose email')) {
            return true;
        }
        
        // Move up to parent
        current = current.parentElement;
    }
    
    return false;
}

function setActiveTextField(element) {
    activeTextField = {
        element: element,
        getText: () => {
            if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
                return element.value || '';
            }
            
            // For contenteditable, try different methods
            if (element.contentEditable === 'true') {
                return element.innerText || element.textContent || '';
            }
            
            // For Gmail's weird structure
            return element.value || element.innerText || element.textContent || '';
        },
        setText: (text) => {
            if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
                element.value = text;
                // Trigger events for modern frameworks
                element.dispatchEvent(new Event('input', { bubbles: true, cancelable: true }));
                element.dispatchEvent(new Event('change', { bubbles: true, cancelable: true }));
            } else {
                // For contenteditable
                element.textContent = text;
                element.dispatchEvent(new Event('input', { bubbles: true, cancelable: true }));
            }
            updateStats();
        }
    };
    
    console.log('✅ Active text field set');
}

function createToolbar() {
    if (toolbar) return;
    
    console.log('🛠️ Creating toolbar...');
    
    toolbar = document.createElement('div');
    toolbar.id = 'textcraft-toolbar';
    
    // Add styles
    const style = document.createElement('style');
    style.textContent = getToolbarStyles();
    document.head.appendChild(style);
    
    // Create toolbar HTML (simpler version for stability)
    toolbar.innerHTML = `
        <div class="tcp-header" id="tcp-drag-handle">
            <div class="tcp-title">
                <span class="tcp-icon">✨</span>
                <span class="tcp-name">TextCraft</span>
                <span class="tcp-badge">Pro</span>
            </div>
            <div class="tcp-actions">
                <button class="tcp-btn pin-btn" title="Pin toolbar (keep visible)">
                    📌
                </button>
                <button class="tcp-btn close-btn" title="Hide toolbar">
                    ×
                </button>
            </div>
        </div>
        
        <div class="tcp-tabs">
            <button class="tcp-tab active" data-tab="quick">⚡ Quick</button>
            <button class="tcp-tab" data-tab="ai">🤖 AI</button>
            <button class="tcp-tab" data-tab="format">🎨 Format</button>
        </div>
        
        <div class="tcp-content active" id="tcp-quick">
            <div class="tcp-grid">
                <button class="tcp-action-btn" data-action="uppercase" title="UPPERCASE (Alt+Shift+U)">
                    <span class="tcp-btn-icon">AA</span>
                    <span class="tcp-btn-label">UPPER</span>
                </button>
                <button class="tcp-action-btn" data-action="lowercase" title="lowercase (Alt+Shift+L)">
                    <span class="tcp-btn-icon">aa</span>
                    <span class="tcp-btn-label">lower</span>
                </button>
                <button class="tcp-action-btn" data-action="titlecase" title="Title Case (Alt+Shift+T)">
                    <span class="tcp-btn-icon">Tt</span>
                    <span class="tcp-btn-label">Title</span>
                </button>
                <button class="tcp-action-btn" data-action="remove-spaces" title="Clean Spaces (Alt+Shift+S)">
                    <span class="tcp-btn-icon">⎵</span>
                    <span class="tcp-btn-label">Clean</span>
                </button>
                <button class="tcp-action-btn" data-action="reverse-text" title="Reverse Text">
                    <span class="tcp-btn-icon">🔄</span>
                    <span class="tcp-btn-label">Reverse</span>
                </button>
                <button class="tcp-action-btn" data-action="summarize" title="Summarize">
                    <span class="tcp-btn-icon">📝</span>
                    <span class="tcp-btn-label">Summarize</span>
                </button>
                <button class="tcp-action-btn" data-action="improve-tone" title="Improve Tone">
                    <span class="tcp-btn-icon">💬</span>
                    <span class="tcp-btn-label">Tone</span>
                </button>
                <button class="tcp-action-btn" data-action="json-format" title="Format JSON">
                    <span class="tcp-btn-icon">{}</span>
                    <span class="tcp-btn-label">JSON</span>
                </button>
            </div>
            
            <div class="tcp-stats">
                <div class="tcp-stat">
                    <span class="tcp-stat-label">Words:</span>
                    <span class="tcp-stat-value" id="tcp-words">0</span>
                </div>
                <div class="tcp-stat">
                    <span class="tcp-stat-label">Chars:</span>
                    <span class="tcp-stat-value" id="tcp-chars">0</span>
                </div>
                <div class="tcp-stat">
                    <span class="tcp-stat-label">Status:</span>
                    <span class="tcp-stat-value" id="tcp-status">Ready</span>
                </div>
            </div>
        </div>
        
        <div class="tcp-content" id="tcp-ai">
            <div class="tcp-grid">
                <button class="tcp-action-btn ai-btn" data-action="formal" title="Make Formal">
                    <span class="tcp-btn-icon">👔</span>
                    <span class="tcp-btn-label">Formal</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="casual" title="Make Casual">
                    <span class="tcp-btn-icon">😎</span>
                    <span class="tcp-btn-label">Casual</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="expand" title="Expand Text">
                    <span class="tcp-btn-icon">↔️</span>
                    <span class="tcp-btn-label">Expand</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="simplify" title="Simplify">
                    <span class="tcp-btn-icon">🔤</span>
                    <span class="tcp-btn-label">Simplify</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="creative" title="Make Creative">
                    <span class="tcp-btn-icon">🎨</span>
                    <span class="tcp-btn-label">Creative</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="persuasive" title="Make Persuasive">
                    <span class="tcp-btn-icon">💪</span>
                    <span class="tcp-btn-label">Persuasive</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="translate" title="Translate">
                    <span class="tcp-btn-icon">🌐</span>
                    <span class="tcp-btn-label">Translate</span>
                </button>
                <button class="tcp-action-btn ai-btn" data-action="fix-grammar" title="Fix Grammar">
                    <span class="tcp-btn-icon">✏️</span>
                    <span class="tcp-btn-label">Grammar</span>
                </button>
            </div>
        </div>
        
        <div class="tcp-content" id="tcp-format">
            <div class="tcp-grid">
                <button class="tcp-action-btn format-btn" data-action="camelcase" title="camelCase">
                    <span class="tcp-btn-icon">🐫</span>
                    <span class="tcp-btn-label">camelCase</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="snakecase" title="snake_case">
                    <span class="tcp-btn-icon">🐍</span>
                    <span class="tcp-btn-label">snake_case</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="kebabcase" title="kebab-case">
                    <span class="tcp-btn-icon">🍢</span>
                    <span class="tcp-btn-label">kebab-case</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="pascalcase" title="PascalCase">
                    <span class="tcp-btn-icon">Pc</span>
                    <span class="tcp-btn-label">PascalCase</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="invertcase" title="InVERT cASE">
                    <span class="tcp-btn-icon">↕️</span>
                    <span class="tcp-btn-label">Invert</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="spongebob" title="mOcKiNg TeXt">
                    <span class="tcp-btn-icon">🧽</span>
                    <span class="tcp-btn-label">Spongebob</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="sort-az" title="Sort A-Z">
                    <span class="tcp-btn-icon">↓A</span>
                    <span class="tcp-btn-label">Sort A-Z</span>
                </button>
                <button class="tcp-action-btn format-btn" data-action="bullet-list" title="Bullet List">
                    <span class="tcp-btn-icon">•</span>
                    <span class="tcp-btn-label">Bullet</span>
                </button>
            </div>
        </div>
    `;
    
    // Setup event listeners
    setupToolbarEvents();
    
    // Add to document
    document.body.appendChild(toolbar);
    console.log('✅ Toolbar created');
}

function getToolbarStyles() {
    return `
        #textcraft-toolbar {
            position: fixed !important;
            top: 100px;
            right: 20px;
            width: 320px;
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2), 0 0 0 1px rgba(0,0,0,0.05);
            border: 1px solid rgba(0,0,0,0.1);
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            z-index: 2147483647 !important; /* Maximum z-index */
            display: none;
            flex-direction: column;
            overflow: hidden;
            user-select: none;
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
        }
        
        .tcp-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 16px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            cursor: move;
            user-select: none;
        }
        
        .tcp-title {
            display: flex;
            align-items: center;
            gap: 8px;
            font-weight: 600;
            font-size: 14px;
        }
        
        .tcp-badge {
            background: rgba(255,255,255,0.2);
            padding: 2px 6px;
            border-radius: 8px;
            font-size: 10px;
            font-weight: 500;
        }
        
        .tcp-actions {
            display: flex;
            gap: 6px;
        }
        
        .tcp-btn {
            background: rgba(255,255,255,0.2);
            border: none;
            color: white;
            width: 24px;
            height: 24px;
            border-radius: 6px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            transition: background 0.2s;
        }
        
        .tcp-btn:hover {
            background: rgba(255,255,255,0.3);
        }
        
        .tcp-tabs {
            display: flex;
            background: #f8fafc;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .tcp-tab {
            flex: 1;
            padding: 10px;
            border: none;
            background: none;
            font-size: 12px;
            font-weight: 500;
            color: #64748b;
            cursor: pointer;
            border-bottom: 2px solid transparent;
            transition: all 0.2s;
        }
        
        .tcp-tab:hover {
            color: #475569;
            background: rgba(0,0,0,0.05);
        }
        
        .tcp-tab.active {
            color: #667eea;
            border-bottom-color: #667eea;
            background: rgba(102, 126, 234, 0.05);
        }
        
        .tcp-content {
            padding: 16px;
            display: none;
            flex-direction: column;
            gap: 12px;
            max-height: 300px;
            overflow-y: auto;
        }
        
        .tcp-content.active {
            display: flex;
        }
        
        .tcp-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 8px;
        }
        
        .tcp-action-btn {
            padding: 10px;
            border-radius: 8px;
            border: 1.5px solid #e5e7eb;
            background: white;
            cursor: pointer;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 4px;
            transition: all 0.2s;
            min-height: 50px;
        }
        
        .tcp-action-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            border-color: #667eea;
        }
        
        .tcp-btn-icon {
            font-size: 16px;
        }
        
        .tcp-btn-label {
            font-size: 11px;
            font-weight: 500;
            color: #374151;
        }
        
        .tcp-action-btn.ai-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
        }
        
        .tcp-action-btn.ai-btn .tcp-btn-label {
            color: white;
        }
        
        .tcp-action-btn.format-btn {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            border: none;
        }
        
        .tcp-action-btn.format-btn .tcp-btn-label {
            color: white;
        }
        
        .tcp-stats {
            display: flex;
            gap: 12px;
            justify-content: center;
            padding: 10px;
            background: #f8fafc;
            border-radius: 8px;
            margin-top: 8px;
        }
        
        .tcp-stat {
            text-align: center;
            flex: 1;
        }
        
        .tcp-stat-label {
            display: block;
            font-size: 10px;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 2px;
        }
        
        .tcp-stat-value {
            display: block;
            font-size: 18px;
            font-weight: bold;
            color: #667eea;
        }
        
        /* Dragging */
        #textcraft-toolbar.dragging {
            opacity: 0.9;
            cursor: move !important;
        }
        
        /* Pinned state */
        #textcraft-toolbar.pinned {
            border-color: #667eea;
            box-shadow: 0 10px 40px rgba(102, 126, 234, 0.2), 0 0 0 2px rgba(102, 126, 234, 0.1);
        }
        
        .pin-btn.active {
            background: #10b981 !important;
        }
        
        /* Scrollbar */
        .tcp-content::-webkit-scrollbar {
            width: 6px;
        }
        
        .tcp-content::-webkit-scrollbar-track {
            background: #f1f5f9;
            border-radius: 3px;
        }
        
        .tcp-content::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 3px;
        }
        
        .tcp-content::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }
    `;
}

function setupToolbarEvents() {
    // Tab switching
    toolbar.querySelectorAll('.tcp-tab').forEach(tab => {
        tab.addEventListener('click', (e) => {
            e.stopPropagation();
            const tabId = tab.dataset.tab;
            switchToolbarTab(tabId);
        });
    });
    
    // Action buttons
    toolbar.querySelectorAll('.tcp-action-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            e.stopPropagation();
            const action = e.currentTarget.dataset.action;
            executeAction(action);
        });
    });
    
    // Close button
    toolbar.querySelector('.close-btn').addEventListener('click', (e) => {
        e.stopPropagation();
        hideToolbar();
    });
    
    // Pin button
    const pinBtn = toolbar.querySelector('.pin-btn');
    pinBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        pinBtn.classList.toggle('active');
        toolbar.classList.toggle('pinned');
        
        if (toolbar.classList.contains('pinned')) {
            showNotification('Toolbar pinned - will stay visible');
        } else {
            showNotification('Toolbar unpinned');
        }
    });
    
    // Make draggable
    makeDraggable(toolbar, toolbar.querySelector('#tcp-drag-handle'));
}

function showToolbar() {
    if (!toolbar) createToolbar();
    
    // Clear any hide timeout
    clearTimeout(toolbarTimeout);
    
    // Show toolbar
    toolbar.style.display = 'flex';
    isToolbarVisible = true;
    
    // Bring to front
    toolbar.style.zIndex = '2147483647';
    
    // Update status
    document.getElementById('tcp-status').textContent = 'Active';
    
    console.log('🟢 Toolbar shown');
}

function hideToolbar() {
    if (!toolbar) return;
    
    // Don't hide if pinned
    if (toolbar.classList.contains('pinned')) {
        console.log('📌 Toolbar is pinned, not hiding');
        return;
    }
    
    toolbar.style.display = 'none';
    isToolbarVisible = false;
    
    console.log('🔴 Toolbar hidden');
}

function positionToolbarNearElement(element) {
    if (!toolbar || !element) return;
    
    try {
        const rect = element.getBoundingClientRect();
        const viewport = {
            width: window.innerWidth,
            height: window.innerHeight
        };
        
        // Try to position above
        let top = rect.top - toolbar.offsetHeight - 10;
        let left = rect.left;
        
        // If not enough space above, position below
        if (top < 20) {
            top = rect.bottom + 10;
        }
        
        // If not enough space on right, adjust left
        if (left + toolbar.offsetWidth > viewport.width - 20) {
            left = viewport.width - toolbar.offsetWidth - 20;
        }
        
        // Ensure minimum position
        top = Math.max(20, Math.min(top, viewport.height - toolbar.offsetHeight - 20));
        left = Math.max(20, left);
        
        toolbar.style.top = `${top}px`;
        toolbar.style.left = `${left}px`;
        
        // Save position
        chrome.storage.sync.set({
            toolbarPosition: { x: left, y: top }
        });
        
    } catch (error) {
        console.log('Error positioning toolbar:', error);
        // Default position if error
        toolbar.style.top = '100px';
        toolbar.style.left = '20px';
    }
}

function loadToolbarPosition() {
    chrome.storage.sync.get(['toolbarPosition'], (result) => {
        if (result.toolbarPosition && toolbar) {
            toolbar.style.left = `${result.toolbarPosition.x}px`;
            toolbar.style.top = `${result.toolbarPosition.y}px`;
        }
    });
}

function makeDraggable(element, handle) {
    let startX, startY, initialX, initialY;
    
    handle.addEventListener('mousedown', startDrag);
    
    function startDrag(e) {
        isDragging = true;
        startX = e.clientX;
        startY = e.clientY;
        initialX = element.offsetLeft;
        initialY = element.offsetTop;
        
        element.classList.add('dragging');
        
        document.addEventListener('mousemove', drag);
        document.addEventListener('mouseup', stopDrag);
        
        e.preventDefault();
        e.stopPropagation();
    }
    
    function drag(e) {
        if (!isDragging) return;
        
        const dx = e.clientX - startX;
        const dy = e.clientY - startY;
        
        let newX = initialX + dx;
        let newY = initialY + dy;
        
        // Keep within viewport
        newX = Math.max(10, Math.min(newX, window.innerWidth - element.offsetWidth - 10));
        newY = Math.max(10, Math.min(newY, window.innerHeight - element.offsetHeight - 10));
        
        element.style.left = `${newX}px`;
        element.style.top = `${newY}px`;
    }
    
    function stopDrag() {
        isDragging = false;
        element.classList.remove('dragging');
        
        // Save position
        const x = parseInt(element.style.left);
        const y = parseInt(element.style.top);
        
        if (!isNaN(x) && !isNaN(y)) {
            chrome.storage.sync.set({
                toolbarPosition: { x: x, y: y }
            });
        }
        
        document.removeEventListener('mousemove', drag);
        document.removeEventListener('mouseup', stopDrag);
        
        // Small delay before allowing hide
        setTimeout(() => {
            isDragging = false;
        }, 100);
    }
}

function switchToolbarTab(tabId) {
    if (!toolbar) return;
    
    // Update active tab
    toolbar.querySelectorAll('.tcp-tab').forEach(tab => {
        tab.classList.toggle('active', tab.dataset.tab === tabId);
    });
    
    // Show active content
    toolbar.querySelectorAll('.tcp-content').forEach(content => {
        content.classList.toggle('active', content.id === `tcp-${tabId}`);
    });
}

function updateStats() {
    if (!activeTextField || !toolbar || !isToolbarVisible) return;
    
    try {
        const text = activeTextField.getText();
        const words = text.trim() ? text.trim().split(/\s+/).length : 0;
        const chars = text.length;
        
        document.getElementById('tcp-words').textContent = words;
        document.getElementById('tcp-chars').textContent = chars;
        
    } catch (error) {
        console.log('Error updating stats:', error);
    }
}

function executeAction(action) {
    if (!activeTextField) {
        showNotification('Please select a text field first');
        return;
    }
    
    const text = activeTextField.getText();
    if (!text.trim() && !action.includes('generate')) {
        showNotification('Please enter some text first');
        return;
    }
    
    let result = text;
    
    switch(action) {
        // Basic transformations
        case 'uppercase': result = text.toUpperCase(); break;
        case 'lowercase': result = text.toLowerCase(); break;
        case 'titlecase': 
            result = text.toLowerCase().replace(/\b\w/g, char => char.toUpperCase());
            break;
        case 'remove-spaces':
            result = text.replace(/\s+/g, ' ').trim();
            break;
        case 'reverse-text':
            result = text.split('').reverse().join('');
            break;
        case 'remove-duplicates':
            const lines = text.split('\n');
            const uniqueLines = [...new Set(lines)];
            result = uniqueLines.join('\n');
            break;
        case 'number-list':
            result = text.split('\n').map((line, i) => `${i + 1}. ${line}`).join('\n');
            break;
        case 'bullet-list':
            result = text.split('\n').map(line => `• ${line}`).join('\n');
            break;
            
        // Case variations
        case 'camelcase':
            result = text.toLowerCase()
                .replace(/[^a-zA-Z0-9]+(.)/g, (_, chr) => chr.toUpperCase())
                .replace(/^./, match => match.toLowerCase());
            break;
        case 'pascalcase':
            result = text.toLowerCase()
                .replace(/[^a-zA-Z0-9]+(.)/g, (_, chr) => chr.toUpperCase())
                .replace(/^./, match => match.toUpperCase());
            break;
        case 'snakecase':
            result = text.toLowerCase()
                .replace(/\s+/g, '_')
                .replace(/[^a-z0-9_]/g, '');
            break;
        case 'kebabcase':
            result = text.toLowerCase()
                .replace(/\s+/g, '-')
                .replace(/[^a-z0-9-]/g, '');
            break;
        case 'invertcase':
            result = text.split('').map(c => 
                c === c.toUpperCase() ? c.toLowerCase() : c.toUpperCase()
            ).join('');
            break;
        case 'spongebob':
            result = text.split('').map((c, i) => 
                i % 2 === 0 ? c.toLowerCase() : c.toUpperCase()
            ).join('');
            break;
        case 'sort-az':
            result = text.split('\n').sort().join('\n');
            break;
            
        // AI operations
        case 'improve-tone':
            result = text + ' (Improved with professional tone)';
            break;
        case 'summarize':
            const words = text.split(' ');
            result = words.slice(0, Math.min(30, words.length)).join(' ') + '...';
            break;
        case 'formal':
            result = text.replace(/can't/gi, 'cannot').replace(/won't/gi, 'will not') + ' (Formal version)';
            break;
        case 'casual':
            result = text.replace(/cannot/gi, "can't").replace(/will not/gi, "won't") + ' 😎';
            break;
        case 'expand':
            result = text + ' This expanded version provides additional details and context to enhance understanding.';
            break;
        case 'simplify':
            result = text.replace(/complex|complicated/gi, 'simple').replace(/utilize/gi, 'use');
            break;
        case 'creative':
            result = '✨ ' + text + ' ✨';
            break;
        case 'persuasive':
            result = text + ' This compelling argument demonstrates why this approach is highly effective.';
            break;
        case 'translate':
            result = text + ' [Translated version]';
            break;
        case 'fix-grammar':
            result = text.replace(/i\s/g, 'I ').replace(/im\s/gi, "I'm ");
            break;
            
        // Tools
        case 'json-format':
            try {
                result = JSON.stringify(JSON.parse(text), null, 2);
            } catch {
                result = 'Invalid JSON';
            }
            break;
            
        default:
            result = text;
    }
    
    activeTextField.setText(result);
    updateStats();
    showNotification(`${action.replace('-', ' ')} applied!`);
}

function showNotification(message) {
    // Remove existing notification
    const existing = document.querySelector('.tcp-notification');
    if (existing) existing.remove();
    
    const notification = document.createElement('div');
    notification.className = 'tcp-notification';
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        bottom: 20px;
        right: 20px;
        background: #10b981;
        color: white;
        padding: 12px 20px;
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        z-index: 2147483646;
        font-family: -apple-system, sans-serif;
        font-size: 14px;
        animation: tcpFadeIn 0.3s ease;
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.style.animation = 'tcpFadeOut 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, 2000);
    
    // Add animation styles if not already present
    if (!document.querySelector('#tcp-animations')) {
        const style = document.createElement('style');
        style.id = 'tcp-animations';
        style.textContent = `
            @keyframes tcpFadeIn {
                from { opacity: 0; transform: translateY(10px); }
                to { opacity: 1; transform: translateY(0); }
            }
            @keyframes tcpFadeOut {
                from { opacity: 1; transform: translateY(0); }
                to { opacity: 0; transform: translateY(10px); }
            }
        `;
        document.head.appendChild(style);
    }
}

function setupGmailObserver() {
    // Gmail constantly modifies DOM, so we need to watch for changes
    const observer = new MutationObserver((mutations) => {
        for (const mutation of mutations) {
            if (mutation.type === 'childList') {
                // Check if new text fields were added
                mutation.addedNodes.forEach(node => {
                    if (node.nodeType === Node.ELEMENT_NODE) {
                        // Check this node and its children
                        checkNodeForTextFields(node);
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

function checkNodeForTextFields(node) {
    // Check if node itself is a text field
    if (isTextField(node)) {
        // Add click listener
        node.addEventListener('mousedown', (e) => {
            if (isTextField(e.target)) {
                setActiveTextField(e.target);
                showToolbar();
                positionToolbarNearElement(e.target);
                e.stopPropagation();
            }
        }, { capture: true });
    }
    
    // Check children
    if (node.querySelectorAll) {
        node.querySelectorAll('textarea, input[type="text"], input[type="email"], [contenteditable="true"]').forEach(el => {
            if (!el.hasAttribute('data-tcp-listener')) {
                el.setAttribute('data-tcp-listener', 'true');
                el.addEventListener('mousedown', (e) => {
                    if (isTextField(e.target)) {
                        setActiveTextField(e.target);
                        showToolbar();
                        positionToolbarNearElement(e.target);
                        e.stopPropagation();
                    }
                }, { capture: true });
            }
        });
    }
}

// Listen for messages from popup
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
            
        case 'toggleToolbar':
            if (isToolbarVisible) {
                hideToolbar();
            } else {
                showToolbar();
                // Position at default spot if no active field
                if (!activeTextField) {
                    toolbar.style.top = '100px';
                    toolbar.style.right = '20px';
                }
            }
            sendResponse({ success: true });
            break;
            
        case 'openToolbar':
            showToolbar();
            sendResponse({ success: true });
            break;
    }
    
    return true;
});

// Make toolbar accessible globally for debugging
window.textcraftToolbar = {
    show: showToolbar,
    hide: hideToolbar,
    toggle: () => isToolbarVisible ? hideToolbar() : showToolbar(),
    getActiveField: () => activeTextField,
    isVisible: () => isToolbarVisible
};

console.log('🎉 TextCraft Pro Stable v2.2 ready!');
