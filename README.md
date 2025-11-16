
## Overview

RecycleX is a blockchain-based incentive system designed to reward verified recycling events. The platform encourages environmental responsibility by providing token-based rewards to users who participate in recycling activities at registered collection points.

## Features

### Core Functionality
- **User Registration**: Citizens can register as recyclers in the system
- **Collection Point Management**: Authorized operators can register and manage recycling collection points
- **Recycling Event Verification**: Operators verify recycling activities and record them on-chain
- **Token Rewards**: Users earn RCX tokens based on the weight and type of materials recycled
- **Redemption System**: Users can redeem accumulated tokens for rewards
- **Material Type Tracking**: Support for multiple recyclable material types (plastic, paper, glass, metal, organic)
- **Leaderboards**: Track top recyclers and encourage community participation
- **Administrative Controls**: Contract owner can manage operators, adjust reward rates, and oversee system health

### Material Types Supported
1. **Plastic** - Base reward rate
2. **Paper** - Base reward rate
3. **Glass** - Higher reward rate (1.5x multiplier)
4. **Metal** - Highest reward rate (2x multiplier)
5. **Organic** - Standard reward rate

## Smart Contract Architecture

### Data Structures

#### Users
- Wallet address
- Total recycling events
- Total weight recycled (kg)
- Total tokens earned
- Total tokens redeemed
- Registration timestamp
- Active status

#### Collection Points
- Unique ID
- Location name
- Operator address
- Total events processed
- Total weight collected
- Active status
- Registration timestamp

#### Recycling Events
- Unique event ID
- User address
- Collection point ID
- Material type
- Weight (in kg)
- Tokens awarded
- Verification timestamp
- Operator who verified

### Key Functions

#### Public Functions
- `register-user`: Register as a recycler
- `submit-recycling-event`: Record verified recycling activity
- `redeem-tokens`: Exchange tokens for rewards
- `get-user-stats`: View user statistics
- `get-collection-point-info`: View collection point details
- `get-recycling-event`: View specific event details
- `get-leaderboard`: View top recyclers

#### Administrative Functions
- `register-collection-point`: Add new collection points
- `add-operator`: Authorize operators to verify events
- `remove-operator`: Revoke operator privileges
- `deactivate-collection-point`: Disable collection points
- `update-reward-rate`: Modify token reward calculations
- `pause-contract`: Emergency pause functionality
- `resume-contract`: Resume operations after pause

### Security Features
- Owner-only administrative functions
- Operator authorization system
- Duplicate event prevention
- Input validation for all parameters
- Paused state for emergency situations
- Weight and reward limits to prevent abuse

## Token Economics

### RCX Token
- Base reward: 10 tokens per kg of recyclable material
- Material multipliers applied based on recycling complexity and value
- Total supply tracked on-chain
- Tokens can be redeemed for real-world rewards through authorized redemption

### Reward Calculation Formula
```
tokens = base_rate * weight * material_multiplier
```

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

1. Clone the repository
```bash
cd RecycleX
```

2. Check contract syntax
```bash
clarinet check
```

3. Run tests
```bash
clarinet test
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`
2. Deploy to devnet for testing:
```bash
clarinet integrate
```

## Usage Examples

### Register as a User
Users must register before participating in recycling activities.

### Submit Recycling Event
Operators at collection points verify and submit recycling events:
- Material type (plastic, paper, glass, metal, organic)
- Weight in kilograms
- User's wallet address

### Check Balance
Users can query their token balance and recycling statistics at any time.

### Redeem Tokens
Users redeem accumulated tokens through authorized redemption partners.

## Project Structure

```
RecycleX/
├── contracts/
│   └── recycle-x.clar          # Main smart contract
├── tests/
│   └── recycle-x_test.ts       # Contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml                # Project configuration
├── package.json
└── README.md
```

## Development

### Adding New Features
1. Modify the contract in `contracts/recycle-x.clar`
2. Run `clarinet check` to verify syntax
3. Update tests accordingly
4. Run full test suite

### Testing
The contract includes comprehensive test coverage for:
- User registration and management
- Collection point operations
- Event submission and verification
- Token rewards and redemption
- Administrative functions
- Security and access controls

## Roadmap

- [ ] Mobile app integration for easy event submission
- [ ] QR code scanning at collection points
- [ ] NFT badges for milestone achievements
- [ ] Partnership with local recycling facilities
- [ ] Carbon offset tracking
- [ ] Multi-chain deployment

## Contributing

Contributions are welcome! Please ensure all contracts pass `clarinet check` before submitting.

## License

MIT License

## Contact

For questions or support, please open an issue in the repository.

---

**RecycleX** - Building a sustainable future, one recycling event at a time. ♻️
