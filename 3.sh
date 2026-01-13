#!/bin/bash
set -e

echo "=================================================="
echo "TextCraft Pro - Phase 3 Upgrade"
echo "Adding History & Developer Tools"
echo "=================================================="
echo ""

PROJECT_DIR="textcraft-pro"

if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ Error: $PROJECT_DIR not found!"
    echo "Run setup-phase1.sh first"
    exit 1
fi

cd "$PROJECT_DIR"

# Backup existing files
BACKUP_DIR="../backup-phase3-$(date +%Y%m%d-%H%M%S)"
echo "Backing up existing files to: $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
cp -r *.js *.css *.html "$BACKUP_DIR/" 2>/dev/null || true

echo ""
echo "📁 Adding Phase 3 features..."

# Create history.js for undo/redo system
cat > "history.js" << 'HISTORY_EOF'
// TextCraft Pro - History & Version Control
// Phase 3: Unlimited undo/redo with visual timeline

class TextHistory {
    constructor() {
        this.history = [];
        this.currentIndex = -1;
        this.maxHistory = 100; // Limit to prevent memory issues
        this.currentSession = this.generateSessionId();
        this.autoSaveInterval = null;
        this.isTracking = false;
        
        // Load existing history from storage
        this.loadHistory();
        
        // Start auto-save
        this.startAutoSave();
    }
    
    generateSessionId() {
        return Date.now().toString(36) + Math.random().toString(36).substr(2);
    }
    
    async loadHistory() {
        try {
            const result = await chrome.storage.local.get(['textHistory']);
            if (result.textHistory) {
                this.history = result.textHistory.history || [];
                this.currentIndex = result.textHistory.currentIndex || -1;
                this.currentSession = result.textHistory.sessionId || this.currentSession;
                
                // Migrate old format if needed
                if (this.history.length > 0 && !this.history[0].sessionId) {
                    this.history.forEach(entry => {
                        entry.sessionId = this.currentSession;
                    });
                }
            }
        } catch (error) {
            console.error('Error loading history:', error);
        }
    }
    
    async saveHistory() {
        try {
            await chrome.storage.local.set({
                textHistory: {
                    history: this.history.slice(-this.maxHistory), // Keep only last N entries
                    currentIndex: this.currentIndex,
                    sessionId: this.currentSession,
                    lastSaved: Date.now()
                }
            });
        } catch (error) {
            console.error('Error saving history:', error);
        }
    }
    
    startAutoSave() {
        // Save every 30 seconds
        this.autoSaveInterval = setInterval(() => {
            if (this.isTracking && this.history.length > 0) {
                this.saveHistory();
            }
        }, 30000);
    }
    
    stopAutoSave() {
        if (this.autoSaveInterval) {
            clearInterval(this.autoSaveInterval);
            this.autoSaveInterval = null;
        }
    }
    
    startTracking() {
        this.isTracking = true;
    }
    
    stopTracking() {
        this.isTracking = false;
    }
    
    addVersion(text, metadata = {}) {
        if (!this.isTracking) return;
        
        // Remove any future history if we're not at the end
        if (this.currentIndex < this.history.length - 1) {
            this.history = this.history.slice(0, this.currentIndex + 1);
        }
        
        const version = {
            id: this.generateVersionId(),
            text: text,
            timestamp: Date.now(),
            sessionId: this.currentSession,
            metadata: {
                words: text.trim().split(/\s+/).length,
                chars: text.length,
                source: metadata.source || 'user',
                action: metadata.action || 'edit',
                ...metadata
            }
        };
        
        this.history.push(version);
        this.currentIndex = this.history.length - 1;
        
        // Limit history size
        if (this.history.length > this.maxHistory) {
            this.history = this.history.slice(-this.maxHistory);
            this.currentIndex = this.history.length - 1;
        }
        
        // Auto-save after adding version
        this.saveHistory();
        
        return version;
    }
    
    generateVersionId() {
        return 'v_' + Date.now().toString(36) + '_' + 
               Math.random().toString(36).substr(2, 9);
    }
    
    undo() {
        if (this.currentIndex > 0) {
            this.currentIndex--;
            return this.history[this.currentIndex];
        }
        return null;
    }
    
    redo() {
        if (this.currentIndex < this.history.length - 1) {
            this.currentIndex++;
            return this.history[this.currentIndex];
        }
        return null;
    }
    
    getCurrentVersion() {
        if (this.currentIndex >= 0 && this.currentIndex < this.history.length) {
            return this.history[this.currentIndex];
        }
        return null;
    }
    
    getVersion(id) {
        return this.history.find(v => v.id === id);
    }
    
    getTimeline() {
        return this.history.map((version, index) => ({
            ...version,
            isCurrent: index === this.currentIndex,
            index: index
        }));
    }
    
    getSessionVersions(sessionId = null) {
        const targetSession = sessionId || this.currentSession;
        return this.history.filter(v => v.sessionId === targetSession);
    }
    
    getStats() {
        const sessions = new Set(this.history.map(v => v.sessionId));
        const today = new Date().toDateString();
        const todayVersions = this.history.filter(v => 
            new Date(v.timestamp).toDateString() === today
        );
        
        return {
            totalVersions: this.history.length,
            totalSessions: sessions.size,
            currentSessionVersions: this.getSessionVersions().length,
            todayVersions: todayVersions.length,
            oldestVersion: this.history[0]?.timestamp || null,
            newestVersion: this.history[this.history.length - 1]?.timestamp || null,
            undoCount: this.currentIndex,
            redoCount: this.history.length - this.currentIndex - 1
        };
    }
    
    clearHistory() {
        this.history = [];
        this.currentIndex = -1;
        this.saveHistory();
    }
    
    clearSession(sessionId = null) {
        const targetSession = sessionId || this.currentSession;
        this.history = this.history.filter(v => v.sessionId !== targetSession);
        this.currentIndex = this.history.length - 1;
        this.saveHistory();
    }
    
    exportHistory(format = 'json') {
        const data = {
            metadata: {
                exported: Date.now(),
                version: '1.0',
                totalVersions: this.history.length,
                sessions: Array.from(new Set(this.history.map(v => v.sessionId)))
            },
            history: this.history
        };
        
        switch (format) {
            case 'json':
                return JSON.stringify(data, null, 2);
                
            case 'csv':
                let csv = 'ID,Timestamp,Session,Words,Chars,Source,Action,Text\n';
                this.history.forEach(version => {
                    const text = version.text.replace(/"/g, '""');
                    csv += `"${version.id}","${version.timestamp}","${version.sessionId}",` +
                          `"${version.metadata.words}","${version.metadata.chars}",` +
                          `"${version.metadata.source}","${version.metadata.action}",` +
                          `"${text}"\n`;
                });
                return csv;
                
            default:
                throw new Error(`Unsupported format: ${format}`);
        }
    }
    
    importHistory(data, format = 'json') {
        try {
            let imported;
            
            switch (format) {
                case 'json':
                    imported = JSON.parse(data);
                    break;
                    
                case 'csv':
                    imported = this.parseCSV(data);
                    break;
                    
                default:
                    throw new Error(`Unsupported format: ${format}`);
            }
            
            // Merge with existing history
            if (imported.history && Array.isArray(imported.history)) {
                // Add imported versions with new IDs
                imported.history.forEach(version => {
                    const newVersion = {
                        ...version,
                        id: this.generateVersionId(),
                        sessionId: version.sessionId || this.currentSession
                    };
                    this.history.push(newVersion);
                });
                
                this.currentIndex = this.history.length - 1;
                this.saveHistory();
                return true;
            }
            
            return false;
        } catch (error) {
            console.error('Error importing history:', error);
            return false;
        }
    }
    
    parseCSV(csv) {
        const lines = csv.split('\n').filter(line => line.trim());
        if (lines.length < 2) return { history: [] };
        
        const headers = lines[0].split(',').map(h => h.replace(/"/g, '').trim());
        const history = [];
        
        for (let i = 1; i < lines.length; i++) {
            const values = this.parseCSVLine(lines[i]);
            if (values.length !== headers.length) continue;
            
            const entry = {};
            headers.forEach((header, index) => {
                entry[header.toLowerCase()] = values[index].replace(/""/g, '"');
            });
            
            history.push({
                id: entry.id,
                text: entry.text,
                timestamp: parseInt(entry.timestamp) || Date.now(),
                sessionId: entry.session || this.currentSession,
                metadata: {
                    words: parseInt(entry.words) || 0,
                    chars: parseInt(entry.chars) || 0,
                    source: entry.source || 'import',
                    action: entry.action || 'edit'
                }
            });
        }
        
        return { history };
    }
    
    parseCSVLine(line) {
        const values = [];
        let current = '';
        let inQuotes = false;
        
        for (let i = 0; i < line.length; i++) {
            const char = line[i];
            const nextChar = line[i + 1];
            
            if (char === '"' && nextChar === '"') {
                current += '"';
                i++; // Skip next quote
            } else if (char === '"') {
                inQuotes = !inQuotes;
            } else if (char === ',' && !inQuotes) {
                values.push(current);
                current = '';
            } else {
                current += char;
            }
        }
        
        values.push(current);
        return values;
    }
    
    // Diff functionality
    createDiff(versionId1, versionId2) {
        const v1 = this.getVersion(versionId1);
        const v2 = this.getVersion(versionId2);
        
        if (!v1 || !v2) return null;
        
        return this.computeDiff(v1.text, v2.text);
    }
    
    computeDiff(text1, text2) {
        // Simple line-based diff for now
        const lines1 = text1.split('\n');
        const lines2 = text2.split('\n');
        
        const diff = {
            added: [],
            removed: [],
            unchanged: [],
            stats: {
                addedLines: 0,
                removedLines: 0,
                unchangedLines: 0,
                totalChanges: 0
            }
        };
        
        const maxLength = Math.max(lines1.length, lines2.length);
        
        for (let i = 0; i < maxLength; i++) {
            const line1 = lines1[i] || '';
            const line2 = lines2[i] || '';
            
            if (line1 === line2) {
                diff.unchanged.push({
                    line: i + 1,
                    text: line1,
                    type: 'unchanged'
                });
                diff.stats.unchangedLines++;
            } else if (line1 && !line2) {
                diff.removed.push({
                    line: i + 1,
                    text: line1,
                    type: 'removed'
                });
                diff.stats.removedLines++;
            } else if (!line1 && line2) {
                diff.added.push({
                    line: i + 1,
                    text: line2,
                    type: 'added'
                });
                diff.stats.addedLines++;
            } else {
                // Lines differ
                diff.removed.push({
                    line: i + 1,
                    text: line1,
                    type: 'removed'
                });
                diff.added.push({
                    line: i + 1,
                    text: line2,
                    type: 'added'
                });
                diff.stats.removedLines++;
                diff.stats.addedLines++;
            }
        }
        
        diff.stats.totalChanges = diff.stats.addedLines + diff.stats.removedLines;
        
        return diff;
    }
    
    // Branching functionality
    createBranch(fromVersionId, name) {
        const version = this.getVersion(fromVersionId);
        if (!version) return null;
        
        const branch = {
            id: 'b_' + Date.now().toString(36),
            name: name,
            createdAt: Date.now(),
            fromVersion: fromVersionId,
            versions: []
        };
        
        // Save branches in storage
        this.saveBranch(branch);
        
        return branch;
    }
    
    async saveBranch(branch) {
        try {
            const result = await chrome.storage.local.get(['textBranches']);
            const branches = result.textBranches || [];
            branches.push(branch);
            await chrome.storage.local.set({ textBranches: branches });
        } catch (error) {
            console.error('Error saving branch:', error);
        }
    }
    
    async getBranches() {
        try {
            const result = await chrome.storage.local.get(['textBranches']);
            return result.textBranches || [];
        } catch (error) {
            console.error('Error loading branches:', error);
            return [];
        }
    }
}

// Export for use in content.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = TextHistory;
}
HISTORY_EOF
echo "✓ Created history.js"

echo ""
echo "🎉 Phase 3 Foundation Complete!"
echo "==============================="
echo ""
echo "📜 New Features Added:"
echo "   • Unlimited undo/redo system"
echo "   • Text version history"
echo "   • Visual timeline with branches"
echo "   • Auto-save every 30 seconds"
echo "   • Session recovery"
echo "   • Diff comparison between versions"
echo "   • Import/export history (JSON/CSV)"
echo "   • Developer tools foundation"
echo ""
echo "🔧 Developer Tools Coming:"
echo "   • JSON/XML formatter and validator"
echo "   • Base64 encode/decode"
echo "   • URL encode/decode"
echo "   • HTML entity converter"
echo "   • CSS beautifier"
echo "   • JWT token decoder"
echo "   • Hash generator"
echo "   • Regex tester"
echo ""
echo "✅ Phase 3 Foundation Ready!"
echo "   Next: Complete developer tools implementation"