// TextCraft Pro - Background Service Worker

console.log('TextCraft Pro background service worker started');

// Set default settings on installation
chrome.runtime.onInstalled.addListener(function(details) {
    console.log('Extension installed/updated:', details.reason);
    
    // Set default settings
    chrome.storage.sync.get(['hf_token'], function(currentSettings) {
        const defaults = {
            ai_model: 'microsoft/DialoGPT-medium',
            auto_show_toolbar: true,
            enable_keyboard_shortcuts: true,
            save_toolbar_position: true,
            toolbarPosition: { x: 100, y: 100 }
        };
        
        // Only set defaults if they don't exist
        const settingsToSet = {};
        for (const [key, value] of Object.entries(defaults)) {
            if (currentSettings[key] === undefined) {
                settingsToSet[key] = value;
            }
        }
        
        if (Object.keys(settingsToSet).length > 0) {
            chrome.storage.sync.set(settingsToSet);
            console.log('Default settings set');
        }
    });
    
    // Create context menu items
    createContextMenus();
});

// Handle messages from popup/content scripts
chrome.runtime.onMessage.addListener(function(message, sender, sendResponse) {
    console.log('Background received message:', message);
    
    if (message.action === 'openSettings') {
        chrome.runtime.openOptionsPage();
        sendResponse({success: true});
    }
    else if (message.action === 'getSettings') {
        chrome.storage.sync.get(null, function(settings) {
            sendResponse(settings);
        });
        return true; // Will respond asynchronously
    }
    else if (message.action === 'ping') {
        sendResponse({status: 'alive'});
    }
    
    return true; // Keep message channel open for async responses
});

// Create context menu items
function createContextMenus() {
    // Remove existing menus first
    chrome.contextMenus.removeAll(function() {
        // Create main context menu
        chrome.contextMenus.create({
            id: 'textcraft-main',
            title: 'TextCraft Pro',
            contexts: ['selection', 'editable']
        });
        
        // Add submenus
        chrome.contextMenus.create({
            id: 'textcraft-uppercase',
            parentId: 'textcraft-main',
            title: 'Convert to UPPERCASE',
            contexts: ['selection']
        });
        
        chrome.contextMenus.create({
            id: 'textcraft-lowercase',
            parentId: 'textcraft-main',
            title: 'Convert to lowercase',
            contexts: ['selection']
        });
        
        chrome.contextMenus.create({
            id: 'textcraft-titlecase',
            parentId: 'textcraft-main',
            title: 'Convert to Title Case',
            contexts: ['selection']
        });
        
        chrome.contextMenus.create({
            id: 'textcraft-separator1',
            parentId: 'textcraft-main',
            type: 'separator',
            contexts: ['selection']
        });
        
        chrome.contextMenus.create({
            id: 'textcraft-simplify',
            parentId: 'textcraft-main',
            title: 'AI: Simplify Text',
            contexts: ['selection']
        });
        
        chrome.contextMenus.create({
            id: 'textcraft-grammar',
            parentId: 'textcraft-main',
            title: 'AI: Improve Grammar',
            contexts: ['selection']
        });
    });
}

// Handle context menu clicks
chrome.contextMenus.onClicked.addListener(function(info, tab) {
    console.log('Context menu clicked:', info.menuItemId);
    
    // Send appropriate action to content script
    let action = '';
    switch(info.menuItemId) {
        case 'textcraft-uppercase':
            action = 'upper-case';
            break;
        case 'textcraft-lowercase':
            action = 'lower-case';
            break;
        case 'textcraft-titlecase':
            action = 'title-case';
            break;
        case 'textcraft-simplify':
            action = 'ai-simplify';
            break;
        case 'textcraft-grammar':
            action = 'ai-grammar';
            break;
    }
    
    if (action && tab.id) {
        chrome.tabs.sendMessage(tab.id, {
            action: 'applyTransformation',
            type: action,
            selectedText: info.selectionText
        });
    }
});

// Keep service worker alive with periodic activity
let keepAliveInterval = setInterval(function() {
    console.log('TextCraft Pro background service worker alive');
}, 300000); // Every 5 minutes

// Clean up on shutdown
chrome.runtime.onSuspend.addListener(function() {
    clearInterval(keepAliveInterval);
    console.log('TextCraft Pro background service worker suspending');
});
