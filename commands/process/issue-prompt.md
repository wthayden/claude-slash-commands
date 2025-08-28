---
description: "Create well-structured GitHub issues with proper formatting and labels"
argument-hint: "[type] - Type of issue (bug/feature/enhancement)"
allowed-tools:
  - write
  - edit
  - multiedit
  - read
  - bash
  - todowrite
---

# GitHub Issue Creator

I'll help you create a well-structured issue that provides Claude with all necessary context and create it directly as a GitHub issue.

**IMPORTANT**: I will NEVER create .md documents in the file structure. I will ALWAYS create GitHub issues using `gh issue create`.

## Issue Types

Please choose one:
1. **Bug** - Something isn't working correctly
2. **Feature** - New functionality to add
3. **Enhancement** - Improve existing functionality
4. **Refactor** - Code improvements without changing behavior
5. **Documentation** - Documentation needs
6. **Performance** - Performance optimization

Or describe your issue and I'll help structure it appropriately.

## My Workflow

1. **Gather Information** - Ask relevant questions based on issue type
2. **Structure Content** - Create comprehensive issue with:
   - Clear title and description
   - Context and background
   - Acceptance criteria
   - Technical details
   - Implementation guidance for Claude
3. **Create GitHub Issue** - Use `gh issue create` with appropriate labels
4. **Provide Summary** - Give you:
   - Bulletpoint summary of issue contents
   - Direct link to the created issue
   - Next steps for implementation

## Issue Template Structure

```markdown
## Context
[Background information and why this matters]

## Current Behavior
[What happens now - for bugs/enhancements]

## Expected Behavior
[What should happen]

## Technical Details
- Affected components:
- Related files:
- Dependencies:

## Acceptance Criteria
- [ ] Specific, measurable outcome 1
- [ ] Specific, measurable outcome 2
- [ ] Test coverage requirements

## Implementation Notes
[Technical guidance, constraints, or suggestions]

## For Claude Implementation
[Special instructions for Claude to implement this issue effectively]
```

What type of issue would you like to create?