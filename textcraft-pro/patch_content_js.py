import sys
import re

with open('content.js', 'r') as f:
    content = f.read()

# Find the AI tab section in createToolbar method
ai_tab_pattern = r'<div class="textcraft-tab-content" id="ai-tab" style="display: none;">\s*<div class="textcraft-grid">(.*?)</div>\s*</div>'

# New AI tab content with ALL 8 options
new_ai_tab = '''<div class="textcraft-tab-content" id="ai-tab" style="display: none;">
                <div class="textcraft-grid">
                    <button class="textcraft-btn textcraft-btn-primary" data-action="formal" title="Make text formal and professional">
                        <span>🎩 Formal</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="casual" title="Make text casual and friendly">
                        <span>👕 Casual</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="professional" title="Professional business tone">
                        <span>💼 Professional</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="friendly" title="Warm and approachable tone">
                        <span>😊 Friendly</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="simplify" title="Simplify complex text">
                        <span>🔤 Simplify</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="expand" title="Expand with more details">
                        <span>📈 Expand</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="summarize" title="Create concise summary">
                        <span>📝 Summarize</span>
                    </button>
                    <button class="textcraft-btn textcraft-btn-primary" data-action="grammar" title="Fix grammar and spelling">
                        <span>✓ Grammar</span>
                    </button>
                </div>
            </div>'''

# Replace the AI tab section
if re.search(ai_tab_pattern, content, re.DOTALL):
    content = re.sub(ai_tab_pattern, new_ai_tab, content, flags=re.DOTALL)
    print("✓ Updated AI tab in toolbar")
else:
    print("⚠ Could not find AI tab pattern, adding manually")
    # Find where to insert (after the quick actions tab)
    insert_point = content.find('id="quick-tab"')
    if insert_point != -1:
        # Find the closing div for quick-tab
        quick_tab_end = content.find('</div>', content.find('</div>', insert_point) + 1)
        if quick_tab_end != -1:
            content = content[:quick_tab_end+6] + '\n\n' + new_ai_tab + content[quick_tab_end+6:]
            print("✓ Added AI tab after quick actions")

# Also update the constructor to include AI actions array
if 'this.aiActions =' not in content:
    # Find constructor
    constructor_start = content.find('constructor() {')
    if constructor_start != -1:
        # Find where to insert after this.position initialization
        pos_init = content.find('this.position = { x: 100, y: 100 }', constructor_start)
        if pos_init != -1:
            insert_pos = content.find(';', pos_init) + 1
            ai_actions_code = '''
        // AI Actions available (matches popup)
        this.aiActions = [
            { id: 'formal', label: '🎩 Formal', icon: '🎩', description: 'Make text formal and professional' },
            { id: 'casual', label: '👕 Casual', icon: '👕', description: 'Make text casual and friendly' },
            { id: 'professional', label: '💼 Professional', icon: '💼', description: 'Professional business tone' },
            { id: 'friendly', label: '😊 Friendly', icon: '😊', description: 'Warm and approachable tone' },
            { id: 'simplify', label: '🔤 Simplify', icon: '🔤', description: 'Simplify complex text' },
            { id: 'expand', label: '📈 Expand', icon: '📈', description: 'Expand with more details' },
            { id: 'summarize', label: '📝 Summarize', icon: '📝', description: 'Create concise summary' },
            { id: 'grammar', label: '✓ Grammar', icon: '✓', description: 'Fix grammar and spelling' }
        ];'''
            content = content[:insert_pos] + ai_actions_code + content[insert_pos:]
            print("✓ Added AI actions array to constructor")

# Add a method to ensure toolbar has all AI options
ensure_toolbar_method = '''
    ensureToolbarHasAllAIOptions() {
        if (!this.toolbar) return;
        
        const shadow = this.toolbar.shadowRoot;
        if (!shadow) return;
        
        const aiTab = shadow.getElementById('ai-tab');
        if (!aiTab) return;
        
        // Check if all AI buttons are present
        const aiButtons = aiTab.querySelectorAll('[data-action]');
        const existingActions = Array.from(aiButtons).map(btn => btn.dataset.action);
        
        // Add missing AI buttons
        this.aiActions.forEach(action => {
            if (!existingActions.includes(action.id)) {
                const button = document.createElement('button');
                button.className = 'textcraft-btn textcraft-btn-primary';
                button.dataset.action = action.id;
                button.title = action.description;
                button.innerHTML = `<span>${action.label}</span>`;
                
                button.addEventListener('click', (e) => {
                    e.preventDefault();
                    e.stopPropagation();
                    this.executeAIAction(action.id);
                });
                
                aiTab.querySelector('.textcraft-grid').appendChild(button);
            }
        });
    }'''

# Add this method to the class
if 'ensureToolbarHasAllAIOptions()' not in content:
    # Find a good place to add it (before destroy method)
    destroy_method = content.find('destroy() {')
    if destroy_method != -1:
        content = content[:destroy_method] + ensure_toolbar_method + '\n\n    ' + content[destroy_method:]
        print("✓ Added ensureToolbarHasAllAIOptions method")

# Also call this method after creating toolbar
if 'this.createToolbar()' in content and 'this.ensureToolbarHasAllAIOptions()' not in content:
    content = content.replace('this.createToolbar()', 'this.createToolbar();\n            this.ensureToolbarHasAllAIOptions();')

with open('content.js', 'w') as f:
    f.write(content)

print("✓ Content.js patched successfully")
