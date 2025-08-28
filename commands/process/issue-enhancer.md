---
description: "Enhance existing GitHub issue with better structure and context for Claude"
argument-hint: "[issue-number] - GitHub issue number to enhance"
allowed-tools:
  - bash
  - write
  - task
---

# Enhance GitHub Issue

I'll analyze an existing GitHub issue and enhance it to align with the standardized format used by `/process:issue-prompt`.

## Step 1: Fetch Issue Details

<bash>
ISSUE_NUMBER="${ARGUMENTS:-}"
if [ -z "$ISSUE_NUMBER" ]; then
  echo "Please provide an issue number"
  exit 1
fi

echo "📋 Fetching issue #$ISSUE_NUMBER..."
gh issue view $ISSUE_NUMBER --json title,body,labels,comments,author,createdAt > /tmp/issue-data.json
</bash>

## Step 2: Analyze and Enhance

I'll analyze the issue and enhance it using the standardized format from `scripts/issue-prompt-builder.js`:

<task>
Task(
  description="Enhance GitHub issue",
  prompt="Analyze this GitHub issue and enhance it following the standardized format from issue-prompt-builder.js. Detect if it's a bug, feature, or enhancement and structure accordingly:

For BUG issues include:
- Context
- Current Behavior 
- Expected Behavior
- Reproduction Steps (numbered list)
- Technical Context (affected components, error patterns, root causes)
- Success Criteria (checklist)
- Implementation Guidance for Claude (numbered steps)

For FEATURE issues include:
- Problem Statement
- User Story (As a user, I want to...)
- Proposed Solution
- Technical Specification (approach, dependencies, architecture pattern)
- Implementation Plan (Analysis/Development/Integration phases)
- Acceptance Criteria (checklist)

For ENHANCEMENT issues use feature format with focus on improvement rather than new functionality.

End with 'Notes for Claude' section covering:
- Follow existing code patterns
- Ensure all changes include tests
- Consider edge cases
- Maintain backward compatibility
- Update documentation

Make the prompt optimized for Claude to understand context and implement efficiently.",
  subagent_type="planner"
)
</task>

## Step 3: Update Issue

The enhanced issue will follow the same structure as issues created with `/process:issue-prompt`, ensuring consistency across all issues.