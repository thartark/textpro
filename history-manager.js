// TextCraft Pro History Manager
class HistoryManager {
  constructor() {
    this.history = new Map(); // fieldId -> array of versions
    this.currentStates = new Map(); // fieldId -> current state
    this.undoStacks = new Map(); // fieldId -> undo stack
    this.redoStacks = new Map(); // fieldId -> redo stack
    this.autoSaveInterval = 30000; // 30 seconds
    this.maxVersionsPerField = 100;
    
    this.init();
  }

  async init() {
    // Load saved history from storage
    await this.loadHistory();
    
    // Set up auto-save
    this.startAutoSave();
    
    // Set up beforeunload to save current state
    window.addEventListener('beforeunload', () => this.saveAllCurrentStates());
    
    // Listen for text changes
    this.setupTextChangeListeners();
    
    // Set up keyboard shortcuts for undo/redo
    this.setupKeyboardShortcuts();
  }

  async loadHistory() {
    try {
      const data = await chrome.storage.local.get(['textcraftHistory', 'textcraftCurrentStates']);
      
      if (data.textcraftHistory) {
        this.history = new Map(Object.entries(data.textcraftHistory));
      }
      
      if (data.textcraftCurrentStates) {
        this.currentStates = new Map(Object.entries(data.textcraftCurrentStates));
      }
      
      console.log('History loaded:', this.history.size, 'fields with history');
    } catch (error) {
      console.error('Failed to load history:', error);
    }
  }

  async saveHistory() {
    try {
      await chrome.storage.local.set({
        textcraftHistory: Object.fromEntries(this.history),
        textcraftCurrentStates: Object.fromEntries(this.currentStates)
      });
    } catch (error) {
      console.error('Failed to save history:', error);
    }
  }

  async saveAllCurrentStates() {
    // Capture current state of all tracked fields
    for (const [fieldId, element] of this.getTrackedElements()) {
      const text = this.getElementText(element);
      if (text !== '') {
        await this.saveVersion(fieldId, text, 'auto-save-beforeunload');
      }
    }
    await this.saveHistory();
  }

  startAutoSave() {
    setInterval(async () => {
      for (const [fieldId, element] of this.getTrackedElements()) {
        const currentText = this.getElementText(element);
        const savedText = this.currentStates.get(fieldId);
        
        if (currentText !== savedText) {
          await this.saveVersion(fieldId, currentText, 'auto-save');
          this.currentStates.set(fieldId, currentText);
        }
      }
      await this.saveHistory();
    }, this.autoSaveInterval);
  }

  setupTextChangeListeners() {
    // Listen for new text fields being focused
    document.addEventListener('focusin', (e) => {
      if (this.isTextElement(e.target)) {
        this.trackElement(e.target);
      }
    });

    // Listen for input events on already focused elements
    document.addEventListener('input', (e) => {
      if (this.isTextElement(e.target)) {
        this.handleTextChange(e.target);
      }
    });
  }

  setupKeyboardShortcuts() {
    document.addEventListener('keydown', (e) => {
      if ((e.ctrlKey || e.metaKey) && !e.altKey) {
        const activeElement = document.activeElement;
        if (this.isTextElement(activeElement)) {
          const fieldId = this.getElementId(activeElement);
          
          if (e.key === 'z' && !e.shiftKey) {
            e.preventDefault();
            this.undo(fieldId);
          } else if ((e.key === 'z' && e.shiftKey) || e.key === 'y') {
            e.preventDefault();
            this.redo(fieldId);
          }
        }
      }
    });
  }

  isTextElement(element) {
    return element && (
      element.tagName === 'TEXTAREA' ||
      element.tagName === 'INPUT' && element.type === 'text' ||
      element.isContentEditable
    );
  }

  trackElement(element) {
    const fieldId = this.getElementId(element);
    
    if (!this.history.has(fieldId)) {
      this.history.set(fieldId, []);
      this.undoStacks.set(fieldId, []);
      this.redoStacks.set(fieldId, []);
      
      // Save initial state
      const initialText = this.getElementText(element);
      if (initialText) {
        this.saveVersion(fieldId, initialText, 'initial-state');
      }
    }
    
    // Update current state
    this.currentStates.set(fieldId, this.getElementText(element));
  }

  getElementId(element) {
    if (element.id) return element.id;
    
    // Generate unique ID based on element properties
    const path = [];
    let current = element;
    
    while (current && current !== document.body) {
      const tag = current.tagName.toLowerCase();
      const siblings = Array.from(current.parentNode.children).filter(el => el.tagName === current.tagName);
      const index = siblings.indexOf(current) + 1;
      path.unshift(`${tag}:nth-child(${index})`);
      current = current.parentNode;
    }
    
    return path.join(' > ') || `element-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
  }

  getElementText(element) {
    if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
      return element.value;
    } else if (element.isContentEditable) {
      return element.textContent || element.innerText || '';
    }
    return '';
  }

  async handleTextChange(element) {
    const fieldId = this.getElementId(element);
    const currentText = this.getElementText(element);
    const previousText = this.currentStates.get(fieldId);
    
    if (currentText !== previousText) {
      await this.saveVersion(fieldId, currentText, 'user-edit');
      this.currentStates.set(fieldId, currentText);
      
      // Push to undo stack
      if (previousText !== undefined) {
        this.undoStacks.get(fieldId).push(previousText);
        // Clear redo stack when new change is made
        this.redoStacks.set(fieldId, []);
      }
    }
  }

  async saveVersion(fieldId, text, source = 'manual') {
    if (!text && text !== '') return; // Don't save undefined
    
    const history = this.history.get(fieldId) || [];
    const version = {
      id: `v${Date.now()}-${Math.random().toString(36).substr(2, 9)}`,
      text: text,
      timestamp: Date.now(),
      source: source,
      length: text.length,
      wordCount: text.split(/\s+/).filter(w => w.trim()).length
    };

    history.unshift(version);
    
    // Limit number of versions per field
    if (history.length > this.maxVersionsPerField) {
      history.length = this.maxVersionsPerField;
    }
    
    this.history.set(fieldId, history);
    await this.saveHistory();
    
    return version;
  }

  undo(fieldId) {
    const undoStack = this.undoStacks.get(fieldId);
    if (!undoStack || undoStack.length === 0) return null;
    
    const previousText = undoStack.pop();
    const redoStack = this.redoStacks.get(fieldId);
    const currentText = this.currentStates.get(fieldId);
    
    if (currentText !== undefined) {
      redoStack.push(currentText);
    }
    
    this.currentStates.set(fieldId, previousText);
    this.applyTextToElement(fieldId, previousText);
    
    return previousText;
  }

  redo(fieldId) {
    const redoStack = this.redoStacks.get(fieldId);
    if (!redoStack || redoStack.length === 0) return null;
    
    const nextText = redoStack.pop();
    const undoStack = this.undoStacks.get(fieldId);
    const currentText = this.currentStates.get(fieldId);
    
    if (currentText !== undefined) {
      undoStack.push(currentText);
    }
    
    this.currentStates.set(fieldId, nextText);
    this.applyTextToElement(fieldId, nextText);
    
    return nextText;
  }

  applyTextToElement(fieldId, text) {
    // Find element by fieldId (simplified - in real implementation would need better element lookup)
    const elements = document.querySelectorAll('textarea, input[type="text"], [contenteditable="true"]');
    
    for (const element of elements) {
      if (this.getElementId(element) === fieldId) {
        if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
          element.value = text;
        } else if (element.isContentEditable) {
          element.textContent = text;
        }
        
        element.dispatchEvent(new Event('input', { bubbles: true }));
        element.dispatchEvent(new Event('change', { bubbles: true }));
        break;
      }
    }
  }

  getHistory(fieldId) {
    return this.history.get(fieldId) || [];
  }

  getVersion(fieldId, versionId) {
    const history = this.history.get(fieldId);
    if (!history) return null;
    
    return history.find(v => v.id === versionId);
  }

  async exportHistory(format = 'json') {
    const data = {
      version: '1.0',
      exportedAt: new Date().toISOString(),
      fields: Array.from(this.history.entries()).map(([fieldId, versions]) => ({
        fieldId,
        versions: versions.map(v => ({
          id: v.id,
          timestamp: v.timestamp,
          source: v.source,
          length: v.length,
          wordCount: v.wordCount,
          textPreview: v.text.substring(0, 100) + (v.text.length > 100 ? '...' : '')
        }))
      }))
    };

    if (format === 'json') {
      return JSON.stringify(data, null, 2);
    } else if (format === 'csv') {
      return this.convertHistoryToCSV(data);
    }
  }

  convertHistoryToCSV(data) {
    const headers = ['Field ID', 'Version ID', 'Timestamp', 'Source', 'Length', 'Word Count', 'Text Preview'];
    const rows = [];
    
    for (const field of data.fields) {
      for (const version of field.versions) {
        rows.push([
          `"${field.fieldId}"`,
          `"${version.id}"`,
          new Date(version.timestamp).toISOString(),
          `"${version.source}"`,
          version.length,
          version.wordCount,
          `"${version.textPreview.replace(/"/g, '""')}"`
        ].join(','));
      }
    }
    
    return [headers.join(','), ...rows].join('\n');
  }

  async compareVersions(fieldId, versionId1, versionId2) {
    const version1 = this.getVersion(fieldId, versionId1);
    const version2 = this.getVersion(fieldId, versionId2);
    
    if (!version1 || !version2) {
      return null;
    }
    
    return this.diffText(version1.text, version2.text);
  }

  diffText(text1, text2) {
    // Simple diff implementation (in production, use a proper diff library)
    const lines1 = text1.split('\n');
    const lines2 = text2.split('\n');
    
    const diff = [];
    const maxLength = Math.max(lines1.length, lines2.length);
    
    for (let i = 0; i < maxLength; i++) {
      const line1 = lines1[i] || '';
      const line2 = lines2[i] || '';
      
      if (line1 !== line2) {
        diff.push({
          line: i + 1,
          old: line1,
          new: line2,
          type: line1 === '' ? 'added' : line2 === '' ? 'removed' : 'modified'
        });
      }
    }
    
    return {
      added: diff.filter(d => d.type === 'added').length,
      removed: diff.filter(d => d.type === 'removed').length,
      modified: diff.filter(d => d.type === 'modified').length,
      changes: diff
    };
  }

  getTrackedElements() {
    const elements = new Map();
    const allElements = document.querySelectorAll('textarea, input[type="text"], [contenteditable="true"]');
    
    for (const element of allElements) {
      const fieldId = this.getElementId(element);
      if (this.history.has(fieldId)) {
        elements.set(fieldId, element);
      }
    }
    
    return elements;
  }

  async clearHistory(fieldId = null) {
    if (fieldId) {
      this.history.delete(fieldId);
      this.currentStates.delete(fieldId);
      this.undoStacks.delete(fieldId);
      this.redoStacks.delete(fieldId);
    } else {
      this.history.clear();
      this.currentStates.clear();
      this.undoStacks.clear();
      this.redoStacks.clear();
    }
    
    await this.saveHistory();
  }

  getStats() {
    let totalVersions = 0;
    let totalBytes = 0;
    
    for (const versions of this.history.values()) {
      totalVersions += versions.length;
      for (const version of versions) {
        totalBytes += version.text.length;
      }
    }
    
    return {
      totalFields: this.history.size,
      totalVersions,
      totalBytes,
      averageVersionsPerField: this.history.size > 0 ? totalVersions / this.history.size : 0
    };
  }
}

// Initialize globally
window.textcraftHistory = new HistoryManager();
