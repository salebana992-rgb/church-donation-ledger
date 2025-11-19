
A blockchain-based donation tracking system that brings full transparency to religious organization finances. This smart contract allows church members to view exactly how their contributions are allocated and spent, fostering trust and accountability.

## Overview

The Church Donation Ledger provides a decentralized platform where:
- Members can donate funds with specific designations (general fund, building fund, missions, etc.)
- Church administrators can record expenditures with detailed descriptions
- All transactions are permanently recorded and publicly viewable
- Monthly and annual financial reports are automatically generated
- Donation receipts are issued on-chain for tax purposes

## Core Features

### Donation Management
- Accept donations with custom categories and purposes
- Issue unique receipt IDs for each contribution
- Track donor history and total giving amounts
- Support for anonymous donations

### Expenditure Tracking
- Record all church spending with category labels
- Attach descriptions and justifications to expenses
- Link expenses to specific donation funds
- Maintain running balances per fund category

### Financial Transparency
- Public ledger of all donations and expenditures
- Query capabilities for specific time periods
- Category-wise fund allocation reports
- Donor-specific giving statements

### Administrative Controls
- Multi-administrator support with role management
- Spending approval workflows
- Budget allocation per category
- Emergency fund reserves

## Technical Details

**Language**: Clarity  
**Platform**: Stacks Blockchain  
**Development Tool**: Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
cd church-donation-ledger
clarinet check
```

### Testing

```bash
clarinet test
```

## Contract Functions

### Public Functions
- `donate`: Record a new donation
- `record-expense`: Log church expenditure
- `add-administrator`: Grant admin privileges
- `remove-administrator`: Revoke admin access
- `set-budget`: Define category spending limits
- `get-donation-receipt`: Retrieve donation confirmation
- `get-fund-balance`: Check available funds per category
- `get-total-donations`: Query total giving amounts
- `get-total-expenses`: View total spending
- `get-donor-history`: Access individual giving records

### Read-Only Functions
- `get-donation-details`: View specific donation information
- `get-expense-details`: Check expenditure records
- `is-administrator`: Verify admin status
- `get-category-balance`: Check fund balances
- `get-monthly-summary`: Monthly financial overview
- `get-donor-total`: Individual donor giving totals

## Fund Categories

1. General Operating Fund
2. Building & Maintenance
3. Missions & Outreach
4. Staff Salaries
5. Youth Programs
6. Community Services
7. Emergency Relief
8. Special Projects

## Security Considerations

- Only authorized administrators can record expenses
- All transactions are immutable and transparent
- Private donor information is protected
- Budget constraints are enforced automatically

## License

MIT License

## Contributing

This project follows open-source principles. Contributions welcome for improving transparency and functionality.
