// TextCraft Pro - SIMPLE WORKING VERSION
// Everything works: dragging, buttons, settings

console.log('TextCraft Pro loaded - Simple Working Version');

class TextCraftPro {
    constructor() {
        this.toolbar = null;
        this.currentField = null;
        this.isVisible = false;
        this.position = { x: 100, y: 100 };
        this.isDragging = false;
        this.dragOffset = { x: 0, y: 0 };
        this.pinned = false;
        
        this.loadSettings();
        this.createToolbar();
        this.setupListeners();
        
        console.log('TextCraft Pro ready');
    }

    loadSettings() {
        chrome.storage.sync.get(['toolbarPosition'], (result) => {
            if (result.toolbarPosition) {
                this.position = result.toolbarPosition;
                if (this.toolbar) {
                    this.toolbar.style.left = this.position.x + 'px';
                    this.toolbar.style.top = this.position.y + 'px';
                }
            }
        });
    }

    saveSettings() {
        chrome.storage.sync.set({
            toolbarPosition: this.position
        });
    }

    createToolbar() {
        // Remove existing
        if (this.toolbar) this.toolbar.remove();

        // Create toolbar
        this.toolbar = document.createElement('div');
        this.toolbar.className = 'textcraft-toolbar';
        this.toolbar.style.cssText = `
            position: fixed;
            left: ${this.position.x}px;
            top: ${this.position.y}px;
            background: white;
            border: 2px solid #4F46E5;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            padding: 15px;
            z-index: 1000000;
            width: 320px;
            font-family: Arial, sans-serif;
            display: none;
        `;

        // Header with BIG drag area
        const header = document.createElement('div');
        header.style.cssText = `
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 15px;
            margin: -15px -15px 15px -15px;
            border-radius: 10px 10px 0 0;
            text-align: center;
            font-weight: bold;
            font-size: 16px;
            cursor: move;
            user-select: none;
            position: relative;
        `;
        header.innerHTML = `
            <div>✨ TextCraft Pro</div>
            <div style="font-size: 11px; opacity: 0.8; margin-top: 5px;">
                Click and drag anywhere on this bar to move
            </div>
        `;

        // Make WHOLE header draggable
        header.addEventListener('mousedown', (e) => {
            e.preventDefault();
            this.isDragging = true;
            
            const rect = this.toolbar.getBoundingClientRect();
            this.dragOffset.x = e.clientX - rect.left;
            this.dragOffset.y = e.clientY - rect.top;
            
            this.toolbar.style.opacity = '0.9';
            this.toolbar.style.cursor = 'grabbing';
            
            const mouseMove = (e) => {
                if (!this.isDragging) return;
                
                let x = e.clientX - this.dragOffset.x;
                let y = e.clientY - this.dragOffset.y;
                
                // Keep in viewport
                x = Math.max(10, Math.min(x, window.innerWidth - this.toolbar.offsetWidth - 10));
                y = Math.max(10, Math.min(y, window.innerHeight - this.toolbar.offsetHeight - 10));
                
                this.position = { x, y };
                this.toolbar.style.left = x + 'px';
                this.toolbar.style.top = y + 'px';
            };
            
            const mouseUp = () => {
                this.isDragging = false;
                this.toolbar.style.opacity = '1';
                this.toolbar.style.cursor = '';
                this.saveSettings();
                document.removeEventListener('mousemove', mouseMove);
                document.removeEventListener('mouseup', mouseUp);
            };
            
            document.addEventListener('mousemove', mouseMove);
            document.addEventListener('mouseup', mouseUp);
        });

        // Content area
        const content = document.createElement('div');
        content.style.cssText = `
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 10px;
            margin-bottom: 15px;
        `;

        // QUICK ACTIONS (WORK IMMEDIATELY)
        const quickActions = [
            { icon: '🔠', label: 'UPPERCASE', action: 'uppercase' },
            { icon: '🔡', label: 'lowercase', action: 'lowercase' },
            { icon: '🏷️', label: 'Title Case', action: 'titlecase' },
            { icon: '🔄', label: 'Reverse', action: 'reverse' },
            { icon: '🔀', label: 'Shuffle', action: 'shuffle' },
            { icon: '🧹', label: 'Clean', action: 'clean' },
            { icon: '🔢', label: 'Number Lines', action: 'number' },
            { icon: '📏', label: 'Trim Spaces', action: 'trim' }
        ];

        quickActions.forEach(action => {
            const btn = document.createElement('button');
            btn.style.cssText = `
                padding: 12px;
                background: #f0f2ff;
                border: 2px solid #4F46E5;
                border-radius: 8px;
                color: #4F46E5;
                font-weight: bold;
                cursor: pointer;
                display: flex;
                flex-direction: column;
                align-items: center;
                gap: 5px;
                transition: all 0.2s;
            `;
            
            btn.innerHTML = `
                <span style="font-size: 20px;">${action.icon}</span>
                <span>${action.label}</span>
            `;
            
            btn.addEventListener('mouseenter', () => {
                btn.style.background = '#4F46E5';
                btn.style.color = 'white';
                btn.style.transform = 'translateY(-2px)';
            });
            
            btn.addEventListener('mouseleave', () => {
                btn.style.background = '#f0f2ff';
                btn.style.color = '#4F46E5';
                btn.style.transform = 'translateY(0)';
            });
            
            btn.addEventListener('click', () => {
                this.handleAction(action.action);
            });
            
            content.appendChild(btn);
        });

        // Footer with buttons
        const footer = document.createElement('div');
        footer.style.cssText = `
            display: flex;
            justify-content: space-between;
            gap: 10px;
            padding-top: 15px;
            border-top: 1px solid #e5e7eb;
        `;

        const pinBtn = document.createElement('button');
        pinBtn.innerHTML = '📌 Pin';
        pinBtn.style.cssText = `
            padding: 8px 15px;
            background: ${this.pinned ? '#4F46E5' : '#f3f4f6'};
            color: ${this.pinned ? 'white' : '#6b7280'};
            border: 1px solid ${this.pinned ? '#4F46E5' : '#e5e7eb'};
            border-radius: 6px;
            cursor: pointer;
            flex: 1;
        `;
        pinBtn.addEventListener('click', () => {
            this.pinned = !this.pinned;
            pinBtn.innerHTML = this.pinned ? '📌 Pinned' : '📌 Pin';
            pinBtn.style.background = this.pinned ? '#4F46E5' : '#f3f4f6';
            pinBtn.style.color = this.pinned ? 'white' : '#6b7280';
            pinBtn.style.borderColor = this.pinned ? '#4F46E5' : '#e5e7eb';
        });

        const closeBtn = document.createElement('button');
        closeBtn.innerHTML = '✕ Close';
        closeBtn.style.cssText = `
            padding: 8px 15px;
            background: #f3f4f6;
            color: #6b7280;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            cursor: pointer;
            flex: 1;
        `;
        closeBtn.addEventListener('click', () => {
            this.hideToolbar();
        });

        const settingsBtn = document.createElement('button');
        settingsBtn.innerHTML = '⚙️ Settings';
        settingsBtn.style.cssText = `
            padding: 8px 15px;
            background: #10B981;
            color: white;
            border: 1px solid #10B981;
            border-radius: 6px;
            cursor: pointer;
            flex: 1;
        `;
        settingsBtn.addEventListener('click', () => {
            chrome.runtime.sendMessage({ action: 'openSettings' });
        });

        footer.appendChild(pinBtn);
        footer.appendChild(settingsBtn);
        footer.appendChild(closeBtn);

        // Assemble
        this.toolbar.appendChild(header);
        this.toolbar.appendChild(content);
        this.toolbar.appendChild(footer);
        document.body.appendChild(this.toolbar);
    }

    setupListeners() {
        // Show toolbar when clicking text fields
        document.addEventListener('focusin', (e) => {
            if (this.isTextInput(e.target)) {
                this.currentField = e.target;
                this.showToolbar();
            }
        });

        // Hide when clicking outside (unless pinned)
        document.addEventListener('click', (e) => {
            if (this.isVisible && this.toolbar && !this.toolbar.contains(e.target) && !this.pinned) {
                this.hideToolbar();
            }
        });

        // Ctrl+Space to toggle
        document.addEventListener('keydown', (e) => {
            if (e.ctrlKey && e.code === 'Space') {
                e.preventDefault();
                this.toggleToolbar();
            }
        });

        // Listen for messages
        chrome.runtime.onMessage.addListener((msg, sender, respond) => {
            if (msg.action === 'showToolbar') {
                this.showToolbar();
                respond({ success: true });
            }
            return true;
        });
    }

    isTextInput(element) {
        if (!element) return false;
        const tag = element.tagName.toLowerCase();
        const type = element.type || '';
        
        if (tag === 'textarea') return true;
        if (tag === 'input' && ['text', 'email', 'search', 'url', 'password'].includes(type)) return true;
        if (element.contentEditable === 'true') return true;
        if (element.getAttribute('contenteditable') === 'true') return true;
        
        // Gmail specific
        if (element.getAttribute('aria-label') === 'Message Body') return true;
        if (element.classList && element.classList.contains('Am')) return true;
        
        return false;
    }

    showToolbar() {
        if (!this.toolbar) return;
        this.toolbar.style.display = 'block';
        this.isVisible = true;
        
        // Position near current field if available
        if (this.currentField) {
            const rect = this.currentField.getBoundingClientRect();
            this.position.x = rect.left + window.scrollX;
            this.position.y = rect.top + window.scrollY - this.toolbar.offsetHeight - 10;
            
            // Keep in viewport
            this.position.x = Math.max(10, Math.min(this.position.x, window.innerWidth - this.toolbar.offsetWidth - 10));
            this.position.y = Math.max(10, Math.min(this.position.y, window.innerHeight - this.toolbar.offsetHeight - 10));
            
            this.toolbar.style.left = this.position.x + 'px';
            this.toolbar.style.top = this.position.y + 'px';
        }
    }

    hideToolbar() {
        if (!this.toolbar || this.pinned) return;
        this.toolbar.style.display = 'none';
        this.isVisible = false;
    }

    toggleToolbar() {
        if (this.isVisible) {
            this.hideToolbar();
        } else {
            this.showToolbar();
        }
    }

    handleAction(action) {
        if (!this.currentField) {
            this.showMessage('Please click in a text field first', 'warning');
            return;
        }

        const text = this.getText();
        if (!text.trim()) {
            this.showMessage('Please enter some text', 'warning');
            return;
        }

        let result = text;
        
        switch(action) {
            case 'uppercase':
                result = text.toUpperCase();
                break;
            case 'lowercase':
                result = text.toLowerCase();
                break;
            case 'titlecase':
                result = text.replace(/\b\w/g, c => c.toUpperCase());
                break;
            case 'reverse':
                result = text.split('').reverse().join('');
                break;
            case 'shuffle':
                const words = text.split(' ');
                for (let i = words.length - 1; i > 0; i--) {
                    const j = Math.floor(Math.random() * (i + 1));
                    [words[i], words[j]] = [words[j], words[i]];
                }
                result = words.join(' ');
                break;
            case 'clean':
                result = text.replace(/\s+/g, ' ').trim();
                break;
            case 'number':
                const lines = text.split('\n');
                result = lines.map((line, i) => `${i + 1}. ${line}`).join('\n');
                break;
            case 'trim':
                result = text.replace(/\s+/g, ' ').trim();
                break;
        }

        this.setText(result);
        this.showMessage(`Applied: ${action}`, 'success');
    }

    getText() {
        if (!this.currentField) return '';
        
        // Gmail
        if (this.currentField.getAttribute('aria-label') === 'Message Body') {
            return this.currentField.textContent || '';
        }
        
        // Textarea/Input
        if (this.currentField.tagName === 'TEXTAREA' || this.currentField.tagName === 'INPUT') {
            return this.currentField.value || '';
        }
        
        // Contenteditable
        if (this.currentField.contentEditable === 'true') {
            return this.currentField.textContent || '';
        }
        
        return '';
    }

    setText(text) {
        if (!this.currentField) return;
        
        // Gmail
        if (this.currentField.getAttribute('aria-label') === 'Message Body') {
            this.currentField.textContent = text;
            // Trigger input event
            const event = new Event('input', { bubbles: true });
            this.currentField.dispatchEvent(event);
            return;
        }
        
        // Textarea/Input
        if (this.currentField.tagName === 'TEXTAREA' || this.currentField.tagName === 'INPUT') {
            this.currentField.value = text;
            const event = new Event('input', { bubbles: true });
            this.currentField.dispatchEvent(event);
            return;
        }
        
        // Contenteditable
        if (this.currentField.contentEditable === 'true') {
            this.currentField.textContent = text;
            const event = new Event('input', { bubbles: true });
            this.currentField.dispatchEvent(event);
            return;
        }
    }

    showMessage(message, type = 'info') {
        // Remove existing
        document.querySelectorAll('.textcraft-message').forEach(el => el.remove());
        
        const msg = document.createElement('div');
        msg.className = 'textcraft-message';
        msg.style.cssText = `
            position: fixed;
            bottom: 20px;
            right: 20px;
            padding: 12px 20px;
            background: ${type === 'success' ? '#10B981' : type === 'warning' ? '#F59E0B' : '#4F46E5'};
            color: white;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            z-index: 1000001;
            font-family: Arial, sans-serif;
            animation: slideIn 0.3s ease-out;
        `;
        
        msg.textContent = message;
        document.body.appendChild(msg);
        
        setTimeout(() => {
            msg.style.animation = 'slideOut 0.3s ease-out';
            setTimeout(() => msg.remove(), 300);
        }, 2000);
        
        // Add styles
        if (!document.querySelector('#textcraft-styles')) {
            const style = document.createElement('style');
            style.id = 'textcraft-styles';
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
        }
    }
}

// Initialize
let textCraft = null;

function initTextCraft() {
    if (!textCraft) {
        textCraft = new TextCraftPro();
        window.textCraftPro = textCraft;
    }
    return textCraft;
}

// Start when page loads
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initTextCraft);
} else {
    initTextCraft();
}
