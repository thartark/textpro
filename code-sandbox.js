// TextCraft Pro Code Sandbox
class CodeSandbox {
  constructor() {
    this.supportedLanguages = {
      'javascript': 'JavaScript',
      'html': 'HTML',
      'css': 'CSS',
      'python': 'Python',
      'json': 'JSON',
      'xml': 'XML',
      'sql': 'SQL',
      'markdown': 'Markdown'
    };
    
    this.defaultCode = {
      'javascript': 'console.log("Hello, TextCraft!");',
      'html': '<!DOCTYPE html>\n<html>\n<head>\n    <title>Test</title>\n</head>\n<body>\n    <h1>Hello World</h1>\n</body>\n</html>',
      'css': 'body {\n    font-family: Arial, sans-serif;\n    margin: 20px;\n}\n\nh1 {\n    color: #333;\n}',
      'python': 'def hello_world():\n    print("Hello, World!")\n\nhello_world()',
      'json': '{\n    "name": "Test",\n    "value": 123\n}',
      'xml': '<?xml version="1.0"?>\n<root>\n    <item>Test</item>\n</root>',
      'sql': 'SELECT * FROM users WHERE active = 1;',
      'markdown': '# Heading\n\nThis is **bold** and *italic* text.\n\n- List item 1\n- List item 2'
    };
    
    this.iframe = null;
    this.consoleOutput = [];
    this.setupSandbox();
  }

  setupSandbox() {
    // Create hidden iframe for sandbox
    this.iframe = document.createElement('iframe');
    this.iframe.style.display = 'none';
    this.iframe.sandbox = 'allow-scripts allow-same-origin';
    document.body.appendChild(this.iframe);
  }

  async execute(code, language = 'javascript') {
    this.consoleOutput = [];
    
    try {
      switch (language) {
        case 'javascript':
          return await this.executeJavaScript(code);
        case 'html':
          return await this.executeHTML(code);
        case 'css':
          return await this.executeCSS(code);
        case 'python':
          return await this.executePython(code);
        case 'json':
          return await this.executeJSON(code);
        case 'xml':
          return await this.executeXML(code);
        case 'sql':
          return await this.executeSQL(code);
        case 'markdown':
          return await this.executeMarkdown(code);
        default:
          throw new Error(`Unsupported language: ${language}`);
      }
    } catch (error) {
      return {
        success: false,
        output: error.message,
        error: error.toString(),
        console: this.consoleOutput
      };
    }
  }

  async executeJavaScript(code) {
    return new Promise((resolve) => {
      try {
        // Override console methods to capture output
        const originalConsole = {
          log: console.log,
          error: console.error,
          warn: console.warn,
          info: console.info
        };

        console.log = (...args) => {
          this.consoleOutput.push({ type: 'log', args });
          originalConsole.log(...args);
        };

        console.error = (...args) => {
          this.consoleOutput.push({ type: 'error', args });
          originalConsole.error(...args);
        };

        console.warn = (...args) => {
          this.consoleOutput.push({ type: 'warn', args });
          originalConsole.warn(...args);
        };

        console.info = (...args) => {
          this.consoleOutput.push({ type: 'info', args });
          originalConsole.info(...args);
        };

        // Execute code
        const result = eval(code);
        
        // Restore original console
        console.log = originalConsole.log;
        console.error = originalConsole.error;
        console.warn = originalConsole.warn;
        console.info = originalConsole.info;

        resolve({
          success: true,
          output: result !== undefined ? String(result) : 'undefined',
          result: result,
          console: this.consoleOutput
        });
      } catch (error) {
        // Restore original console
        console.log = originalConsole.log;
        console.error = originalConsole.error;
        console.warn = originalConsole.warn;
        console.info = originalConsole.info;

        resolve({
          success: false,
          output: error.message,
          error: error.toString(),
          console: this.consoleOutput
        });
      }
    });
  }

  async executeHTML(code) {
    return new Promise((resolve) => {
      try {
        // Create a new document in the iframe
        const doc = this.iframe.contentDocument || this.iframe.contentWindow.document;
        doc.open();
        doc.write(code);
        doc.close();
        
        // Extract text content for output
        const text = doc.body.textContent || doc.body.innerText || '';
        
        resolve({
          success: true,
          output: text.trim(),
          preview: code,
          console: this.consoleOutput
        });
      } catch (error) {
        resolve({
          success: false,
          output: error.message,
          error: error.toString(),
          console: this.consoleOutput
        });
      }
    });
  }

  async executeCSS(code) {
    return new Promise((resolve) => {
      try {
        // Validate CSS by trying to parse it
        const style = document.createElement('style');
        style.textContent = code;
        document.head.appendChild(style);
        
        // Check if CSS was applied
        const isValid = style.sheet && style.sheet.cssRules.length > 0;
        document.head.removeChild(style);
        
        resolve({
          success: isValid,
          output: isValid ? 'CSS is valid' : 'CSS parsing failed',
          preview: code,
          console: this.consoleOutput
        });
      } catch (error) {
        resolve({
          success: false,
          output: error.message,
          error: error.toString(),
          console: this.consoleOutput
        });
      }
    });
  }

  async executePython(code) {
    // Note: This is a client-side simulation. For real Python execution,
    // you would need a backend service or WebAssembly Python runtime.
    return {
      success: true,
      output: '[Python execution simulated]\n' + code,
      note: 'Python execution requires backend service. This is a simulation.',
      console: this.consoleOutput
    };
  }

  async executeJSON(code) {
    try {
      const parsed = JSON.parse(code);
      return {
        success: true,
        output: JSON.stringify(parsed, null, 2),
        parsed: parsed,
        console: this.consoleOutput
      };
    } catch (error) {
      return {
        success: false,
        output: error.message,
        error: error.toString(),
        console: this.consoleOutput
      };
    }
  }

  async executeXML(code) {
    try {
      // Try to parse XML
      const parser = new DOMParser();
      const xmlDoc = parser.parseFromString(code, "text/xml");
      
      // Check for parsing errors
      const parserError = xmlDoc.getElementsByTagName("parsererror");
      if (parserError.length > 0) {
        throw new Error(parserError[0].textContent);
      }
      
      return {
        success: true,
        output: xmlDoc.documentElement.outerHTML,
        parsed: xmlDoc,
        console: this.consoleOutput
      };
    } catch (error) {
      return {
        success: false,
        output: error.message,
        error: error.toString(),
        console: this.consoleOutput
      };
    }
  }

  async executeSQL(code) {
    // Note: This is a simulation. Real SQL execution would require a database.
    return {
      success: true,
      output: '[SQL execution simulated]\n' + code,
      note: 'SQL execution requires database connection. This is a simulation.',
      console: this.consoleOutput
    };
  }

  async executeMarkdown(code) {
    try {
      // Simple markdown to HTML conversion
      const html = this.markdownToHTML(code);
      return {
        success: true,
        output: html,
        preview: code,
        console: this.consoleOutput
      };
    } catch (error) {
      return {
        success: false,
        output: error.message,
        error: error.toString(),
        console: this.consoleOutput
      };
    }
  }

  markdownToHTML(markdown) {
    // Simple markdown parser for demonstration
    let html = markdown
      .replace(/^# (.*$)/gm, '<h1>$1</h1>')
      .replace(/^## (.*$)/gm, '<h2>$1</h2>')
      .replace(/^### (.*$)/gm, '<h3>$1</h3>')
      .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
      .replace(/\*(.*?)\*/g, '<em>$1</em>')
      .replace(/`(.*?)`/g, '<code>$1</code>')
      .replace(/^\s*-\s+(.*$)/gm, '<li>$1</li>')
      .replace(/(<li>.*<\/li>)/s, '<ul>$1</ul>')
      .replace(/\n\n/g, '</p><p>')
      .replace(/\n/g, '<br>');
    
    return `<div class="markdown-preview">${html}</div>`;
  }

  getDefaultCode(language) {
    return this.defaultCode[language] || '';
  }

  validate(code, language) {
    try {
      switch (language) {
        case 'javascript':
          // Try to parse as JavaScript
          new Function(code);
          return { valid: true, message: 'Valid JavaScript' };
        case 'json':
          JSON.parse(code);
          return { valid: true, message: 'Valid JSON' };
        case 'html':
          // Try to parse as HTML
          const parser = new DOMParser();
          const doc = parser.parseFromString(code, 'text/html');
          return { 
            valid: doc.body.children.length > 0, 
            message: doc.body.children.length > 0 ? 'Valid HTML' : 'Empty HTML' 
          };
        case 'css':
          // Try to create a stylesheet
          const style = document.createElement('style');
          style.textContent = code;
          document.head.appendChild(style);
          const isValid = style.sheet && style.sheet.cssRules.length > 0;
          document.head.removeChild(style);
          return { 
            valid: isValid, 
            message: isValid ? 'Valid CSS' : 'Invalid CSS' 
          };
        default:
          return { valid: true, message: 'Validation not available for this language' };
      }
    } catch (error) {
      return { valid: false, message: error.message };
    }
  }

  format(code, language) {
    try {
      switch (language) {
        case 'javascript':
        case 'json':
          return JSON.stringify(JSON.parse(code), null, 2);
        case 'html':
        case 'xml':
          return this.formatXML(code);
        case 'css':
          return this.formatCSS(code);
        default:
          return code;
      }
    } catch (error) {
      return code;
    }
  }

  formatXML(xml) {
    // Simple XML formatter
    let formatted = '';
    let indent = '';
    const indentSize = 2;
    
    xml.split(/>\s*</).forEach((node) => {
      if (node.match(/^\/\w/)) {
        // Closing tag
        indent = indent.substring(indentSize);
        formatted += indent + '<' + node + '>\n';
      } else if (node.match(/^<\w[^>]*[^/]>.*$/)) {
        // Opening tag
        formatted += indent + '<' + node + '>\n';
        indent += ' '.repeat(indentSize);
      } else {
        // Self-closing tag or text
        formatted += indent + '<' + node + '>\n';
      }
    });
    
    return formatted.substring(1, formatted.length - 2);
  }

  formatCSS(css) {
    // Simple CSS formatter
    return css
      .replace(/\s*{\s*/g, ' {\n  ')
      .replace(/;\s*/g, ';\n  ')
      .replace(/\s*}/g, '\n}')
      .replace(/\s*:\s*/g, ': ')
      .replace(/,\s*/g, ', ');
  }

  clearConsole() {
    this.consoleOutput = [];
  }

  getConsoleOutput() {
    return this.consoleOutput.map(entry => ({
      type: entry.type,
      timestamp: new Date().toISOString(),
      message: entry.args.map(arg => 
        typeof arg === 'object' ? JSON.stringify(arg) : String(arg)
      ).join(' ')
    }));
  }
}

// Initialize globally
window.textcraftSandbox = new CodeSandbox();
