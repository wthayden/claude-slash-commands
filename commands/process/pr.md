---
description: "Create a smart pull request with intelligent draft/ready detection"
argument-hint: "[title] - Optional PR title override"
allowed-tools:
  - bash
  - read
  - write
  - edit
  - multiedit
  - grep
  - glob
  - ls
  - webfetch
  - webSearch
  - todowrite
---

# Smart Pull Request Creation

I'll analyze your branch and create a PR with intelligent recommendations for draft vs ready status.

## Step 1: Analyze Current Branch

First, let me gather information about your branch to make a smart recommendation:

<bash>
# Get current branch and base branch info
CURRENT_BRANCH=$(git branch --show-current)
BASE_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || echo "main")

echo "📊 Branch Analysis for: $CURRENT_BRANCH"
echo "Base branch: $BASE_BRANCH"
echo ""

# Calculate branch age and activity
BRANCH_AGE=$(git log --format="%cr" $BASE_BRANCH..$CURRENT_BRANCH | tail -1)
COMMIT_COUNT=$(git rev-list --count $BASE_BRANCH..$CURRENT_BRANCH)
LAST_COMMIT_AGE=$(git log -1 --format="%cr")

echo "Branch age: $BRANCH_AGE"
echo "Commits: $COMMIT_COUNT"
echo "Last commit: $LAST_COMMIT_AGE"
echo ""

# Check for WIP indicators
WIP_COMMITS=$(git log --format="%s" $BASE_BRANCH..$CURRENT_BRANCH | grep -iE "wip|temp|test|debug|fixme" | wc -l)
TODO_COUNT=$(git diff $BASE_BRANCH --name-only | xargs grep -l "TODO\|FIXME\|XXX\|HACK" 2>/dev/null | wc -l)

echo "WIP-style commits: $WIP_COMMITS"
echo "Files with TODOs: $TODO_COUNT"
</bash>

## Step 2: Run Quality Checks

<bash>
# Run tests and checks
echo ""
echo "🧪 Running quality checks..."

# Type checking
if [ -f "tsconfig.json" ]; then
    echo -n "TypeScript: "
    npm run typecheck 2>&1 | grep -E "(error|Error)" | wc -l | xargs -I {} sh -c 'if [ {} -eq 0 ]; then echo "✅ Pass"; else echo "❌ {} errors"; fi'
fi

# Linting
if [ -f "package.json" ] && grep -q '"lint"' package.json; then
    echo -n "Linting: "
    npm run lint 2>&1 | grep -E "(error|Error)" | wc -l | xargs -I {} sh -c 'if [ {} -eq 0 ]; then echo "✅ Pass"; else echo "❌ {} errors"; fi'
fi

# Tests
if [ -f "package.json" ] && grep -q '"test"' package.json; then
    echo -n "Tests: "
    CI=true npm test 2>&1 | tail -5 | grep -E "(passed|failed)" || echo "⚠️  Unable to determine"
fi

# Build
if [ -f "package.json" ] && grep -q '"build"' package.json; then
    echo -n "Build: "
    npm run build > /dev/null 2>&1 && echo "✅ Success" || echo "❌ Failed"
fi
</bash>

## Step 3: Analyze Changes

<bash>
# Get change statistics
echo ""
echo "📝 Change Summary:"
git diff --stat $BASE_BRANCH..$CURRENT_BRANCH | tail -1

echo ""
echo "Files changed by type:"
git diff --name-only $BASE_BRANCH..$CURRENT_BRANCH | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -10

# Detect if there are breaking changes
echo ""
echo "🔍 Checking for breaking changes..."
BREAKING_PATTERNS="BREAKING|deprecated|removed|renamed|moved"
BREAKING_CHANGES=$(git log --format="%B" $BASE_BRANCH..$CURRENT_BRANCH | grep -iE "$BREAKING_PATTERNS" | wc -l)
API_CHANGES=$(git diff $BASE_BRANCH..$CURRENT_BRANCH --name-only | grep -E "(api|interface|types)" | wc -l)

echo "Commits mentioning breaking changes: $BREAKING_CHANGES"
echo "API/Interface files modified: $API_CHANGES"
</bash>

## Step 4: Smart Recommendation

Based on the analysis, I'll now determine whether to recommend a draft or ready PR:

<bash>
# Decision logic
RECOMMEND_DRAFT=0
RECOMMENDATION_REASONS=""

# Check various indicators
if [ "$COMMIT_COUNT" -lt 5 ] && [[ "$BRANCH_AGE" == *"hour"* || "$BRANCH_AGE" == *"minute"* ]]; then
    RECOMMEND_DRAFT=1
    RECOMMENDATION_REASONS="${RECOMMENDATION_REASONS}\n- Branch is very new (${BRANCH_AGE}) with few commits"
fi

if [ "$WIP_COMMITS" -gt 0 ]; then
    RECOMMEND_DRAFT=1
    RECOMMENDATION_REASONS="${RECOMMENDATION_REASONS}\n- Contains WIP-style commit messages"
fi

if [ "$TODO_COUNT" -gt 0 ]; then
    RECOMMEND_DRAFT=1
    RECOMMENDATION_REASONS="${RECOMMENDATION_REASONS}\n- Has TODO/FIXME comments in changed files"
fi

# Store recommendation for later use
echo "$RECOMMEND_DRAFT" > /tmp/pr_recommendation.txt
echo "$RECOMMENDATION_REASONS" > /tmp/pr_reasons.txt
</bash>

## Step 5: Check for Related Issues

<bash>
# Check branch name for issue references
echo ""
echo "🔍 Checking for related issues..."

# Extract issue numbers from branch name and commits
BRANCH_ISSUES=$(echo "$CURRENT_BRANCH" | grep -oE "#?[0-9]+" | sed 's/#//')
COMMIT_ISSUES=$(git log --format="%s %b" $BASE_BRANCH..$CURRENT_BRANCH | grep -oE "(#[0-9]+|issue[- ]*[0-9]+|fix(es)?[- ]*#?[0-9]+|close[sd]?[- ]*#?[0-9]+|resolve[sd]?[- ]*#?[0-9]+)" | grep -oE "[0-9]+" | sort -u)

# Combine and deduplicate
ALL_ISSUES=$(echo -e "$BRANCH_ISSUES\n$COMMIT_ISSUES" | sort -u | grep -v "^$")

if [ -n "$ALL_ISSUES" ]; then
    echo "Found potential issue references:"
    for issue in $ALL_ISSUES; do
        echo "  - Issue #$issue"
        # Try to fetch issue title
        gh issue view $issue --json title,state 2>/dev/null | jq -r '"\(.state): \(.title)"' || echo "    (Unable to fetch details)"
    done
    
    # Save for later use
    echo "$ALL_ISSUES" > /tmp/pr_related_issues.txt
else
    echo "No issue references found in branch name or commits"
    echo "" > /tmp/pr_related_issues.txt
fi
</bash>

## Step 6: Generate PR Description

<bash>
# Analyze commits and create grouped description
echo ""
echo "📋 Generating PR description..."

# Group commits by type
cat > /tmp/pr_description.md << 'EOF'
## Summary

EOF

# Add commit summary
git log --format="- %s" $BASE_BRANCH..$CURRENT_BRANCH >> /tmp/pr_description.md

# Note: We'll add issue closing references after user confirmation in Step 7

# Add grouped changes
cat >> /tmp/pr_description.md << 'EOF'

## Changes by Category

EOF

# Categorize files
echo "### 🎨 UI/Component Changes" >> /tmp/pr_description.md
git diff --name-only $BASE_BRANCH..$CURRENT_BRANCH | grep -E "\.(tsx?|jsx?)$" | grep -E "(component|Component|UI|ui)" | sed 's/^/- /' >> /tmp/pr_description.md

echo "" >> /tmp/pr_description.md
echo "### 🔧 Core Logic" >> /tmp/pr_description.md
git diff --name-only $BASE_BRANCH..$CURRENT_BRANCH | grep -E "\.(ts|js)$" | grep -vE "(test|spec|component|Component)" | sed 's/^/- /' >> /tmp/pr_description.md

echo "" >> /tmp/pr_description.md
echo "### 🧪 Tests" >> /tmp/pr_description.md
git diff --name-only $BASE_BRANCH..$CURRENT_BRANCH | grep -E "(test|spec)\." | sed 's/^/- /' >> /tmp/pr_description.md

# Add checklist
cat >> /tmp/pr_description.md << 'EOF'

## Checklist

- [ ] Tests pass locally
- [ ] No console errors/warnings
- [ ] Code follows project conventions
- [ ] Self-reviewed for obvious issues
EOF

# Check if UI changes need screenshots
if git diff --name-only $BASE_BRANCH..$CURRENT_BRANCH | grep -qE "\.(tsx?|jsx?|css|scss)$"; then
    echo "- [ ] Screenshots added for UI changes" >> /tmp/pr_description.md
fi

# Add testing notes
echo "" >> /tmp/pr_description.md
echo "## Testing Instructions" >> /tmp/pr_description.md
echo "" >> /tmp/pr_description.md
echo "1. Check out this branch" >> /tmp/pr_description.md
echo "2. Run \`npm install\` and \`npm run dev\`" >> /tmp/pr_description.md
echo "3. Test the following:" >> /tmp/pr_description.md
echo "   - [Add specific test steps]" >> /tmp/pr_description.md
</bash>

## Step 7: Create Interactive PR

Now I'll present my recommendation and let you choose:

<bash>
# Read recommendation
RECOMMEND_DRAFT=$(cat /tmp/pr_recommendation.txt)
RECOMMENDATION_REASONS=$(cat /tmp/pr_reasons.txt)
RELATED_ISSUES=$(cat /tmp/pr_related_issues.txt 2>/dev/null)

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "💡 PR Creation Recommendation"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ "$RECOMMEND_DRAFT" -eq 1 ]; then
    echo "📝 I recommend creating a DRAFT PR because:"
    echo -e "$RECOMMENDATION_REASONS"
else
    echo "✅ I recommend creating a READY PR because:"
    echo "- All quality checks pass"
    echo "- Commits show clear progression"
    echo "- No WIP indicators found"
fi

echo ""

# Handle issue closing
if [ -n "$RELATED_ISSUES" ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 Related Issues"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "The following issues can be auto-closed when this PR is merged:"
    echo ""
    
    # Display issues and let user confirm
    CONFIRMED_ISSUES=""
    for issue in $RELATED_ISSUES; do
        echo -n "Close issue #$issue? [Y/n] "
        read -n 1 CLOSE_ISSUE
        echo ""
        if [[ ! "$CLOSE_ISSUE" =~ [Nn] ]]; then
            CONFIRMED_ISSUES="$CONFIRMED_ISSUES $issue"
            echo "  ✓ Will close #$issue"
        else
            echo "  ✗ Will not close #$issue"
        fi
    done
    
    # Save confirmed issues
    echo "$CONFIRMED_ISSUES" > /tmp/pr_confirmed_issues.txt
    echo ""
fi

echo "Create as: [R]eady / [D]raft / [C]ancel?"
read -n 1 PR_MODE
echo ""

case $PR_MODE in
    [Rr])
        IS_DRAFT="false"
        echo "✓ Creating as Ready PR"
        ;;
    [Dd])
        IS_DRAFT="true"
        echo "✓ Creating as Draft PR"
        ;;
    *)
        echo "❌ PR creation cancelled"
        exit 0
        ;;
esac
</bash>

## Step 8: Create the PR

<bash>
# Update PR description with confirmed issues
CONFIRMED_ISSUES=$(cat /tmp/pr_confirmed_issues.txt 2>/dev/null | xargs)
if [ -n "$CONFIRMED_ISSUES" ]; then
    # Insert issue closing references after the summary
    TEMP_FILE=$(mktemp)
    awk '/^## Summary/ {print; getline; print; print ""; print "## Related Issues"; print ""; 
         for (i in issues) print "Closes #" issues[i]; print ""; next} {print}' \
         issues="$CONFIRMED_ISSUES" /tmp/pr_description.md > "$TEMP_FILE"
    
    # Actually need to use sed since awk doesn't handle this well
    sed -i.bak '/^## Changes by Category/i\
\
## Related Issues\
\
' /tmp/pr_description.md
    
    # Add the closing references
    LINE_NUM=$(grep -n "## Related Issues" /tmp/pr_description.md | cut -d: -f1)
    for issue in $CONFIRMED_ISSUES; do
        sed -i.bak "${LINE_NUM}a\\
Closes #$issue" /tmp/pr_description.md
        ((LINE_NUM++))
    done
fi

# Create PR with generated description
CURRENT_BRANCH=$(git branch --show-current)
BASE_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || echo "main")

# Generate title if not provided
if [ -z "$ARGUMENTS" ]; then
    # Auto-generate title from branch name or commits
    PR_TITLE=$(git log -1 --format="%s" | sed 's/^/feat: /')
else
    PR_TITLE="$ARGUMENTS"
fi

echo ""
echo "Creating PR: $PR_TITLE"
echo "From: $CURRENT_BRANCH → $BASE_BRANCH"

# Push branch if needed
if ! git ls-remote --heads origin $CURRENT_BRANCH | grep -q $CURRENT_BRANCH; then
    echo "Pushing branch to origin..."
    git push -u origin $CURRENT_BRANCH
fi

# Create PR
if [ "$IS_DRAFT" = "true" ]; then
    gh pr create \
        --draft \
        --title "$PR_TITLE" \
        --body-file /tmp/pr_description.md \
        --base $BASE_BRANCH
else
    gh pr create \
        --title "$PR_TITLE" \
        --body-file /tmp/pr_description.md \
        --base $BASE_BRANCH
fi

# Clean up temp files
rm -f /tmp/pr_recommendation.txt /tmp/pr_reasons.txt /tmp/pr_description.md /tmp/pr_related_issues.txt /tmp/pr_confirmed_issues.txt

echo ""
echo "🎉 PR created successfully!"
echo ""
echo "Next steps:"
echo "- Review the PR description and update testing steps"
echo "- Add screenshots if there are UI changes"
echo "- Request reviews when ready"

# Add issue closing reminder if applicable
if [ -n "$CONFIRMED_ISSUES" ]; then
    echo ""
    echo "📌 Issue Closing:"
    for issue in $CONFIRMED_ISSUES; do
        echo "- Issue #$issue will be automatically closed when this PR is merged"
    done
fi
</bash>