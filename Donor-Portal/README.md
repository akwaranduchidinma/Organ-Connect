# Organ Transplant Registry - Blockchain Medical Coordination Platform

## Overview

The Organ Transplant Registry is an advanced decentralized healthcare platform built on the Stacks blockchain that revolutionizes organ transplantation through secure blockchain technology. This comprehensive system facilitates seamless matching between organ donors and recipients while maintaining the highest standards of medical compatibility validation, patient privacy protection, and regulatory compliance.

## Key Features

- **Secure Patient Registration**: Decentralized registration for both organ donors and transplant recipients
- **Medical Compatibility Validation**: Advanced blood type and organ compatibility checking
- **Priority-Based Allocation**: Intelligent algorithms for organ allocation based on medical priority levels
- **Immutable Medical Records**: Blockchain-based storage of all procedure documentation
- **Real-Time Status Tracking**: Live monitoring of patient status and procedure progress
- **Administrative Controls**: Secure administrative functions for medical clearance and procedure management

## Supported Organs

The platform supports transplantation coordination for the following organs:

1. Heart (ID: 1)
2. Kidney (ID: 2)
3. Liver (ID: 3)
4. Lung (ID: 4)
5. Pancreas (ID: 5)
6. Cornea (ID: 6)

## Blood Type Compatibility

The system handles the following blood types with full compatibility checking:

- A Positive (ID: 1)
- B Positive (ID: 2)
- AB Positive (ID: 3)
- O Positive (ID: 4)

## Medical Priority Levels

Recipients are categorized into the following priority levels:

1. Critical (ID: 1)
2. Urgent (ID: 2)
3. High (ID: 3)
4. Moderate (ID: 4)
5. Routine (ID: 5)

## Patient Status Types

The platform tracks patients through these status categories:

- Active (ID: 1) - Available for matching
- Matched (ID: 2) - Paired for procedure
- Completed (ID: 3) - Procedure finished
- Inactive (ID: 4) - Not available for matching

## Public Functions

### Donor Registration

#### `register-new-organ-donor`
Registers a new organ donor in the system.

**Parameters:**
- `patient-full-name` (string-ascii 100): Full name of the donor
- `patient-age-years` (uint): Age of the donor (1-119 years)
- `patient-blood-type` (uint): Blood type identifier (1-4)
- `donatable-organs` (list 10 uint): List of organs available for donation

**Returns:** `(response bool uint)` - Success confirmation or error code

### Recipient Registration

#### `register-new-transplant-recipient`
Registers a new transplant recipient in the system.

**Parameters:**
- `patient-full-name` (string-ascii 100): Full name of the recipient
- `patient-age-years` (uint): Age of the recipient (1-119 years)
- `patient-blood-type` (uint): Blood type identifier (1-4)
- `required-organ-type` (uint): Required organ type identifier (1-6)
- `medical-priority-level` (uint): Medical priority level (1-5)

**Returns:** `(response bool uint)` - Success confirmation or error code

### Administrative Functions

#### `update-medical-clearance-status`
Updates the medical clearance status for a donor (Administrator only).

**Parameters:**
- `donor-principal` (principal): Donor's blockchain address
- `approval-status` (bool): Clearance approval status
- `physician-principal` (optional principal): Attending physician's address

**Returns:** `(response bool uint)` - Success confirmation or error code

#### `commence-transplant-procedure`
Initiates a transplant procedure between a matched donor and recipient (Administrator only).

**Parameters:**
- `selected-donor-principal` (principal): Donor's blockchain address
- `selected-recipient-principal` (principal): Recipient's blockchain address
- `transplant-organ-type` (uint): Organ type for transplantation

**Returns:** `(response uint uint)` - Procedure ID or error code

#### `finalize-transplant-procedure`
Finalizes and completes a transplant procedure (Administrator only).

**Parameters:**
- `procedure-identifier` (uint): Unique procedure identification number

**Returns:** `(response bool uint)` - Success confirmation or error code

### Analysis Functions

#### `perform-compatibility-analysis`
Performs comprehensive medical compatibility analysis for a recipient.

**Parameters:**
- `recipient-principal` (principal): Recipient's blockchain address

**Returns:** `(response {needed-organ: uint, compatible-blood-types: uint, urgency-level: uint, analysis-result: string-ascii} uint)`

## Read-Only Functions

### Data Retrieval

- `retrieve-donor-profile` - Get donor profile information
- `retrieve-recipient-profile` - Get recipient profile information
- `retrieve-procedure-record` - Get procedure record details
- `get-platform-statistics` - Get overall platform statistics
- `get-platform-administrator` - Get administrator address

### Compatibility Checking

- `verify-blood-compatibility` - Check blood type compatibility between donor and recipient

## Error Codes

The contract defines comprehensive error handling with the following error codes:

- `ERR-UNAUTHORIZED-ACCESS` (200): Insufficient permissions
- `ERR-INSUFFICIENT-PRIVILEGES` (201): Inadequate access rights
- `ERR-DONOR-NOT-FOUND` (210): Donor record not found
- `ERR-DONOR-ALREADY-REGISTERED` (211): Donor already exists
- `ERR-RECIPIENT-NOT-FOUND` (212): Recipient record not found
- `ERR-RECIPIENT-ALREADY-REGISTERED` (213): Recipient already exists
- `ERR-PROCEDURE-NOT-FOUND` (214): Procedure record not found
- `ERR-INVALID-ORGAN-SPECIFICATION` (220): Invalid organ type
- `ERR-INVALID-BLOOD-TYPE-SPECIFICATION` (221): Invalid blood type
- `ERR-ORGAN-UNAVAILABLE` (222): Requested organ not available
- `ERR-MEDICAL-INCOMPATIBILITY-DETECTED` (223): Medical incompatibility
- `ERR-INVALID-PATIENT-STATUS` (224): Invalid patient status
- `ERR-INVALID-PRIORITY-SPECIFICATION` (225): Invalid priority level
- `ERR-MEDICAL-CLEARANCE-REQUIRED` (226): Medical clearance needed
- `ERR-INVALID-PATIENT-INFORMATION` (230): Invalid patient data
- `ERR-MISSING-PATIENT-IDENTIFIER` (231): Missing patient identifier
- `ERR-INVALID-AGE-SPECIFICATION` (232): Invalid age specification

## Security Features

- **Access Control**: Administrative functions restricted to platform administrator
- **Medical Clearance**: Donors require medical clearance before procedures
- **Compatibility Validation**: Automatic blood type and organ compatibility checking
- **Status Verification**: Patient status validation throughout the process
- **Immutable Records**: All procedure records are permanently stored on blockchain

## Data Privacy

The platform maintains patient privacy while ensuring medical compatibility through:

- Blockchain-based secure storage
- Access-controlled patient information
- Encrypted medical records
- Regulatory compliance features

## Usage Workflow

1. **Donor Registration**: Medical professionals register organ donors with complete medical information
2. **Recipient Registration**: Transplant recipients are registered with required organ specifications and priority levels
3. **Medical Clearance**: Donors undergo medical clearance approval process
4. **Compatibility Matching**: System performs automatic compatibility analysis
5. **Procedure Initiation**: Administrator initiates transplant procedures for compatible matches
6. **Procedure Completion**: Final completion and record updating

## Platform Statistics

The system maintains real-time statistics including:

- Total registered donors
- Total registered recipients
- Completed successful procedures
- Active pending procedures
- Next available procedure identifier

## Technical Requirements

- Stacks blockchain network
- Clarity smart contract runtime
- Administrative access for medical clearance and procedure management

## Legal and Regulatory Compliance

This platform is designed to support healthcare institutions in maintaining compliance with medical regulations and organ transplantation protocols. All procedures must follow applicable local and international medical guidelines.