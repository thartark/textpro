// TextCraft Pro - Analytics Module
// Phase 2: Advanced text analytics

class TextAnalytics {
    constructor() {
        this.metrics = {
            words: 0,
            characters: 0,
            sentences: 0,
            paragraphs: 0,
            readingTime: 0,
            speakingTime: 0,
            readability: 0,
            gradeLevel: 0,
            keywordDensity: {},
            passiveVoice: 0,
            avgSentenceLength: 0,
            uniqueWords: 0,
            vocabularyRichness: 0
        };
    }
    
    analyzeText(text) {
        if (!text || !text.trim()) {
            return this.getEmptyMetrics();
        }
        
        const words = this.getWords(text);
        const sentences = this.getSentences(text);
        const paragraphs = this.getParagraphs(text);
        
        this.metrics = {
            words: words.length,
            characters: text.length,
            sentences: sentences.length,
            paragraphs: paragraphs.length,
            readingTime: this.calculateReadingTime(text),
            speakingTime: this.calculateSpeakingTime(text),
            readability: this.calculateReadability(text),
            gradeLevel: this.calculateGradeLevel(text),
            keywordDensity: this.calculateKeywordDensity(words),
            passiveVoice: this.calculatePassiveVoice(sentences),
            avgSentenceLength: this.calculateAvgSentenceLength(words, sentences),
            uniqueWords: this.calculateUniqueWords(words),
            vocabularyRichness: this.calculateVocabularyRichness(words)
        };
        
        return this.metrics;
    }
    
    getWords(text) {
        return text.toLowerCase()
            .replace(/[^\w\s]/g, ' ')
            .split(/\s+/)
            .filter(word => word.length > 0);
    }
    
    getSentences(text) {
        return text.split(/[.!?]+/)
            .map(s => s.trim())
            .filter(s => s.length > 0);
    }
    
    getParagraphs(text) {
        return text.split(/\n\s*\n/)
            .map(p => p.trim())
            .filter(p => p.length > 0);
    }
    
    calculateReadingTime(text) {
        const words = this.getWords(text).length;
        const wordsPerMinute = 200; // Average reading speed
        return Math.ceil(words / wordsPerMinute);
    }
    
    calculateSpeakingTime(text) {
        const words = this.getWords(text).length;
        const wordsPerMinute = 150; // Average speaking speed
        return Math.ceil(words / wordsPerMinute);
    }
    
    calculateReadability(text) {
        // Flesch Reading Ease Score
        const words = this.getWords(text);
        const sentences = this.getSentences(text);
        
        if (words.length === 0 || sentences.length === 0) return 100;
        
        const totalSyllables = this.countSyllables(text);
        const wordsPerSentence = words.length / sentences.length;
        const syllablesPerWord = totalSyllables / words.length;
        
        const score = 206.835 - (1.015 * wordsPerSentence) - (84.6 * syllablesPerWord);
        return Math.max(0, Math.min(100, Math.round(score)));
    }
    
    calculateGradeLevel(text) {
        // Flesch-Kincaid Grade Level
        const words = this.getWords(text);
        const sentences = this.getSentences(text);
        
        if (words.length === 0 || sentences.length === 0) return 0;
        
        const totalSyllables = this.countSyllables(text);
        const wordsPerSentence = words.length / sentences.length;
        const syllablesPerWord = totalSyllables / words.length;
        
        const gradeLevel = (0.39 * wordsPerSentence) + (11.8 * syllablesPerWord) - 15.59;
        return Math.max(1, Math.min(12, Math.round(gradeLevel * 10) / 10));
    }
    
    countSyllables(text) {
        const words = text.toLowerCase()
            .replace(/[^\w\s]/g, ' ')
            .split(/\s+/)
            .filter(word => word.length > 0);
        
        let syllableCount = 0;
        const vowelPattern = /[aeiouy]+/g;
        const exceptions = {
            'the': 1, 'and': 1, 'but': 1, 'for': 1, 'not': 1,
            'you': 1, 'are': 1, 'was': 1, 'were': 1, 'been': 1
        };
        
        for (const word of words) {
            if (exceptions[word]) {
                syllableCount += exceptions[word];
                continue;
            }
            
            let wordSyllables = 0;
            const vowels = word.match(vowelPattern);
            if (vowels) {
                wordSyllables = vowels.length;
            }
            
            // Adjust for silent e
            if (word.endsWith('e') && wordSyllables > 1) {
                wordSyllables--;
            }
            
            // Adjust for consecutive vowels
            wordSyllables = Math.max(1, wordSyllables);
            
            syllableCount += wordSyllables;
        }
        
        return syllableCount;
    }
    
    calculateKeywordDensity(words) {
        const wordFrequency = {};
        const stopWords = new Set([
            'a', 'an', 'the', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
            'of', 'with', 'by', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
            'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would', 'shall',
            'should', 'may', 'might', 'must', 'can', 'could'
        ]);
        
        // Count word frequencies
        for (const word of words) {
            const cleanWord = word.toLowerCase().replace(/[^a-z]/g, '');
            if (cleanWord.length > 2 && !stopWords.has(cleanWord)) {
                wordFrequency[cleanWord] = (wordFrequency[cleanWord] || 0) + 1;
            }
        }
        
        // Calculate density
        const totalWords = words.length;
        const density = {};
        
        for (const [word, count] of Object.entries(wordFrequency)) {
            if (count > 1) { // Only include words that appear more than once
                density[word] = {
                    count: count,
                    percentage: Math.round((count / totalWords) * 1000) / 10, // One decimal
                    score: Math.min(100, Math.round((count / totalWords) * 10000))
                };
            }
        }
        
        // Sort by frequency
        return Object.entries(density)
            .sort(([,a], [,b]) => b.count - a.count)
            .slice(0, 20) // Top 20 keywords
            .reduce((obj, [key, value]) => {
                obj[key] = value;
                return obj;
            }, {});
    }
    
    calculatePassiveVoice(sentences) {
        const passivePatterns = [
            /\bis\s+[a-z]+\s+by\b/gi,
            /\bare\s+[a-z]+\s+by\b/gi,
            /\bwas\s+[a-z]+\s+by\b/gi,
            /\bwere\s+[a-z]+\s+by\b/gi,
            /\bbe\s+[a-z]+\s+by\b/gi,
            /\bbeing\s+[a-z]+\s+by\b/gi,
            /\bbeen\s+[a-z]+\s+by\b/gi,
            /\bget\s+[a-z]+\s+by\b/gi,
            /\bgets\s+[a-z]+\s+by\b/gi,
            /\bgot\s+[a-z]+\s+by\b/gi,
            /\bgotten\s+[a-z]+\s+by\b/gi
        ];
        
        let passiveCount = 0;
        
        for (const sentence of sentences) {
            for (const pattern of passivePatterns) {
                if (pattern.test(sentence)) {
                    passiveCount++;
                    break;
                }
            }
        }
        
        return {
            count: passiveCount,
            percentage: sentences.length > 0 ? Math.round((passiveCount / sentences.length) * 100) : 0,
            sentences: sentences.filter(s => {
                return passivePatterns.some(pattern => pattern.test(s));
            })
        };
    }
    
    calculateAvgSentenceLength(words, sentences) {
        if (sentences.length === 0) return 0;
        return Math.round(words.length / sentences.length);
    }
    
    calculateUniqueWords(words) {
        const uniqueSet = new Set(words);
        return {
            count: uniqueSet.size,
            percentage: words.length > 0 ? Math.round((uniqueSet.size / words.length) * 100) : 0,
            words: Array.from(uniqueSet).sort()
        };
    }
    
    calculateVocabularyRichness(words) {
        if (words.length === 0) return 0;
        const uniqueWords = new Set(words).size;
        
        // Type-token ratio with adjustment for text length
        const ttr = uniqueWords / words.length;
        
        // Adjust for text length (Herdan's C)
        const c = Math.log(uniqueWords) / Math.log(words.length);
        
        // Combine metrics (0-100 scale)
        const score = Math.round((ttr * 0.7 + c * 0.3) * 100);
        return Math.max(0, Math.min(100, score));
    }
    
    getReadabilityDescription(score) {
        if (score >= 90) return "Very Easy (5th grade)";
        if (score >= 80) return "Easy (6th grade)";
        if (score >= 70) return "Fairly Easy (7th grade)";
        if (score >= 60) return "Standard (8th-9th grade)";
        if (score >= 50) return "Fairly Difficult (10th-12th grade)";
        if (score >= 30) return "Difficult (College)";
        return "Very Difficult (College graduate)";
    }
    
    getGradeLevelDescription(grade) {
        if (grade <= 6) return "Elementary School";
        if (grade <= 8) return "Middle School";
        if (grade <= 12) return "High School";
        return "College/Professional";
    }
    
    getVocabularyScoreDescription(score) {
        if (score >= 80) return "Excellent";
        if (score >= 60) return "Good";
        if (score >= 40) return "Average";
        if (score >= 20) return "Basic";
        return "Limited";
    }
    
    getEmptyMetrics() {
        return {
            words: 0,
            characters: 0,
            sentences: 0,
            paragraphs: 0,
            readingTime: 0,
            speakingTime: 0,
            readability: 0,
            gradeLevel: 0,
            keywordDensity: {},
            passiveVoice: { count: 0, percentage: 0, sentences: [] },
            avgSentenceLength: 0,
            uniqueWords: { count: 0, percentage: 0, words: [] },
            vocabularyRichness: 0
        };
    }
}

// Export for use in content.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = TextAnalytics;
}
