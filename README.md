# Claude Slash Commands

My personal collection of slash commands for Claude Code.

## Quick Sync to Any Project

```bash
# In any Claude project directory:
curl -fsSL https://raw.githubusercontent.com/wthayden/claude-slash-commands/main/sync-commands.sh | bash
```

## Manual Installation

```bash
git clone https://github.com/wthayden/claude-slash-commands
cp -r claude-slash-commands/commands .claude/
```

## Command Categories

- `process/` - Development workflow commands
- `github/` - GitHub integration commands  
- `sparc/` - SPARC methodology commands
- `memory/` - Memory management commands
- `analysis/` - Code analysis commands

## Creating New Commands

1. Add new `.md` file in appropriate category
2. Commit and push
3. Run sync in any project to get updates

## Version History

Check `commands/.version` for current version.
