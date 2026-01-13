document.addEventListener('DOMContentLoaded', function() {
    console.log('Popup loaded');
    
    // Check token status
    chrome.storage.sync.get(['hf_token'], function(result) {
        const status = document.getElementById('status');
        if (result.hf_token) {
            status.innerHTML = '✅ <strong>AI Ready</strong><br>Hugging Face connected';
            status.style.borderLeftColor = '#10B981';
        } else {
            status.innerHTML = '⚠️ <strong>Add API Token</strong><br>Get free token for AI features';
            status.style.borderLeftColor = '#F59E0B';
        }
    });
    
    // Settings button
    document.getElementById('settingsBtn').addEventListener('click', function() {
        chrome.runtime.openOptionsPage();
        window.close();
    });
    
    // Test button
    document.getElementById('testBtn').addEventListener('click', function() {
        chrome.tabs.query({active: true, currentWindow: true}, function(tabs) {
            if (tabs[0]) {
                chrome.tabs.sendMessage(tabs[0].id, {action: 'showToolbar'})
                    .then(() => {
                        window.close();
                    })
                    .catch(() => {
                        alert('Please refresh the page and try again');
                    });
            }
        });
    });
    
    // Tutorial button
    document.getElementById('tutorialBtn').addEventListener('click', function() {
        chrome.tabs.create({
            url: 'https://github.com/huggingface/token'
        });
    });
});
