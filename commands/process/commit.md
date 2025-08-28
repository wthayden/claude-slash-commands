# Smart Commit Command

## Purpose
Create a well-formatted conventional commit with detailed description, stage all changes, commit, and push to origin.

## Instructions

1. **Check git status** to see what files have been modified
2. **Determine the commit type** based on the changes:
   - `fix:` for bug fixes
   - `feat:` for new features
   - `refactor:` for code restructuring without changing functionality
   - `docs:` for documentation only
   - `style:` for formatting, missing semicolons, etc.
   - `test:` for adding or fixing tests
   - `chore:` for maintenance tasks, dependency updates, etc.

3. **Create the commit message** with this structure:
   ```
   <type>: <subject line - max 50 chars>
   
   <body - explain WHY the change was made>
   
   Key changes:
   - <bullet point 1>
   - <bullet point 2>
   - <bullet point 3>
   
   🤖 Generated with [Claude Code](https://claude.ai/code)
   
   Co-Authored-By: Claude <noreply@anthropic.com>
   ```

4. **Before committing**:
   - Run linting: `npm run lint` to automatically fix code style issues
   - Show a summary of what will be committed
   - If there are untracked files, ask if they should be included

5. **Execute the commit**:
   ```bash
   npm run lint  # Run linting and auto-fix issues
   git add -A  # Stage all changes (including any lint fixes)
   git commit -m "<your formatted message>"
   git push origin HEAD  # Push to current branch
   ```

6. **After committing**:
   - Show the commit hash
   - Confirm the push was successful
   - Display the current branch status

## Important Guidelines
- Keep subject line under 50 characters
- Use imperative mood ("fix bug" not "fixed bug")
- Focus on WHY the change was made, not just what changed
- Reference issue numbers if applicable
- Be concise but complete in bullet points

## Example Output
```
fix: Resolve chart data ID mismatch in SimpleNumbers

Fixed issue where chart selections showed "No data series available"
due to ID generation inconsistencies between components.

Key changes:
- Unified ID generation logic across table and data processor
- Added shared utility for departmental gross profit calculations  
- Fixed Map vs Object handling in chart data lookup

Resolves #8

🤖 Generated with [Claude Code](https://claude.ai/code)

Co-Authored-By: Claude <noreply@anthropic.com>
```