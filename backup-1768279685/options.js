// TextCraft Pro - Options/Settings Script
document.addEventListener('DOMContentLoaded', function() {
    // Load saved settings
    loadSettings();
    
    // Setup event listeners
    setupEventListeners();
});

function loadSettings() {
    chrome.storage.sync.get([
        'hf_token',
        'ai_model',
        'auto_show_toolbar',
        'enable_keyboard_shortcuts',
        'save_toolbar_position'
    ], function(settings) {
        // API Token
        if (settings.hf_token) {
            document.getElementById('api-token').value = settings.hf_token;
            updateAPIStatus('Token saved', true);
        }
        
        // AI Model
        if (settings.ai_model) {
            document.getElementById('default-model').value = settings.ai_model;
        }
        
        // Checkboxes
        document.getElementById('auto-show-toolbar').checked = 
            settings.auto_show_toolbar !== false; // Default to true
        document.getElementById('enable-keyboard-shortcuts').checked = 
            settings.enable_keyboard_shortcuts !== false; // Default to true
        document.getElementById('save-toolbar-position').checked = 
            settings.save_toolbar_position !== false; // Default to true
    });
}

function setupEventListeners() {
    // Save button
    document.getElementById('save-btn').addEventListener('click', saveSettings);
    
    // Test connection button
    document.getElementById('test-btn').addEventListener('click', testAPIConnection);
    
    // Back link
    document.getElementById('back-link').addEventListener('click', function(e) {
        e.preventDefault();
        window.close(); // Close settings page
    });
    
    // Auto-save when token is pasted (detect hf_ prefix)
    document.getElementById('api-token').addEventListener('input', function() {
        if (this.value.trim().startsWith('hf_')) {
            setTimeout(saveSettings, 1000); // Auto-save after 1 second
        }
    });
}

function saveSettings() {
    const token = document.getElementById('api-token').value.trim();
    const model = document.getElementById('default-model').value;
    
    const settings = {
        hf_token: token,
        ai_model: model,
        auto_show_toolbar: document.getElementById('auto-show-toolbar').checked,
        enable_keyboard_shortcuts: document.getElementById('enable-keyboard-shortcuts').checked,
        save_toolbar_position: document.getElementById('save-toolbar-position').checked
    };
    
    chrome.storage.sync.set(settings, function() {
        showStatus('Settings saved successfully!', 'success');
        updateAPIStatus(token ? 'Token saved' : 'No token set', !!token);
        
        // Also notify content scripts that settings changed
        chrome.runtime.sendMessage({action: 'settingsUpdated', settings: settings});
    });
}

function testAPIConnection() {
    const token = document.getElementById('api-token').value.trim();
    
    if (!token) {
        showStatus('Please enter your Hugging Face API token first', 'error');
        return;
    }
    
    if (!token.startsWith('hf_')) {
        showStatus('Invalid token format. Token should start with "hf_"', 'error');
        return;
    }
    
    showStatus('Testing connection to Hugging Face API...', 'info');
    
    // Simple test API call
    fetch('https://api-inference.huggingface.co/models/gpt2', {
        method: 'POST',
        headers: {
            'Authorization': `Bearer ${token}`,
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({inputs: 'test'})
    })
    .then(response => {
        if (response.status === 401) {
            throw new Error('Invalid API token');
        } else if (response.status === 429) {
            throw new Error('Rate limit exceeded');
        } else if (!response.ok) {
            throw new Error(`API error: ${response.status}`);
        }
        return response.json();
    })
    .then(data => {
        showStatus('✅ Connection successful! Your API token is valid.', 'success');
        updateAPIStatus('Connected', true);
    })
    .catch(error => {
        if (error.message.includes('Failed to fetch')) {
            showStatus('❌ Network error. Please check your internet connection.', 'error');
        } else {
            showStatus(`❌ ${error.message}`, 'error');
        }
        updateAPIStatus('Connection failed', false);
    });
}

function showStatus(message, type) {
    const statusEl = document.getElementById('status-message');
    statusEl.textContent = message;
    statusEl.className = 'status-message ' + type;
    
    // Auto-hide success messages after 5 seconds
    if (type === 'success') {
        setTimeout(() => {
            statusEl.className = 'status-message';
            statusEl.textContent = '';
        }, 5000);
    }
}

function updateAPIStatus(text, isConnected) {
    const apiStatusEl = document.getElementById('api-status');
    const apiStatusText = document.getElementById('api-status-text');
    
    apiStatusText.textContent = text;
    apiStatusEl.style.display = 'block';
    apiStatusEl.style.background = isConnected ? '#d1fae5' : '#fef3c7';
    apiStatusEl.style.color = isConnected ? '#065f46' : '#92400e';
}
