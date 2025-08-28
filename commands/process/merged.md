---
description: "Smart cleanup for merged branches with GitHub detection"
argument-hint: "[branch-name] - Optional specific branch to clean up"
allowed-tools:
  - bash
  - read
  - write
  - edit
  - grep
  - glob
  - ls
  - todowrite
---

# Smart Merged Branch Cleanup

I'll detect your recently merged branches and help you clean them up intelligently.

## Step 1: Check for Uncommitted Changes

<bash>
# First, let's make sure we don't lose any work
if [ -n "$(git status --porcelain)" ]; then
    echo "⚠️  You have uncommitted changes:"
    git status --short
    echo ""
    echo "Would you like to:"
    echo "[S]tash changes and continue"
    echo "[C]ommit changes first"
    echo "[A]bort cleanup"
    read -n 1 STASH_CHOICE
    echo ""
    
    case $STASH_CHOICE in
        [Ss])
            git stash push -m "Auto-stash before branch cleanup $(date +%Y%m%d_%H%M%S)"
            echo "✓ Changes stashed"
            CHANGES_STASHED=1
            ;;
        [Cc])
            echo "Please commit your changes first, then run /merged again"
            exit 0
            ;;
        *)
            echo "❌ Cleanup aborted"
            exit 0
            ;;
    esac
else
    CHANGES_STASHED=0
fi
</bash>

## Step 2: Find Recently Merged Branches

<bash>
echo "🔍 Detecting merged branches..."
echo ""

# Get current branch
CURRENT_BRANCH=$(git branch --show-current)

# Get recently merged PRs from GitHub
echo "Recently merged PRs:"
gh pr list --state merged --author @me --limit 10 --json number,title,headRefName,mergedAt,baseRefName \
    --jq '.[] | "- PR #\(.number): \(.title)\n  Branch: \(.headRefName) → \(.baseRefName)\n  Merged: \(.mergedAt)"' | head -20

echo ""

# Create list of merged branch names
gh pr list --state merged --author @me --limit 10 --json headRefName -q '.[].headRefName' > /tmp/merged_branches.txt

# Find which ones still exist locally
echo "Local branches that have been merged:"
> /tmp/branches_to_delete.txt
while read branch; do
    if git show-ref --verify --quiet "refs/heads/$branch"; then
        echo "✅ $branch (local)"
        echo "$branch" >> /tmp/branches_to_delete.txt
    fi
done < /tmp/merged_branches.txt

# Check which merged branches still exist on remote
echo ""
echo "Remote branches that have been merged but not deleted:"
> /tmp/remote_branches_to_delete.txt
while read branch; do
    if git ls-remote --heads origin "$branch" | grep -q "$branch"; then
        echo "🌐 origin/$branch (remote)"
        echo "$branch" >> /tmp/remote_branches_to_delete.txt
    fi
done < /tmp/merged_branches.txt

# Also check for branches deleted on remote but still exist locally
echo ""
echo "Orphaned branches (deleted on remote, still local):"
git for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads | grep '\[gone\]' | awk '{print $1}' | while read branch; do
    echo "⚠️  $branch"
    echo "$branch" >> /tmp/branches_to_delete.txt
done

# Count branches found
LOCAL_COUNT=$(sort -u /tmp/branches_to_delete.txt | grep -v "^$" | wc -l | tr -d ' ')
REMOTE_COUNT=$(sort -u /tmp/remote_branches_to_delete.txt | grep -v "^$" | wc -l | tr -d ' ')

if [ "$LOCAL_COUNT" -eq 0 ] && [ "$REMOTE_COUNT" -eq 0 ]; then
    echo ""
    echo "✨ No merged branches found to clean up!"
    if [ "$CHANGES_STASHED" -eq 1 ]; then
        echo ""
        echo "Restoring stashed changes..."
        git stash pop
    fi
    exit 0
fi

echo ""
echo "Summary: $LOCAL_COUNT local, $REMOTE_COUNT remote branches to clean up"
</bash>

## Step 3: Interactive Branch Selection

<bash>
# Handle command argument if provided
if [ -n "$ARGUMENTS" ]; then
    # User specified a branch
    if git show-ref --verify --quiet "refs/heads/$ARGUMENTS"; then
        echo ""
        echo "Cleaning up specified branch: $ARGUMENTS"
        echo "$ARGUMENTS" > /tmp/selected_branches.txt
        # Also check if it exists remotely
        if git ls-remote --heads origin "$ARGUMENTS" | grep -q "$ARGUMENTS"; then
            echo "$ARGUMENTS" > /tmp/selected_remote_branches.txt
        else
            > /tmp/selected_remote_branches.txt
        fi
    else
        echo "❌ Branch '$ARGUMENTS' not found locally"
        exit 1
    fi
else
    # Interactive selection
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Found branches to clean up:"
    echo "  📁 Local: $LOCAL_COUNT"
    echo "  🌐 Remote: $REMOTE_COUNT"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Clean up: [A]ll / [S]elect individually / [L]ocal only / [R]emote only / [N]one?"
    read -n 1 CLEANUP_CHOICE
    echo ""
    
    case $CLEANUP_CHOICE in
        [Aa])
            sort -u /tmp/branches_to_delete.txt > /tmp/selected_branches.txt
            sort -u /tmp/remote_branches_to_delete.txt > /tmp/selected_remote_branches.txt
            echo "✓ Cleaning up all branches (local + remote)"
            ;;
        [Ll])
            sort -u /tmp/branches_to_delete.txt > /tmp/selected_branches.txt
            > /tmp/selected_remote_branches.txt
            echo "✓ Cleaning up local branches only"
            ;;
        [Rr])
            > /tmp/selected_branches.txt
            sort -u /tmp/remote_branches_to_delete.txt > /tmp/selected_remote_branches.txt
            echo "✓ Cleaning up remote branches only"
            ;;
        [Ss])
            > /tmp/selected_branches.txt
            > /tmp/selected_remote_branches.txt
            echo "Select branches to delete:"
            echo ""
            
            # Select local branches
            if [ "$LOCAL_COUNT" -gt 0 ]; then
                echo "LOCAL BRANCHES:"
                sort -u /tmp/branches_to_delete.txt | while read branch; do
                    echo -n "  Delete local $branch? [y/N] "
                    read -n 1 DELETE_THIS
                    echo ""
                    if [[ $DELETE_THIS =~ [Yy] ]]; then
                        echo "$branch" >> /tmp/selected_branches.txt
                        echo "    ✓ Will delete"
                    else
                        echo "    ⏭️  Skipping"
                    fi
                done
            fi
            
            # Select remote branches
            if [ "$REMOTE_COUNT" -gt 0 ]; then
                echo ""
                echo "REMOTE BRANCHES:"
                sort -u /tmp/remote_branches_to_delete.txt | while read branch; do
                    echo -n "  Delete remote origin/$branch? [y/N] "
                    read -n 1 DELETE_THIS
                    echo ""
                    if [[ $DELETE_THIS =~ [Yy] ]]; then
                        echo "$branch" >> /tmp/selected_remote_branches.txt
                        echo "    ✓ Will delete"
                    else
                        echo "    ⏭️  Skipping"
                    fi
                done
            fi
            ;;
        *)
            echo "❌ Cleanup cancelled"
            if [ "$CHANGES_STASHED" -eq 1 ]; then
                echo "Restoring stashed changes..."
                git stash pop
            fi
            exit 0
            ;;
    esac
fi

# Count selected branches
SELECTED_LOCAL=$(grep -v "^$" /tmp/selected_branches.txt 2>/dev/null | wc -l | tr -d ' ')
SELECTED_REMOTE=$(grep -v "^$" /tmp/selected_remote_branches.txt 2>/dev/null | wc -l | tr -d ' ')

if [ "$SELECTED_LOCAL" -eq 0 ] && [ "$SELECTED_REMOTE" -eq 0 ]; then
    echo "No branches selected for deletion"
    exit 0
fi
</bash>

## Step 4: Perform Cleanup

<bash>
echo ""
echo "🧹 Starting cleanup..."

# Switch to main if we're on a branch that will be deleted
CURRENT_BRANCH=$(git branch --show-current)
if [ -f /tmp/selected_branches.txt ] && grep -q "^$CURRENT_BRANCH$" /tmp/selected_branches.txt; then
    echo "Switching to main (currently on $CURRENT_BRANCH which will be deleted)..."
    git checkout main || git checkout master
fi

# Pull latest main
echo ""
echo "Updating main branch..."
git pull origin main || git pull origin master

# Delete selected local branches
if [ -f /tmp/selected_branches.txt ] && [ "$SELECTED_LOCAL" -gt 0 ]; then
    echo ""
    echo "Deleting local branches:"
    while read branch; do
        if [ -n "$branch" ]; then
            echo -n "  Deleting $branch... "
            # Check for unmerged commits as safety
            UNMERGED=$(git cherry -v main "$branch" 2>/dev/null | wc -l | tr -d ' ')
            if [ "$UNMERGED" -gt 0 ]; then
                echo "⚠️  Warning: $UNMERGED unmerged commits!"
                echo -n "    Force delete? [y/N] "
                read -n 1 FORCE_DELETE
                echo ""
                if [[ $FORCE_DELETE =~ [Yy] ]]; then
                    git branch -D "$branch"
                    echo "    ✓ Force deleted"
                else
                    echo "    ⏭️  Skipped"
                fi
            else
                git branch -d "$branch" 2>/dev/null && echo "✓ Deleted" || echo "❌ Failed"
            fi
        fi
    done < /tmp/selected_branches.txt
fi

# Delete selected remote branches
if [ -f /tmp/selected_remote_branches.txt ] && [ "$SELECTED_REMOTE" -gt 0 ]; then
    echo ""
    echo "Deleting remote branches:"
    while read branch; do
        if [ -n "$branch" ]; then
            echo -n "  Deleting origin/$branch... "
            git push origin --delete "$branch" 2>/dev/null && echo "✓ Deleted" || echo "❌ Failed (may already be deleted)"
        fi
    done < /tmp/selected_remote_branches.txt
fi

# Clean up temp files
rm -f /tmp/merged_branches.txt /tmp/branches_to_delete.txt /tmp/selected_branches.txt /tmp/remote_branches_to_delete.txt /tmp/selected_remote_branches.txt
</bash>

## Step 5: Post-Cleanup Status

<bash>
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✨ Cleanup Complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Show current status
echo "Current branch: $(git branch --show-current)"
echo ""
echo "Remaining local branches:"
git branch | grep -v "^\*"

# Restore stashed changes if any
if [ "$CHANGES_STASHED" -eq 1 ]; then
    echo ""
    echo "Restoring stashed changes..."
    git stash pop
fi

# Suggest next steps
echo ""
echo "💡 Next steps:"

# Check for open PRs
OPEN_PRS=$(gh pr list --state open --author @me --limit 5 --json number,title,headRefName)
if [ "$(echo "$OPEN_PRS" | jq '. | length')" -gt 0 ]; then
    echo "You have open PRs:"
    echo "$OPEN_PRS" | jq -r '.[] | "  - PR #\(.number): \(.title) (branch: \(.headRefName))"'
else
    echo "  - Create a new feature branch for your next task"
    echo "  - Run 'git checkout -b feature/your-next-feature'"
fi

# Show if any merged branches still exist on remote
echo ""
REMAINING_REMOTE=$(gh pr list --state merged --author @me --limit 20 --json headRefName -q '.[].headRefName' | while read branch; do
    if git ls-remote --heads origin "$branch" | grep -q "$branch"; then
        echo "$branch"
    fi
done | head -5)

if [ -n "$REMAINING_REMOTE" ]; then
    echo "💡 Tip: These merged branches still exist on remote:"
    echo "$REMAINING_REMOTE" | while read branch; do
        echo "  🌐 origin/$branch"
    done
    echo ""
    echo "Run '/merged' again to clean them up!"
fi

# Check if any branches need rebasing
echo ""
git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | grep -v "\[gone\]" | grep "\[behind" | while read branch tracking; do
    echo "⚠️  Branch '$branch' is behind and may need rebasing"
done
</bash>