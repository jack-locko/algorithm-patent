# Algorithm Patent Registry

A decentralized intellectual property registry smart contract for algorithms and mathematical formulas built on the Stacks blockchain using Clarity.

## Description

The Algorithm Patent Registry is a smart contract system that allows users to register, transfer, and manage intellectual property rights for algorithms and mathematical formulas. It provides a decentralized approach to algorithm patent registration with built-in ownership management, transfer capabilities, and time-based expiration.

## Features

- **Patent Registration**: Register algorithms and mathematical formulas with metadata including title, description, and category
- **Hash-based Verification**: Secure algorithm identification using SHA-256 hashes
- **Ownership Management**: Track patent ownership with transfer capabilities
- **Time-based Expiration**: Configurable patent duration with automatic expiration
- **Transfer History**: Complete audit trail of ownership transfers
- **Category Classification**: Organize patents by algorithm categories
- **Fee Management**: Configurable registration fees in STX
- **Access Control**: Owner-only operations with proper authorization

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 2.0
- **Epoch**: 2.5
- **Maximum Patent Duration**: ~1 year (525,600 blocks)
- **Minimum Patent Duration**: ~1 day (1,440 blocks)
- **Default Registration Fee**: 1 STX
- **Maximum Patents per Owner**: 100

## Data Structures

### Patent Record
- `owner`: Principal address of the patent holder
- `title`: Algorithm title (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `algorithm-hash`: SHA-256 hash of the algorithm (32 bytes)
- `category`: Algorithm category (max 50 characters)
- `registration-block`: Block height when registered
- `expiry-block`: Block height when patent expires
- `is-active`: Active status flag

## Installation

### Prerequisites

- [Clarinet CLI](https://github.com/hirosystems/clarinet)
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd algorithm-patent
```

2. Navigate to the contract directory:
```bash
cd algorithm-patent_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Register a New Patent

```clarity
(contract-call? .algorithm-patent register-patent
  "QuickSort Algorithm"
  "An efficient sorting algorithm using divide-and-conquer approach"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
  "Sorting"
  u144000) ;; ~100 days duration
```

### Transfer Patent Ownership

```clarity
(contract-call? .algorithm-patent transfer-patent
  u1  ;; patent-id
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7) ;; new-owner
```

### Query Patent Details

```clarity
(contract-call? .algorithm-patent get-patent u1)
```

### Check Patent Validity

```clarity
(contract-call? .algorithm-patent is-patent-valid u1)
```

## Contract Functions

### Public Functions

#### `register-patent`
Registers a new algorithm patent.
- **Parameters**: `title`, `description`, `algorithm-hash`, `category`, `duration`
- **Returns**: Patent ID on success
- **Fee**: Registration fee in STX

#### `transfer-patent`
Transfers patent ownership to a new principal.
- **Parameters**: `patent-id`, `new-owner`
- **Returns**: `true` on success
- **Authorization**: Current patent owner only

#### `deactivate-patent`
Deactivates a patent before expiration.
- **Parameters**: `patent-id`
- **Returns**: `true` on success
- **Authorization**: Patent owner only

#### `set-registration-fee`
Updates the registration fee (admin only).
- **Parameters**: `new-fee`
- **Returns**: `true` on success
- **Authorization**: Contract owner only

### Read-Only Functions

#### `get-patent`
Returns patent details by ID.
- **Parameters**: `patent-id`
- **Returns**: Patent record or `none`

#### `get-patent-transfer`
Returns transfer history for a patent.
- **Parameters**: `patent-id`
- **Returns**: Transfer record or `none`

#### `get-owner-patents`
Returns list of patent IDs owned by a principal.
- **Parameters**: `owner`
- **Returns**: List of patent IDs

#### `is-patent-valid`
Checks if a patent is active and not expired.
- **Parameters**: `patent-id`
- **Returns**: Boolean status

#### `get-registration-fee`
Returns the current registration fee.
- **Returns**: Fee amount in microSTX

#### `get-next-patent-id`
Returns the next available patent ID.
- **Returns**: Next patent ID

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Test contract functions:
```clarity
(contract-call? .algorithm-patent get-registration-fee)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

## Testing

The project includes comprehensive test coverage using Vitest and Clarinet SDK.

### Run Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode
```bash
npm run test:watch
```

## Security Considerations

- **Hash Uniqueness**: The contract includes functions to check algorithm hash uniqueness, though current implementation has limitations
- **Authorization**: All ownership-sensitive operations require proper authorization
- **Fee Payments**: Registration fees are transferred to the contract before patent registration
- **Expiration Checks**: Patent validity is checked before transfers and operations
- **Input Validation**: Duration limits and parameter validation prevent invalid registrations

### Known Limitations

- Hash uniqueness checking is partially implemented and may not work for large datasets
- Maximum of 100 patents per owner due to list size limitations
- No mechanism for patent renewal after expiration

## Error Codes

- `u1001`: Not authorized
- `u1002`: Patent not found
- `u1003`: Patent already exists
- `u1004`: Invalid patent ID
- `u1005`: Patent expired
- `u1006`: Invalid duration

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the ISC License.