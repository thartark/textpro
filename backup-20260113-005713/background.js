// Background service worker
console.log('TextCraft Pro background loaded');

// Set defaults on install
chrome.runtime.onInstalled.addListener(function(details) {
    console.log('Extension installed:', details.reason);
    
    chrome.storage.sync.get(['hf_token'], function(current) {
        const defaults = {
            ai_model: 'microsoft/DialoGPT-medium',
            auto_show_toolbar: true,
            enable_keyboard_shortcuts: true,
            toolbarPosition: { x: 100, y: 100 }
        };
        
        const toSet = {};
        for (const [key, value] of Object.entries(defaults)) {
            if (current[key] === undefined) {
                toSet[key] = value;
            }
        }
        
        if (Object.keys(toSet).length > 0) {
            chrome.storage.sync.set(toSet);
        }
    });
});

// Handle messages
chrome.runtime.onMessage.addListener(function(message, sender, sendResponse) {
    console.log('Message received:', message);
    
    if (message.action === 'openSettings') {
        chrome.runtime.openOptionsPage();
        sendResponse({ success: true });
    }
    
    return true;
});

// Keep alive
setInterval(() => {
    console.log('TextCraft Pro background active');
}, 300000);
