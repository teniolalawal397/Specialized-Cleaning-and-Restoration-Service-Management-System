# Specialized Cleaning and Restoration Service Management System

A comprehensive blockchain-based system for managing hazmat cleanup and biohazard remediation services built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a decentralized platform for specialized cleaning and restoration services, focusing on:

- **Hazmat Cleanup & Biohazard Remediation**: Complete service lifecycle management
- **Technician Certification Tracking**: Automated certification validation and compliance
- **Safety Protocol Compliance**: Real-time monitoring and enforcement
- **Transparent Pricing**: Immutable pricing structures and cost calculations
- **Insurance Claim Coordination**: Streamlined claim processing and documentation
- **Emergency Response**: 24/7 service availability and rapid deployment
- **Regulatory Compliance**: Automated compliance checking and reporting
- **Waste Disposal Documentation**: Complete audit trail for hazardous materials

## Smart Contract Architecture

### Core Contracts

1. **service-manager.clar** - Main service orchestration and job management
2. **technician-registry.clar** - Technician certification and qualification tracking
3. **pricing-engine.clar** - Dynamic pricing and cost calculation system
4. **compliance-tracker.clar** - Regulatory compliance and safety protocol monitoring
5. **waste-disposal.clar** - Hazardous waste tracking and disposal documentation

## Key Features

### Service Management
- Job creation and assignment
- Service type classification (biohazard, chemical spill, mold remediation, etc.)
- Real-time status tracking
- Quality assurance workflows

### Certification System
- Automated certification validation
- Expiration tracking and renewal alerts
- Specialized skill verification
- Training record maintenance

### Pricing Transparency
- Standardized pricing models
- Dynamic cost adjustments based on complexity
- Insurance integration
- Transparent billing and invoicing

### Compliance & Safety
- Regulatory requirement tracking
- Safety protocol enforcement
- Incident reporting and documentation
- Audit trail maintenance

### Emergency Response
- 24/7 availability tracking
- Rapid response team deployment
- Priority service classification
- Emergency contact management

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd clarity-cleaning-system

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Testing

The system includes comprehensive test coverage using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run specific test file
npm test service-manager.test.js

# Run tests with coverage
npm run test:coverage
