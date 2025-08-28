---
description: "Implement multiple related features in parallel using swarm agents"
argument-hint: "[issue-numbers] - Comma-separated issue numbers or 'related' to find related issues"
allowed-tools:
  - bash
  - task
  - todoupdate
  - read
  - write
  - edit
  - multiedit
  - glob
  - grep
---

# Parallel Implementation with Swarm Agents

I'll coordinate multiple agents to implement related features in parallel, maximizing efficiency and maintaining consistency.

## Step 1: Identify Implementation Targets

<bash>
ISSUES="${ARGUMENTS:-}"

if [ -z "$ISSUES" ]; then
  echo "📋 Usage: /parallel-implement [issue-numbers]"
  echo "Examples:"
  echo "  /parallel-implement 10,11,12"
  echo "  /parallel-implement related"
  echo ""
  echo "Current open issues:"
  gh issue list --state open --json number,title,labels --limit 20 | \
    jq -r '.[] | "  #\(.number): \(.title) [\(.labels | map(.name) | join(", "))]"'
  exit 0
fi

if [ "$ISSUES" = "related" ]; then
  echo "🔍 Finding related issues based on labels and dependencies..."
  # Get issues with common labels or mentioned in each other
  gh issue list --state open --json number,title,labels,body --limit 50 > /tmp/all-issues.json
  
  # Group by common labels
  echo ""
  echo "📊 Issues grouped by labels:"
  jq -r '.[] | .labels[].name' /tmp/all-issues.json | sort | uniq -c | sort -rn | head -10
  
  echo ""
  echo "Please specify which issues to implement in parallel"
  exit 0
fi

# Parse comma-separated issue numbers
IFS=',' read -ra ISSUE_ARRAY <<< "$ISSUES"
echo "🎯 Preparing to implement issues: ${ISSUE_ARRAY[@]}"
echo ""
</bash>

## Step 2: Analyze Issues for Parallel Implementation

<bash>
# Fetch details for all specified issues
echo "📊 Analyzing issues for parallel implementation..."
echo ""

> /tmp/parallel-issues.txt
for issue in "${ISSUE_ARRAY[@]}"; do
  echo "Issue #$issue:" >> /tmp/parallel-issues.txt
  gh issue view $issue --json title,body,labels | jq -r '"Title: \(.title)\nLabels: \(.labels | map(.name) | join(", "))\n"' >> /tmp/parallel-issues.txt
  echo "---" >> /tmp/parallel-issues.txt
done

cat /tmp/parallel-issues.txt

# Check for dependencies between issues
echo ""
echo "🔗 Checking for dependencies..."
for issue in "${ISSUE_ARRAY[@]}"; do
  gh issue view $issue --json body | jq -r '.body' | grep -i "depends on\|blocks\|related to" || true
done
echo ""
</bash>

## Step 3: Create Parallel Implementation Strategy

Based on the issues, I'll determine:
1. **Independent tasks** that can run fully in parallel
2. **Dependent tasks** that need coordination
3. **Shared components** that multiple issues might need
4. **Optimal agent allocation** for efficiency

## Step 4: Initialize Swarm for Parallel Work

I'll now set up a swarm with specialized agents for parallel implementation:

<task subagent_type="swarm-init" description="Initialize parallel swarm">
Initialize a mesh topology swarm optimized for parallel feature implementation.

Configure with:
- Topology: mesh (for peer-to-peer coordination)
- Max agents: 8-10 (based on issue count)
- Strategy: balanced
- Enable memory sharing for consistency

Return the swarm configuration details.
</task>

## Step 5: Spawn Specialized Agents

<bash>
# Count different types of work needed
FRONTEND_COUNT=$(cat /tmp/parallel-issues.txt | grep -ci "ui\|component\|frontend" || echo 0)
BACKEND_COUNT=$(cat /tmp/parallel-issues.txt | grep -ci "api\|backend\|service" || echo 0)
TEST_COUNT=${#ISSUE_ARRAY[@]}  # One test specialist per issue

echo "🤖 Agent allocation plan:"
echo "  - Frontend specialists: $FRONTEND_COUNT"
echo "  - Backend specialists: $BACKEND_COUNT"
echo "  - Test specialists: $TEST_COUNT"
echo "  - Code analyzer: 1"
echo "  - Coordinator: 1"
echo ""
</bash>

I'll spawn agents based on the work requirements:

<task subagent_type="task-orchestrator" description="Orchestrate parallel agents">
Spawn and coordinate specialized agents for parallel implementation:

1. **Spawn Agents**:
   - Frontend developers for UI work
   - Backend developers for API work
   - Test specialists (one per issue)
   - Code analyzer for consistency
   - Coordinator for synchronization

2. **Assign Tasks**:
   For each issue in [${ISSUE_ARRAY[@]}]:
   - Assign primary agent based on issue type
   - Assign test specialist for TDD
   - Share memory keys for coordination

3. **Coordination Strategy**:
   - Use memory keys: "parallel/issue-{number}/*"
   - Sync points for shared components
   - Regular status updates

4. **Quality Gates**:
   - Each agent must write tests first
   - Code analyzer reviews for patterns
   - Coordinator ensures consistency

Begin parallel implementation with progress tracking.
</task>

## Step 6: Create Shared Components Registry

<bash>
# Create a shared components tracking file
echo "# Shared Components Registry" > /tmp/shared-components.md
echo "Track components created during parallel implementation" >> /tmp/shared-components.md
echo "" >> /tmp/shared-components.md
echo "## Components" >> /tmp/shared-components.md
echo "" >> /tmp/shared-components.md

# Store in memory for agents
echo "📝 Creating shared components registry..."
</bash>

<task subagent_type="memory-coordinator" description="Setup shared memory">
Initialize shared memory structure for parallel implementation:

1. Create namespaces:
   - "parallel/components" - Shared component registry
   - "parallel/utilities" - Common utilities
   - "parallel/types" - Shared TypeScript types
   - "parallel/tests" - Test utilities
   - "parallel/progress" - Implementation progress

2. Set up sync mechanisms:
   - Component creation notifications
   - Conflict resolution protocols
   - Progress checkpoints

3. Initialize registries:
   - Component registry with usage tracking
   - API endpoint registry
   - Test pattern library

Store initial configuration and return memory structure.
</task>

## Step 7: Monitor Parallel Progress

<todoupdate>
Create todos for parallel implementation:

1. Initialize swarm infrastructure (in_progress)
2. Spawn specialized agents
3. Set up shared memory coordination
4. Implement Issue #${ISSUE_ARRAY[0]}
5. Implement Issue #${ISSUE_ARRAY[1]} (if exists)
6. Implement Issue #${ISSUE_ARRAY[2]} (if exists)
7. Synchronize shared components
8. Run integration tests
9. Code review and consistency check
10. Merge parallel branches
</todoupdate>

## Step 8: Real-time Progress Dashboard

<bash>
# Create progress tracking
echo "📊 Parallel Implementation Progress"
echo "=================================="
echo ""
for issue in "${ISSUE_ARRAY[@]}"; do
  echo "Issue #$issue: ⏳ Initializing..."
done
echo ""
echo "Shared Components: 0 created"
echo "Test Coverage: Calculating..."
echo ""
</bash>

## Step 9: Execute Parallel Implementation

The swarm is now configured for parallel implementation. Here's what's happening:

1. **🚀 Agent Deployment**:
   - Each issue gets dedicated agents
   - Agents coordinate through shared memory
   - Real-time progress tracking enabled

2. **🔄 Synchronization Points**:
   - Shared component creation
   - API endpoint coordination
   - Test suite integration
   - Code style consistency

3. **📈 Optimization**:
   - Agents learn from each other's patterns
   - Reusable components identified automatically
   - Test patterns shared across implementations

4. **🎯 Quality Assurance**:
   - TDD enforced for all agents
   - Continuous integration checks
   - Cross-issue compatibility verified

## Step 10: Compound Benefits

This parallel implementation will generate:

1. **🏗️ Reusable Systems**:
   - Shared component library
   - Test pattern templates
   - Implementation blueprints

2. **📚 Knowledge Base**:
   - Common patterns documented
   - Decision rationale captured
   - Performance optimizations logged

3. **🤖 Future Automation**:
   - Templates for similar features
   - Learned patterns for AI agents
   - Workflow optimizations identified

The swarm is now implementing your features in parallel while maintaining consistency and quality!

<bash>
# Monitor swarm activity
echo "🔍 Monitoring swarm activity..."
echo "Use 'gh issue list' to track issue status"
echo "Check shared components in memory: parallel/components"
echo ""
</bash>