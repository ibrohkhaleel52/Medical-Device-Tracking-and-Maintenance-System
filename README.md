# Medical Device Tracking and Maintenance System

A comprehensive blockchain-based system for tracking medical equipment throughout its entire lifecycle, from manufacturing to end-of-life disposal. Built with Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a complete solution for medical device management, ensuring regulatory compliance, safety monitoring, and efficient maintenance scheduling. The platform enables healthcare organizations to maintain detailed audit trails, coordinate recalls, and optimize device performance through real-time monitoring.

## Key Features

### 🏥 Complete Lifecycle Tracking
- Device registration from manufacturing
- Ownership transfer management
- Location and status tracking
- End-of-life disposal records

### 🔧 Maintenance Management
- Automated maintenance scheduling
- Service history tracking
- Technician assignment and verification
- Parts replacement documentation

### 📊 Calibration Control
- Scheduled calibration reminders
- Calibration certificate management
- Compliance status monitoring
- Historical calibration data

### 🚨 Safety Monitoring
- Real-time device performance tracking
- Automated alert generation
- Safety incident reporting
- Performance analytics

### 📢 Recall Coordination
- Rapid recall notification system
- Affected device identification
- Response tracking and verification
- Regulatory reporting automation

## System Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Device Registry Contract (`device-registry.clar`)
- Core device registration and ownership management
- Device metadata and specifications
- Ownership transfer functionality
- Device status tracking

### 2. Maintenance Tracking Contract (`maintenance-tracking.clar`)
- Maintenance schedule management
- Service record creation and updates
- Technician verification system
- Parts inventory tracking

### 3. Calibration Management Contract (`calibration-management.clar`)
- Calibration schedule automation
- Certificate storage and verification
- Compliance status monitoring
- Historical calibration records

### 4. Safety Monitoring Contract (`safety-monitoring.clar`)
- Performance data collection
- Alert threshold management
- Incident reporting system
- Safety analytics and reporting

### 5. Recall Coordination Contract (`recall-coordination.clar`)
- Recall initiation and management
- Device identification and notification
- Response tracking and verification
- Regulatory compliance reporting

## Data Models

### Device
- `device-id`: Unique identifier
- `manufacturer`: Device manufacturer
- `model`: Device model number
- `serial-number`: Unique serial number
- `manufacture-date`: Manufacturing date
- `owner`: Current owner principal
- `location`: Current location
- `status`: Current operational status
- `category`: Device category/type

### Maintenance Record
- `record-id`: Unique maintenance record ID
- `device-id`: Associated device
- `maintenance-type`: Type of maintenance performed
- `scheduled-date`: Scheduled maintenance date
- `completed-date`: Actual completion date
- `technician`: Performing technician
- `notes`: Maintenance notes and observations
- `parts-used`: List of replacement parts

### Calibration Record
- `calibration-id`: Unique calibration ID
- `device-id`: Associated device
- `calibration-date`: Date of calibration
- `next-due-date`: Next calibration due date
- `technician`: Calibrating technician
- `certificate-hash`: Hash of calibration certificate
- `status`: Calibration status (pass/fail)

## Security Features

- **Access Control**: Role-based permissions for different user types
- **Data Integrity**: Immutable audit trails on blockchain
- **Authentication**: Principal-based user verification
- **Encryption**: Sensitive data protection
- **Compliance**: Built-in regulatory compliance checks

## Regulatory Compliance

The system supports compliance with major medical device regulations:
- FDA 21 CFR Part 820 (Quality System Regulation)
- ISO 13485 (Medical Device Quality Management)
- IEC 62304 (Medical Device Software)
- HIPAA (Health Insurance Portability and Accountability Act)

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation

1. Clone the repository
2. Install dependencies: `npm install`
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

### Usage Examples

#### Register a New Device
```clarity
(contract-call? .device-registry register-device
  "MFG-001"           ;; manufacturer
  "MODEL-X1"          ;; model
  "SN123456789"       ;; serial-number
  u1640995200         ;; manufacture-date
  "Ultrasound"        ;; category
  "Hospital-A-Room-101" ;; location
)
