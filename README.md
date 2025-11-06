# Public Records Request System

A blockchain-based government transparency platform for managing FOIA (Freedom of Information Act) requests, document retrieval, redaction coordination, and public disclosure compliance.

## Overview

The Public Records Request System provides a transparent, auditable platform for citizens to request public records and for government agencies to efficiently process and respond to these requests. Built on blockchain technology, this system ensures accountability, tracks deadlines, and maintains an immutable record of all requests and responses.

## Key Features

### Request Management
- **Citizen Request Submission**: Easy-to-use interface for submitting FOIA requests
- **Request Tracking**: Unique identifier for each request with status updates
- **Priority Classification**: Urgent, standard, and expedited request handling
- **Request History**: Complete timeline of all citizen requests

### Document Retrieval
- **Document Search**: Locate relevant documents across agency systems
- **Document Classification**: Categorize documents by type, sensitivity, and relevance
- **Retrieval Tracking**: Monitor document collection progress
- **Document Metadata**: Comprehensive information about each retrieved document

### Redaction Coordination
- **Redaction Workflow**: Structured process for reviewing and redacting sensitive information
- **Multi-level Review**: Legal, security, and administrative review stages
- **Redaction Justification**: Document legal basis for each redaction
- **Audit Trail**: Complete record of all redaction decisions

### Deadline Management
- **Statutory Deadline Tracking**: Automatic calculation of response deadlines
- **Extension Requests**: Formal process for deadline extensions
- **Alert System**: Proactive notifications for approaching deadlines
- **Compliance Monitoring**: Track agency performance against legal requirements

### Public Disclosure
- **Release Approval**: Multi-party approval workflow for document release
- **Public Access**: Secure distribution of approved documents
- **Partial Releases**: Handle partial disclosures with detailed explanations
- **Release Records**: Permanent record of all document releases

## Smart Contract Architecture

### Core Components

#### Request Submission
- Citizen request intake and validation
- Request type classification
- Automatic deadline calculation
- Receipt generation

#### Processing Workflow
- Request assignment to responsible departments
- Document search and retrieval
- Progress tracking and updates
- Inter-agency coordination

#### Redaction Management
- Identify documents requiring redaction
- Assign to review personnel
- Track redaction decisions
- Maintain justification records

#### Compliance Tracking
- Monitor processing timelines
- Track extension requests
- Generate compliance reports
- Alert on deadline risks

## Use Cases

### For Citizens & Requesters
- Submit FOIA requests online
- Track request status in real-time
- Receive notifications on progress
- Access released documents securely
- Appeal denials or inadequate responses

### For Government Agencies
- Streamline request intake
- Coordinate multi-department responses
- Ensure statutory compliance
- Reduce processing time
- Maintain transparency

### For Records Officers
- Manage request queue efficiently
- Track deadlines automatically
- Coordinate with legal and security teams
- Generate compliance reports
- Document decision-making processes

### For Oversight Bodies
- Monitor agency compliance
- Audit request processing
- Identify systemic delays
- Track transparency metrics
- Generate public reports

## Technical Stack

- **Blockchain**: Stacks blockchain for transparent, immutable records
- **Smart Contracts**: Clarity language for secure, predictable logic
- **Data Storage**: On-chain request metadata with secure off-chain document storage
- **Integration**: APIs for agency document management systems

## Data Structure

### Request Record
- Unique request ID
- Requester information
- Request description and scope
- Date submitted
- Statutory deadline
- Current status
- Assigned personnel

### Document Record
- Document ID
- Document type
- Retrieval date
- Review status
- Redaction requirements
- Release status

### Redaction Record
- Document reference
- Redacted sections
- Legal exemption cited
- Reviewer information
- Review date
- Approval status

### Timeline Record
- Request ID
- Event type (submission, assignment, retrieval, review, release)
- Timestamp
- Responsible party
- Status update

## Security & Privacy

- **Data Protection**: Sensitive information secured until redaction complete
- **Access Control**: Role-based permissions for agency personnel
- **Audit Logging**: Complete record of all system access and actions
- **Exemption Protection**: Proper handling of legally protected information
- **Encryption**: End-to-end encryption for unreleased documents

## Compliance Features

- **FOIA Compliance**: Adherence to federal and state FOIA requirements
- **Deadline Calculation**: Automatic computation of statutory deadlines
- **Extension Protocols**: Compliant processes for deadline extensions
- **Denial Documentation**: Proper recording of denials with legal citations
- **Appeal Rights**: Clear process for requester appeals

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet configured
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone https://github.com/jessica799wilson/Public-records-request.git

# Navigate to project directory
cd Public-records-request

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test file
clarinet test tests/records-request-manager_test.ts
```

## Contract Deployment

### Testnet Deployment
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## API Integration

The smart contracts expose functions for:
- Submitting new FOIA requests
- Updating request status
- Recording document retrieval
- Managing redaction workflow
- Approving document releases
- Tracking compliance metrics

## Workflow Example

1. **Citizen submits request** → System generates unique ID and calculates deadline
2. **Agency receives request** → Assigns to appropriate department
3. **Department searches documents** → Identifies relevant records
4. **Legal review** → Determines redaction requirements
5. **Redaction performed** → Documents redacted per legal exemptions
6. **Final approval** → Multi-party sign-off on release
7. **Documents released** → Secure delivery to requester
8. **Record archived** → Permanent record of entire process

## Roadmap

### Phase 1: Core Request Management
- ✅ Request submission and tracking
- ✅ Deadline management
- ✅ Basic status updates
- ✅ Compliance monitoring

### Phase 2: Enhanced Features
- Advanced document search
- AI-assisted redaction suggestions
- Inter-agency coordination
- Public request portal

### Phase 3: Ecosystem Integration
- Integration with agency document systems
- Mobile application for requesters
- Analytics and reporting dashboard
- API for third-party tools

## Performance Metrics

Track key transparency indicators:
- Average response time
- Compliance rate with statutory deadlines
- Request backlog
- Appeal rate
- Requester satisfaction

## Contributing

Contributions are welcome! Please read our contributing guidelines and submit pull requests for any enhancements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or support:
- Open an issue on GitHub
- Contact the development team
- Check documentation at [project website]

## Acknowledgments

Built on the Stacks blockchain to enhance government transparency and ensure efficient, accountable processing of public records requests in compliance with FOIA and state open records laws.
