// TextCraft Pro - Popup Script
document.addEventListener('DOMContentLoaded', function() {
    console.log('Popup loaded');
    
    // Update AI status
    updateAIStatus();
    
    // Setup button event listeners
    setupButtonListeners();
    
    // Check current page status
    checkPageStatus();
});

function updateAIStatus() {
    chrome.storage.sync.get(['hf_token'], function(result) {
        const aiStatus = document.getElementById('ai-status');
        const statusText = document.getElementById('status-text');
        const statusDetails = document.getElementById('status-details');
        
        if (result.hf_token) {
            aiStatus.className = 'ai-connected';
            statusText.textContent = 'AI Connected';
            statusDetails.innerHTML = '✅ Hugging Face API ready. Full AI features enabled.';
        } else {
            aiStatus.className = 'ai-disconnected';
            statusText.textContent = 'AI Disconnected';
            statusDetails.innerHTML = '⚠️ Add your <a href="https://huggingface.co/settings/tokens" target="_blank" style="color: #4F46E5; text-decoration: underline;">Hugging Face token</a> for AI features. Quick actions work offline.';
        }
    });
}

function setupButtonListeners() {
    // Settings button - opens options page
    document.getElementById('settings-btn').addEventListener('click', function() {
        chrome.runtime.openOptionsPage();
        window.close(); // Close popup after clicking
    });
    
    // Test button - shows toolbar on current page
    document.getElementById('test-btn').addEventListener('click', function() {
        chrome.tabs.query({active: true, currentWindow: true}, function(tabs) {
            if (tabs[0]) {
                // Try to send message to content script
                chrome.tabs.sendMessage(tabs[0].id, {action: 'showToolbar'}, function(response) {
                    if (chrome.runtime.lastError) {
                        // Content script might not be loaded yet
                        console.log('Injecting content script...');
                        chrome.scripting.executeScript({
                            target: {tabId: tabs[0].id},
                            files: ['content.js']
                        }, function() {
                            // Now send the message
                            chrome.tabs.sendMessage(tabs[0].id, {action: 'showToolbar'});
                        });
                    }
                });
                window.close();
            }
        });
    });
    
    // Tutorial button - opens tutorial
    document.getElementById('tutorial-btn').addEventListener('click', function() {
        chrome.tabs.create({url: chrome.runtime.getURL('tutorial.html')});
        window.close();
    });
}

function checkPageStatus() {
    chrome.tabs.query({active: true, currentWindow: true}, function(tabs) {
        if (tabs[0]) {
            // Check if content script is active on this page
            chrome.tabs.sendMessage(tabs[0].id, {action: 'ping'}, function(response) {
                if (chrome.runtime.lastError) {
                    // Content script not active on this page
                    document.getElementById('status-details').innerHTML += 
                        '<br><span style="color: #f59e0b;">⚠️ Toolbar may not appear on this page. Try a page with text fields.</span>';
                }
            });
        }
    });
}

// Also listen for storage changes (e.g., when token is added)
chrome.storage.onChanged.addListener(function(changes, namespace) {
    if (changes.hf_token) {
        updateAIStatus();
    }
});
