// TextCraft Pro - Phase 3 Content Script Updates

// Listen for messages from popup
chrome.runtime.onMessage.addListener((request, sender, sendResponse) => {
  switch (request.action) {
    case 'insertSnippet':
      insertSnippet(request.snippet);
      sendResponse({ success: true });
      break;
      
    case 'insertEmailTemplate':
      insertEmailTemplate(request.templateId);
      sendResponse({ success: true });
      break;
      
    case 'restoreVersion':
      restoreVersion(request.versionId);
      sendResponse({ success: true });
      break;
      
    case 'undo':
      if (window.textcraftHistory) {
        const fieldId = window.textcraftHistory.getElementId(document.activeElement);
        window.textcraftHistory.undo(fieldId);
      }
      sendResponse({ success: true });
      break;
      
    case 'redo':
      if (window.textcraftHistory) {
        const fieldId = window.textcraftHistory.getElementId(document.activeElement);
        window.textcraftHistory.redo(fieldId);
      }
      sendResponse({ success: true });
      break;
      
    case 'replaceText':
      replaceText(request.text);
      sendResponse({ success: true });
      break;
  }
  
  return true; // Keep message channel open for async response
});

function insertSnippet(snippet) {
  const activeElement = document.activeElement;
  if (!activeElement) return;
  
  const processedContent = window.textcraftSnippets.processTemplate(snippet.content);
  window.textcraftSnippets.insertTextAtCursor(activeElement, processedContent);
}

function insertEmailTemplate(templateId) {
  const activeElement = document.activeElement;
  if (!activeElement) return;
  
  const template = window.textcraftEmailTemplates.getTemplate(templateId);
  if (!template) return;
  
  // Try to extract variables from context
  const variables = {};
  
  // Extract name from email if possible
  if (window.location.href.includes('mail.google.com')) {
    const toField = document.querySelector('[name="to"]');
    if (toField) {
      const email = toField.value;
      const nameMatch = email.match(/([^<]+)<([^>]+)>/);
      if (nameMatch) {
        variables.name = nameMatch[1].trim();
      }
    }
  }
  
  const processedContent = window.textcraftEmailTemplates.processTemplate(templateId, variables);
  window.textcraftSnippets.insertTextAtCursor(activeElement, processedContent);
}

function restoreVersion(versionId) {
  const activeElement = document.activeElement;
  if (!activeElement || !window.textcraftHistory) return;
  
  const fieldId = window.textcraftHistory.getElementId(activeElement);
  const version = window.textcraftHistory.getVersion(fieldId, versionId);
  
  if (version) {
    window.textcraftSnippets.insertTextAtCursor(activeElement, version.text);
  }
}

function replaceText(text) {
  const activeElement = document.activeElement;
  if (!activeElement) return;
  
  if (activeElement.tagName === 'TEXTAREA' || activeElement.tagName === 'INPUT') {
    activeElement.value = text;
    activeElement.dispatchEvent(new Event('input', { bubbles: true }));
  } else if (activeElement.isContentEditable) {
    activeElement.textContent = text;
    activeElement.dispatchEvent(new Event('input', { bubbles: true }));
  }
}

// Initialize new features when content script loads
function initializePhase3Features() {
  // Load snippet manager
  const snippetScript = document.createElement('script');
  snippetScript.src = chrome.runtime.getURL('snippets/snippets-manager.js');
  document.head.appendChild(snippetScript);
  
  // Load email templates
  const templateScript = document.createElement('script');
  templateScript.src = chrome.runtime.getURL('templates/email-templates.js');
  document.head.appendChild(templateScript);
  
  // Load history manager
  const historyScript = document.createElement('script');
  historyScript.src = chrome.runtime.getURL('history-manager.js');
  document.head.appendChild(historyScript);
  
  // Load advanced tools
  const qrScript = document.createElement('script');
  qrScript.src = chrome.runtime.getURL('qr-code-generator.js');
  document.head.appendChild(qrScript);
  
  const alignScript = document.createElement('script');
  alignScript.src = chrome.runtime.getURL('column-aligner.js');
  document.head.appendChild(alignScript);
  
  const diffScript = document.createElement('script');
  diffScript.src = chrome.runtime.getURL('text-diff.js');
  document.head.appendChild(diffScript);
  
  const sandboxScript = document.createElement('script');
  sandboxScript.src = chrome.runtime.getURL('code-sandbox.js');
  document.head.appendChild(sandboxScript);
  
  // Wait for scripts to load
  setTimeout(() => {
    console.log('TextCraft Pro Phase 3 features loaded');
  }, 1000);
}

// Check if we should initialize
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initializePhase3Features);
} else {
  initializePhase3Features();
}
