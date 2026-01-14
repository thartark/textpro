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
