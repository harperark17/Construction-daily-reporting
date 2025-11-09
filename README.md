# Construction Daily Reporting

A blockchain-based project management platform for tracking daily workforce attendance, equipment usage, weather conditions, and progress documentation on construction sites.

## Overview

This smart contract system provides transparent and immutable tracking of daily construction activities. It enables project managers, contractors, and stakeholders to document workforce deployment, equipment utilization, environmental conditions, and project milestones with complete auditability and real-time visibility.

## Features

### Workforce Attendance Tracking
- Record daily worker check-ins and check-outs
- Track labor hours by trade and classification
- Monitor crew sizes and composition
- Document overtime and shift differentials

### Equipment Usage Management
- Log equipment deployment and operation hours
- Track fuel consumption and maintenance
- Monitor equipment downtime and repairs
- Document equipment transfer between sites

### Weather Documentation
- Record daily weather conditions
- Track temperature, precipitation, and wind
- Document weather-related delays
- Link weather to productivity impacts

### Progress Measurement
- Document completed work activities
- Track milestone achievements
- Record quality inspections
- Monitor schedule adherence

### Report Generation
- Create comprehensive daily reports
- Aggregate project metrics
- Generate compliance documentation
- Export audit trails

## Contract Structure

### daily-report-manager
The main contract managing all construction reporting operations including:
- Worker attendance logging
- Equipment usage tracking
- Weather condition recording
- Progress documentation
- Report compilation

## Data Types

- **Daily Report**: Date, site, weather, summary
- **Worker Log**: Worker ID, trade, hours worked, tasks
- **Equipment Log**: Equipment ID, hours used, operator, fuel
- **Weather Record**: Temperature, conditions, visibility
- **Progress Entry**: Activity completed, quantity, inspector
- **Site Information**: Location, contractor, project phase

## Technical Details

- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Token Standard**: None (administrative system)
- **Access Control**: Role-based permissions for supervisors and managers

## Security & Compliance

- Tamper-proof daily records
- Multi-party verification support
- Audit trail for all entries
- Compliance with OSHA reporting requirements
- Davis-Bacon Act wage documentation support

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/harperark17/Construction-daily-reporting.git

# Navigate to project directory
cd Construction-daily-reporting

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/daily-report-manager_test.ts
```

## Usage

### Create Daily Report
```clarity
(contract-call? .daily-report-manager create-daily-report 
  site-id 
  report-date 
  weather-conditions 
  summary)
```

### Log Worker Attendance
```clarity
(contract-call? .daily-report-manager log-worker-attendance 
  report-id 
  worker-id 
  trade 
  hours-worked)
```

### Record Equipment Usage
```clarity
(contract-call? .daily-report-manager record-equipment-usage 
  report-id 
  equipment-id 
  hours-used 
  operator-id)
```

### Document Progress
```clarity
(contract-call? .daily-report-manager document-progress 
  report-id 
  activity-description 
  quantity-completed 
  unit-measure)
```

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built with Clarity and Clarinet for the Stacks blockchain ecosystem.
