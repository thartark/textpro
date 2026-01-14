// TextCraft Pro Snippets Manager
class SnippetsManager {
  constructor() {
    this.snippets = new Map();
    this.categories = new Map();
    this.tags = new Set();
    this.loadSnippets();
    this.setupKeyboardShortcuts();
  }

  async loadSnippets() {
    try {
      const data = await chrome.storage.local.get(['snippets', 'snippetCategories', 'snippetTags']);
      this.snippets = new Map(Object.entries(data.snippets || {}));
      this.categories = new Map(Object.entries(data.snippetCategories || {}));
      this.tags = new Set(data.snippetTags || []);
      
      // Load default email templates if none exist
      if (this.snippets.size === 0) {
        await this.loadDefaultTemplates();
      }
    } catch (error) {
      console.error('Failed to load snippets:', error);
    }
  }

  async loadDefaultTemplates() {
    const defaultTemplates = [
      {
        id: 'email-introduction',
        name: 'Professional Introduction',
        content: 'Dear {{name}},\n\nI hope this email finds you well. My name is {{yourName}} and I am reaching out regarding {{topic}}.\n\n{{body}}\n\nBest regards,\n{{yourName}}',
        category: 'email',
        tags: ['professional', 'introduction', 'business'],
        variables: ['name', 'yourName', 'topic', 'body']
      },
      {
        id: 'email-followup',
        name: 'Follow-up Email',
        content: 'Dear {{name}},\n\nFollowing up on my previous email about {{topic}}. I wanted to check if you had a chance to review this.\n\n{{body}}\n\nLooking forward to hearing from you.\n\nBest regards,\n{{yourName}}',
        category: 'email',
        tags: ['followup', 'professional', 'business'],
        variables: ['name', 'topic', 'body', 'yourName']
      },
      {
        id: 'email-thankyou',
        name: 'Thank You Email',
        content: 'Dear {{name}},\n\nThank you for your time {{today}} regarding {{topic}}. I appreciate your insights and guidance.\n\n{{body}}\n\nThank you again,\n{{yourName}}',
        category: 'email',
        tags: ['thankyou', 'gratitude', 'professional'],
        variables: ['name', 'today', 'topic', 'body', 'yourName']
      },
      {
        id: 'code-html-template',
        name: 'HTML5 Template',
        content: '<!DOCTYPE html>\n<html lang="en">\n<head>\n    <meta charset="UTF-8">\n    <meta name="viewport" content="width=device-width, initial-scale=1.0">\n    <title>{{title}}</title>\n    <link rel="stylesheet" href="styles.css">\n</head>\n<body>\n    {{content}}\n    <script src="script.js"></script>\n</body>\n</html>',
        category: 'code',
        language: 'html',
        tags: ['html', 'template', 'web'],
        variables: ['title', 'content']
      }
    ];

    for (const template of defaultTemplates) {
      this.snippets.set(template.id, template);
    }

    // Default categories
    this.categories.set('email', { name: 'Email Templates', color: '#4299E1' });
    this.categories.set('code', { name: 'Code Snippets', color: '#48BB78' });
    this.categories.set('business', { name: 'Business', color: '#ED8936' });
    this.categories.set('personal', { name: 'Personal', color: '#9F7AEA' });

    await this.saveSnippets();
  }

  async saveSnippets() {
    try {
      const snippetsObj = Object.fromEntries(this.snippets);
      await chrome.storage.local.set({
        snippets: snippetsObj,
        snippetCategories: Object.fromEntries(this.categories),
        snippetTags: Array.from(this.tags)
      });
    } catch (error) {
      console.error('Failed to save snippets:', error);
    }
  }

  async addSnippet(snippet) {
    const id = snippet.id || `snippet-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
    const fullSnippet = {
      ...snippet,
      id,
      createdAt: Date.now(),
      updatedAt: Date.now(),
      usageCount: 0
    };

    this.snippets.set(id, fullSnippet);
    
    // Update categories and tags
    if (snippet.category && !this.categories.has(snippet.category)) {
      this.categories.set(snippet.category, { 
        name: snippet.category.charAt(0).toUpperCase() + snippet.category.slice(1),
        color: this.getRandomColor()
      });
    }
    
    if (snippet.tags) {
      snippet.tags.forEach(tag => this.tags.add(tag));
    }

    await this.saveSnippets();
    return fullSnippet;
  }

  async updateSnippet(id, updates) {
    const snippet = this.snippets.get(id);
    if (snippet) {
      const updatedSnippet = {
        ...snippet,
        ...updates,
        updatedAt: Date.now()
      };
      this.snippets.set(id, updatedSnippet);
      await this.saveSnippets();
      return updatedSnippet;
    }
    return null;
  }

  async deleteSnippet(id) {
    this.snippets.delete(id);
    await this.saveSnippets();
  }

  async incrementUsage(id) {
    const snippet = this.snippets.get(id);
    if (snippet) {
      snippet.usageCount = (snippet.usageCount || 0) + 1;
      snippet.lastUsed = Date.now();
      this.snippets.set(id, snippet);
      await this.saveSnippets();
    }
  }

  searchSnippets(query) {
    const results = [];
    const queryLower = query.toLowerCase();
    
    for (const [id, snippet] of this.snippets.entries()) {
      const searchableText = [
        snippet.name,
        snippet.content,
        snippet.category,
        ...(snippet.tags || [])
      ].join(' ').toLowerCase();

      // Fuzzy matching (simple implementation)
      if (this.fuzzyMatch(queryLower, searchableText)) {
        results.push({ id, snippet, score: this.calculateScore(queryLower, searchableText) });
      }
    }

    return results.sort((a, b) => b.score - a.score).map(r => r.snippet);
  }

  fuzzyMatch(query, text) {
    if (!query) return true;
    
    let queryIndex = 0;
    let textIndex = 0;
    
    while (textIndex < text.length) {
      if (query[queryIndex] === text[textIndex]) {
        queryIndex++;
        if (queryIndex === query.length) return true;
      }
      textIndex++;
    }
    
    return false;
  }

  calculateScore(query, text) {
    let score = 0;
    
    // Exact match bonus
    if (text.includes(query)) {
      score += 100;
    }
    
    // Start of word bonus
    const words = text.split(' ');
    for (const word of words) {
      if (word.startsWith(query)) {
        score += 50;
      }
    }
    
    // Tag match bonus
    if (text.includes(` ${query} `)) {
      score += 30;
    }
    
    // Length penalty (shorter is better)
    score -= Math.min(text.length / 100, 50);
    
    return score;
  }

  getRandomColor() {
    const colors = ['#4299E1', '#48BB78', '#ED8936', '#9F7AEA', '#F56565', '#ECC94B', '#38B2AC'];
    return colors[Math.floor(Math.random() * colors.length)];
  }

  setupKeyboardShortcuts() {
    document.addEventListener('keydown', (e) => {
      // Only trigger in text areas
      if (e.target.matches('textarea, input[type="text"], [contenteditable="true"]')) {
        // Check for snippet trigger pattern
        if (e.key === '/' && !e.ctrlKey && !e.metaKey && !e.altKey) {
          const text = e.target.value || e.target.textContent;
          const lastWord = text.split(/\s+/).pop();
          
          if (lastWord.startsWith('/')) {
            const snippetName = lastWord.substring(1);
            this.triggerSnippet(snippetName, e.target);
          }
        }
      }
    });
  }

  async triggerSnippet(name, target) {
    // Find snippet by name or shortcut
    const snippet = Array.from(this.snippets.values()).find(s => 
      s.name.toLowerCase() === name.toLowerCase() || 
      (s.shortcut && s.shortcut.toLowerCase() === name.toLowerCase())
    );

    if (snippet) {
      const processedContent = this.processTemplate(snippet.content);
      this.insertTextAtCursor(target, processedContent);
      await this.incrementUsage(snippet.id);
    }
  }

  processTemplate(template) {
    let processed = template;
    const variables = {
      '{{date}}': new Date().toLocaleDateString(),
      '{{time}}': new Date().toLocaleTimeString(),
      '{{datetime}}': new Date().toISOString(),
      '{{name}}': 'Recipient',
      '{{yourName}}': 'Your Name',
      '{{company}}': 'Company Name',
      '{{title}}': 'Document Title'
    };

    for (const [variable, value] of Object.entries(variables)) {
      processed = processed.replace(new RegExp(variable, 'g'), value);
    }

    return processed;
  }

  insertTextAtCursor(element, text) {
    if (element.tagName === 'TEXTAREA' || element.tagName === 'INPUT') {
      const start = element.selectionStart;
      const end = element.selectionEnd;
      const currentValue = element.value;
      
      element.value = currentValue.substring(0, start) + 
                     text + 
                     currentValue.substring(end);
      
      element.selectionStart = element.selectionEnd = start + text.length;
      element.dispatchEvent(new Event('input', { bubbles: true }));
    } else if (element.isContentEditable) {
      document.execCommand('insertText', false, text);
    }
    
    element.focus();
  }

  async exportSnippets(format = 'json') {
    const data = {
      version: '1.0',
      exportedAt: new Date().toISOString(),
      snippets: Array.from(this.snippets.values()),
      categories: Object.fromEntries(this.categories),
      tags: Array.from(this.tags)
    };

    if (format === 'json') {
      return JSON.stringify(data, null, 2);
    } else if (format === 'csv') {
      return this.convertToCSV(data.snippets);
    }
  }

  convertToCSV(snippets) {
    const headers = ['Name', 'Category', 'Tags', 'Content', 'Usage Count'];
    const rows = snippets.map(snippet => [
      `"${snippet.name}"`,
      `"${snippet.category}"`,
      `"${(snippet.tags || []).join(',')}"`,
      `"${snippet.content.replace(/"/g, '""')}"`,
      snippet.usageCount || 0
    ].join(','));

    return [headers.join(','), ...rows].join('\n');
  }

  async importSnippets(data, format = 'json') {
    try {
      let parsed;
      
      if (format === 'json') {
        parsed = JSON.parse(data);
      } else if (format === 'csv') {
        parsed = this.parseCSV(data);
      }

      if (parsed.snippets) {
        for (const snippet of parsed.snippets) {
          await this.addSnippet(snippet);
        }
      }

      if (parsed.categories) {
        for (const [id, category] of Object.entries(parsed.categories)) {
          this.categories.set(id, category);
        }
      }

      if (parsed.tags) {
        parsed.tags.forEach(tag => this.tags.add(tag));
      }

      await this.saveSnippets();
      return true;
    } catch (error) {
      console.error('Failed to import snippets:', error);
      return false;
    }
  }

  parseCSV(csvText) {
    const lines = csvText.split('\n');
    const headers = lines[0].split(',').map(h => h.replace(/"/g, '').trim());
    const snippets = [];

    for (let i = 1; i < lines.length; i++) {
      if (!lines[i].trim()) continue;
      
      const values = this.parseCSVLine(lines[i]);
      const snippet = {
        name: values[0].replace(/"/g, ''),
        category: values[1].replace(/"/g, ''),
        tags: values[2].replace(/"/g, '').split(',').filter(t => t.trim()),
        content: values[3].replace(/""/g, '"').replace(/^"|"$/g, ''),
        usageCount: parseInt(values[4]) || 0
      };

      snippets.push(snippet);
    }

    return { snippets };
  }

  parseCSVLine(line) {
    const values = [];
    let inQuotes = false;
    let currentValue = '';

    for (let i = 0; i < line.length; i++) {
      const char = line[i];
      const nextChar = line[i + 1];

      if (char === '"') {
        if (inQuotes && nextChar === '"') {
          currentValue += '"';
          i++; // Skip next quote
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char === ',' && !inQuotes) {
        values.push(currentValue);
        currentValue = '';
      } else {
        currentValue += char;
      }
    }

    values.push(currentValue);
    return values;
  }
}

// Initialize globally
window.textcraftSnippets = new SnippetsManager();
