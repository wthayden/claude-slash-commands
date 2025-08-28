# Review and Learn Command

## Purpose
Post-implementation review to extract learnings, update patterns, and continuously improve the development process.

## Usage
```
/process:review-and-learn [branch-name|commit-hash]
```

Run this after completing `/process:issue-implement` to capture learnings.

## Process

### Phase 1: Extract Learnings

#### 1. Analyze What Patterns Worked Well
- Review successful implementations
- Identify reusable code patterns
- Note effective testing strategies
- Capture architectural decisions that paid off

#### 2. Identify Mistakes Made
- Review failed tests or bugs encountered
- Note incorrect assumptions
- Identify areas that required rework
- Capture time-consuming detours

#### 3. Determine Speed Improvements
- Identify repetitive tasks that could be automated
- Note missing tools or commands
- Capture common code snippets for reuse
- Find opportunities for better templates

### Phase 2: Apply Learnings

#### 1. Update Command Templates
- Enhance existing commands with new patterns
- Add new checks or validations discovered
- Update default implementations
- Improve error handling based on issues found

#### 2. Create New Review Rules
- Add new linting rules for common mistakes
- Create validation checks for patterns
- Update testing templates
- Enhance CI/CD checks

#### 3. Document in LEARNED.md
- Add new patterns to pattern library
- Document antipatterns to avoid
- Update troubleshooting guides
- Create reusable code snippets

## Implementation Steps

### 1. Gather Implementation Data
```bash
# Get recent changes
git log --oneline -10

# Review test results
npm test -- --coverage

# Check for TODOs or FIXMEs
grep -r "TODO\|FIXME" --include="*.js" --include="*.ts" .

# Analyze code complexity
npx complexity-report-cli src/
```

### 2. Extract Patterns
```markdown
## Patterns That Worked
- [Pattern Name]: [Description]
  ```code
  // Example implementation
  ```

## Mistakes to Avoid
- [Mistake]: [Why it happened] -> [How to prevent]

## Speed Improvements
- [Task]: [Current approach] -> [Better approach]
```

### 3. Update Templates
- Identify which command templates need updates
- Apply learnings to templates
- Test updated templates

### 4. Document Everything
```markdown
# LEARNED.md Update Template

## Issue #[number]: [title]
Date: [date]

### What Worked Well
- [Success 1]
- [Success 2]

### Challenges Faced
- [Challenge 1] -> Solution: [solution]
- [Challenge 2] -> Solution: [solution]

### Patterns Discovered
```code
// Pattern implementation
```

### Time Savers for Next Time
- [Automation opportunity]
- [Reusable component]
- [Command shortcut]

### Command Updates Made
- Updated: [command] - [change made]
- Created: [new command] - [purpose]
```

## Example Review Session

```bash
# After implementing issue #12 (Chart date formatting)

## Extract
1. **What worked well?**
   - TDD approach caught edge cases early
   - Date formatting utility is reusable
   - Test-first helped clarify requirements

2. **What mistakes were made?**
   - Initially forgot about timezone handling
   - Didn't check for null dates first
   - Overlooked existing date utilities in codebase

3. **What would speed this up?**
   - A date formatting snippet library
   - Template for chart-related tests
   - Utility to scan for existing helpers

## Apply
1. **Update Templates**
   - Add timezone handling to date templates
   - Include null checks in test templates
   - Add "search for existing utilities" step

2. **New Review Rules**
   - Always check for existing utilities before creating new ones
   - Date handling must consider timezones
   - Null/undefined checks required for all formatters

3. **Document in LEARNED.md**
   ```markdown
   ## Issue #12: Chart Date Formatting
   
   ### Pattern: Safe Date Formatter
   ```javascript
   const formatDate = (date, format = 'MMM YYYY') => {
     if (!date) return 'N/A';
     if (!(date instanceof Date)) {
       date = new Date(date);
     }
     if (isNaN(date.getTime())) return 'Invalid Date';
     // Use consistent timezone handling
     return date.toLocaleDateString('en-US', { 
       timeZone: 'UTC',
       ...formatOptions 
     });
   };
   ```
   
   ### Speed Improvement
   Before: Write date formatter from scratch each time
   After: Use `formatDate` utility from utils/date.js
   ```
```

## Automation Hooks

### Post-Implementation Hook
```bash
# .claude/hooks/post-implement.sh
#!/bin/bash
echo "🎯 Implementation complete! Run review-and-learn:"
echo "claude /process:review-and-learn"
```

### Integration with CI/CD
- Automatically extract metrics from builds
- Track test coverage improvements
- Monitor build time changes
- Identify flaky tests

## Benefits
1. **Continuous Improvement**: Each implementation makes the next one better
2. **Knowledge Preservation**: Learnings aren't lost between sessions
3. **Pattern Library**: Build reusable solutions over time
4. **Mistake Prevention**: Avoid repeating the same errors
5. **Speed Optimization**: Reduce time on repetitive tasks

## Related Commands
- `/process:issue-implement` - Implementation phase
- `/issue-creator` - Create well-structured issues
- `/parallel-implement` - Implement multiple issues