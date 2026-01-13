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
