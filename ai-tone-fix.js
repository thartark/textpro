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
