// Background service worker for TextCraft Pro
// Handles installation and future features

chrome.runtime.onInstalled.addListener((details) => {
    if (details.reason === 'install') {
        console.log('TextCraft Pro installed');
        
        // Set default settings
        chrome.storage.sync.set({
            hf_token: '',
            autoShowToolbar: true,
            toolbarPosition: { x: 100, y: 100 }
        });
        
        // Open welcome page
        chrome.tabs.create({
            url: chrome.runtime.getURL('welcome.html')
        });
    }
});

// Handle messages from popup/content scripts
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
    if (message.action === 'getSettings') {
        chrome.storage.sync.get(['hf_token', 'autoShowToolbar'], sendResponse);
        return true;
    }
    
    if (message.action === 'callHuggingFace') {
        handleHuggingFaceAPI(message, sendResponse);
        return true;
    }
});

async function handleHuggingFaceAPI(message, sendResponse) {
    try {
        const { text, model, task } = message;
        const settings = await chrome.storage.sync.get(['hf_token']);
        const token = settings.hf_token;
        
        if (!token) {
            sendResponse({
                success: false,
                error: 'No Hugging Face token configured. Please add your token in settings.'
            });
            return;
        }
        
        // For now, simulate API calls for common tasks
        // In Phase 2, we'll implement real API calls
        const result = simulateAIResponse(text, task);
        
        sendResponse({
            success: true,
            result: result
        });
    } catch (error) {
        console.error('Hugging Face API error:', error);
        sendResponse({
            success: false,
            error: error.message
        });
    }
}

function simulateAIResponse(text, task) {
    // Simulate AI responses for Phase 1
    switch(task) {
        case 'improve-tone':
            return text + ' (Improved with professional tone)';
        case 'summarize':
            return text.split(' ').slice(0, 20).join(' ') + '... [Summarized]';
        case 'expand':
            return text + ' Additionally, this expanded version provides more detail and context to better explain the concepts involved.';
        case 'simplify':
            return text.replace(/complex/g, 'simple').replace(/complicated/g, 'easy');
        default:
            return text;
    }
}

// Keep service worker alive
setInterval(() => {
    console.log('TextCraft Pro background service active');
}, 60000);
