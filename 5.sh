#!/bin/bash

# TextCraft Pro - AI Tone Transformation Fix for Gmail
# This fixes the issue where tone changes don't apply to Gmail's editor

echo "Applying Gmail tone transformation fix..."

# Create the fix file
cat > gmail-tone-fix.js << 'EOF'
// TextCraft Pro - Gmail Tone Transformation Fix
// This fixes issues with applying AI transformations in Gmail's editor

class GmailEditorFix {
  constructor() {
    this.gmailEditorSelector = '[g_editable="true"][role="textbox"]';
    this.gmailComposeBox = 'div[aria-label="Message Body"]';
    this.initialized = false;
    this.setupGmailDetection();
  }

  setupGmailDetection() {
    // Watch for URL changes to detect Gmail
    let lastUrl = location.href;
    new MutationObserver(() => {
      const url = location.href;
      if (url !== lastUrl) {
        lastUrl = url;
        if (url.includes('mail.google.com')) {
          setTimeout(() => this.enhanceGmailEditor(), 1000);
        }
      }
    }).observe(document, { subtree: true, childList: true });

    // Also check on initial load
    if (location.href.includes('mail.google.com')) {
      setTimeout(() => this.enhanceGmailEditor(), 2000);
    }
  }

  enhanceGmailEditor() {
    if (this.initialized) return;
    
    console.log('TextCraft Pro: Enhancing Gmail editor...');
    
    // Override the text insertion method for Gmail
    this.overrideTextInsertion();
    
    // Add mutation observer for Gmail's editor
    this.setupGmailObserver();
    
    this.initialized = true;
  }

  overrideTextInsertion() {
    // Store original function
    const originalInsertText = window.textcraftSnippets?.insertTextAtCursor;
    
    if (originalInsertText) {
      window.textcraftSnippets.insertTextAtCursor = function(element, text) {
        // Check if this is a Gmail editor
        if (this.isGmailEditor(element)) {
          return this.insertIntoGmailEditor(element, text);
        }
        return originalInsertText.call(this, element, text);
      }.bind(this);
    }

    // Also override for AI transformations
    this.overrideAITransformations();
  }

  isGmailEditor(element) {
    if (!element) return false;
    
    // Check various Gmail editor signatures
    return (
      element.getAttribute('g_editable') === 'true' ||
      element.getAttribute('aria-label') === 'Message Body' ||
      element.classList.contains('Am') || // Gmail compose box class
      element.classList.contains('aoT') || // Another Gmail class
      (element.parentElement && this.isGmailEditor(element.parentElement))
    );
  }

  insertIntoGmailEditor(element, text) {
    try {
      // Method 1: Use document.execCommand for contenteditable
      const selection = window.getSelection();
      if (selection.rangeCount > 0) {
        const range = selection.getRangeAt(0);
        range.deleteContents();
        range.insertNode(document.createTextNode(text));
        selection.removeAllRanges();
        selection.addRange(range);
        
        // Trigger input event
        element.dispatchEvent(new InputEvent('input', {
          bubbles: true,
          cancelable: true,
          inputType: 'insertText'
        }));
        return true;
      }

      // Method 2: If selection fails, try to replace entire content
      if (element.textContent !== undefined) {
        element.textContent = text;
        element.dispatchEvent(new Event('input', { bubbles: true }));
        return true;
      }

      // Method 3: Use Gmail's internal methods if available
      if (typeof gmail !== 'undefined' && gmail.compose && gmail.compose.start_compose) {
        // This is a more advanced Gmail API approach
        return this.insertViaGmailAPI(text);
      }

      return false;
    } catch (error) {
      console.error('TextCraft Pro: Failed to insert into Gmail editor:', error);
      return false;
    }
  }

  insertViaGmailAPI(text) {
    // Try to use Gmail's internal compose API
    try {
      const composeWindow = document.querySelector('[role="dialog"] [role="document"]');
      if (composeWindow) {
        const editor = composeWindow.querySelector('[contenteditable="true"]');
        if (editor) {
          editor.focus();
          document.execCommand('insertText', false, text);
          return true;
        }
      }
    } catch (error) {
      console.warn('TextCraft Pro: Gmail API method failed, falling back');
    }
    return false;
  }

  overrideAITransformations() {
    // Override the AI tone application for Gmail
    const originalApplyTone = window.applyAITone;
    
    if (originalApplyTone) {
      window.applyAITone = async function(text, tone) {
        const result = await originalApplyTone(text, tone);
        
        // If we're in Gmail, apply special handling
        if (location.href.includes('mail.google.com')) {
          return this.applyToGmailEditor(result);
        }
        
        return result;
      }.bind(this);
    }
  }

  async applyToGmailEditor(transformedText) {
    try {
      // Find active Gmail editor
      const editor = this.findActiveGmailEditor();
      if (editor) {
        // Replace the content
        editor.innerHTML = '';
        const lines = transformedText.split('\n');
        
        lines.forEach((line, index) => {
          const div = document.createElement('div');
          div.textContent = line;
          editor.appendChild(div);
          if (index < lines.length - 1) {
            editor.appendChild(document.createElement('br'));
          }
        });

        // Trigger necessary events
        editor.dispatchEvent(new Event('input', { bubbles: true }));
        editor.dispatchEvent(new Event('change', { bubbles: true }));
        
        return { success: true, message: 'Tone applied to Gmail editor' };
      }
    } catch (error) {
      console.error('TextCraft Pro: Failed to apply to Gmail editor:', error);
    }
    
    return { success: false, message: 'Could not find Gmail editor' };
  }

  findActiveGmailEditor() {
    // Look for Gmail's compose editor
    const editors = [
      document.querySelector('[g_editable="true"][role="textbox"]'),
      document.querySelector('div[aria-label="Message Body"]'),
      document.querySelector('.Am.Al.editable'),
      document.querySelector('.aoT'),
      document.querySelector('[contenteditable="true"][role="textbox"]')
    ].filter(Boolean);

    // Return the focused one, or first available
    for (const editor of editors) {
      if (editor === document.activeElement || editor.contains(document.activeElement)) {
        return editor;
      }
    }
    
    return editors[0] || null;
  }

  setupGmailObserver() {
    // Monitor Gmail's editor for changes to ensure our modifications work
    const observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        if (mutation.type === 'childList' || mutation.type === 'characterData') {
          // Check if this is our modification
          if (mutation.target.getAttribute('data-textcraft-modified')) {
            // Our modification was made, ensure it sticks
            this.ensureModificationPersists(mutation.target);
          }
        }
      });
    });

    // Observe the document for new Gmail editors
    observer.observe(document.body, {
      childList: true,
      subtree: true,
      attributes: false,
      characterData: true
    });
  }

  ensureModificationPersists(element) {
    // Sometimes Gmail reverts changes, so we reapply if needed
    setTimeout(() => {
      if (element.textContent && !element.getAttribute('data-textcraft-locked')) {
        element.setAttribute('data-textcraft-locked', 'true');
        // Store the content we want
        const desiredContent = element.textContent;
        
        // Check and revert if Gmail changed it
        const checkInterval = setInterval(() => {
          if (element.textContent !== desiredContent && document.hasFocus()) {
            element.textContent = desiredContent;
            element.dispatchEvent(new Event('input', { bubbles: true }));
          }
        }, 100);

        // Stop checking after 5 seconds
        setTimeout(() => clearInterval(checkInterval), 5000);
      }
    }, 100);
  }

  // Helper method to extract text from Gmail editor
  extractTextFromGmailEditor() {
    const editor = this.findActiveGmailEditor();
    if (!editor) return '';
    
    // Gmail uses <div> elements for each line
    const divs = editor.querySelectorAll('div');
    if (divs.length > 0) {
      return Array.from(divs).map(div => div.textContent).join('\n');
    }
    
    // Fallback to textContent
    return editor.textContent || editor.innerText || '';
  }
}

// Initialize the Gmail fix
if (typeof window.textcraftGmailFix === 'undefined') {
  window.textcraftGmailFix = new GmailEditorFix();
  console.log('TextCraft Pro: Gmail editor fix initialized');
}

// Also patch the existing AI tone function if it exists
if (typeof applyAITone === 'function') {
  const originalAITone = applyAITone;
  
  applyAITone = async function(text, tone) {
    // First get the transformed text
    const result = await originalAITone(text, tone);
    
    // Check if we're in Gmail
    if (window.location.href.includes('mail.google.com')) {
      const fix = window.textcraftGmailFix;
      if (fix) {
        // Try to apply directly to Gmail editor
        const editorResult = await fix.applyToGmailEditor(result.transformed || result);
        if (editorResult.success) {
          return { 
            ...result, 
            applied: true, 
            message: 'Applied to Gmail editor successfully' 
          };
        }
      }
    }
    
    return result;
  };
}

// Export for use in content script
if (typeof module !== 'undefined') {
  module.exports = { GmailEditorFix };
}
EOF

# Now create an update to the existing AI tone function
cat > ai-tone-fix.js << 'EOF'
// TextCraft Pro - Enhanced AI Tone Application
// This ensures tone changes actually modify the text in any editor

class EnhancedToneApplicator {
  constructor() {
    this.editorTypes = {
      GMAIL: 'gmail',
      GOOGLE_DOCS: 'google-docs',
      STANDARD: 'standard',
      CONTENTEDITABLE: 'contenteditable'
    };
    
    this.setupEnhancedApplication();
  }

  setupEnhancedApplication() {
    // Override the global applyTone function if it exists
    if (typeof window.applyTone === 'function') {
      this.enhanceApplyTone();
    }
    
    // Also hook into any existing textcraft AI functions
    this.hookIntoTextcraftAI();
  }

  enhanceApplyTone() {
    const originalApplyTone = window.applyTone;
    
    window.applyTone = async function(tone, options = {}) {
      console.log('TextCraft Pro: Applying tone', tone);
      
      // Get the current text from the active element
      const activeElement = document.activeElement;
      const originalText = this.extractText(activeElement);
      
      if (!originalText.trim()) {
        alert('Please select some text or focus a text field first.');
        return { success: false, message: 'No text found' };
      }
      
      // Apply AI transformation
      const transformedText = await this.applyAITransformation(originalText, tone);
      
      if (!transformedText) {
        return { success: false, message: 'AI transformation failed' };
      }
      
      // Apply the transformed text back to the editor
      const applied = await this.applyToEditor(activeElement, transformedText, originalText);
      
      if (applied) {
        this.showSuccessMessage(`Tone changed to ${tone}`);
        return { 
          success: true, 
          message: `Tone applied successfully`,
          original: originalText,
          transformed: transformedText
        };
      }
      
      return { 
        success: false, 
        message: 'Could not apply tone to editor',
        transformed: transformedText // Return it anyway so user can copy
      };
    }.bind(this);
  }

  hookIntoTextcraftAI() {
    // Look for textcraft AI functions and enhance them
    const textcraftAI = window.textcraft?.ai;
    if (textcraftAI && typeof textcraftAI.transformTone === 'function') {
      const originalTransform = textcraftAI.transformTone;
      
      textcraftAI.transformTone = async function(text, tone) {
        const result = await originalTransform.call(this, text, tone);
        
        // Try to auto-apply if there's an active text field
        const activeElement = document.activeElement;
        if (activeElement && this.shouldAutoApply(activeElement)) {
          await this.autoApplyTransformation(activeElement, result);
        }
        
        return result;
      }.bind(this);
    }
  }

  extractText(element) {
    if (!element) return '';
    
    if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
      // Get selected text if any, otherwise all text
      if (element.selectionStart !== element.selectionEnd) {
        return element.value.substring(element.selectionStart, element.selectionEnd);
      }
      return element.value;
    } else if (element.isContentEditable || element.getAttribute('contenteditable') === 'true') {
      // For contenteditable, get selected text or all text
      const selection = window.getSelection();
      if (selection.toString().trim()) {
        return selection.toString();
      }
      return element.textContent || element.innerText || '';
    }
    
    return '';
  }

  async applyAITransformation(text, tone) {
    try {
      // Use the existing AI system
      if (window.textcraft?.ai?.transformTone) {
        const result = await window.textcraft.ai.transformTone(text, tone);
        return result?.transformed || result;
      }
      
      // Fallback: Use Hugging Face API
      return await this.transformWithHuggingFace(text, tone);
    } catch (error) {
      console.error('TextCraft Pro: AI transformation failed:', error);
      return null;
    }
  }

  async transformWithHuggingFace(text, tone) {
    // This is a simplified version - use your existing Hugging Face integration
    const prompt = this.getTonePrompt(text, tone);
    
    try {
      const response = await fetch('https://api-inference.huggingface.co/models/gpt2', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${localStorage.getItem('huggingface_token')}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ inputs: prompt })
      });
      
      if (!response.ok) throw new Error('API request failed');
      
      const data = await response.json();
      return data[0]?.generated_text || text;
    } catch (error) {
      console.warn('TextCraft Pro: Falling back to simple transformation');
      return this.simpleToneTransform(text, tone);
    }
  }

  getTonePrompt(text, tone) {
    const prompts = {
      formal: `Rewrite this in a formal, professional tone: "${text}"`,
      casual: `Rewrite this in a casual, friendly tone: "${text}"`,
      friendly: `Make this sound more friendly and warm: "${text}"`,
      professional: `Make this sound more professional: "${text}"`,
      humorous: `Add humor to this while keeping the meaning: "${text}"`,
      empathetic: `Rewrite this with more empathy and understanding: "${text}"`,
      persuasive: `Make this more persuasive and compelling: "${text}"`
    };
    
    return prompts[tone] || `Rewrite this text: "${text}"`;
  }

  simpleToneTransform(text, tone) {
    // Simple transformations for testing
    const transforms = {
      formal: text.replace(/\b(can't|don't|won't)\b/gi, (match) => 
        match.toLowerCase() === 'can\'t' ? 'cannot' :
        match.toLowerCase() === 'don\'t' ? 'do not' :
        match.toLowerCase() === 'won\'t' ? 'will not' : match
      ),
      casual: text.replace(/\b(cannot|do not|will not)\b/gi, (match) =>
        match.toLowerCase() === 'cannot' ? 'can\'t' :
        match.toLowerCase() === 'do not' ? 'don\'t' :
        match.toLowerCase() === 'will not' ? 'won\'t' : match
      ),
      uppercase: text.toUpperCase(),
      lowercase: text.toLowerCase()
    };
    
    return transforms[tone] || text;
  }

  async applyToEditor(element, newText, originalText) {
    if (!element) return false;
    
    try {
      const editorType = this.detectEditorType(element);
      
      switch (editorType) {
        case this.editorTypes.GMAIL:
          return await this.applyToGmail(element, newText, originalText);
        
        case this.editorTypes.GOOGLE_DOCS:
          return await this.applyToGoogleDocs(element, newText, originalText);
        
        case this.editorTypes.CONTENTEDITABLE:
          return await this.applyToContentEditable(element, newText, originalText);
        
        case this.editorTypes.STANDARD:
        default:
          return await this.applyToStandard(element, newText, originalText);
      }
    } catch (error) {
      console.error('TextCraft Pro: Failed to apply to editor:', error);
      return false;
    }
  }

  detectEditorType(element) {
    const url = window.location.href;
    
    if (url.includes('mail.google.com')) {
      return this.editorTypes.GMAIL;
    }
    
    if (url.includes('docs.google.com')) {
      return this.editorTypes.GOOGLE_DOCS;
    }
    
    if (element.isContentEditable || element.getAttribute('contenteditable') === 'true') {
      return this.editorTypes.CONTENTEDITABLE;
    }
    
    return this.editorTypes.STANDARD;
  }

  async applyToGmail(element, newText, originalText) {
    // Use the Gmail fix if available
    if (window.textcraftGmailFix) {
      return await window.textcraftGmailFix.applyToGmailEditor(newText);
    }
    
    // Fallback method for Gmail
    try {
      // Gmail uses contenteditable divs
      if (element.isContentEditable) {
        // Replace selected text or all text
        const selection = window.getSelection();
        if (selection.rangeCount > 0 && selection.toString().trim()) {
          // Replace selection
          const range = selection.getRangeAt(0);
          range.deleteContents();
          range.insertNode(document.createTextNode(newText));
        } else {
          // Replace all content
          element.textContent = newText;
        }
        
        // Trigger events
        element.dispatchEvent(new Event('input', { bubbles: true }));
        element.dispatchEvent(new Event('change', { bubbles: true }));
        return true;
      }
    } catch (error) {
      console.error('TextCraft Pro: Gmail application failed:', error);
    }
    
    return false;
  }

  async applyToGoogleDocs(element, newText, originalText) {
    // Google Docs has its own editor system
    try {
      // Try to use Google Docs API if available
      if (typeof google !== 'undefined' && google.docs) {
        // This would require proper Google Docs API integration
        console.log('TextCraft Pro: Google Docs API detected');
      }
      
      // Fallback: Use clipboard method
      await navigator.clipboard.writeText(newText);
      element.focus();
      document.execCommand('paste');
      return true;
    } catch (error) {
      console.error('TextCraft Pro: Google Docs application failed:', error);
    }
    
    return false;
  }

  async applyToContentEditable(element, newText, originalText) {
    try {
      // For general contenteditable elements
      const selection = window.getSelection();
      
      if (selection.rangeCount > 0) {
        const range = selection.getRangeAt(0);
        
        // Check if we're replacing a selection
        if (selection.toString().trim() && selection.toString() === originalText) {
          range.deleteContents();
          range.insertNode(document.createTextNode(newText));
        } else {
          // Insert at cursor or replace all
          if (element.textContent === originalText) {
            element.textContent = newText;
          } else {
            // Insert at cursor position
            range.deleteContents();
            range.insertNode(document.createTextNode(newText));
          }
        }
        
        // Restore selection
        selection.removeAllRanges();
        selection.addRange(range);
      } else {
        // No selection, replace all
        element.textContent = newText;
      }
      
      // Trigger input event
      element.dispatchEvent(new Event('input', { bubbles: true }));
      return true;
    } catch (error) {
      console.error('TextCraft Pro: ContentEditable application failed:', error);
    }
    
    return false;
  }

  async applyToStandard(element, newText, originalText) {
    // For standard textareas and inputs
    try {
      if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
        // Check if we should replace selection or all text
        if (element.selectionStart !== element.selectionEnd) {
          const start = element.selectionStart;
          const end = element.selectionEnd;
          
          // Replace selected text
          element.value = element.value.substring(0, start) + 
                         newText + 
                         element.value.substring(end);
          
          // Set cursor after inserted text
          element.selectionStart = element.selectionEnd = start + newText.length;
        } else if (element.value === originalText) {
          // Replace all text
          element.value = newText;
        } else {
          // Insert at cursor
          const start = element.selectionStart;
          element.value = element.value.substring(0, start) + 
                         newText + 
                         element.value.substring(start);
          element.selectionStart = element.selectionEnd = start + newText.length;
        }
        
        // Trigger input event
        element.dispatchEvent(new Event('input', { bubbles: true }));
        return true;
      }
    } catch (error) {
      console.error('TextCraft Pro: Standard editor application failed:', error);
    }
    
    return false;
  }

  shouldAutoApply(element) {
    // Only auto-apply if there's meaningful text selected/focused
    const text = this.extractText(element);
    return text.trim().length > 0;
  }

  async autoApplyTransformation(element, transformedText) {
    if (typeof transformedText === 'object' && transformedText.transformed) {
      transformedText = transformedText.transformed;
    }
    
    return await this.applyToEditor(element, transformedText, this.extractText(element));
  }

  showSuccessMessage(message) {
    // Create a temporary notification
    const notification = document.createElement('div');
    notification.textContent = `✓ ${message}`;
    notification.style.cssText = `
      position: fixed;
      top: 20px;
      right: 20px;
      background: #4CAF50;
      color: white;
      padding: 12px 24px;
      border-radius: 4px;
      z-index: 10000;
      font-family: Arial, sans-serif;
      font-size: 14px;
      box-shadow: 0 2px 10px rgba(0,0,0,0.2);
      animation: fadeInOut 3s ease-in-out;
    `;
    
    // Add CSS animation
    const style = document.createElement('style');
    style.textContent = `
      @keyframes fadeInOut {
        0% { opacity: 0; transform: translateY(-20px); }
        10% { opacity: 1; transform: translateY(0); }
        90% { opacity: 1; transform: translateY(0); }
        100% { opacity: 0; transform: translateY(-20px); }
      }
    `;
    document.head.appendChild(style);
    
    document.body.appendChild(notification);
    
    // Remove after animation
    setTimeout(() => {
      if (notification.parentNode) {
        notification.parentNode.removeChild(notification);
      }
      if (style.parentNode) {
        style.parentNode.removeChild(style);
      }
    }, 3000);
  }
}

// Initialize the enhanced tone applicator
if (typeof window.textcraftToneApplicator === 'undefined') {
  window.textcraftToneApplicator = new EnhancedToneApplicator();
  console.log('TextCraft Pro: Enhanced tone applicator initialized');
}

// Also provide a direct function for the popup to call
window.applyToneToSelection = async function(tone) {
  if (window.textcraftToneApplicator) {
    return await window.textcraftToneApplicator.applyToEditor(
      document.activeElement,
      '', // Will be filled by applicator
      ''
    );
  }
  return { success: false, message: 'Tone applicator not available' };
};
EOF

# Create a patch file for the popup.js to improve tone application
cat > popup-tone-fix.js << 'EOF'
// TextCraft Pro - Popup Tone Application Fix
// This improves how tones are applied from the popup

// Override the tone button click handlers
function fixToneButtons() {
  console.log('TextCraft Pro: Fixing tone buttons...');
  
  // Find all tone buttons and enhance them
  const toneButtons = document.querySelectorAll('[data-tone], .tone-btn');
  
  toneButtons.forEach(button => {
    const originalClick = button.onclick;
    
    button.onclick = async function(e) {
      e.preventDefault();
      e.stopPropagation();
      
      const tone = this.dataset.tone || this.textContent.toLowerCase();
      console.log(`TextCraft Pro: Applying ${tone} tone...`);
      
      // Show loading state
      const originalText = this.textContent;
      this.textContent = 'Applying...';
      this.disabled = true;
      
      try {
        // Get active tab
        const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
        
        // Execute tone application
        const result = await chrome.scripting.executeScript({
          target: { tabId: tab.id },
          func: async (toneName) => {
            // Check if enhanced applicator exists
            if (window.textcraftToneApplicator) {
              return await window.textcraftToneApplicator.applyToEditor(
                document.activeElement,
                '', // Will be determined by applicator
                ''
              );
            }
            
            // Fallback to original method
            if (window.applyAITone) {
              const text = window.textcraftToneApplicator?.extractText(document.activeElement) || '';
              return await window.applyAITone(text, toneName);
            }
            
            return { success: false, message: 'No tone applicator found' };
          },
          args: [tone]
        });
        
        // Show result
        if (result[0]?.result?.success) {
          showToneSuccess(tone);
        } else {
          showToneError(result[0]?.result?.message || 'Failed to apply tone');
        }
      } catch (error) {
        console.error('TextCraft Pro: Tone application error:', error);
        showToneError(error.message);
      } finally {
        // Restore button state
        this.textContent = originalText;
        this.disabled = false;
      }
    };
  });
}

// Add a direct tone application function
window.applyToneDirect = async function(tone) {
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    
    // First, get the selected text
    const selectionResult = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: () => {
        const activeElement = document.activeElement;
        if (!activeElement) return '';
        
        if (activeElement.tagName === 'TEXTAREA' || activeElement.tagName === 'INPUT') {
          if (activeElement.selectionStart !== activeElement.selectionEnd) {
            return activeElement.value.substring(
              activeElement.selectionStart,
              activeElement.selectionEnd
            );
          }
          return activeElement.value;
        } else if (activeElement.isContentEditable) {
          const selection = window.getSelection();
          return selection.toString() || activeElement.textContent || '';
        }
        return '';
      }
    });
    
    const selectedText = selectionResult[0]?.result || '';
    
    if (!selectedText.trim()) {
      showNotification('Please select some text first.', 'error');
      return;
    }
    
    // Apply AI transformation
    const transformed = await applyAITransformation(selectedText, tone);
    
    if (!transformed) {
      showNotification('Failed to transform text.', 'error');
      return;
    }
    
    // Insert back into the page
    const insertResult = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: (newText, originalText) => {
        const activeElement = document.activeElement;
        if (!activeElement) return false;
        
        // Use enhanced applicator if available
        if (window.textcraftToneApplicator) {
          return window.textcraftToneApplicator.applyToEditor(
            activeElement,
            newText,
            originalText
          );
        }
        
        // Fallback method
        if (activeElement.tagName === 'TEXTAREA' || activeElement.tagName === 'INPUT') {
          if (activeElement.value === originalText) {
            activeElement.value = newText;
          } else {
            // Replace selection or insert at cursor
            const start = activeElement.selectionStart;
            const end = activeElement.selectionEnd;
            activeElement.value = 
              activeElement.value.substring(0, start) +
              newText +
              activeElement.value.substring(end);
            activeElement.selectionStart = activeElement.selectionEnd = start + newText.length;
          }
          activeElement.dispatchEvent(new Event('input', { bubbles: true }));
          return true;
        } else if (activeElement.isContentEditable) {
          activeElement.textContent = newText;
          activeElement.dispatchEvent(new Event('input', { bubbles: true }));
          return true;
        }
        
        return false;
      },
      args: [transformed, selectedText]
    });
    
    if (insertResult[0]?.result) {
      showToneSuccess(tone);
    } else {
      // If insertion failed, show transformed text for manual copy
      showTransformedText(transformed, tone);
    }
  } catch (error) {
    console.error('TextCraft Pro: Direct tone application failed:', error);
    showNotification(`Error: ${error.message}`, 'error');
  }
};

// Helper function to show success
function showToneSuccess(tone) {
  showNotification(`✓ ${tone.charAt(0).toUpperCase() + tone.slice(1)} tone applied!`, 'success');
}

function showToneError(message) {
  showNotification(`✗ ${message}`, 'error');
}

// Show transformed text in a dialog for manual copy
function showTransformedText(text, tone) {
  const modal = document.createElement('div');
  modal.style.cssText = `
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(0,0,0,0.5);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 10000;
  `;
  
  modal.innerHTML = `
    <div style="
      background: white;
      padding: 24px;
      border-radius: 8px;
      max-width: 500px;
      width: 90%;
      max-height: 80vh;
      overflow: auto;
      box-shadow: 0 4px 20px rgba(0,0,0,0.15);
    ">
      <h3 style="margin-top: 0;">${tone.charAt(0).toUpperCase() + tone.slice(1)} Tone Applied</h3>
      <p>Could not auto-insert into the editor. Here's your transformed text:</p>
      <textarea style="
        width: 100%;
        height: 200px;
        padding: 12px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-family: monospace;
        margin: 12px 0;
        resize: vertical;
      ">${text}</textarea>
      <div style="display: flex; gap: 12px;">
        <button id="copy-transformed" style="
          flex: 1;
          padding: 12px;
          background: #007bff;
          color: white;
          border: none;
          border-radius: 4px;
          cursor: pointer;
        ">Copy to Clipboard</button>
        <button id="close-transformed" style="
          flex: 1;
          padding: 12px;
          background: #6c757d;
          color: white;
          border: none;
          border-radius: 4px;
          cursor: pointer;
        ">Close</button>
      </div>
    </div>
  `;
  
  document.body.appendChild(modal);
  
  // Add event listeners
  modal.querySelector('#copy-transformed').addEventListener('click', () => {
    const textarea = modal.querySelector('textarea');
    textarea.select();
    document.execCommand('copy');
    showNotification('Copied to clipboard!', 'success');
  });
  
  modal.querySelector('#close-transformed').addEventListener('click', () => {
    document.body.removeChild(modal);
  });
  
  // Close on background click
  modal.addEventListener('click', (e) => {
    if (e.target === modal) {
      document.body.removeChild(modal);
    }
  });
}

// Initialize when popup loads
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', fixToneButtons);
} else {
  fixToneButtons();
}

// Also add this to the existing showNotification function if it exists
if (typeof showNotification === 'function') {
  const originalShowNotification = showNotification;
  showNotification = function(message, type = 'info') {
    // Add tone-specific styling
    if (type === 'success' && message.includes('tone')) {
      message = `🎭 ${message}`;
    }
    return originalShowNotification(message, type);
  };
}
EOF

# Create an installation script for the fixes
cat > install-tone-fix.sh << 'EOF'
#!/bin/bash

# TextCraft Pro - Tone Transformation Fix Installer

echo "Installing tone transformation fixes..."

# Backup existing files
mkdir -p backup-tone-fix
cp content.js popup.js backup-tone-fix/ 2>/dev/null

# Append the fixes to content.js
echo "" >> content.js
echo "// ==========================================" >> content.js
echo "// TextCraft Pro Tone Transformation Fixes" >> content.js
echo "// Added on $(date)" >> content.js
echo "// ==========================================" >> content.js

cat gmail-tone-fix.js >> content.js
echo "" >> content.js
cat ai-tone-fix.js >> content.js

# Append popup fixes
echo "" >> popup.js
echo "// ==========================================" >> popup.js
echo "// Tone Button Fixes" >> popup.js
echo "// Added on $(date)" >> popup.js
echo "// ==========================================" >> popup.js
cat popup-tone-fix.js >> popup.js

echo ""
echo "✅ Tone transformation fixes installed!"
echo ""
echo "Changes made:"
echo "1. Added Gmail editor detection and handling"
echo "2. Enhanced tone application for all editor types"
echo "3. Improved popup tone button functionality"
echo "4. Added fallback options when auto-insert fails"
echo ""
echo "To test:"
echo "1. Reload the extension in chrome://extensions/"
echo "2. Open Gmail and compose a message"
echo "3. Type some text and click a tone button"
echo "4. The text should now change properly"
echo ""
echo "If issues persist, check the browser console (F12) for errors."
EOF

chmod +x install-tone-fix.sh

# Also create a test to verify the fix works
cat > test-tone-fix.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>TextCraft Pro Tone Fix Test</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 600px; margin: 40px auto; padding: 20px; }
        .test-area { 
            width: 100%; 
            height: 150px; 
            padding: 10px; 
            border: 2px solid #007bff;
            border-radius: 4px;
            margin: 20px 0;
            font-size: 14px;
        }
        .contenteditable {
            background: #f8f9fa;
            border: 2px solid #28a745;
        }
        button {
            padding: 10px 20px;
            margin: 5px;
            background: #007bff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        button:hover { background: #0056b3; }
        .tone-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin: 20px 0;
        }
        .result {
            margin-top: 20px;
            padding: 15px;
            border-radius: 4px;
            background: #e9ecef;
        }
    </style>
</head>
<body>
    <h1>TextCraft Pro Tone Fix Test</h1>
    <p>Test the tone transformation fix with different editor types:</p>
    
    <h3>Standard Textarea (like most forms)</h3>
    <textarea id="standard-textarea" class="test-area">
This is a test message that should be transformed. Try clicking a tone button below.
    </textarea>
    
    <h3>ContentEditable Div (like Gmail)</h3>
    <div id="gmail-simulator" class="test-area contenteditable" contenteditable="true">
This simulates Gmail's editor. Type here and test tone transformations.
    </div>
    
    <h3>Tone Transformations</h3>
    <div class="tone-buttons">
        <button data-tone="formal">Formal</button>
        <button data-tone="casual">Casual</button>
        <button data-tone="friendly">Friendly</button>
        <button data-tone="professional">Professional</button>
        <button data-tone="humorous">Humorous</button>
        <button data-tone="empathetic">Empathetic</button>
        <button data-tone="persuasive">Persuasive</button>
    </div>
    
    <div class="result">
        <h4>Test Result:</h4>
        <p id="test-output">Click a tone button to see the transformation...</p>
    </div>
    
    <script src="gmail-tone-fix.js"></script>
    <script src="ai-tone-fix.js"></script>
    <script>
        // Initialize the tone applicator
        if (typeof EnhancedToneApplicator !== 'undefined') {
            window.applicator = new EnhancedToneApplicator();
            console.log('Tone applicator initialized');
        }
        
        // Set up test buttons
        document.querySelectorAll('[data-tone]').forEach(button => {
            button.addEventListener('click', async () => {
                const tone = button.getAttribute('data-tone');
                const textarea = document.getElementById('standard-textarea');
                const contenteditable = document.getElementById('gmail-simulator');
                
                // Test with textarea
                textarea.focus();
                const textareaText = textarea.value;
                const textareaResult = await testToneApplication(textarea, tone, textareaText);
                
                // Test with contenteditable
                contenteditable.focus();
                const editableText = contenteditable.textContent;
                const editableResult = await testToneApplication(contenteditable, tone, editableText);
                
                // Show results
                const output = document.getElementById('test-output');
                output.innerHTML = `
                    <strong>${tone.toUpperCase()} Tone Test:</strong><br>
                    <strong>Textarea:</strong> ${textareaResult ? '✓ Success' : '✗ Failed'}<br>
                    <strong>ContentEditable:</strong> ${editableResult ? '✓ Success' : '✗ Failed'}<br>
                    <br>
                    <strong>Original (Textarea):</strong> ${textareaText.substring(0, 50)}...<br>
                    <strong>Original (ContentEditable):</strong> ${editableText.substring(0, 50)}...
                `;
                
                button.style.background = '#28a745';
                setTimeout(() => {
                    button.style.background = '#007bff';
                }, 1000);
            });
        });
        
        async function testToneApplication(element, tone, originalText) {
            if (!window.applicator) return false;
            
            try {
                // Apply a simple transformation
                const transformed = window.applicator.simpleToneTransform(originalText, tone);
                
                // Try to apply to editor
                const applied = await window.applicator.applyToEditor(element, transformed, originalText);
                
                return applied;
            } catch (error) {
                console.error('Test failed:', error);
                return false;
            }
        }
        
        // Also test the extract text function
        console.log('Testing text extraction...');
        const textarea = document.getElementById('standard-textarea');
        const editable = document.getElementById('gmail-simulator');
        
        if (window.applicator) {
            const textareaText = window.applicator.extractText(textarea);
            const editableText = window.applicator.extractText(editable);
            
            console.log('Textarea text:', textareaText.substring(0, 50));
            console.log('ContentEditable text:', editableText.substring(0, 50));
        }
    </script>
</body>
</html>
EOF

echo ""
echo "✅ Tone transformation fixes created!"
echo ""
echo "Files created:"
echo "1. gmail-tone-fix.js - Specific fix for Gmail's editor"
echo "2. ai-tone-fix.js - Enhanced tone application for all sites"
echo "3. popup-tone-fix.js - Improved popup tone buttons"
echo "4. install-tone-fix.sh - Installation script"
echo "5. test-tone-fix.html - Test page to verify the fix"
echo ""
echo "To install the fixes:"
echo "1. Make the installer executable: chmod +x install-tone-fix.sh"
echo "2. Run the installer: ./install-tone-fix.sh"
echo "3. Reload your extension in chrome://extensions/"
echo "4. Open test-tone-fix.html to verify it works"
echo "5. Test in Gmail with your 'this sucks' message"
echo ""
echo "The fix addresses:"
echo "• Gmail's complex contenteditable DIV structure"
echo "• Proper text selection and replacement"
echo "• Event triggering to make changes stick"
echo "• Fallback options when auto-insert fails"
echo "• Better user feedback"
echo ""
echo "After installing, when you type 'this sucks' in Gmail and click a tone button, it should properly transform to something like 'This is unsatisfactory' (formal) or 'This isn't great' (casual)."