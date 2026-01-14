// TextCraft Pro Column Text Aligner
class ColumnAligner {
  constructor() {
    this.delimiters = {
      tab: '\t',
      comma: ',',
      space: ' ',
      pipe: '|',
      semicolon: ';'
    };
  }

  align(text, options = {}) {
    const {
      delimiter = 'tab',
      alignments = 'left',
      minColumnWidth = 0,
      padding = 1,
      format = 'plain'
    } = options;

    const delimiterChar = this.delimiters[delimiter] || delimiter;
    const lines = text.split('\n');
    
    // Parse all lines to find columns
    const parsedLines = lines.map(line => {
      if (delimiter === 'fixed') {
        return this.parseFixedWidth(line, minColumnWidth);
      }
      return line.split(delimiterChar).map(cell => cell.trim());
    });

    // Find maximum width for each column
    const maxWidths = this.getMaxWidths(parsedLines);
    
    // Apply minimum column width
    for (let i = 0; i < maxWidths.length; i++) {
      if (maxWidths[i] < minColumnWidth) {
        maxWidths[i] = minColumnWidth;
      }
    }

    // Align each line
    const alignedLines = parsedLines.map(cells => {
      return this.alignCells(cells, maxWidths, alignments, padding);
    });

    // Format output
    if (format === 'markdown') {
      return this.toMarkdownTable(alignedLines, maxWidths, alignments);
    } else if (format === 'html') {
      return this.toHTMLTable(alignedLines, alignments);
    } else if (format === 'csv') {
      return this.toCSV(alignedLines, delimiter);
    }

    return alignedLines.join('\n');
  }

  parseFixedWidth(line, columnWidth) {
    const cells = [];
    let pos = 0;
    
    while (pos < line.length) {
      const cell = line.substring(pos, Math.min(pos + columnWidth, line.length));
      cells.push(cell.trim());
      pos += columnWidth;
    }
    
    return cells;
  }

  getMaxWidths(parsedLines) {
    const maxWidths = [];
    
    for (const cells of parsedLines) {
      for (let i = 0; i < cells.length; i++) {
        const cellWidth = cells[i].length;
        if (maxWidths[i] === undefined || cellWidth > maxWidths[i]) {
          maxWidths[i] = cellWidth;
        }
      }
    }
    
    return maxWidths;
  }

  alignCells(cells, maxWidths, alignments, padding) {
    const alignmentArray = Array.isArray(alignments) ? alignments : alignments.split('');
    const padStr = ' '.repeat(padding);
    
    return cells.map((cell, index) => {
      const maxWidth = maxWidths[index] || 0;
      const alignment = alignmentArray[index] || 'left';
      
      let alignedCell;
      switch (alignment) {
        case 'right':
          alignedCell = cell.padStart(maxWidth);
          break;
        case 'center':
          const totalPadding = maxWidth - cell.length;
          const leftPadding = Math.floor(totalPadding / 2);
          const rightPadding = totalPadding - leftPadding;
          alignedCell = ' '.repeat(leftPadding) + cell + ' '.repeat(rightPadding);
          break;
        case 'left':
        default:
          alignedCell = cell.padEnd(maxWidth);
          break;
      }
      
      return padStr + alignedCell + padStr;
    }).join('');
  }

  toMarkdownTable(alignedLines, maxWidths, alignments) {
    if (alignedLines.length === 0) return '';
    
    const header = alignedLines[0];
    const separator = maxWidths.map((width, index) => {
      const alignment = (Array.isArray(alignments) ? alignments[index] : alignments[index]) || 'left';
      const dashes = '-'.repeat(width);
      
      if (alignment === 'center') {
        return ':' + dashes.slice(1, -1) + ':';
      } else if (alignment === 'right') {
        return dashes.slice(0, -1) + ':';
      } else {
        return ':' + dashes.slice(1);
      }
    }).join('|');

    const rows = alignedLines.slice(1);
    
    return [
      '|' + header.trim() + '|',
      '|' + separator + '|',
      ...rows.map(row => '|' + row.trim() + '|')
    ].join('\n');
  }

  toHTMLTable(alignedLines, alignments) {
    const alignmentArray = Array.isArray(alignments) ? alignments : alignments.split('');
    
    const thead = alignedLines.length > 0 ? 
      `<thead><tr>${alignedLines[0].split('  ').filter(cell => cell.trim()).map((cell, index) => 
        `<th style="text-align: ${this.getAlignmentCSS(alignmentArray[index])}">${cell.trim()}</th>`
      ).join('')}</tr></thead>` : '';
    
    const tbody = alignedLines.length > 1 ? 
      `<tbody>${alignedLines.slice(1).map(row => 
        `<tr>${row.split('  ').filter(cell => cell.trim()).map((cell, index) => 
          `<td style="text-align: ${this.getAlignmentCSS(alignmentArray[index])}">${cell.trim()}</td>`
        ).join('')}</tr>`
      ).join('')}</tbody>` : '';
    
    return `<table border="1" style="border-collapse: collapse;">${thead}${tbody}</table>`;
  }

  getAlignmentCSS(alignment) {
    switch (alignment) {
      case 'left': return 'left';
      case 'right': return 'right';
      case 'center': return 'center';
      default: return 'left';
    }
  }

  toCSV(alignedLines, delimiter) {
    const delimiterChar = delimiter === 'comma' ? ',' : 
                         delimiter === 'tab' ? '\t' :
                         delimiter === 'pipe' ? '|' :
                         delimiter === 'semicolon' ? ';' : ',';
    
    return alignedLines.map(row => {
      const cells = row.split('  ').filter(cell => cell.trim()).map(cell => {
        const trimmed = cell.trim();
        // Escape quotes and wrap in quotes if contains delimiter or quotes
        if (trimmed.includes(delimiterChar) || trimmed.includes('"') || trimmed.includes('\n')) {
          return '"' + trimmed.replace(/"/g, '""') + '"';
        }
        return trimmed;
      });
      return cells.join(delimiterChar);
    }).join('\n');
  }

  detectFormat(text) {
    const lines = text.split('\n').slice(0, 10); // Check first 10 lines
    let maxCommas = 0;
    let maxTabs = 0;
    let maxPipes = 0;
    let maxSemicolons = 0;
    
    for (const line of lines) {
      const commas = (line.match(/,/g) || []).length;
      const tabs = (line.match(/\t/g) || []).length;
      const pipes = (line.match(/\|/g) || []).length;
      const semicolons = (line.match(/;/g) || []).length;
      
      maxCommas = Math.max(maxCommas, commas);
      maxTabs = Math.max(maxTabs, tabs);
      maxPipes = Math.max(maxPipes, pipes);
      maxSemicolons = Math.max(maxSemicolons, semicolons);
    }
    
    const counts = {
      comma: maxCommas,
      tab: maxTabs,
      pipe: maxPipes,
      semicolon: maxSemicolons
    };
    
    const max = Math.max(...Object.values(counts));
    
    if (max === 0) return 'plain';
    
    for (const [format, count] of Object.entries(counts)) {
      if (count === max) return format;
    }
    
    return 'plain';
  }

  transpose(text, delimiter = 'tab') {
    const delimiterChar = this.delimiters[delimiter] || delimiter;
    const lines = text.split('\n').map(line => line.split(delimiterChar));
    
    // Find max columns
    const maxCols = Math.max(...lines.map(line => line.length));
    
    // Transpose
    const transposed = [];
    for (let col = 0; col < maxCols; col++) {
      const newRow = [];
      for (let row = 0; row < lines.length; row++) {
        newRow.push(lines[row][col] || '');
      }
      transposed.push(newRow);
    }
    
    return transposed.map(row => row.join(delimiterChar)).join('\n');
  }

  sortByColumn(text, columnIndex = 0, direction = 'asc', delimiter = 'tab') {
    const delimiterChar = this.delimiters[delimiter] || delimiter;
    const lines = text.split('\n');
    
    const parsed = lines.map((line, index) => ({
      original: line,
      cells: line.split(delimiterChar),
      index
    }));
    
    parsed.sort((a, b) => {
      const aVal = a.cells[columnIndex] || '';
      const bVal = b.cells[columnIndex] || '';
      
      let comparison;
      
      // Try numeric comparison first
      const aNum = parseFloat(aVal.replace(/[^0-9.-]/g, ''));
      const bNum = parseFloat(bVal.replace(/[^0-9.-]/g, ''));
      
      if (!isNaN(aNum) && !isNaN(bNum)) {
        comparison = aNum - bNum;
      } else {
        // String comparison
        comparison = aVal.localeCompare(bVal);
      }
      
      return direction === 'asc' ? comparison : -comparison;
    });
    
    return parsed.map(p => p.original).join('\n');
  }
}

// Initialize globally
window.textcraftColumnAligner = new ColumnAligner();
