## Overview

GreenProof is a blockchain-based renewable energy certification system built on the Stacks blockchain using Clarity smart contracts. The system enables the verification and tracking of green power origin, providing transparent and immutable records of renewable energy generation and certification.

## Purpose

The GreenProof smart contract system allows:
- Energy producers to register and certify their renewable energy generation
- Certification authorities to verify and approve energy claims
- Third parties to verify the authenticity of renewable energy certificates
- Transparent tracking of renewable energy production and consumption

## Features

### Core Functionality
- **Energy Producer Registration**: Register renewable energy producers with detailed facility information
- **Certificate Issuance**: Issue renewable energy certificates (RECs) with specific energy amounts and types
- **Certificate Verification**: Verify and validate certificates by authorized certification authorities
- **Certificate Transfer**: Transfer certificate ownership between parties
- **Certificate Retirement**: Retire certificates to prevent double-counting
- **Energy Type Tracking**: Support multiple renewable energy types (solar, wind, hydro, geothermal, biomass)
- **Authority Management**: Manage certification authorities with registration and revocation capabilities
- **Audit Trail**: Complete transparent history of all certificate operations

### Data Integrity
- Immutable record of all certificates and transactions
- Cryptographic verification of certificate authenticity
- Prevention of double-spending through certificate retirement
- Timestamp tracking for all operations

## Smart Contract Structure

### Main Contract: `green-proof-certification`

The contract manages:
- Producer registrations
- Certificate lifecycle (issuance, verification, transfer, retirement)
- Certification authority management
- Energy type definitions
- Certificate status tracking

## Usage

### For Energy Producers
1. Register as an energy producer
2. Request certificate issuance for generated renewable energy
3. Transfer certificates to buyers or consumers
4. Track certificate status and history

### For Certification Authorities
1. Register as a certification authority (requires admin approval)
2. Verify and approve certificate issuance requests
3. Validate energy production claims
4. Monitor certificate lifecycle

### For Energy Consumers
1. Receive certificates through transfers
2. Verify certificate authenticity
3. Retire certificates to claim renewable energy usage
4. Track certificate history

## Technical Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Framework**: Clarinet
- **Contract Type**: Smart Contract (on-chain logic)

## Development Setup

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Installation
```bash
# Clone the repository
cd green-proof

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Functions

### Public Functions
- `register-producer`: Register a new energy producer
- `register-authority`: Register a certification authority
- `issue-certificate`: Issue a new renewable energy certificate
- `verify-certificate`: Verify a certificate (authority only)
- `transfer-certificate`: Transfer certificate ownership
- `retire-certificate`: Retire a certificate for consumption
- `revoke-authority`: Revoke certification authority status

### Read-Only Functions
- `get-producer`: Get producer details
- `get-certificate`: Get certificate details
- `get-authority-status`: Check authority status
- `is-certificate-valid`: Verify certificate validity
- `get-producer-certificate-count`: Get total certificates for a producer
- `get-certificate-by-index`: Get certificate by producer index

## Security Considerations

- Only registered authorities can verify certificates
- Only certificate owners can transfer or retire certificates
- Contract owner has exclusive admin rights
- All operations are validated with appropriate checks
- Prevention of unauthorized modifications

## Energy Types Supported

1. Solar - Photovoltaic and solar thermal
2. Wind - Onshore and offshore wind power
3. Hydro - Hydroelectric power generation
4. Geothermal - Geothermal energy extraction
5. Biomass - Organic matter energy production

## Certificate States

1. **Pending** - Issued but not yet verified
2. **Verified** - Approved by certification authority
3. **Transferred** - Ownership changed
4. **Retired** - Consumed and removed from circulation

## License

MIT License

## Contributing

Contributions are welcome! Please follow the standard GitHub flow:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For questions or issues, please open an issue on the GitHub repository.

## Version

1.0.0 - Initial Release
