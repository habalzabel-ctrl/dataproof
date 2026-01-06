
A comprehensive smart contract system for ensuring dataset authenticity and tracking data lineage on the Stacks blockchain.

## 🌟 Overview

DataProof is a blockchain-based data provenance system that provides immutable proof of dataset authenticity, tracks data lineage, and enables distributed verification of data integrity. Built with Clarity smart contracts, it ensures trust and transparency in data management workflows.

## 🚀 Features

### Core Functionality
- **Dataset Registration**: Register datasets with cryptographic hashes and metadata
- **Data Integrity Verification**: Verify data authenticity using blockchain-stored hashes
- **Lineage Tracking**: Track data derivation and transformation history
- **Distributed Verification**: Allow multiple parties to verify dataset authenticity
- **Access Control**: Manage permissions for dataset access and operations
- **Reputation System**: Track user reputation based on contributions and verifications

### Key Components
- **Data Structures**: Comprehensive maps for datasets, lineage, verifications, and permissions
- **Verification System**: Multi-party verification with confidence scoring
- **Tagging System**: Organize datasets with custom tags
- **Status Management**: Track dataset lifecycle (Active, Verified, Flagged, Archived)
- **Admin Controls**: Contract pause/unpause functionality

## 📋 Smart Contract Details

### Contract Name
`data-provenance.clar`

### Key Functions

#### Registration Functions
- `register-dataset`: Register a new dataset with full metadata and lineage tracking
- `add-dataset-tag`: Add descriptive tags to datasets
- `update-dataset-status`: Change dataset status

#### Verification Functions
- `verify-dataset`: Submit verification for a dataset
- `verify-data-integrity`: Check if provided hash matches stored dataset hash
- `get-dataset-verification-count`: Get number of verifications for a dataset

#### Access Control Functions
- `grant-access`: Grant specific access permissions to users
- `get-access-permission`: Check user access permissions

#### Query Functions
- `get-dataset`: Retrieve complete dataset information
- `get-dataset-lineage`: Get data derivation history
- `get-verification`: Get specific verification details
- `get-user-reputation`: Check user reputation metrics
- `is-dataset-verified`: Check if dataset has achieved verified status

### Data Status Types
- `STATUS_ACTIVE` (1): Dataset is active and available
- `STATUS_VERIFIED` (2): Dataset has sufficient verifications
- `STATUS_FLAGGED` (3): Dataset has been flagged for review
- `STATUS_ARCHIVED` (4): Dataset is archived

### Access Levels
- Level 0: Public read access
- Level 1: Restricted read access
- Level 2: Private access
- Level 3: Full control access

## 🛠️ Usage Examples

### Register a Dataset
```clarity
(contract-call? .data-provenance register-dataset
  u"Climate Data 2024"
  u"Temperature and precipitation data for 2024"
  0x1234567890abcdef...  ;; data hash
  0xfedcba0987654321...  ;; metadata hash
  u1048576               ;; size in bytes (1MB)
  u1                     ;; access level
  none                   ;; no parent dataset
  none                   ;; no derivation method
)
```

### Verify a Dataset
```clarity
(contract-call? .data-provenance verify-dataset
  u1                     ;; dataset ID
  0xabcdef1234567890...  ;; verification hash
  u"SHA256-checksum"     ;; verification method
  u95                    ;; confidence score (0-100)
  u"Verified using independent computation"
)
```

### Grant Access to Another User
```clarity
(contract-call? .data-provenance grant-access
  u1                           ;; dataset ID
  'SP1ABC...                   ;; user principal
  u2                           ;; access type
  (some u144000)               ;; expires at block height
)
```

## 🏗️ Project Structure

```
dataproof/
├── contracts/
│   └── data-provenance.clar    # Main smart contract
├── tests/
│   └── data-provenance.test.ts # TypeScript tests
├── settings/
│   ├── Devnet.toml             # Development network config
│   ├── Testnet.toml            # Test network config
│   └── Mainnet.toml            # Main network config
├── docs/                       # Documentation files
├── Clarinet.toml               # Project configuration
├── package.json                # Node.js dependencies
└── README.md                   # This file
```

## 🚀 Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Node.js and npm (for testing)

### Setup
1. Clone or navigate to the project directory:
   ```bash
   cd dataproof
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contract syntax:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   npm test
   ```

### Development Workflow
1. **Contract Development**: Edit `contracts/data-provenance.clar`
2. **Validation**: Run `clarinet check` to verify syntax
3. **Testing**: Write and run tests in `tests/data-provenance.test.ts`
4. **Deployment**: Use Clarinet deployment tools for different networks

## 🔧 Configuration

### Network Settings
- **Devnet**: Local development environment
- **Testnet**: Stacks testnet for testing
- **Mainnet**: Production Stacks network

### Contract Parameters
- Maximum dataset size: 1GB (1,000,000,000 bytes)
- Verification threshold for "verified" status: 3 verifications
- Reputation scoring: +10 for dataset creation, +5 for verification

## 🛡️ Security Features

### Data Integrity
- Cryptographic hash verification
- Immutable blockchain storage
- Multi-party verification system

### Access Control
- Principal-based authentication
- Granular permission system
- Time-based access expiration

### Contract Security
- Input validation for all parameters
- Error handling with descriptive codes
- Admin pause functionality for emergencies

## 📊 Use Cases

### Research Data Management
- Track research dataset versions
- Verify data integrity across institutions
- Maintain audit trails for regulatory compliance

### Supply Chain Data
- Prove authenticity of product data
- Track data transformations through supply chain
- Enable third-party verification

### Financial Data Verification
- Ensure integrity of financial datasets
- Track data lineage for regulatory reporting
- Enable multi-party verification of calculations

### Healthcare Data Provenance
- Maintain patient data integrity
- Track data transformations for research
- Ensure compliance with data governance requirements

## 🤝 Contributing

1. Follow Clarity best practices
2. Ensure all tests pass with `clarinet check`
3. Write comprehensive tests for new features
4. Document any changes in the README
5. Use semantic commit messages

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support and questions:
- Check the [Clarity documentation](https://docs.stacks.co/clarity)
- Review the [Clarinet documentation](https://docs.hiro.so/clarinet)
- Open an issue in the project repository

## 🎯 Roadmap

- [ ] Integration with external verification services
- [ ] Enhanced metadata schema support
- [ ] Batch operations for multiple datasets
- [ ] Integration with IPFS for large dataset storage
- [ ] Advanced analytics and reporting features

---

Built with ❤️ using Clarity and the Stacks blockchain.