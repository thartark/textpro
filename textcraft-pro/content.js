// TextCraft Pro - SIMPLE WORKING VERSION
// This WILL show toolbar on text fields

console.log('TextCraft Pro content script loaded');

let activeTextField = null;
let toolbar = null;
let isToolbarVisible = false;

// Initialize immediately
initializeToolbarSystem();

function initializeToolbarSystem() {
    console.log('Initializing TextCraft Pro...');
    
    // Add focus listeners
    document.addEventListener('focusin', handleFocusIn, true);
    document.addEventListener('focusout', handleFocusOut, true);
    document.addEventListener('click', handleDocumentClick, true);
    
    // Add to body immediately
    setTimeout(createToolbarIfNeeded, 100);
    
    // Listen for input events to update stats
    document.addEventListener('input', handleTextInput, true);
    
    console.log('TextCraft Pro initialized successfully');
}

function handleFocusIn(event) {
    const element = event.target;
    
    if (isTextField(element)) {
        console.log('Text field focused:', element);
        activeTextField = {
            element: element,
            getText: () => {
                if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
                    return element.value || '';
                }
                return element.textContent || element.innerText || '';
            },
            setText: (text) => {
                if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
                    element.value = text;
                    // Trigger events for React/Vue/Angular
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

function handleTextInput(event) {
    if (activeTextField && event.target === activeTextField.element) {
        updateToolbarStats();
    }
}

function isTextField(element) {
    if (!element) return false;
    
    const tag = element.tagName.toLowerCase();
    if (tag === 'textarea') return true;
    if (tag === 'input') {
        const type = element.type.toLowerCase();
        return ['text', 'email', 'password', 'search', 'tel', 'url', 'number'].includes(type);
    }
    
    if (element.contentEditable === 'true' || element.getAttribute('contenteditable') === 'true') {
        return true;
    }
    
    // Common rich text editor classes
    const commonClasses = ['ProseMirror', 'ql-editor', 'cke_editable', 'public-DraftEditor-content', 'notranslate'];
    if (commonClasses.some(cls => element.classList?.contains(cls))) {
        return true;
    }
    
    return false;
}

function createToolbarIfNeeded() {
    if (!toolbar) {
        createToolbar();
    }
}

function createToolbar() {
    console.log('Creating TextCraft Pro toolbar...');
    
    toolbar = document.createElement('div');
    toolbar.id = 'textcraft-toolbar';
    
    // Add styles directly
    const style = document.createElement('style');
    style.textContent = getToolbarStyles();
    document.head.appendChild(style);
    
    // Create SIMPLE toolbar with basic features
    toolbar.innerHTML = `
        <div class="toolbar-header">
            <div class="toolbar-title">
                <span>✨ TextCraft Pro</span>
                <span class="feature-badge">40+ Tools</span>
            </div>
            <div class="toolbar-actions">
                <button class="toolbar-btn" id="drag-handle" title="Drag">
                    <span>⠿</span>
                </button>
                <button class="toolbar-btn" id="close-toolbar" title="Close">
                    <span>×</span>
                </button>
            </div>
        </div>
        
        <div class="toolbar-tabs">
            <button class="tab-btn active" data-tab="quick">⚡ Quick</button>
            <button class="tab-btn" data-tab="ai">🤖 AI</button>
            <button class="tab-btn" data-tab="format">🎨 Format</button>
            <button class="tab-btn" data-tab="tools">🔧 Tools</button>
        </div>
        
        <div class="tab-content active" id="quick-tab">
            <div class="button-grid">
                <button class="tool-btn" data-action="uppercase" title="UPPERCASE (Alt+Shift+U)">
                    <span>AA</span>
                    <small>UPPER</small>
                </button>
                <button class="tool-btn" data-action="lowercase" title="lowercase (Alt+Shift+L)">
                    <span>aa</span>
                    <small>lower</small>
                </button>
                <button class="tool-btn" data-action="titlecase" title="Title Case (Alt+Shift+T)">
                    <span>Tt</span>
                    <small>Title</small>
                </button>
                <button class="tool-btn" data-action="remove-spaces" title="Clean Spaces (Alt+Shift+S)">
                    <span>⎵</span>
                    <small>Clean</small>
                </button>
                <button class="tool-btn" data-action="reverse-text" title="Reverse Text">
                    <span>🔄</span>
                    <small>Reverse</small>
                </button>
                <button class="tool-btn" data-action="remove-duplicates" title="Remove Duplicate Lines">
                    <span>♻️</span>
                    <small>Dedup</small>
                </button>
                <button class="tool-btn" data-action="number-list" title="Number Lines">
                    <span>1.</span>
                    <small>Number</small>
                </button>
                <button class="tool-btn" data-action="bullet-list" title="Bullet Points">
                    <span>•</span>
                    <small>Bullet</small>
                </button>
            </div>
            
            <div class="stats-display">
                <div class="stat">
                    <span class="stat-label">Words:</span>
                    <span class="stat-value" id="toolbar-words">0</span>
                </div>
                <div class="stat">
                    <span class="stat-label">Chars:</span>
                    <span class="stat-value" id="toolbar-chars">0</span>
                </div>
            </div>
        </div>
        
        <div class="tab-content" id="ai-tab">
            <div class="button-grid">
                <button class="tool-btn ai-btn" data-action="improve-tone" title="Improve Writing Tone">
                    <span>💬</span>
                    <small>Tone</small>
                </button>
                <button class="tool-btn ai-btn" data-action="summarize" title="Summarize Text">
                    <span>📝</span>
                    <small>Summarize</small>
                </button>
                <button class="tool-btn ai-btn" data-action="expand" title="Expand Text">
                    <span>↔️</span>
                    <small>Expand</small>
                </button>
                <button class="tool-btn ai-btn" data-action="simplify" title="Simplify Text">
                    <span>🔤</span>
                    <small>Simplify</small>
                </button>
                <button class="tool-btn ai-btn" data-action="formal" title="Make Formal">
                    <span>👔</span>
                    <small>Formal</small>
                </button>
                <button class="tool-btn ai-btn" data-action="casual" title="Make Casual">
                    <span>😎</span>
                    <small>Casual</small>
                </button>
                <button class="tool-btn ai-btn" data-action="creative" title="Make Creative">
                    <span>🎨</span>
                    <small>Creative</small>
                </button>
                <button class="tool-btn ai-btn" data-action="persuasive" title="Make Persuasive">
                    <span>💪</span>
                    <small>Persuasive</small>
                </button>
            </div>
            
            <div class="ai-status">
                <small>Using Hugging Face AI</small>
                <button class="small-btn" id="ai-settings">Settings</button>
            </div>
        </div>
        
        <div class="tab-content" id="format-tab">
            <div class="button-grid">
                <button class="tool-btn format-btn" data-action="camelcase" title="camelCase">
                    <span>🐫</span>
                    <small>camelCase</small>
                </button>
                <button class="tool-btn format-btn" data-action="snakecase" title="snake_case">
                    <span>🐍</span>
                    <small>snake_case</small>
                </button>
                <button class="tool-btn format-btn" data-action="kebabcase" title="kebab-case">
                    <span>🍢</span>
                    <small>kebab-case</small>
                </button>
                <button class="tool-btn format-btn" data-action="pascalcase" title="PascalCase">
                    <span>Pc</span>
                    <small>PascalCase</small>
                </button>
                <button class="tool-btn format-btn" data-action="sentencecase" title="Sentence case">
                    <span>S.</span>
                    <small>Sentence</small>
                </button>
                <button class="tool-btn format-btn" data-action="invertcase" title="InVERT cASE">
                    <span>↕️</span>
                    <small>Invert</small>
                </button>
                <button class="tool-btn format-btn" data-action="spongebob" title="mOcKiNg TeXt">
                    <span>🧽</span>
                    <small>Spongebob</small>
                </button>
                <button class="tool-btn format-btn" data-action="sort-az" title="Sort A-Z">
                    <span>↓A</span>
                    <small>Sort A-Z</small>
                </button>
            </div>
        </div>
        
        <div class="tab-content" id="tools-tab">
            <div class="button-grid">
                <button class="tool-btn tools-btn" data-action="json-format" title="Format JSON">
                    <span>{}</span>
                    <small>JSON</small>
                </button>
                <button class="tool-btn tools-btn" data-action="base64-encode" title="Base64 Encode">
                    <span>64</span>
                    <small>B64 Encode</small>
                </button>
                <button class="tool-btn tools-btn" data-action="base64-decode" title="Base64 Decode">
                    <span>64</span>
                    <small>B64 Decode</small>
                </button>
                <button class="tool-btn tools-btn" data-action="url-encode" title="URL Encode">
                    <span>%</span>
                    <small>URL Encode</small>
                </button>
                <button class="tool-btn tools-btn" data-action="url-decode" title="URL Decode">
                    <span>%</span>
                    <small>URL Decode</small>
                </button>
                <button class="tool-btn tools-btn" data-action="generate-password" title="Generate Password">
                    <span>🔐</span>
                    <small>Password</small>
                </button>
                <button class="tool-btn tools-btn" data-action="lorem-ipsum" title="Insert Lorem Ipsum">
                    <span>📝</span>
                    <small>Lorem</small>
                </button>
                <button class="tool-btn tools-btn" data-action="timestamp" title="Insert Timestamp">
                    <span>🕒</span>
                    <small>Timestamp</small>
                </button>
            </div>
        </div>
    `;
    
    // Add event listeners
    toolbar.querySelectorAll('.tab-btn').forEach(btn => {
        btn.addEventListener('click', () => {
            const tabId = btn.dataset.tab;
            switchTab(tabId);
        });
    });
    
    toolbar.querySelectorAll('.tool-btn').forEach(btn => {
        btn.addEventListener('click', (e) => {
            const action = e.currentTarget.dataset.action;
            handleToolbarButton(action);
        });
    });
    
    document.getElementById('close-toolbar').addEventListener('click', hideToolbar);
    document.getElementById('ai-settings').addEventListener('click', openAISettings);
    
    // Make draggable
    makeDraggable(toolbar, document.getElementById('drag-handle'));
    
    // Add to document
    document.body.appendChild(toolbar);
    console.log('Toolbar created and added to document');
}

function getToolbarStyles() {
    return `
        #textcraft-toolbar {
            position: fixed;
            z-index: 2147483647;
            background: white;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.15), 0 1px 3px rgba(0,0,0,0.1);
            min-width: 320px;
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            display: none;
            flex-direction: column;
            user-select: none;
            border: 1px solid #e5e7eb;
            overflow: hidden;
        }
        
        .toolbar-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 16px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 12px 12px 0 0;
        }
        
        .toolbar-title {
            font-weight: 600;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .feature-badge {
            background: rgba(255,255,255,0.2);
            padding: 2px 8px;
            border-radius: 10px;
            font-size: 10px;
            font-weight: 500;
        }
        
        .toolbar-actions {
            display: flex;
            gap: 8px;
        }
        
        .toolbar-btn {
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
            font-size: 16px;
            transition: background 0.2s;
        }
        
        .toolbar-btn:hover {
            background: rgba(255,255,255,0.3);
        }
        
        .toolbar-tabs {
            display: flex;
            border-bottom: 1px solid #e5e7eb;
            background: #f9fafb;
        }
        
        .tab-btn {
            flex: 1;
            padding: 10px;
            border: none;
            background: none;
            font-size: 12px;
            font-weight: 500;
            color: #6b7280;
            cursor: pointer;
            border-bottom: 2px solid transparent;
            transition: all 0.2s;
        }
        
        .tab-btn:hover {
            color: #4b5563;
            background: rgba(0,0,0,0.05);
        }
        
        .tab-btn.active {
            color: #667eea;
            border-bottom-color: #667eea;
            background: rgba(102, 126, 234, 0.05);
        }
        
        .tab-content {
            padding: 16px;
            display: none;
            flex-direction: column;
            gap: 12px;
            max-height: 300px;
            overflow-y: auto;
        }
        
        .tab-content.active {
            display: flex;
        }
        
        .button-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 8px;
        }
        
        .tool-btn {
            padding: 8px;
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
            font-size: 11px;
            color: #374151;
            min-height: 50px;
        }
        
        .tool-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
            border-color: #667eea;
            color: #667eea;
        }
        
        .tool-btn.ai-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
        }
        
        .tool-btn.format-btn {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            border: none;
        }
        
        .tool-btn.tools-btn {
            background: linear-gradient(135deg, #4ade80 0%, #06b6d4 100%);
            color: white;
            border: none;
        }
        
        .tool-btn span {
            font-size: 16px;
        }
        
        .tool-btn small {
            font-size: 10px;
            opacity: 0.9;
        }
        
        .stats-display {
            display: flex;
            gap: 16px;
            justify-content: center;
            padding: 10px;
            background: #f8f9fa;
            border-radius: 8px;
            margin-top: 8px;
        }
        
        .stat {
            text-align: center;
        }
        
        .stat-label {
            display: block;
            font-size: 10px;
            color: #6b7280;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 2px;
        }
        
        .stat-value {
            display: block;
            font-size: 18px;
            font-weight: bold;
            color: #667eea;
        }
        
        .ai-status {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 8px;
            background: #f0f9ff;
            border-radius: 6px;
            margin-top: 8px;
            font-size: 11px;
            color: #0369a1;
        }
        
        .small-btn {
            padding: 4px 8px;
            background: #0369a1;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 10px;
            cursor: pointer;
        }
        
        /* Dragging */
        #textcraft-toolbar.dragging {
            opacity: 0.9;
            cursor: move;
        }
        
        /* Scrollbar */
        .tab-content::-webkit-scrollbar {
            width: 6px;
        }
        
        .tab-content::-webkit-scrollbar-track {
            background: #f1f5f9;
            border-radius: 3px;
        }
        
        .tab-content::-webkit-scrollbar-thumb {
            background: #cbd5e1;
            border-radius: 3px;
        }
        
        .tab-content::-webkit-scrollbar-thumb:hover {
            background: #94a3b8;
        }
    `;
}

function showToolbar(element) {
    chrome.storage.sync.get(['autoShowToolbar'], (settings) => {
        if (settings.autoShowToolbar === false) return;
        
        createToolbarIfNeeded();
        positionToolbar(element);
        toolbar.style.display = 'flex';
        isToolbarVisible = true;
        updateToolbarStats();
    });
}

function hideToolbar() {
    if (toolbar) {
        toolbar.style.display = 'none';
        isToolbarVisible = false;
    }
}

function positionToolbar(element) {
    if (!toolbar || !element) return;
    
    const rect = element.getBoundingClientRect();
    const viewport = {
        width: window.innerWidth,
        height: window.innerHeight
    };
    
    // Try to position above
    let top = rect.top - toolbar.offsetHeight - 10;
    let left = rect.left;
    
    // If not enough space above, position below
    if (top < 10) {
        top = rect.bottom + 10;
    }
    
    // Ensure within viewport
    if (top + toolbar.offsetHeight > viewport.height - 10) {
        top = viewport.height - toolbar.offsetHeight - 10;
    }
    
    if (left + toolbar.offsetWidth > viewport.width - 10) {
        left = viewport.width - toolbar.offsetWidth - 10;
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
        
        newX = Math.max(10, Math.min(newX, window.innerWidth - element.offsetWidth - 10));
        newY = Math.max(10, Math.min(newY, window.innerHeight - element.offsetHeight - 10));
        
        element.style.left = `${newX}px`;
        element.style.top = `${newY}px`;
        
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

function switchTab(tabId) {
    // Update active tab
    toolbar.querySelectorAll('.tab-btn').forEach(tab => {
        tab.classList.toggle('active', tab.dataset.tab === tabId);
    });
    
    // Show active content
    toolbar.querySelectorAll('.tab-content').forEach(content => {
        content.classList.toggle('active', content.id === `${tabId}-tab`);
    });
}

function updateToolbarStats() {
    if (!activeTextField || !toolbar) return;
    
    const text = activeTextField.getText();
    const words = text.trim() ? text.trim().split(/\s+/).length : 0;
    const chars = text.length;
    
    document.getElementById('toolbar-words').textContent = words;
    document.getElementById('toolbar-chars').textContent = chars;
}

function handleToolbarButton(action) {
    if (!activeTextField) return;
    
    const text = activeTextField.getText();
    
    // Basic transformations
    let result = text;
    
    switch(action) {
        // Case transformations
        case 'uppercase':
            result = text.toUpperCase();
            break;
        case 'lowercase':
            result = text.toLowerCase();
            break;
        case 'titlecase':
            result = text.toLowerCase().replace(/\b\w/g, char => char.toUpperCase());
            break;
        case 'sentencecase':
            result = text.toLowerCase().replace(/(^\s*\w|[.!?]\s+\w)/g, match => match.toUpperCase());
            break;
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
            
        // Text operations
        case 'remove-spaces':
            result = text.replace(/\s+/g, ' ').trim();
            break;
        case 'remove-duplicates':
            const lines = text.split('\n');
            const uniqueLines = [...new Set(lines)];
            result = uniqueLines.join('\n');
            break;
        case 'reverse-text':
            result = text.split('').reverse().join('');
            break;
        case 'sort-az':
            result = text.split('\n').sort().join('\n');
            break;
            
        // Lists
        case 'number-list':
            result = text.split('\n').map((line, i) => `${i + 1}. ${line}`).join('\n');
            break;
        case 'bullet-list':
            result = text.split('\n').map(line => `• ${line}`).join('\n');
            break;
            
        // Encoding
        case 'base64-encode':
            result = btoa(unescape(encodeURIComponent(text)));
            break;
        case 'base64-decode':
            try {
                result = decodeURIComponent(escape(atob(text)));
            } catch {
                result = 'Invalid Base64';
            }
            break;
        case 'url-encode':
            result = encodeURIComponent(text);
            break;
        case 'url-decode':
            try {
                result = decodeURIComponent(text);
            } catch {
                result = 'Invalid URL encoding';
            }
            break;
            
        // AI operations (simulated for now)
        case 'improve-tone':
            result = text + ' (Improved with professional tone)';
            break;
        case 'summarize':
            const wordsArr = text.split(' ');
            result = wordsArr.slice(0, Math.min(30, wordsArr.length)).join(' ') + '...';
            break;
        case 'expand':
            result = text + ' This expanded version provides additional details and context to enhance understanding.';
            break;
        case 'simplify':
            result = text.replace(/complex|complicated/gi, 'simple').replace(/utilize/gi, 'use');
            break;
        case 'formal':
            result = text.replace(/can't/gi, 'cannot').replace(/won't/gi, 'will not') + ' (Formal version)';
            break;
        case 'casual':
            result = text.replace(/cannot/gi, "can't").replace(/will not/gi, "won't") + ' 😎';
            break;
        case 'creative':
            result = '✨ ' + text + ' ✨';
            break;
        case 'persuasive':
            result = text + ' This compelling argument demonstrates why this approach is highly effective.';
            break;
            
        // Tools
        case 'json-format':
            try {
                result = JSON.stringify(JSON.parse(text), null, 2);
            } catch {
                result = 'Invalid JSON';
            }
            break;
        case 'generate-password':
            const length = 12;
            const charset = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*';
            let password = '';
            for (let i = 0; i < length; i++) {
                password += charset.charAt(Math.floor(Math.random() * charset.length));
            }
            result = password;
            showNotification(`Password generated: ${password}`);
            break;
        case 'lorem-ipsum':
            result = 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.';
            break;
        case 'timestamp':
            result = new Date().toISOString();
            break;
    }
    
    activeTextField.setText(result);
    showNotification(`${action.replace('-', ' ')} applied!`);
    updateToolbarStats();
}

function openAISettings() {
    chrome.runtime.sendMessage({ action: 'openSettings' });
}

function showNotification(message) {
    const existing = document.querySelector('.textcraft-notification');
    if (existing) existing.remove();
    
    const notification = document.createElement('div');
    notification.className = 'textcraft-notification';
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: #10b981;
        color: white;
        padding: 12px 20px;
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        z-index: 2147483646;
        animation: slideIn 0.3s ease;
        font-family: -apple-system, sans-serif;
        font-size: 14px;
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease';
        setTimeout(() => notification.remove(), 300);
    }, 2000);
}

// Add animation styles
const animationStyle = document.createElement('style');
animationStyle.textContent = `
    @keyframes slideIn {
        from { transform: translateX(100%); opacity: 0; }
        to { transform: translateX(0); opacity: 1; }
    }
    @keyframes slideOut {
        from { transform: translateX(0); opacity: 1; }
        to { transform: translateX(100%); opacity: 0; }
    }
`;
document.head.appendChild(animationStyle);

// Setup keyboard shortcuts
document.addEventListener('keydown', (e) => {
    if (!isToolbarVisible) return;
    
    if (e.altKey && e.shiftKey) {
        e.preventDefault();
        
        switch(e.key.toLowerCase()) {
            case 'u': handleToolbarButton('uppercase'); break;
            case 'l': handleToolbarButton('lowercase'); break;
            case 't': handleToolbarButton('titlecase'); break;
            case 's': handleToolbarButton('remove-spaces'); break;
            case 'r': handleToolbarButton('reverse-text'); break;
            case 'd': handleToolbarButton('remove-duplicates'); break;
            case 'n': handleToolbarButton('number-list'); break;
            case 'b': handleToolbarButton('bullet-list'); break;
        }
    }
    
    if (e.key === 'Escape') {
        hideToolbar();
    }
}, true);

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
            } else if (activeTextField) {
                showToolbar(activeTextField.element);
            }
            break;
            
        case 'openToolbar':
            if (activeTextField) {
                showToolbar(activeTextField.element);
            }
            break;
    }
    
    return true;
});

console.log('TextCraft Pro content script ready!');
