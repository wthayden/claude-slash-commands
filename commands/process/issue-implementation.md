---
description: "Implement GitHub issue using TDD approach with proper architecture and learned patterns"
argument-hint: "[issue-number] - Optional issue number, will list open issues if not provided"
allowed-tools:
  - bash
  - read
  - write
  - edit
  - multiedit
  - task
  - grep
  - glob
  - todoupdate
---

# TDD Issue Implementation with Learned Patterns

I'll help you implement a GitHub issue using Test-Driven Development, proper componentized architecture, and applying learned patterns from previous implementations.

## TDD Cycle
1. **Red** 🔴 - Write failing tests that define expected behavior
2. **Green** 🟢 - Write minimal code to make tests pass
3. **Refactor** 🔵 - Improve code quality while keeping tests passing

## Step 1: Select Issue & Create Branch

<bash>
ISSUE_NUMBER="${ARGUMENTS:-}"

if [ -z "$ISSUE_NUMBER" ]; then
  echo "📋 Fetching open issues..."
  echo ""
  gh issue list --state open --json number,title,labels --limit 20 | \
    jq -r '.[] | "  #\(.number): \(.title) [\(.labels | map(.name) | join(", "))]"'
  echo ""
  echo "Please specify an issue number to implement"
  exit 0
fi

echo "🔍 Fetching issue #$ISSUE_NUMBER details..."

# Create branch using GitHub's issue develop feature
echo "🌿 Creating branch for issue #$ISSUE_NUMBER..."
gh issue develop $ISSUE_NUMBER --checkout

# Get the current branch name
BRANCH_NAME=$(git branch --show-current)
echo "✅ Created and checked out branch: $BRANCH_NAME"
</bash>

## Step 2: Extract Issue Context & Load Patterns

<bash>
# Get comprehensive issue data including comments
gh issue view $ISSUE_NUMBER --json title,body,labels,comments,assignees > /tmp/issue-$ISSUE_NUMBER.json

# Extract key information
ISSUE_TITLE=$(jq -r '.title' /tmp/issue-$ISSUE_NUMBER.json)
ISSUE_BODY=$(jq -r '.body' /tmp/issue-$ISSUE_NUMBER.json)
ISSUE_LABELS=$(jq -r '.labels[].name' /tmp/issue-$ISSUE_NUMBER.json | tr '\n' ', ')

echo "📄 Issue Summary:"
echo "  Title: $ISSUE_TITLE"
echo "  Labels: ${ISSUE_LABELS%,}"
echo ""

# Load learned patterns
echo "📚 Loading learned patterns from LEARNED.md..."
if [ -f "LEARNED.md" ]; then
  echo "Found patterns from previous implementations:"
  grep -A5 -i "similar\|pattern\|lesson" LEARNED.md | head -20
else
  echo "No LEARNED.md found - will create one after implementation"
fi
echo ""
</bash>

## Step 3: Parse Implementation Details

I'll analyze the issue to extract:
- **Acceptance criteria** - What defines success
- **Implementation plan** - Steps from issue description
- **Technical requirements** - Specific constraints
- **Architecture patterns** - Reusable components needed

<bash>
# Display the issue body for analysis
echo "📝 Issue Description:"
echo "$ISSUE_BODY" | head -50
echo ""

# Look for acceptance criteria
echo "✅ Acceptance Criteria:"
echo "$ISSUE_BODY" | grep -A 20 -i "acceptance criteria" || echo "No explicit acceptance criteria found"
echo ""

# Look for technical details
echo "🔧 Technical Details:"
echo "$ISSUE_BODY" | grep -A 10 -i "technical" || echo "No explicit technical details found"
echo ""

# Check for related files mentioned
echo "📁 Files/Components Mentioned:"
echo "$ISSUE_BODY" | grep -E "(src/|components/|utils/|services/|hooks/)" || echo "No specific files mentioned"
</bash>

## Step 4: TDD Implementation Plan

Based on the issue analysis, I'll now:

### 4.1: Test Planning & Execution (Red Phase)
- Create test file structure
- Write tests for each acceptance criterion
- **Run tests to ensure they fail** (Red state)
  ```bash
  npm test -- --watch
  # or yarn test --watch
  # or jest --watch
  ```
- Verify failures are for the right reasons
- Apply test patterns from LEARNED.md

### 4.2: Implementation & Testing (Green Phase)
- Follow implementation plan from issue
- Write minimal code to pass each test
- **Run tests after each change**
  ```bash
  npm test -- --coverage
  ```
- Apply successful patterns from LEARNED.md
- Avoid known antipatterns
- Continue until all tests pass (Green state)

### 4.3: Refactoring & Validation (Blue Phase)
- Extract common functionality
- Ensure proper component architecture:
  - Reusable components in `/src/components/shared/`
  - Utilities in `/src/utils/`
  - Services in `/src/services/`
  - Hooks in `/src/hooks/`
- **Run tests continuously during refactoring**
  ```bash
  npm test -- --watchAll
  ```
- Improve code quality while keeping tests green
- Check final coverage meets targets

### Architecture Checklist:
- [ ] Is this feature reusable across multiple pages?
- [ ] Should this be a shared component?
- [ ] Are there existing utilities we can leverage?
- [ ] Do we need new services or hooks?
- [ ] What patterns from LEARNED.md apply?
- [ ] What's the testing strategy?

## Step 5: Track Implementation Progress

I'll use TodoWrite to track each implementation step based on:
1. Acceptance criteria from the issue
2. Test cases to be written
3. Components to implement
4. Patterns to apply from LEARNED.md

## Step 6: Validate & Learn

After implementation:

### 6.1: Run Full Test Suite
<bash>
echo "🧪 Running full test suite with coverage..."
npm test -- --coverage --no-watch

echo ""
echo "📊 Coverage Summary:"
# Display coverage summary if available
if [ -f "coverage/lcov-report/index.html" ]; then
  echo "Coverage report generated at: coverage/lcov-report/index.html"
fi
</bash>

### 6.2: Run Linting & Type Checks
<bash>
echo "🔍 Running linting..."
npm run lint || echo "No lint script found"

echo ""
echo "📝 Running type checks..."
npm run typecheck || echo "No typecheck script found"
</bash>

### 6.3: Verify Acceptance Criteria
- Check each criterion from the issue
- Ensure all tests pass
- Verify coverage meets target (80%+)

### 6.4: Update LEARNED.md
- Document new patterns discovered
- Note any challenges overcome
- Record reusable solutions

### 6.5: Update GitHub Issue
<bash>
echo "💬 Commenting on issue with results..."
gh issue comment $ISSUE_NUMBER --body "✅ Implementation complete!

## Summary
- Branch: $BRANCH_NAME
- Tests: All passing
- Coverage: [Check coverage report]
- Linting: Clean
- Type checks: Passing

## What was implemented:
[Summary of changes]

## Patterns applied from LEARNED.md:
[List any patterns used]

Ready for review!"
</bash>

## Example Workflow

```javascript
// 1. Red Phase - Write failing test
test('should format date objects as readable strings', () => {
  const dateObj = new Date('2023-01-15');
  const formatted = formatChartDate(dateObj);
  expect(formatted).toBe('Jan 2023'); // This will fail initially
});

// 2. Green Phase - Make it pass
function formatChartDate(date) {
  return date.toLocaleDateString('en-US', { 
    month: 'short', 
    year: 'numeric' 
  });
}

// 3. Refactor Phase - Improve
function formatChartDate(date) {
  if (!date || !(date instanceof Date)) {
    throw new Error('Invalid date provided');
  }
  return date.toLocaleDateString('en-US', { 
    month: 'short', 
    year: 'numeric' 
  });
}
```

## Configuration
Add to your CLAUDE.md:
```markdown
## TDD Configuration
- Test Framework: [Jest/Mocha/etc]
- Coverage Target: 80%
- Test Location: /tests
- Naming Convention: *.test.js
```

## Ready to Implement

I've set up the context and am ready to begin the TDD implementation following:
- ✅ Creates branch from issue
- ✅ Writes & plans tests first
- ✅ Implements step-by-step from issue plans
- ✅ Applies learned patterns from LEARNED.md

Would you like me to proceed with analyzing the issue and creating the implementation plan?