document.addEventListener('DOMContentLoaded', function() {
    console.log('Options page loaded');
    
    // Load saved settings
    loadSettings();
    
    // Setup event listeners
    setupEvents();
});

function loadSettings() {
    chrome.storage.sync.get([
        'hf_token',
        'ai_model',
        'auto_show_toolbar',
        'enable_keyboard_shortcuts'
    ], function(settings) {
        document.getElementById('token').value = settings.hf_token || '';
        document.getElementById('model').value = settings.ai_model || 'microsoft/DialoGPT-medium';
        document.getElementById('autoShow').checked = settings.auto_show_toolbar !== false;
        document.getElementById('enableShortcuts').checked = settings.enable_keyboard_shortcuts !== false;
    });
}

function setupEvents() {
    // Save button
    document.getElementById('saveBtn').addEventListener('click', saveSettings);
    
    // Test button
    document.getElementById('testBtn').addEventListener('click', testConnection);
    
    // Back button
    document.getElementById('backBtn').addEventListener('click', function(e) {
        e.preventDefault();
        window.close();
    });
    
    // Auto-save when token is pasted
    document.getElementById('token').addEventListener('blur', function() {
        if (this.value.trim().startsWith('hf_')) {
            setTimeout(saveSettings, 1000);
        }
    });
}

function saveSettings() {
    const token = document.getElementById('token').value.trim();
    const model = document.getElementById('model').value;
    
    const settings = {
        hf_token: token,
        ai_model: model,
        auto_show_toolbar: document.getElementById('autoShow').checked,
        enable_keyboard_shortcuts: document.getElementById('enableShortcuts').checked
    };
    
    chrome.storage.sync.set(settings, function() {
        showStatus('✅ Settings saved successfully!', 'success');
        
        // Notify background script
        chrome.runtime.sendMessage({
            action: 'settingsUpdated',
            settings: settings
        });
    });
}

function testConnection() {
    const token = document.getElementById('token').value.trim();
    
    if (!token) {
        showStatus('❌ Please enter your API token first', 'error');
        return;
    }
    
    if (!token.startsWith('hf_')) {
        showStatus('❌ Invalid token format. Should start with "hf_"', 'error');
        return;
    }
    
    showStatus('🔌 Testing connection...', 'info');
    
    // Simple test request
    fetch('https://api-inference.huggingface.co/models/gpt2', {
        method: 'POST',
        headers: {
            'Authorization': `Bearer ${token}`,
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({ inputs: 'test' })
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
        showStatus('✅ Connection successful! Your token is valid.', 'success');
    })
    .catch(error => {
        showStatus(`❌ ${error.message}`, 'error');
    });
}

function showStatus(message, type) {
    const status = document.getElementById('status');
    status.textContent = message;
    status.className = 'status ' + type;
    
    if (type === 'success') {
        setTimeout(() => {
            status.className = 'status';
            status.textContent = '';
        }, 3000);
    }
}
