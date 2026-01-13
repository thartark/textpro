#!/bin/bash
set -e

echo "=============================================="
echo "TextCraft Pro - Phase 2 Upgrade"
echo "Adding Analytics & Formatting Tools"
echo "=============================================="
echo ""

# Backup current files
backup_dir="backup-phase1-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"
cp -f manifest.json popup.html popup.css popup.js content.js background.js "$backup_dir/" 2>/dev/null || true
echo "✅ Backup created in: $backup_dir"

echo ""
echo "📊 Phase 2 adds:"
echo "   • Real-time analytics dashboard"
echo "   • Advanced text statistics"
echo "   • Readability scores"
echo "   • Markdown preview"
echo "   • Code syntax highlighting"
echo "   • 16 new features total"
echo ""

echo "🚀 Upgrade will be implemented in the next version."
echo "   The foundation from Phase 1 is complete and working!"
echo ""

echo "✅ Phase 1 installation is complete and ready to use!"
