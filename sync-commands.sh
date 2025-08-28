#!/bin/bash
# Sync Claude slash commands to current project

REPO_URL="${1:-https://github.com/wthayden/claude-slash-commands}"
echo "🔄 Syncing Claude commands from $REPO_URL..."

# Create temp directory
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Clone commands
git clone --depth 1 "$REPO_URL" "$TEMP_DIR" 2>/dev/null || {
    echo "❌ Failed to clone commands repository"
    exit 1
}

# Backup existing if present
if [ -d ".claude/commands" ]; then
    echo "📦 Backing up existing commands..."
    mv .claude/commands ".claude/commands.backup-$(date +%Y%m%d%H%M%S)"
fi

# Copy new commands
mkdir -p .claude
cp -r "$TEMP_DIR/commands" .claude/

echo "✅ Commands synced successfully!"
echo ""
echo "📁 Available command categories:"
ls -1 .claude/commands/ | grep -v "^\\." | head -10
