// TextCraft Pro QR Code Generator
class QRCodeGenerator {
  constructor() {
    this.canvas = document.createElement('canvas');
    this.ctx = this.canvas.getContext('2d');
    this.defaultSize = 256;
    this.margin = 4;
  }

  async generate(text, options = {}) {
    const {
      size = this.defaultSize,
      margin = this.margin,
      darkColor = '#000000',
      lightColor = '#FFFFFF',
      logo = null,
      logoSize = 0.2,
      errorCorrection = 'M' // L, M, Q, H
    } = options;

    // Validate input
    if (!text || text.trim() === '') {
      throw new Error('Text cannot be empty');
    }

    if (size < 50 || size > 2000) {
      throw new Error('Size must be between 50 and 2000 pixels');
    }

    // Generate QR code matrix using simple algorithm
    const qrMatrix = this.generateQRMatrix(text, errorCorrection);
    
    // Set canvas size
    this.canvas.width = size;
    this.canvas.height = size;
    
    // Clear canvas
    this.ctx.fillStyle = lightColor;
    this.ctx.fillRect(0, 0, size, size);
    
    // Calculate cell size
    const matrixSize = qrMatrix.length;
    const cellSize = (size - 2 * margin) / matrixSize;
    
    // Draw QR code
    this.ctx.fillStyle = darkColor;
    
    for (let y = 0; y < matrixSize; y++) {
      for (let x = 0; x < matrixSize; x++) {
        if (qrMatrix[y][x]) {
          this.ctx.fillRect(
            margin + x * cellSize,
            margin + y * cellSize,
            cellSize,
            cellSize
          );
        }
      }
    }

    // Add logo if provided
    if (logo) {
      await this.addLogo(logo, size, logoSize);
    }

    return this.canvas.toDataURL('image/png');
  }

  generateQRMatrix(text, errorCorrection) {
    // This is a simplified QR code generator
    // In production, use a proper QR code library like qrcode-generator
    
    // For now, create a simple pattern for demonstration
    const size = 21; // Version 1 QR code size
    const matrix = Array(size).fill().map(() => Array(size).fill(false));
    
    // Add finder patterns (simplified)
    this.addFinderPattern(matrix, 0, 0);
    this.addFinderPattern(matrix, 0, size - 7);
    this.addFinderPattern(matrix, size - 7, 0);
    
    // Add timing patterns
    for (let i = 8; i < size - 8; i++) {
      matrix[6][i] = i % 2 === 0;
      matrix[i][6] = i % 2 === 0;
    }
    
    // Add data (simplified - just a pattern for demo)
    const binaryText = this.textToBinary(text);
    let bitIndex = 0;
    
    for (let y = size - 1; y >= 0; y -= 2) {
      for (let x = size - 1; x >= 0; x--) {
        // Skip finder patterns
        if ((x < 7 && y < 7) || (x < 7 && y > size - 8) || (x > size - 8 && y < 7)) {
          continue;
        }
        
        if (bitIndex < binaryText.length) {
          matrix[y][x] = binaryText[bitIndex] === '1';
          if (y > 0) {
            matrix[y - 1][x] = binaryText[bitIndex] === '1';
          }
          bitIndex++;
        }
      }
    }
    
    return matrix;
  }

  addFinderPattern(matrix, startX, startY) {
    for (let y = 0; y < 7; y++) {
      for (let x = 0; x < 7; x++) {
        const isBorder = x === 0 || x === 6 || y === 0 || y === 6;
        const isInner = x >= 2 && x <= 4 && y >= 2 && y <= 4;
        
        matrix[startY + y][startX + x] = isBorder || isInner;
      }
    }
  }

  textToBinary(text) {
    return text.split('').map(char => {
      const binary = char.charCodeAt(0).toString(2);
      return '00000000'.substring(binary.length) + binary;
    }).join('');
  }

  async addLogo(logoUrl, canvasSize, logoSizeRatio) {
    return new Promise((resolve, reject) => {
      const logoImg = new Image();
      logoImg.crossOrigin = 'anonymous';
      
      logoImg.onload = () => {
        const logoSize = canvasSize * logoSizeRatio;
        const x = (canvasSize - logoSize) / 2;
        const y = (canvasSize - logoSize) / 2;
        
        // Draw white background for logo
        this.ctx.fillStyle = '#FFFFFF';
        this.ctx.fillRect(x - 2, y - 2, logoSize + 4, logoSize + 4);
        
        // Draw logo
        this.ctx.drawImage(logoImg, x, y, logoSize, logoSize);
        resolve();
      };
      
      logoImg.onerror = reject;
      logoImg.src = logoUrl;
    });
  }

  downloadQRCode(dataUrl, filename = 'qrcode.png') {
    const link = document.createElement('a');
    link.href = dataUrl;
    link.download = filename;
    link.click();
  }

  generateForURL(url, options = {}) {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://' + url;
    }
    return this.generate(url, options);
  }

  generateForEmail(email, subject = '', body = '', options = {}) {
    const mailto = `mailto:${email}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
    return this.generate(mailto, options);
  }

  generateForPhone(phone, options = {}) {
    const tel = `tel:${phone}`;
    return this.generate(tel, options);
  }

  generateForWifi(ssid, password, encryption = 'WPA', hidden = false, options = {}) {
    const wifiString = `WIFI:S:${ssid};T:${encryption};P:${password};H:${hidden};`;
    return this.generate(wifiString, options);
  }
}

// Initialize globally
window.textcraftQRCode = new QRCodeGenerator();
