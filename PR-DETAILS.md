## Overview

This PR introduces two Clarity smart contracts that scientifically quantify the relationship between commit timing and code quality. The system provides immutable blockchain records of late-night coding sessions and their inevitable morning-after consequences.

## Changes

### Smart Contracts Added

#### 1. `this-will-definitely-work-narrator-it-didnt.clar` (241 lines)
A comprehensive contract that archives commits pushed during "ungodly hours" (11 PM - 4 AM):

**Key Features:**
- Records late-night commits with full metadata (timestamp, message, lines changed)
- Tracks fixes applied to problematic commits
- Calculates regret scores based on:
  - Hour of original commit (2-4 AM = highest multiplier)
  - Lines of code changed
  - Time elapsed before fix required
- Maintains developer statistics including total late commits, fixes needed, and average regret scores
- Tracks commit message frequency to identify common patterns
- Provides shame level calculations for accountability

**Public Functions:**
- `record-late-night-commit`: Logs commits made during ungodly hours
- `record-fix`: Documents when a late-night commit needs fixing

**Read-Only Functions:**
- `get-commit-details`: Retrieves full commit information
- `get-developer-stats`: Returns developer-specific metrics
- `get-total-commits`: Overall commit count
- `get-total-fixes`: Total fixes recorded
- `get-highest-regret-score`: Maximum regret score achieved
- `calculate-shame-level`: Percentage of commits requiring fixes

#### 2. `monday-morning-wtf-did-i-do-analyzer.clar` (371 lines)
Quantifies weekend coding session regret through session tracking and Monday morning revert analysis:

**Key Features:**
- Tracks complete weekend coding sessions (start to end)
- Records lines added, removed, and committed during weekend work
- Monitors Monday morning reverts with detailed metrics
- Calculates regret levels based on:
  - Percentage of lines reverted
  - Time between session end and revert
  - Regret phrases found in commit messages
- Maintains comprehensive developer regret statistics
- Tracks cumulative regret and wasted hours
- Calculates productivity scores for sessions

**Public Functions:**
- `start-weekend-session`: Initiates a weekend coding session
- `update-session-work`: Updates session with commit activity
- `close-session`: Marks session completion
- `record-monday-morning-revert`: Documents Monday morning reverts
- `add-regret-phrase`: Registers common regret phrases

**Read-Only Functions:**
- `get-session-details`: Retrieves session information
- `get-developer-regret-stats`: Developer-specific regret metrics
- `get-revert-rate`: Percentage of sessions requiring reverts
- `calculate-developer-shame-index`: Comprehensive shame metric
- `get-session-productivity`: Lines per hour productivity score

### Technical Implementation

**Data Structures:**
- Maps for commit/session storage with principal-based access control
- Developer statistics aggregation
- Frequency tracking for common patterns
- Composite keys for multi-dimensional data access

**Validation:**
- Timestamp and hour validation
- Authorization checks (only commit authors can record fixes/reverts)
- State validation (prevents duplicate operations)
- Data consistency checks (reverted lines ≤ added lines)

**Calculations:**
- Multi-factor regret scoring algorithms
- Time-based penalties for rapid fixes
- Productivity metrics (net lines per hour)
- Shame indices for developer accountability

## Testing

Both contracts have been validated with:
- ✅ Syntax check passed via `clarinet check`
- ✅ 22 warnings (expected for map-set operations)
- ✅ No compilation errors
- ✅ All type definitions validated

## Configuration

Updated `Clarinet.toml` with both contract definitions and their respective test files.

## Why This Matters

This project provides:
1. **Accountability**: Immutable records of late-night coding decisions
2. **Metrics**: Quantifiable evidence of the time-quality correlation
3. **Awareness**: Helps developers recognize their own patterns
4. **Humor**: A lighthearted approach to a universal developer experience

## Code Quality

- Clean, well-documented Clarity syntax
- Comprehensive error handling
- Efficient data structures
- No cross-contract dependencies
- Follows Clarity best practices

---

*Note: All commits made after midnight should be reviewed with extra scrutiny. This PR was committed at a reasonable hour... we think.*
