# Skills Exchange Network

A decentralized platform for peer-to-peer skill sharing and education where community members can teach and learn from each other. Features skill verification, learning path optimization, and knowledge preservation.

## Overview

The Skills Exchange Network is built on the Stacks blockchain using Clarity smart contracts. It enables a trustless environment where community members can:

- Register and verify their skills through peer validation
- Create personalized learning paths based on community expertise
- Match with appropriate mentors and learners
- Track progress through skill development journeys
- Earn rewards for successful knowledge transfer

## Architecture

The platform consists of two main smart contracts:

### 1. Skill Registry Contract (`skill-registry.clar`)

The skill registry maintains a decentralized registry of community members' skills and expertise levels. Key features include:

- **Peer-based skill verification**: Community members can endorse and validate each other's skills
- **Teaching and learning activity tracking**: Records all educational interactions
- **Skill endorsement management**: Handles the endorsement process and reputation scoring
- **Competency profiles**: Creates comprehensive profiles showcasing verified skills

### 2. Learning Paths Contract (`learning-paths.clar`)

The learning paths contract creates personalized learning journeys based on individual goals and available community expertise. Features include:

- **Mentor-learner matching**: Intelligent matching based on skills and availability
- **Progress tracking**: Monitors advancement through learning objectives
- **Reward distribution**: Handles incentives for successful knowledge transfer
- **Learning journey optimization**: Suggests optimal paths based on community data

## Key Features

### Decentralized Skill Verification
- Peer-to-peer skill endorsement system
- Reputation-based validation mechanisms
- Transparent verification history
- Skill level progression tracking

### Intelligent Learning Paths
- Personalized curriculum generation
- Community expertise matching
- Goal-oriented learning journeys
- Progress milestone tracking

### Incentive Mechanisms
- Reward tokens for teaching activities
- Reputation scoring for quality interactions
- Achievement badges for learning milestones
- Community contribution recognition

### Knowledge Preservation
- Permanent record of learning interactions
- Skill transfer documentation
- Community knowledge base building
- Educational content curation

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing Framework**: Vitest with Clarinet SDK

## Smart Contract Functions

### Skill Registry
- Register new skills and expertise levels
- Submit skill endorsements and validations
- Query skill profiles and competencies
- Track teaching and learning activities

### Learning Paths
- Create personalized learning journeys
- Match learners with mentors
- Track progress through learning objectives
- Distribute rewards for successful completions

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/LouettaTellier37/skills-exchange-network.git
cd skills-exchange-network
```

2. Install dependencies:
```bash
npm install
```

3. Run contract checks:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

### Development

The project follows a standard Clarinet structure:

```
skills-exchange-network/
├── contracts/
│   ├── skill-registry.clar
│   └── learning-paths.clar
├── tests/
│   ├── skill-registry_test.ts
│   └── learning-paths_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── package.json
```

### Testing

Run the test suite to verify contract functionality:

```bash
clarinet test
```

## Contributing

We welcome contributions to improve the Skills Exchange Network. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with proper tests
4. Submit a pull request with detailed description

## Use Cases

### For Learners
- Discover available skills in the community
- Find qualified mentors for specific topics
- Track learning progress and achievements
- Earn recognition for completed learning paths

### For Teachers
- Register expertise and teaching capabilities
- Connect with motivated learners
- Earn rewards for successful knowledge transfer
- Build teaching reputation in the community

### For the Community
- Preserve collective knowledge and expertise
- Create sustainable learning ecosystems
- Incentivize knowledge sharing behaviors
- Build stronger educational communities

## Future Enhancements

- Integration with educational content platforms
- Advanced skill assessment mechanisms
- Cross-chain compatibility for broader reach
- Mobile application for enhanced accessibility
- AI-powered learning path optimization

## License

This project is open-source and available under the MIT License.

## Contact

For questions, suggestions, or collaboration opportunities, please open an issue on GitHub or contact the development team.

---

*Building decentralized education, one skill at a time.*