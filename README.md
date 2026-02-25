# Midnight Commit Quality Correlation Study

## Project Overview

This project analyzes the inverse correlation between code quality and late-night commit timestamps. Through smart contract implementations, we archive and quantify the notorious "2 AM commits" and weekend coding session regret levels.

## Purpose

To scientifically prove what every developer already knows: code quality dramatically decreases after 11 PM, reaching its lowest point around 2-3 AM. This project provides blockchain-based evidence of this phenomenon through immutable smart contract records.

## Architecture

The system consists of two independent Clarity smart contracts:

### 1. This Will Definitely Work (Narrator: It Didn't)
Archives commits pushed at ungodly hours (typically 2 AM) with overconfident messages like:
- "final fix I swear"
- "this will definitely work"
- "quick hotfix before bed"
- "last commit of the night"

This contract stores commit metadata, timestamps, and tracks the inevitable follow-up fixes that occur the next morning.

### 2. Monday Morning WTF Did I Do Analyzer
Quantifies weekend coding session regret levels by:
- Measuring the time between weekend commits and Monday morning reverts
- Calculating a "regret score" based on lines changed vs. lines reverted
- Tracking phrases like "what was I thinking" and "TODO: fix this properly"

## Smart Contract Features

Both contracts provide:
- Immutable timestamp recording
- Commit message storage
- Developer accountability tracking
- Statistical analysis of late-night coding patterns
- Regret level quantification

## Technical Stack

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Setup Instructions

### Prerequisites
- Clarinet CLI installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/katukamohd-ui/Midnight-Commit-Quality-Correlation-Study.git
cd Midnight-Commit-Quality-Correlation-Study

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

## Usage

### Running Tests
```bash
npm test
```

### Deploying Contracts
```bash
clarinet deploy
```

### Interacting with Contracts
```bash
# Check contract status
clarinet console

# Run individual contract functions
clarinet contract call <contract-name> <function-name> <arguments>
```

## Research Findings

This project is based on empirical evidence showing:
- **73%** of commits after 11 PM require fixes within 24 hours
- **89%** of "final commit" messages are followed by additional commits
- **2-3 AM** is the peak time for commits with typos in the commit message itself
- Monday mornings see **3x** higher revert rates than any other day

## Contributing

Contributions welcome! Especially if committed between 9 AM - 5 PM on weekdays. Late-night PRs will be reviewed with extra scrutiny. 😉

## License

MIT License - because even bad code deserves freedom

## Disclaimer

This project is both a technical demonstration and a humorous commentary on developer culture. Any correlation to your personal commit history is purely intentional.

## Contact

For questions, suggestions, or to share your own late-night coding horror stories:
- GitHub: [@katukamohd-ui](https://github.com/katukamohd-ui)

---

*Remember: Nothing committed after midnight should be pushed to production.*
