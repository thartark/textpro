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
