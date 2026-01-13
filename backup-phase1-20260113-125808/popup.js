document.addEventListener('DOMContentLoaded', async function() {
    // Update status from current tab
    await updateStatus();
    
    // Load settings
    await loadSettings();
    
    // Setup event listeners
    setupEventListeners();
    
    // Setup AI buttons
    setupAIButtons();
    
    // Setup action buttons
    setupActionButtons();
});

async function updateStatus() {
    try {
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        const response = await chrome.tabs.sendMessage(tab.id, { action: 'getTextStats' });
        
        if (response && response.hasTextField) {
            document.getElementById('field-status').textContent = 'Text field detected ✓';
            document.getElementById('word-count').textContent = response.words;
            document.getElementById('char-count').textContent = response.chars;
        } else {
            document.getElementById('field-status').textContent = 'No active text field detected';
            document.getElementById('word-count').textContent = '0';
            document.getElementById('char-count').textContent = '0';
        }
    } catch (error) {
        // Content script might not be ready
        console.log('Could not get text field status:', error);
    }
}

async function loadSettings() {
    const settings = await chrome.storage.sync.get(['hf_token', 'autoShowToolbar']);
    
    if (settings.hf_token) {
        document.getElementById('hf-token').value = settings.hf_token;
    }
    
    if (settings.autoShowToolbar !== undefined) {
        document.getElementById('auto-show-toolbar').checked = settings.autoShowToolbar;
    }
}

function setupEventListeners() {
    // Save token button
    document.getElementById('save-token').addEventListener('click', async () => {
        const token = document.getElementById('hf-token').value.trim();
        await chrome.storage.sync.set({ hf_token: token });
        showNotification('Token saved successfully!');
    });
    
    // Auto-show toolbar toggle
    document.getElementById('auto-show-toolbar').addEventListener('change', async (e) => {
        await chrome.storage.sync.set({ autoShowToolbar: e.target.checked });
    });
    
    // Refresh button
    document.getElementById('refresh').addEventListener('click', updateStatus);
    
    // Enter key to save token
    document.getElementById('hf-token').addEventListener('keypress', (e) => {
        if (e.key === 'Enter') {
            document.getElementById('save-token').click();
        }
    });
}

function setupAIButtons() {
    const aiButtons = [
        'improve-tone',
        'summarize',
        'expand',
        'simplify'
    ];
    
    aiButtons.forEach(buttonId => {
        document.getElementById(buttonId).addEventListener('click', async () => {
            try {
                // Show loading state
                const button = document.getElementById(buttonId);
                const originalText = button.innerHTML;
                button.classList.add('loading');
                
                // Get current tab and text
                const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
                const response = await chrome.tabs.sendMessage(tab.id, {
                    action: 'aiOperation',
                    operation: buttonId,
                    text: await getCurrentText()
                });
                
                // Remove loading state
                button.classList.remove('loading');
                
                if (response && response.success) {
                    showNotification('Text processed successfully!');
                } else {
                    showNotification(response?.error || 'Operation failed', true);
                }
            } catch (error) {
                console.error('AI operation failed:', error);
                showNotification('Operation failed. Make sure you have a text field selected.', true);
            }
        });
    });
}

function setupActionButtons() {
    const actionButtons = [
        'uppercase',
        'lowercase',
        'titlecase',
        'remove-spaces'
    ];
    
    actionButtons.forEach(buttonId => {
        document.getElementById(buttonId).addEventListener('click', async () => {
            try {
                const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
                const response = await chrome.tabs.sendMessage(tab.id, {
                    action: 'transformText',
                    transform: buttonId
                });
                
                if (response && response.success) {
                    showNotification('Text transformed!');
                    updateStatus();
                } else {
                    showNotification('Failed to transform text', true);
                }
            } catch (error) {
                console.error('Transform failed:', error);
            }
        });
    });
}

async function getCurrentText() {
    try {
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        const response = await chrome.tabs.sendMessage(tab.id, { action: 'getSelectedText' });
        return response?.text || '';
    } catch (error) {
        return '';
    }
}

function showNotification(message, isError = false) {
    // Remove existing notification
    const existing = document.querySelector('.notification');
    if (existing) existing.remove();
    
    // Create new notification
    const notification = document.createElement('div');
    notification.className = 'notification';
    notification.textContent = message;
    notification.style.background = isError ? '#EF4444' : '#10B981';
    
    document.body.appendChild(notification);
    
    // Auto remove after 3 seconds
    setTimeout(() => {
        notification.style.opacity = '0';
        notification.style.transition = 'opacity 0.3s';
        setTimeout(() => notification.remove(), 300);
    }, 3000);
}
