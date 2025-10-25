# ProjectChain

A decentralized public works approval protocol for municipal construction projects built on the Stacks blockchain using Clarity smart contracts.

## Overview

ProjectChain provides a transparent, immutable system for managing municipal construction project proposals, approvals, and tracking. The protocol enables democratic governance of public works by allowing authorized municipal authorities to review and approve construction projects while maintaining complete transparency and accountability.

## Features

- **Project Lifecycle Management**: Complete workflow from proposal submission to project completion
- **Authority Management**: Decentralized authorization system for municipal authorities
- **Approval Tracking**: Transparent record of which authorities approved which projects
- **Milestone Tracking**: Break down projects into trackable milestones with completion status
- **Status Management**: Five-stage project status tracking (Pending, Approved, Rejected, In Progress, Completed)
- **Access Control**: Role-based permissions ensuring only authorized entities can perform specific actions
- **Immutable Records**: All project data and approvals permanently recorded on the blockchain
- **Cost Estimation**: Track estimated costs for budget planning and transparency

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Project Status Codes

- `0` - Pending: Project submitted and awaiting approval
- `1` - Approved: Project approved by municipal authority
- `2` - Rejected: Project rejected by municipal authority
- `3` - In Progress: Construction has started
- `4` - Completed: Project construction completed

### Error Codes

- `u100` - Owner only: Action requires contract owner privileges
- `u101` - Not authorized: Caller lacks required permissions
- `u102` - Project not found: Specified project ID does not exist
- `u103` - Project already exists: Project ID collision
- `u104` - Invalid status: Operation not valid for current project status
- `u105` - Already approved: Project has already been approved
- `u106` - Already rejected: Project has already been rejected
- `u107` - Not authority: Caller is not a registered municipal authority
- `u108` - Authority already exists: Authority is already registered
- `u109` - Milestone not found: Specified milestone ID does not exist

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ProjectChain
```

2. Navigate to the contract directory:
```bash
cd ProjectChain_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
clarinet test
```

5. Start local development environment:
```bash
clarinet console
```

## Usage Examples

### For Contract Owner

#### Adding a Municipal Authority

```clarity
(contract-call? .ProjectChain add-authority 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Removing a Municipal Authority

```clarity
(contract-call? .ProjectChain remove-authority 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Citizens/Proposers

#### Submitting a New Project Proposal

```clarity
(contract-call? .ProjectChain submit-project
    "Downtown Bridge Repair"
    "Repair and reinforce the main downtown bridge structure with new support beams and resurfacing"
    u500000
    "123 Main Street, Downtown District"
)
```

#### Starting an Approved Project

```clarity
(contract-call? .ProjectChain start-project u1)
```

#### Adding a Milestone

```clarity
(contract-call? .ProjectChain add-milestone
    u1
    "Complete foundation inspection and approval"
)
```

#### Completing a Milestone

```clarity
(contract-call? .ProjectChain complete-milestone u1)
```

#### Completing a Project

```clarity
(contract-call? .ProjectChain complete-project u1)
```

### For Municipal Authorities

#### Approving a Project

```clarity
(contract-call? .ProjectChain approve-project u1)
```

#### Rejecting a Project

```clarity
(contract-call? .ProjectChain reject-project u1)
```

### Read-Only Queries

#### Check if Address is Authority

```clarity
(contract-call? .ProjectChain is-authority 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Project Details

```clarity
(contract-call? .ProjectChain get-project u1)
```

#### Get Milestone Details

```clarity
(contract-call? .ProjectChain get-milestone u1)
```

#### Get Total Project Count

```clarity
(contract-call? .ProjectChain get-project-count)
```

#### Check if Authority Approved Project

```clarity
(contract-call? .ProjectChain has-approved u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Authority Management

**add-authority**
- **Access**: Contract owner only
- **Parameters**: `(authority principal)`
- **Returns**: `(response bool uint)`
- **Description**: Adds a new municipal authority who can approve/reject projects

**remove-authority**
- **Access**: Contract owner only
- **Parameters**: `(authority principal)`
- **Returns**: `(response bool uint)`
- **Description**: Removes a municipal authority (cannot remove contract owner)

#### Project Management

**submit-project**
- **Access**: Any user
- **Parameters**:
  - `(name (string-ascii 100))`
  - `(description (string-ascii 500))`
  - `(estimated-cost uint)`
  - `(location (string-ascii 200))`
- **Returns**: `(response uint uint)` - Returns the new project ID
- **Description**: Submits a new construction project proposal

**approve-project**
- **Access**: Authorities only
- **Parameters**: `(project-id uint)`
- **Returns**: `(response bool uint)`
- **Description**: Approves a pending project and records the approving authority

**reject-project**
- **Access**: Authorities only
- **Parameters**: `(project-id uint)`
- **Returns**: `(response bool uint)`
- **Description**: Rejects a pending project

**start-project**
- **Access**: Project proposer only
- **Parameters**: `(project-id uint)`
- **Returns**: `(response bool uint)`
- **Description**: Marks an approved project as in progress

**complete-project**
- **Access**: Project proposer only
- **Parameters**: `(project-id uint)`
- **Returns**: `(response bool uint)`
- **Description**: Marks an in-progress project as completed

#### Milestone Management

**add-milestone**
- **Access**: Project proposer or authorities
- **Parameters**:
  - `(project-id uint)`
  - `(description (string-ascii 300))`
- **Returns**: `(response uint uint)` - Returns the new milestone ID
- **Description**: Adds a trackable milestone to a project

**complete-milestone**
- **Access**: Project proposer only
- **Parameters**: `(milestone-id uint)`
- **Returns**: `(response bool uint)`
- **Description**: Marks a milestone as completed

### Read-Only Functions

**is-authority**
- **Parameters**: `(address principal)`
- **Returns**: `bool`
- **Description**: Checks if an address is a registered authority

**get-project**
- **Parameters**: `(project-id uint)`
- **Returns**: `(response (optional project-data) uint)`
- **Description**: Retrieves all data for a specific project

**get-milestone**
- **Parameters**: `(milestone-id uint)`
- **Returns**: `(response (optional milestone-data) uint)`
- **Description**: Retrieves all data for a specific milestone

**get-project-count**
- **Returns**: `(response uint uint)`
- **Description**: Returns the total number of projects created

**get-milestone-count**
- **Returns**: `(response uint uint)`
- **Description**: Returns the total number of milestones created

**has-approved**
- **Parameters**:
  - `(project-id uint)`
  - `(authority principal)`
- **Returns**: `bool`
- **Description**: Checks if a specific authority approved a specific project

**get-contract-owner**
- **Returns**: `(response principal uint)`
- **Description**: Returns the contract owner address

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Check the contract:
```bash
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Thoroughly test on testnet first

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the contract deployment on the Stacks explorer

### Post-Deployment Steps

1. Record the contract address
2. Add initial municipal authorities using `add-authority`
3. Configure any frontend applications with the contract address
4. Announce the contract to potential users

## Security Notes

### Access Control

- **Contract Owner**: The deploying address becomes the immutable contract owner with exclusive authority management rights
- **Authorities**: Only registered authorities can approve or reject projects
- **Proposers**: Only project proposers can start, complete projects, and complete milestones
- **Immutability**: The contract owner cannot be changed after deployment

### Best Practices

1. **Authority Management**: Carefully vet all addresses before adding them as authorities
2. **Project Validation**: Validate all project data before submission to ensure accuracy
3. **Status Transitions**: Projects follow a strict status flow - ensure operations are performed in order
4. **Milestone Tracking**: Use milestones for better transparency and progress tracking
5. **Cost Estimates**: Provide realistic cost estimates for budget planning
6. **Multi-Signature**: Consider using multi-sig wallets for the contract owner address

### Known Limitations

- Project and milestone data cannot be modified after creation (only status updates)
- No built-in dispute resolution mechanism
- No automatic fund escrow or payment functionality
- Authority removal does not revoke past approvals
- String lengths are limited (name: 100, description: 500, location: 200)

### Audit Status

This contract has not been formally audited. Use at your own risk. Community audits and contributions are welcome.

## Project Structure

```
ProjectChain/
├── ProjectChain_contract/
│   ├── contracts/
│   │   └── ProjectChain.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml                # Development network config
│   │   ├── Testnet.toml               # Testnet configuration
│   │   └── Mainnet.toml               # Mainnet configuration
│   ├── tests/                          # Contract tests
│   ├── Clarinet.toml                   # Clarinet configuration
│   ├── package.json                    # Node dependencies
│   └── tsconfig.json                   # TypeScript configuration
└── README.md                           # This file
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is open source. Please check the repository for specific license information.

## Support

For questions, issues, or contributions:
- Open an issue on the repository
- Review existing documentation
- Check the Clarity language documentation
- Consult the Stacks blockchain documentation

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Designed to bring transparency and accountability to municipal construction project management.
