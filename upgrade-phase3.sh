#!/bin/bash

# TextCraft Pro - Phase 3 Installation Script
# This script adds Templates, History, and Advanced Tools features

echo "========================================="
echo "TextCraft Pro - Phase 3 Upgrade"
echo "========================================="
echo "Adding 17 new features:"
echo "1. 📝 Templates & Snippets (8 features)"
echo "2. 💾 History & Recovery (6 features)"
echo "3. 🛠️ Advanced Tools (3 remaining)"
echo "========================================="

# Check if we're in the right directory
if [ ! -f "manifest.json" ]; then
  echo "Error: manifest.json not found. Please run from project root."
  exit 1
fi

# Backup existing files
echo ""
echo "Creating backup..."
BACKUP_DIR="backup-phase2-$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp manifest.json background.js content.js popup.html popup.js "$BACKUP_DIR/" 2>/dev/null
echo "✓ Backup created in $BACKUP_DIR/"

# Create directories
echo ""
echo "Creating directories..."
mkdir -p snippets
mkdir -p templates
mkdir -p assets
echo "✓ Directories created"

# Copy new feature files
echo ""
echo "Copying new feature files..."
cp -f snippets/snippets-manager.js snippets/ 2>/dev/null || true
cp -f templates/email-templates.js templates/ 2>/dev/null || true
cp -f history-manager.js . 2>/dev/null || true
cp -f qr-code-generator.js . 2>/dev/null || true
cp -f column-aligner.js . 2>/dev/null || true
cp -f text-diff.js . 2>/dev/null || true
cp -f code-sandbox.js . 2>/dev/null || true
echo "✓ Feature files copied"

# Update manifest.json
echo ""
echo "Updating manifest.json..."
if [ -f "manifest-update.json" ]; then
  # Merge permissions and web_accessible_resources
  python3 -c "
import json

with open('manifest.json', 'r') as f:
    manifest = json.load(f)

with open('manifest-update.json', 'r') as f:
    update = json.load(f)

# Merge permissions (unique)
if 'permissions' in update:
    manifest['permissions'] = list(set(manifest.get('permissions', []) + update['permissions']))

if 'host_permissions' in update:
    manifest['host_permissions'] = list(set(manifest.get('host_permissions', []) + update['host_permissions']))

# Merge web_accessible_resources
if 'web_accessible_resources' in update:
    if 'web_accessible_resources' not in manifest:
        manifest['web_accessible_resources'] = update['web_accessible_resources']
    else:
        # Merge resources arrays
        for new_resource in update['web_accessible_resources']:
            found = False
            for existing_resource in manifest['web_accessible_resources']:
                if existing_resource['matches'] == new_resource['matches']:
                    existing_resource['resources'] = list(set(existing_resource['resources'] + new_resource['resources']))
                    found = True
                    break
            if not found:
                manifest['web_accessible_resources'].append(new_resource)

# Update content_security_policy if present
if 'content_security_policy' in update:
    manifest['content_security_policy'] = update['content_security_policy']

with open('manifest.json', 'w') as f:
    json.dump(manifest, f, indent=2)
"
  echo "✓ Manifest.json updated"
else
  echo "⚠ manifest-update.json not found, skipping manifest update"
fi

# Update popup.html
echo ""
echo "Updating popup.html..."
if [ -f "popup-update.html" ]; then
  # Check if templates tab already exists
  if ! grep -q "templates-tab" popup.html; then
    # Add new tab button
    sed -i '/<div class="tabs">/a\
        <button id="templates-tab-btn" class="tab-btn">\
          <i class="icon-template"></i>\
          <span>Templates</span>\
        </button>\
        <button id="history-tab-btn" class="tab-btn">\
          <i class="icon-history"></i>\
          <span>History</span>\
        </button>' popup.html
    
    # Add tab content at the end before closing body
    sed -i '/<\/body>/i\
    <!-- Templates & Snippets Tab -->\
    <div id="templates-tab" class="tab-content" style="display: none;">\
      <!-- Content from popup-update.html will be inserted here -->\
    </div>\
    \
    <!-- History Tab -->\
    <div id="history-tab" class="tab-content" style="display: none;">\
      <!-- Content from popup-update.html will be inserted here -->\
    </div>' popup.html
    
    # Insert actual content
    TEMPLATES_CONTENT=$(sed -n '/<!-- Templates & Snippets Tab -->/,/<!-- History Tab -->/p' popup-update.html | sed '1d;$d')
    HISTORY_CONTENT=$(sed -n '/<!-- History Tab -->/,/<!-- Advanced Tools Tab Updates -->/p' popup-update.html | sed '1d;$d')
    ADVANCED_CONTENT=$(sed -n '/<!-- Advanced Tools Tab Updates -->/,/<!-- Add these CSS styles/p' popup-update.html | sed '1d;$d')
    CSS_STYLES=$(sed -n '/<!-- Add these CSS styles/,//p' popup-update.html | sed '1d')
    
    # Replace placeholder with actual content
    awk -v templates="$TEMPLATES_CONTENT" \
        -v history="$HISTORY_CONTENT" \
        -v advanced="$ADVANCED_CONTENT" \
        -v styles="$CSS_STYLES" '
    /<!-- Templates & Snippets Tab -->/ {
        print
        print templates
        next
    }
    /<!-- History Tab -->/ {
        print
        print history
        next
    }
    /<!-- Advanced Tools Tab Updates -->/ {
        print
        print advanced
        next
    }
    /<\/style>/ {
        print
        print styles
        next
    }
    { print }
    ' popup.html > popup.html.tmp && mv popup.html.tmp popup.html
    
    echo "✓ popup.html updated with new tabs and content"
  else
    echo "⚠ Templates tab already exists in popup.html"
  fi
else
  echo "⚠ popup-update.html not found, skipping popup.html update"
fi

# Update popup.js
echo ""
echo "Updating popup.js..."
if [ -f "popup-update.js" ]; then
  # Append new functionality to popup.js
  cat popup-update.js >> popup.js
  echo "✓ popup.js updated with new functionality"
else
  echo "⚠ popup-update.js not found, skipping popup.js update"
fi

# Update content.js
echo ""
echo "Updating content.js..."
if [ -f "content-update.js" ]; then
  # Append new functionality to content.js
  cat content-update.js >> content.js
  echo "✓ content.js updated with new functionality"
else
  echo "⚠ content-update.js not found, skipping content.js update"
fi

# Create test files
echo ""
echo "Creating test files..."
cat > test-phase3.html << 'TESTEOF'
<!DOCTYPE html>
<html>
<head>
    <title>TextCraft Pro Phase 3 Test</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 40px auto; padding: 20px; }
        textarea { width: 100%; height: 200px; margin: 10px 0; padding: 10px; }
        .test-section { margin: 30px 0; padding: 20px; border: 1px solid #ddd; border-radius: 8px; }
        button { padding: 10px 20px; margin: 5px; background: #007bff; color: white; border: none; border-radius: 4px; cursor: pointer; }
        button:hover { background: #0056b3; }
    </style>
</head>
<body>
    <h1>TextCraft Pro Phase 3 Test</h1>
    
    <div class="test-section">
        <h2>Snippets Test</h2>
        <textarea id="test-snippet" placeholder="Type /signature to test snippet insertion..."></textarea>
        <div>
            <button onclick="testSaveSnippet()">Save as Snippet</button>
            <button onclick="testLoadSnippets()">Load Snippets</button>
        </div>
    </div>
    
    <div class="test-section">
        <h2>History Test</h2>
        <textarea id="test-history" placeholder="Type here to test history tracking..."></textarea>
        <div>
            <button onclick="testUndo()">Undo (Ctrl+Z)</button>
            <button onclick="testRedo()">Redo (Ctrl+Y)</button>
            <button onclick="testShowHistory()">Show History</button>
        </div>
        <div id="history-output"></div>
    </div>
    
    <div class="test-section">
        <h2>QR Code Test</h2>
        <input type="text" id="qr-input" placeholder="Enter URL or text..." style="width: 300px;">
        <button onclick="testGenerateQR()">Generate QR Code</button>
        <div id="qr-output" style="margin-top: 20px;"></div>
    </div>
    
    <div class="test-section">
        <h2>Column Alignment Test</h2>
        <textarea id="column-input" rows="5">Name,Age,City
John,25,New York
Alice,30,London
Bob,35,Tokyo</textarea>
        <div>
            <button onclick="testAlignColumns()">Align Columns</button>
            <button onclick="testTranspose()">Transpose</button>
        </div>
        <pre id="column-output" style="background: #f5f5f5; padding: 10px;"></pre>
    </div>
    
    <div class="test-section">
        <h2>Code Sandbox Test</h2>
        <select id="sandbox-lang">
            <option value="javascript">JavaScript</option>
            <option value="html">HTML</option>
            <option value="css">CSS</option>
        </select>
        <textarea id="sandbox-code" rows="5">console.log("Hello, TextCraft!");</textarea>
        <button onclick="testRunCode()">Run Code</button>
        <div id="sandbox-output" style="margin-top: 10px;"></div>
    </div>

    <script src="snippets/snippets-manager.js"></script>
    <script src="templates/email-templates.js"></script>
    <script src="history-manager.js"></script>
    <script src="qr-code-generator.js"></script>
    <script src="column-aligner.js"></script>
    <script src="code-sandbox.js"></script>
    <script>
        // Initialize managers
        const snippetsManager = new SnippetsManager();
        const historyManager = new HistoryManager();
        
        // Test functions
        function testSaveSnippet() {
            const text = document.getElementById('test-snippet').value;
            if (text) {
                snippetsManager.addSnippet({
                    name: 'Test Snippet',
                    content: text,
                    category: 'test',
                    tags: ['test', 'demo']
                }).then(() => {
                    alert('Snippet saved! Try typing /Test in the textarea.');
                });
            }
        }
        
        function testLoadSnippets() {
            const snippets = Array.from(snippetsManager.snippets.values());
            alert(`Found ${snippets.length} snippets`);
        }
        
        function testUndo() {
            const fieldId = historyManager.getElementId(document.getElementById('test-history'));
            historyManager.undo(fieldId);
        }
        
        function testRedo() {
            const fieldId = historyManager.getElementId(document.getElementById('test-history'));
            historyManager.redo(fieldId);
        }
        
        function testShowHistory() {
            const fieldId = historyManager.getElementId(document.getElementById('test-history'));
            const history = historyManager.getHistory(fieldId);
            const output = document.getElementById('history-output');
            output.innerHTML = `<h3>History (${history.length} versions)</h3>`;
            history.forEach(v => {
                output.innerHTML += `<div>${new Date(v.timestamp).toLocaleString()}: ${v.text.substring(0, 50)}...</div>`;
            });
        }
        
        async function testGenerateQR() {
            const text = document.getElementById('qr-input').value;
            if (text) {
                const qrCode = new QRCodeGenerator();
                const dataUrl = await qrCode.generate(text, { size: 200 });
                document.getElementById('qr-output').innerHTML = `<img src="${dataUrl}" alt="QR Code">`;
            }
        }
        
        function testAlignColumns() {
            const text = document.getElementById('column-input').value;
            const aligner = new ColumnAligner();
            const aligned = aligner.align(text, { delimiter: 'comma', alignments: 'left' });
            document.getElementById('column-output').textContent = aligned;
        }
        
        function testTranspose() {
            const text = document.getElementById('column-input').value;
            const aligner = new ColumnAligner();
            const transposed = aligner.transpose(text, 'comma');
            document.getElementById('column-output').textContent = transposed;
        }
        
        async function testRunCode() {
            const code = document.getElementById('sandbox-code').value;
            const language = document.getElementById('sandbox-lang').value;
            const sandbox = new CodeSandbox();
            const result = await sandbox.execute(code, language);
            document.getElementById('sandbox-output').innerHTML = `
                <div>Success: ${result.success}</div>
                <div>Output: ${result.output}</div>
            `;
        }
    </script>
</body>
</html>
TESTEOF

echo "✓ Test file created: test-phase3.html"

# Create documentation
echo ""
echo "Creating documentation..."
cat > PHASE3_FEATURES.md << 'DOCEOF'
# TextCraft Pro - Phase 3 Features

## 📝 Templates & Snippets System

### 8 Features Added:

1. **Save unlimited text snippets with keyboard shortcuts**
   - Save frequently used text as snippets
   - Use shortcuts like `/signature` to insert
   - Organize by categories and tags

2. **Email template library**
   - Professional introduction emails
   - Follow-up templates
   - Thank you emails
   - Meeting requests
   - Cold outreach templates

3. **Code snippet manager**
   - Save code with syntax highlighting
   - Organize by programming language
   - Quick insertion into code editors

4. **Dynamic templates with variables**
   - Use `{{name}}`, `{{date}}`, `{{company}}` placeholders
   - Auto-fill from context when possible
   - Custom variable system

5. **Share snippets via link**
   - Generate shareable URLs for snippets
   - Public/private visibility options
   - Collaborate with team members

6. **Import/export snippet collections**
   - Backup snippets to JSON/CSV
   - Restore from backup
   - Sync across devices

7. **Category and tag organization**
   - Multi-level categories
   - Color-coded tags
   - Advanced filtering

8. **Search snippets with fuzzy matching**
   - Typo-tolerant search
   - Search by content, tags, or categories
   - Real-time results

## 💾 History & Recovery System

### 6 Features Added:

1. **Unlimited undo/redo with visual timeline**
   - Track all changes in a visual timeline
   - Branch between versions
   - Restore to any point in history

2. **Auto-save every form field**
   - Survive browser crashes
   - Periodic auto-save (every 30 seconds)
   - Per-field tracking

3. **Session recovery**
   - Restore all open text fields after restart
   - Crash recovery system
   - Automatic state preservation

4. **Text version history**
   - Timestamped versions
   - Save important milestones
   - Annotate versions with comments

5. **Export history to JSON/CSV**
   - Complete backup of history
   - Searchable archive
   - Data portability

6. **Compare any two versions**
   - Side-by-side diff view
   - Inline diff highlighting
   - Word-level change detection
   - Color-coded changes

## 🛠️ Advanced Tools (Phase 3)

### 4 Features Added:

1. **QR code generator**
   - Create QR codes from text or URLs
   - Customizable size and colors
   - Download as PNG
   - Support for WiFi, email, phone QR codes

2. **Column text alignment**
   - Align text in columns
   - CSV formatting tools
   - Space/tab delimited support
   - Visual column editor
   - Transpose data

3. **Text diff comparison**
   - Compare two text blocks
   - Character/word/line level diff
   - Merge changes between versions
   - Generate patch files

4. **Code sandbox**
   - Test code snippets inline
   - JavaScript execution
   - HTML/CSS preview
   - Console output capture
   - Syntax validation

## 🚀 Installation

1. Run the upgrade script:
   ```bash
   chmod +x upgrade-phase3.sh
   ./upgrade-phase3.sh
