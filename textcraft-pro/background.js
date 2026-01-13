// TextCraft Pro Background Service

chrome.runtime.onInstalled.addListener((details) => {
    if (details.reason === 'install') {
        console.log('TextCraft Pro installed');
        
        // Set default settings
        chrome.storage.sync.set({
            hf_token: '',
            autoShowToolbar: true,
            toolbarPosition: { x: 100, y: 100 },
            aiModel: 'facebook/bart-large-cnn',
            defaultTab: 'quick',
            theme: 'auto',
            showStats: true
        });
        
        // Open welcome page
        chrome.tabs.create({
            url: chrome.runtime.getURL('welcome.html')
        });
    }
});

// Handle messages
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    if (message.action === 'getSettings') {
        chrome.storage.sync.get([
            'hf_token', 'autoShowToolbar', 'aiModel', 'defaultTab', 'theme', 'showStats'
        ], sendResponse);
        return true;
    }
    
    if (message.action === 'openSettings') {
        chrome.runtime.openOptionsPage();
        return true;
    }
});

// Keep service worker alive
setInterval(() => {
    console.log('TextCraft Pro service active');
}, 30000);
