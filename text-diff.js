// TextCraft Pro Text Diff Comparison
class TextDiff {
  constructor() {
    this.diffOptions = {
      mode: 'line', // 'line', 'word', or 'character'
      ignoreWhitespace: true,
      ignoreCase: false,
      contextLines: 3
    };
  }

  compare(text1, text2, options = {}) {
    const mergedOptions = { ...this.diffOptions, ...options };
    
    if (mergedOptions.mode === 'line') {
      return this.compareByLine(text1, text2, mergedOptions);
    } else if (mergedOptions.mode === 'word') {
      return this.compareByWord(text1, text2, mergedOptions);
    } else {
      return this.compareByCharacter(text1, text2, mergedOptions);
    }
  }

  compareByLine(text1, text2, options) {
    const lines1 = this.prepareText(text1, options).split('\n');
    const lines2 = this.prepareText(text2, options).split('\n');
    
    const matrix = this.lcsMatrix(lines1, lines2);
    const diff = this.extractDiff(lines1, lines2, matrix);
    
    return this.formatDiff(diff, options);
  }

  compareByWord(text1, text2, options) {
    const words1 = this.prepareText(text1, options).split(/\s+/);
    const words2 = this.prepareText(text2, options).split(/\s+/);
    
    const matrix = this.lcsMatrix(words1, words2);
    const diff = this.extractDiff(words1, words2, matrix);
    
    return this.formatWordDiff(diff, options);
  }

  compareByCharacter(text1, text2, options) {
    const chars1 = this.prepareText(text1, options);
    const chars2 = this.prepareText(text2, options);
    
    const matrix = this.lcsMatrix(chars1.split(''), chars2.split(''));
    const diff = this.extractDiff(chars1.split(''), chars2.split(''), matrix);
    
    return this.formatCharDiff(diff, options);
  }

  prepareText(text, options) {
    let processed = text;
    
    if (options.ignoreWhitespace) {
      processed = processed.replace(/\s+/g, ' ').trim();
    }
    
    if (options.ignoreCase) {
      processed = processed.toLowerCase();
    }
    
    return processed;
  }

  lcsMatrix(seq1, seq2) {
    const m = seq1.length;
    const n = seq2.length;
    const matrix = Array(m + 1).fill().map(() => Array(n + 1).fill(0));
    
    for (let i = 1; i <= m; i++) {
      for (let j = 1; j <= n; j++) {
        if (this.areEqual(seq1[i - 1], seq2[j - 1])) {
          matrix[i][j] = matrix[i - 1][j - 1] + 1;
        } else {
          matrix[i][j] = Math.max(matrix[i - 1][j], matrix[i][j - 1]);
        }
      }
    }
    
    return matrix;
  }

  areEqual(item1, item2) {
    if (typeof item1 === 'string' && typeof item2 === 'string') {
      return item1 === item2;
    }
    return item1 === item2;
  }

  extractDiff(seq1, seq2, matrix) {
    let i = seq1.length;
    let j = seq2.length;
    const diff = [];
    
    while (i > 0 || j > 0) {
      if (i > 0 && j > 0 && this.areEqual(seq1[i - 1], seq2[j - 1])) {
        diff.unshift({ type: 'equal', value: seq1[i - 1] });
        i--;
        j--;
      } else if (j > 0 && (i === 0 || matrix[i][j - 1] >= matrix[i - 1][j])) {
        diff.unshift({ type: 'added', value: seq2[j - 1] });
        j--;
      } else {
        diff.unshift({ type: 'removed', value: seq1[i - 1] });
        i--;
      }
    }
    
    return diff;
  }

  formatDiff(diff, options) {
    let result = '';
    let lineNum1 = 0;
    let lineNum2 = 0;
    
    for (const item of diff) {
      switch (item.type) {
        case 'equal':
          lineNum1++;
          lineNum2++;
          result += `  ${lineNum1}:${lineNum2} ${item.value}\n`;
          break;
        case 'added':
          lineNum2++;
          result += `+ ${lineNum1}:${lineNum2} ${item.value}\n`;
          break;
        case 'removed':
          lineNum1++;
          result += `- ${lineNum1}:${lineNum2} ${item.value}\n`;
          break;
      }
    }
    
    return {
      diff: result,
      stats: this.calculateStats(diff),
      formatted: this.highlightDiff(result)
    };
  }

  formatWordDiff(diff, options) {
    let result = '';
    let inChange = false;
    
    for (const item of diff) {
      if (item.type === 'equal') {
        if (inChange) {
          result += '</span> ';
          inChange = false;
        }
        result += item.value + ' ';
      } else if (item.type === 'added') {
        if (!inChange) {
          result += '<span class="diff-added">';
          inChange = true;
        }
        result += `<ins>${item.value}</ins> `;
      } else if (item.type === 'removed') {
        if (!inChange) {
          result += '<span class="diff-removed">';
          inChange = true;
        }
        result += `<del>${item.value}</del> `;
      }
    }
    
    if (inChange) {
      result += '</span>';
    }
    
    return {
      diff: result,
      stats: this.calculateStats(diff),
      formatted: result
    };
  }

  formatCharDiff(diff, options) {
    let result = '';
    let inChange = false;
    
    for (const item of diff) {
      if (item.type === 'equal') {
        if (inChange) {
          result += '</span>';
          inChange = false;
        }
        result += item.value;
      } else if (item.type === 'added') {
        if (!inChange) {
          result += '<span class="diff-change">';
          inChange = true;
        }
        result += `<ins>${item.value}</ins>`;
      } else if (item.type === 'removed') {
        if (!inChange) {
          result += '<span class="diff-change">';
          inChange = true;
        }
        result += `<del>${item.value}</del>`;
      }
    }
    
    if (inChange) {
      result += '</span>';
    }
    
    return {
      diff: result,
      stats: this.calculateStats(diff),
      formatted: result
    };
  }

  calculateStats(diff) {
    const stats = {
      added: 0,
      removed: 0,
      unchanged: 0,
      total: diff.length,
      similarity: 0
    };
    
    for (const item of diff) {
      if (item.type === 'added') {
        stats.added++;
      } else if (item.type === 'removed') {
        stats.removed++;
      } else {
        stats.unchanged++;
      }
    }
    
    if (stats.total > 0) {
      stats.similarity = Math.round((stats.unchanged / stats.total) * 100);
    }
    
    return stats;
  }

  highlightDiff(diffText) {
    const lines = diffText.split('\n');
    let highlighted = '';
    
    for (const line of lines) {
      if (line.startsWith('+')) {
        highlighted += `<div class="diff-line diff-added">${this.escapeHtml(line)}</div>`;
      } else if (line.startsWith('-')) {
        highlighted += `<div class="diff-line diff-removed">${this.escapeHtml(line)}</div>`;
      } else {
        highlighted += `<div class="diff-line diff-equal">${this.escapeHtml(line)}</div>`;
      }
    }
    
    return highlighted;
  }

  escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  merge(text1, text2, base = null) {
    if (!base) {
      base = text1;
    }
    
    const diff1 = this.compare(base, text1);
    const diff2 = this.compare(base, text2);
    
    // Simple three-way merge
    const lines1 = text1.split('\n');
    const lines2 = text2.split('\n');
    const baseLines = base.split('\n');
    
    const merged = [];
    const conflicts = [];
    
    const maxLength = Math.max(lines1.length, lines2.length, baseLines.length);
    
    for (let i = 0; i < maxLength; i++) {
      const line1 = lines1[i] || '';
      const line2 = lines2[i] || '';
      const baseLine = baseLines[i] || '';
      
      if (line1 === line2) {
        merged.push(line1);
      } else if (line1 === baseLine) {
        merged.push(line2);
      } else if (line2 === baseLine) {
        merged.push(line1);
      } else {
        // Conflict
        conflicts.push({
          line: i + 1,
          base: baseLine,
          version1: line1,
          version2: line2
        });
        merged.push(`<<<<<<< Version 1\n${line1}\n=======\n${line2}\n>>>>>>> Version 2`);
      }
    }
    
    return {
      merged: merged.join('\n'),
      conflicts,
      hasConflicts: conflicts.length > 0
    };
  }

  createPatch(text1, text2) {
    const diff = this.compareByLine(text1, text2, { contextLines: 3 });
    const lines1 = text1.split('\n');
    const lines2 = text2.split('\n');
    
    let patch = `--- Original\n+++ Modified\n`;
    let inHunk = false;
    let hunkStart = 0;
    
    const diffLines = diff.diff.split('\n');
    let i = 0;
    
    while (i < diffLines.length) {
      const line = diffLines[i];
      
      if (line.startsWith('+') || line.startsWith('-')) {
        if (!inHunk) {
          // Start new hunk
          hunkStart = i;
          inHunk = true;
          patch += `@@ -${lines1.length},${lines1.length} +${lines2.length},${lines2.length} @@\n`;
        }
        patch += line + '\n';
      } else if (inHunk) {
        // End hunk if we have enough context
        let contextCount = 0;
        let j = i;
        
        while (j < diffLines.length && contextCount < 3 && !diffLines[j].startsWith('+') && !diffLines[j].startsWith('-')) {
          contextCount++;
          j++;
        }
        
        if (j >= diffLines.length || diffLines[j].startsWith('+') || diffLines[j].startsWith('-')) {
          // Another change is coming, end this hunk
          inHunk = false;
          i--; // Re-process this line
        }
      }
      
      i++;
    }
    
    return patch;
  }
}

// Initialize globally
window.textcraftDiff = new TextDiff();
