document.addEventListener('DOMContentLoaded', async function() {
    await updateStatus();
    await loadSettings();
    setupEventListeners();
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
            document.getElementById('field-status').textContent = 'Click a text field on page';
            document.getElementById('word-count').textContent = '0';
            document.getElementById('char-count').textContent = '0';
        }
    } catch (error) {
        document.getElementById('field-status').textContent = 'Refresh page to activate';
    }
}

async function loadSettings() {
    const settings = await chrome.storage.sync.get([
        'hf_token', 'autoShowToolbar', 'aiModel'
    ]);
    
    document.getElementById('hf-token').value = settings.hf_token || '';
    document.getElementById('ai-model').value = settings.aiModel || 'facebook/bart-large-cnn';
    document.getElementById('auto-show-toolbar').checked = settings.autoShowToolbar !== false;
}

function setupEventListeners() {
    // Toolbar control
    document.getElementById('toggle-toolbar').addEventListener('click', toggleToolbar);
    document.getElementById('show-toolbar').addEventListener('click', showToolbar);
    document.getElementById('hide-toolbar').addEventListener('click', hideToolbar);
    
    // Settings
    document.getElementById('save-token').addEventListener('click', saveSettings);
    document.getElementById('test-token').addEventListener('click', testToken);
    
    document.getElementById('hf-token').addEventListener('input', saveSettings);
    document.getElementById('ai-model').addEventListener('change', saveSettings);
    document.getElementById('auto-show-toolbar').addEventListener('change', saveSettings);
}

async function toggleToolbar() {
    try {
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        await chrome.tabs.sendMessage(tab.id, { action: 'toggleToolbar' });
        showNotification('Toolbar toggled');
        setTimeout(updateStatus, 500);
    } catch (error) {
        showNotification('Go to a webpage first', true);
    }
}

async function showToolbar() {
    try {
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        await chrome.tabs.sendMessage(tab.id, { action: 'openToolbar' });
        showNotification('Toolbar shown');
    } catch (error) {
        showNotification('Refresh the page first', true);
    }
}

async function hideToolbar() {
    try {
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        await chrome.tabs.sendMessage(tab.id, { action: 'toggleToolbar' });
        showNotification('Toolbar hidden');
    } catch (error) {
        showNotification('Toolbar not active', true);
    }
}

async function saveSettings() {
    const settings = {
        hf_token: document.getElementById('hf-token').value.trim(),
        aiModel: document.getElementById('ai-model').value,
        autoShowToolbar: document.getElementById('auto-show-toolbar').checked
    };
    
    await chrome.storage.sync.set(settings);
    showNotification('Settings saved!');
}

async function testToken() {
    const token = document.getElementById('hf-token').value.trim();
    if (!token) {
        showNotification('Enter token first', true);
        return;
    }
    
    showNotification('Testing token...');
    
    try {
        const response = await fetch('https://api-inference.huggingface.co/models/facebook/bart-large-cnn', {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ inputs: 'test' })
        });
        
        if (response.status === 200 || response.status === 503) {
            showNotification('✅ Token is valid!');
        } else if (response.status === 401) {
            showNotification('❌ Invalid token', true);
        } else {
            showNotification('Token test completed');
        }
    } catch (error) {
        showNotification('Network error', true);
    }
}

function showNotification(message, isError = false) {
    const notification = document.createElement('div');
    notification.className = 'notification';
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 10px;
        left: 50%;
        transform: translateX(-50%);
        background: ${isError ? '#ef4444' : '#10b981'};
        color: white;
        padding: 10px 20px;
        border-radius: 8px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        z-index: 10000;
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.remove();
    }, 3000);
}
