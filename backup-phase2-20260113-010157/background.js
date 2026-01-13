// TextCraft Pro - Background Service Worker
// Version 1.0.0

// Listen for extension installation
chrome.runtime.onInstalled.addListener((details) => {
    if (details.reason === 'install') {
        console.log('TextCraft Pro installed');
        
        // Set default settings
        chrome.storage.sync.set({
            'toolbar_position': { x: 100, y: 100 },
            'show_tooltips': true,
            'auto_show_toolbar': true,
            'enable_ai': true
        });
        
        // Open onboarding page
        chrome.tabs.create({
            url: chrome.runtime.getURL('popup.html') + '#onboarding'
        });
    }
});

// Listen for messages from content scripts and popup
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    switch (message.type) {
        case 'OPEN_SETTINGS':
            chrome.runtime.openOptionsPage();
            break;
            
        case 'GET_TOKEN_STATUS':
            chrome.storage.sync.get(['hf_token'], (result) => {
                sendResponse({ hasToken: !!result.hf_token });
            });
            return true; // Keep channel open for async response
            
        case 'VALIDATE_TOKEN':
            validateHuggingFaceToken(message.token)
                .then(isValid => {
                    sendResponse({ valid: isValid });
                })
                .catch(error => {
                    sendResponse({ valid: false, error: error.message });
                });
            return true;
    }
});

// Validate Hugging Face token
async function validateHuggingFaceToken(token) {
    if (!token) return false;
    
    try {
        const response = await fetch('https://api-inference.huggingface.co/models/gpt2', {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${token}`,
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ inputs: 'test' })
        });
        
        // Even if we get an error other than 401, the token is valid
        return response.status !== 401;
    } catch (error) {
        console.error('Token validation error:', error);
        return false;
    }
}

// Keep service worker alive
chrome.runtime.onStartup.addListener(() => {
    console.log('TextCraft Pro starting up');
});

// Handle extension updates
chrome.runtime.onUpdateAvailable.addListener((details) => {
    console.log('Update available:', details.version);
    chrome.runtime.reload();
});
