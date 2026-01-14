// TextCraft Pro - Phase 3 Updates

// Tab switching for new tabs
document.getElementById('templates-tab-btn').addEventListener('click', () => {
  switchTab('templates');
  loadSnippets();
});

document.getElementById('history-tab-btn').addEventListener('click', () => {
  switchTab('history');
  loadHistory();
});

// Templates & Snippets functionality
async function loadSnippets() {
  const snippetsList = document.getElementById('snippets-list');
  snippetsList.innerHTML = '<div class="loading">Loading snippets...</div>';
  
  try {
    const snippetsManager = window.textcraftSnippets;
    const snippets = Array.from(snippetsManager.snippets.values());
    
    if (snippets.length === 0) {
      snippetsList.innerHTML = '<div class="empty-state">No snippets saved yet.</div>';
      return;
    }
    
    const searchTerm = document.getElementById('snippet-search').value.toLowerCase();
    const categoryFilter = document.getElementById('snippet-category').value;
    
    const filteredSnippets = snippets.filter(snippet => {
      const matchesSearch = !searchTerm || 
        snippet.name.toLowerCase().includes(searchTerm) ||
        snippet.content.toLowerCase().includes(searchTerm) ||
        (snippet.tags && snippet.tags.some(tag => tag.toLowerCase().includes(searchTerm)));
      
      const matchesCategory = !categoryFilter || snippet.category === categoryFilter;
      
      return matchesSearch && matchesCategory;
    });
    
    snippetsList.innerHTML = '';
    
    filteredSnippets.forEach(snippet => {
      const item = document.createElement('div');
      item.className = 'snippet-item';
      item.innerHTML = `
        <div>
          <div class="snippet-name">${escapeHtml(snippet.name)}</div>
          <div class="snippet-preview">${escapeHtml(snippet.content.substring(0, 50))}${snippet.content.length > 50 ? '...' : ''}</div>
        </div>
        <div>
          <span class="snippet-category">${snippet.category || 'Uncategorized'}</span>
        </div>
      `;
      
      item.addEventListener('click', () => {
        insertSnippet(snippet);
      });
      
      snippetsList.appendChild(item);
    });
  } catch (error) {
    snippetsList.innerHTML = `<div class="error">Error loading snippets: ${error.message}</div>`;
  }
}

async function saveCurrentSnippet() {
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    
    const result = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: () => {
        const activeElement = document.activeElement;
        if (activeElement && (activeElement.tagName === 'TEXTAREA' || 
            activeElement.tagName === 'INPUT' || 
            activeElement.isContentEditable)) {
          
          const text = activeElement.tagName === 'TEXTAREA' || activeElement.tagName === 'INPUT' 
            ? activeElement.value 
            : activeElement.textContent || activeElement.innerText;
          
          return { text, success: true };
        }
        return { text: '', success: false, error: 'No text field focused' };
      }
    });
    
    if (result[0].result.success) {
      const name = prompt('Enter a name for this snippet:');
      if (name) {
        const snippet = {
          name,
          content: result[0].result.text,
          category: prompt('Category (optional):') || 'uncategorized',
          tags: prompt('Tags (comma-separated, optional):')?.split(',').map(tag => tag.trim()) || []
        };
        
        await window.textcraftSnippets.addSnippet(snippet);
        loadSnippets();
        showNotification('Snippet saved successfully!');
      }
    } else {
      showNotification('Please focus a text field first.');
    }
  } catch (error) {
    showNotification(`Error: ${error.message}`);
  }
}

function insertSnippet(snippet) {
  chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
    chrome.tabs.sendMessage(tabs[0].id, {
      action: 'insertSnippet',
      snippet: snippet
    }, (response) => {
      if (response && response.success) {
        showNotification('Snippet inserted!');
      }
    });
  });
}

// Email templates
document.querySelectorAll('.template-card').forEach(button => {
  button.addEventListener('click', async (e) => {
    const templateId = e.currentTarget.dataset.template;
    
    chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
      chrome.tabs.sendMessage(tabs[0].id, {
        action: 'insertEmailTemplate',
        templateId: templateId
      }, (response) => {
        if (response && response.success) {
          showNotification('Template inserted!');
        }
      });
    });
  });
});

// History functionality
async function loadHistory() {
  const timeline = document.getElementById('history-timeline');
  timeline.innerHTML = '<div class="loading">Loading history...</div>';
  
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    
    const result = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: () => {
        if (window.textcraftHistory) {
          const history = window.textcraftHistory.getHistory(window.textcraftHistory.getElementId(document.activeElement));
          return { history, success: true };
        }
        return { history: [], success: false };
      }
    });
    
    if (result[0].result.success) {
      const history = result[0].result.history;
      
      if (history.length === 0) {
        timeline.innerHTML = '<div class="empty-state">No history for this field.</div>';
        return;
      }
      
      timeline.innerHTML = '';
      
      history.forEach(version => {
        const item = document.createElement('div');
        item.className = 'timeline-item';
        item.innerHTML = `
          <div class="timeline-time">${new Date(version.timestamp).toLocaleString()}</div>
          <div class="timeline-preview">${escapeHtml(version.text.substring(0, 100))}${version.text.length > 100 ? '...' : ''}</div>
          <div class="timeline-source">${version.source}</div>
        `;
        
        item.addEventListener('click', () => {
          restoreVersion(version.id);
        });
        
        timeline.appendChild(item);
      });
      
      // Update stats
      document.getElementById('version-count').textContent = history.length;
      document.getElementById('last-saved').textContent = history.length > 0 
        ? new Date(history[0].timestamp).toLocaleTimeString() 
        : 'Never';
    }
  } catch (error) {
    timeline.innerHTML = `<div class="error">Error loading history: ${error.message}</div>`;
  }
}

function restoreVersion(versionId) {
  chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
    chrome.tabs.sendMessage(tabs[0].id, {
      action: 'restoreVersion',
      versionId: versionId
    }, (response) => {
      if (response && response.success) {
        showNotification('Version restored!');
      }
    });
  });
}

// QR Code Generator
document.getElementById('generate-qr').addEventListener('click', async () => {
  const text = document.getElementById('qr-text').value;
  const size = parseInt(document.getElementById('qr-size').value);
  const color = document.getElementById('qr-color').value;
  
  if (!text.trim()) {
    showNotification('Please enter text for the QR code.');
    return;
  }
  
  try {
    const qrCode = await window.textcraftQRCode.generate(text, {
      size: size,
      darkColor: color,
      lightColor: '#FFFFFF'
    });
    
    const preview = document.getElementById('qr-preview');
    preview.innerHTML = `<img src="${qrCode}" alt="QR Code">`;
    
    const downloadBtn = document.getElementById('download-qr');
    downloadBtn.style.display = 'block';
    downloadBtn.onclick = () => {
      window.textcraftQRCode.downloadQRCode(qrCode, 'qrcode.png');
    };
  } catch (error) {
    showNotification(`Error generating QR code: ${error.message}`);
  }
});

// Column Alignment
document.getElementById('align-text').addEventListener('click', async () => {
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  
  const result = await chrome.scripting.executeScript({
    target: { tabId: tab.id },
    func: () => {
      const activeElement = document.activeElement;
      if (activeElement && (activeElement.tagName === 'TEXTAREA' || 
          activeElement.tagName === 'INPUT' || 
          activeElement.isContentEditable)) {
        
        const text = activeElement.tagName === 'TEXTAREA' || activeElement.tagName === 'INPUT' 
          ? activeElement.value 
          : activeElement.textContent || activeElement.innerText;
        
        return { text, success: true };
      }
      return { text: '', success: false };
    }
  });
  
  if (result[0].result.success) {
    const delimiter = document.getElementById('align-delimiter').value;
    const alignment = document.getElementById('align-alignment').value;
    
    const alignedText = window.textcraftColumnAligner.align(result[0].result.text, {
      delimiter: delimiter,
      alignments: alignment,
      minColumnWidth: 10,
      padding: 2
    });
    
    chrome.tabs.sendMessage(tab.id, {
      action: 'replaceText',
      text: alignedText
    });
  }
});

// Code Sandbox
document.getElementById('run-code').addEventListener('click', async () => {
  const code = document.getElementById('sandbox-code').value;
  const language = document.getElementById('sandbox-language').value;
  
  if (!code.trim()) {
    showNotification('Please enter some code to run.');
    return;
  }
  
  try {
    const result = await window.textcraftSandbox.execute(code, language);
    
    const outputDiv = document.getElementById('sandbox-output');
    outputDiv.innerHTML = '';
    
    if (result.success) {
      outputDiv.innerHTML = `<div class="success">Execution successful!</div>`;
      
      if (result.output) {
        const output = document.createElement('div');
        output.className = 'output-text';
        output.textContent = result.output;
        outputDiv.appendChild(output);
      }
    } else {
      outputDiv.innerHTML = `<div class="error">Error: ${result.error}</div>`;
    }
    
    // Update console
    const consoleDiv = document.getElementById('sandbox-console');
    consoleDiv.innerHTML = '';
    
    if (result.console && result.console.length > 0) {
      result.console.forEach(entry => {
        const consoleEntry = document.createElement('div');
        consoleEntry.className = `console-${entry.type}`;
        consoleEntry.textContent = entry.args.map(arg => 
          typeof arg === 'object' ? JSON.stringify(arg) : String(arg)
        ).join(' ');
        consoleDiv.appendChild(consoleEntry);
      });
    }
  } catch (error) {
    const outputDiv = document.getElementById('sandbox-output');
    outputDiv.innerHTML = `<div class="error">Execution error: ${error.message}</div>`;
  }
});

document.getElementById('clear-console').addEventListener('click', () => {
  document.getElementById('sandbox-output').innerHTML = '';
  document.getElementById('sandbox-console').innerHTML = '';
  window.textcraftSandbox.clearConsole();
});

// Utility functions
function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

function showNotification(message, type = 'info') {
  const notification = document.createElement('div');
  notification.className = `notification notification-${type}`;
  notification.textContent = message;
  notification.style.cssText = `
    position: fixed;
    top: 20px;
    right: 20px;
    padding: 10px 20px;
    background: ${type === 'error' ? '#f8d7da' : '#d4edda'};
    color: ${type === 'error' ? '#721c24' : '#155724'};
    border: 1px solid ${type === 'error' ? '#f5c6cb' : '#c3e6cb'};
    border-radius: 4px;
    z-index: 1000;
  `;
  
  document.body.appendChild(notification);
  
  setTimeout(() => {
    notification.remove();
  }, 3000);
}

// Initialize when popup opens
document.addEventListener('DOMContentLoaded', () => {
  // Load default code for sandbox
  const languageSelect = document.getElementById('sandbox-language');
  const codeTextarea = document.getElementById('sandbox-code');
  
  languageSelect.addEventListener('change', () => {
    codeTextarea.value = window.textcraftSandbox.getDefaultCode(languageSelect.value);
  });
  
  // Set initial code
  codeTextarea.value = window.textcraftSandbox.getDefaultCode('javascript');
  
  // Setup snippet search
  document.getElementById('snippet-search').addEventListener('input', loadSnippets);
  document.getElementById('snippet-category').addEventListener('change', loadSnippets);
  
  // Setup buttons
  document.getElementById('save-snippet').addEventListener('click', saveCurrentSnippet);
  document.getElementById('undo-btn').addEventListener('click', () => {
    chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
      chrome.tabs.sendMessage(tabs[0].id, { action: 'undo' });
    });
  });
  
  document.getElementById('redo-btn').addEventListener('click', () => {
    chrome.tabs.query({ active: true, currentWindow: true }, (tabs) => {
      chrome.tabs.sendMessage(tabs[0].id, { action: 'redo' });
    });
  });
});
