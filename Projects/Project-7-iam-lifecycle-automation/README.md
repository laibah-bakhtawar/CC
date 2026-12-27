# Project 7 – Terraform IAM Joiner-Mover-Leaver Automation

## 1. Project Overview

This project aims to automate the management of AWS Identity
and Access Management (IAM) users throughout the employee
lifecycle using Infrastructure as Code (IaC).

The system supports employee onboarding, role changes and
offboarding through a controlled CSV-based workflow.

Terraform manages AWS infrastructure, Bash scripts validate
access requests, and Ansible deploys a sanitized audit
dashboard on an Amazon EC2 instance.

## 2. Problem Statement

Manual management of AWS IAM users and permissions can lead
to incorrect access assignments, unauthorized access,
inconsistent configurations and delayed removal of employee
permissions.

This project addresses these challenges through automation,
validation, version control and a structured approval process.

## 3. Project Objectives

- Automate IAM user and group management.
- Implement CSV-driven employee lifecycle management.
- Validate access requests using Bash scripts.
- Manage AWS infrastructure using Terraform.
- Protect Terraform state using a private S3 backend.
- Implement Git-based review and approval workflows.
- Deploy a restricted audit dashboard using Ansible.
- Verify infrastructure security and resource cleanup.

## 4. Technologies and Tools

| Technology | Purpose |
|---|---|
| Git | Version control |
| GitHub | Source code management and collaboration |
| GitHub Codespaces | Cloud-based development environment |
| AWS CLI | AWS resource inspection and verification |
| Terraform | Infrastructure provisioning |
| AWS IAM | Identity and access management |
| Amazon EC2 | Audit dashboard hosting |
| Amazon VPC | Network infrastructure |
| Amazon S3 | Private Terraform state storage |
| Ansible | Server configuration and automation |
| Bash | CSV validation and audit export |
| Nginx | Web server |
| CSV | Employee access request data |

## 5. Development Environment

| Component | Version |
|---|---|
| Operating System | Ubuntu 24.04.5 LTS |
| AWS CLI | 2.44.8 |
| Terraform | 1.17.3 |
| Ansible Core | 2.22.1 |
| Python | 3.14.2 |
| Tree | 2.1.1 |
| AWS Region | ap-southeast-1 |

## 6. Repository Structure

The project follows a modular directory structure to
separate infrastructure configuration, automation scripts,
input data, generated reports and documentation.

| Directory | Description |
|---|---|
| terraform/ | Main Terraform infrastructure configuration |
| terraform/backend/ | Private S3 backend provisioning |
| terraform/modules/iam_groups/ | IAM groups and managed policy attachments |
| terraform/modules/iam_users/ | IAM users and group memberships |
| terraform/modules/vpc/ | Virtual Private Cloud configuration |
| terraform/modules/subnet/ | Subnet, Internet Gateway and routing configuration |
| terraform/modules/webserver/ | EC2 instance and security group configuration |
| ansible/ | Ansible configuration and playbooks |
| ansible/inventory/ | Target server inventory |
| ansible/roles/audit_dashboard/ | Reusable audit dashboard role |
| data/ | CSV-based employee access requests |
| scripts/ | Bash validation and audit automation |
| audit/ | Generated sanitized audit reports |
| screenshots/ | Implementation and verification evidence |
| docs/ | Architecture and supporting documentation |
| report/ | Final project report |

## 7. Employee Lifecycle Workflow

The project supports three employee lifecycle operations.

| Operation | Description |
|---|---|
| Joiner | Create an IAM user and assign the approved group |
| Mover | Update the existing user's group membership |
| Leaver | Remove the IAM user and associated membership |

### Implementation Workflow

1. Update employee records in `data/users.csv` on a feature branch.
2. Validate CSV structure and administrator safety conditions.
3. Generate a Terraform execution plan through the validation wrapper.
4. Review the proposed infrastructure changes.
5. Create a GitHub pull request for independent peer review.
6. Obtain approval and merge the reviewed changes.
7. Generate and review a fresh plan for the merged configuration.
8. Apply the approved execution plan through the wrapper.
9. Verify IAM resources and group memberships using AWS CLI.
10. Generate a sanitized audit report.
11. Publish the verified report through Ansible and Nginx.

## 8. IAM Group Structure

The project implements three IAM groups with separate
AWS-managed policy assignments.

| Group | AWS Managed Policies | Purpose |
|---|---|---|
| CloudAdmins | IAMReadOnlyAccess, AmazonVPCReadOnlyAccess | IAM and VPC inspection |
| Developers | AmazonVPCReadOnlyAccess | Network resource inspection |
| Auditors | IAMReadOnlyAccess | IAM access auditing |

The demonstration configuration uses read-only policies
to limit permissions.

The CloudAdmins group name represents its organizational
role. Its configured policies do not grant full
administrative privileges.

### Lifecycle Operations

| Operation | CSV Modification | Expected Terraform Action |
|---|---|---|
| Joiner | Add an active employee | Create IAM user and membership |
| Mover | Change an employee's group | Update group membership |
| Leaver | Mark an employee inactive | Plan removal of the managed user and membership |

The configuration requires at least one active
CloudAdmins member to remain in the employee dataset.

## 9. Infrastructure Design

The infrastructure is organized into reusable Terraform
modules to support independent configuration and testing.

| Module | Responsibility |
|---|---|
| iam_groups | IAM groups and managed policy attachments |
| iam_users | IAM users, ownership tags and group memberships |
| vpc | VPC and Internet Gateway |
| subnet | Subnet, routing and route table association |
| webserver | EC2 instance and restricted security group |

### Remote State Management

Terraform uses an encrypted Amazon S3 backend with
separate state keys for bootstrap and main infrastructure.

| Configuration | State Key |
|---|---|
| Bootstrap | project7/bootstrap/terraform.tfstate |
| Main Infrastructure | project7/main/terraform.tfstate |

The backend configuration includes:

- Server-side encryption
- Bucket versioning
- S3 Block Public Access
- Native S3 state locking
- Separate infrastructure state files
- Private backend configuration outside Git

Dashboard infrastructure is disabled by default.
It is provisioned only when the required dashboard
configuration is explicitly supplied.

## 10. Security Considerations

The project incorporates security controls across
infrastructure provisioning, employee lifecycle
management and audit reporting.

### IAM and CSV Security

- Case-insensitive duplicate username detection
- Mandatory ownership information
- Approved group validation
- Active and inactive status validation
- Protection of the final active CloudAdmins member
- Read-only demonstration policies
- No automatic generation of IAM passwords or access keys

### Terraform Security

- Encrypted remote state storage
- Native S3 state locking
- Private execution plan storage
- SHA-256 integrity verification of CSV and saved plans
- CSV validation before plan and apply operations
- Manual confirmation before applying reviewed plans
- Exclusion of sensitive configuration files from Git

### Network and Server Security

- SSH access restricted to an authorized IPv4 /32 address
- No public inbound HTTP access
- Encrypted EC2 root volume
- Mandatory IMDSv2
- Restricted outbound network rules
- Private Nginx dashboard listener
- SSH tunnelling for dashboard access

### GitHub Security

- Feature branch development
- Pull request reviews
- Credential pattern checks
- Exclusion of Terraform state and generated audit files
- Separation of implementation and peer review

## 11. Audit Dashboard

The audit dashboard provides a restricted HTML-based
view of verified IAM group memberships.

The Bash audit export script retrieves IAM information
and compares group memberships and managed policy
attachments against Terraform outputs.

The generated report contains only the following fields.

| Field | Description |
|---|---|
| username | IAM username |
| group | Verified IAM group membership |
| create_date | IAM user creation date |

If verification fails, the previous audit report is
preserved.

### Dashboard Implementation

- Bash generates the sanitized CSV report.
- Ansible validates and processes the report.
- Jinja2 renders the HTML dashboard.
- Nginx serves the dashboard on the loopback interface.
- An SSH tunnel provides restricted remote access.

Passwords, access keys, authentication tokens, ownership
information and Terraform state contents are excluded
from the published dashboard.

## 12. Project Status

| Phase | Status |
|---|---|
| Environment Setup | Completed |
| Repository Structure | Completed |
| GitHub Collaboration | In Progress |
| S3 Backend Provisioning | Completed and Verified |
| Remote State Migration | Completed and Verified |
| CSV Validation | Implemented and Tested |
| Terraform Execution Controls | Implemented and Tested |
| IAM Group and User Modules | Implemented and Merged |
| Administrator Protection | Mock Tests Passed |
| IAM Execution Plan | Reviewed |
| Live IAM Deployment | Pending |
| Audit Export Automation | Implemented and Mock Tested |
| Ansible Dashboard | Local Preview Verified |
| VPC and Subnet Modules | Mock Tests Passed |
| EC2 Security Configuration | Mock Tests Passed |
| Dashboard Integration | Mock Tests Passed |
| Live Dashboard Deployment | Pending |
| Live Lifecycle Verification | Pending |
| Final Documentation | In Progress |
| Resource Cleanup | Deferred Until After Viva |

### Deployment Status

The Terraform bootstrap infrastructure has been
successfully deployed and verified in AWS.

IAM provisioning, audit export and dashboard components
have undergone configuration validation and automated
testing where applicable.

Live IAM deployment, dashboard provisioning and
end-to-end lifecycle verification remain pending.

The demonstration environment will be retained until
the project viva is completed.
## 13. Dashboard Architecture and Access Controls

The diagram represents the proposed deployment architecture.
The S3 backend has been deployed and verified. IAM and dashboard
deployment are awaiting review. Infrastructure testing has been
performed using mock providers and sample data.

```mermaid
flowchart TD
  C["data/users.csv"] --> B["Bash validation"]
  B --> P["Terraform plan"]
  P --> R["GitHub PR review"]
  R -->|Approved plan| T["Terraform apply"]

  T <-->|State and locking| S[("Private S3")]
  T --> I["AWS IAM"]

  I -->|AWS CLI| E["Bash audit export"]
  T -->|Group and policy outputs| E

  E -->|Sanitized CSV| A["Ansible and Jinja2"]

  A -->|SSH deployment| G
  U["Authorized viewer"] -->|SSH tunnel| G

  subgraph V["p7-audit-vpc  10.70.0.0/16"]
    G["p7-audit-igw"]

    subgraph D["p7-audit-subnet  10.70.1.0/24"]
      F["p7-audit-sg  TCP 22 from one /32"]
      H["p7-audit-server"]
      N["Nginx  127.0.0.1:8080"]

      F --> H -->|Local only| N
    end

    G --> F
  end

  T -.->|Optional EC2| H

  classDef control fill:#dbeafe,stroke:#2563eb,color:#172554
  classDef infra fill:#ede9fe,stroke:#7c3aed,color:#3b0764
  classDef automation fill:#ffedd5,stroke:#ea580c,color:#7c2d12
  classDef service fill:#dcfce7,stroke:#16a34a,color:#14532d
  classDef storage fill:#fef3c7,stroke:#ca8a04,color:#713f12

  class C,R,U control
  class P,T infra
  class B,E,A automation
  class G,F,H,N,I service
  class S storage
```

### Architecture Components

| Component | Responsibility |
|---|---|
| GitHub | Version control and peer review |
| Bash | CSV validation and audit generation |
| Terraform | Infrastructure provisioning |
| AWS IAM | Users, groups and policy assignments |
| Amazon S3 | Encrypted remote state storage |
| Ansible | Server configuration and deployment |
| Amazon EC2 | Audit dashboard hosting |
| Nginx | Restricted HTML report publishing |

### Network Configuration

| Resource | Configuration |
|---|---|
| Region | ap-southeast-1 |
| VPC | p7-audit-vpc |
| VPC CIDR | 10.70.0.0/16 |
| Subnet | p7-audit-subnet |
| Subnet CIDR | 10.70.1.0/24 |
| Internet Gateway | p7-audit-igw |
| Route Table | p7-audit-rt |
| Security Group | p7-audit-sg |
| EC2 Instance | p7-audit-server |
| Dashboard Listener | 127.0.0.1:8080 |

### Security Design

- SSH access is restricted to one authorized IPv4 address.
- Dashboard access is provided through an SSH tunnel.
- Public inbound HTTP access is excluded.
- Root storage encryption is enabled in the configuration.
- IMDSv2 is required.
- Terraform state is stored in encrypted S3 storage.
- Native S3 state locking is configured.
- Only sanitized audit information is published.
- The proposed IAM demonstration policies provide read-only access.

## 14. Installation and Execution Guide

### 14.1 Prerequisites

The following tools and services are required to reproduce
the project environment.

| Requirement | Purpose |
|---|---|
| Git | Version control |
| GitHub | Repository hosting and collaboration |
| GitHub Codespaces or Linux | Development environment |
| Terraform | Infrastructure provisioning |
| AWS CLI | AWS authentication and resource verification |
| Bash | Validation and automation |
| Ansible | Dashboard configuration |
| Python | Ansible execution |
| AWS Account | Cloud infrastructure deployment |

### 14.2 Repository Setup

Clone the repository and navigate to the project directory.

```bash
git clone https://github.com/laibah-bakhtawar/CC.git

cd CC/Projects/Project-7-iam-lifecycle-automation
```

Use an approved branch containing the required project
components.

### 14.3 AWS Authentication

Authenticate using authorized AWS credentials and verify
the active session.

```bash
aws sts get-caller-identity \
  --region ap-southeast-1 \
  --no-cli-pager > /dev/null &&
echo "AWS authentication successful"
```

AWS credentials must remain outside the repository.

### 14.4 Terraform Initialization

The S3 backend must exist before initializing the main
Terraform configuration.

The backend bucket name is supplied through a private
backend configuration file.

```bash
terraform -chdir=terraform init \
  -input=false \
  -backend-config="$HOME/.p7-private/backend.tfbackend"
```

Verify Terraform formatting and configuration.

```bash
terraform -chdir=terraform fmt -recursive -check -diff

terraform -chdir=terraform validate
```

### 14.5 Employee CSV Validation

Employee records are maintained in `data/users.csv`.

The required CSV structure is shown below.

```csv
username,owner,group,status
p7-admin01,platform-team,CloudAdmins,active
```

Validate employee records before generating an
infrastructure execution plan.

```bash
./scripts/validate-users.sh
```

Invalid employee records must be corrected before
continuing.

### 14.6 Terraform Execution Plan

Generate the execution plan using the validation wrapper.

```bash
./scripts/checked-terraform.sh plan
```

Review the saved execution plan.

```bash
terraform -chdir=terraform show -no-color \
  "$HOME/.p7-plans/p7-main.tfplan"
```

The execution plan and its integrity verification file
are stored outside the Git repository.

Review all proposed additions, modifications and
deletions before deployment.

A fresh plan must be generated and reviewed whenever
the relevant configuration changes.

### 14.7 Controlled Infrastructure Deployment

Infrastructure deployment is performed through the
Terraform execution wrapper after peer review and
approval of the current execution plan.

```bash
./scripts/checked-terraform.sh apply
```

The wrapper performs CSV validation, saved plan
verification and manual confirmation before execution.

### 14.8 Audit Report Generation

Following successful IAM deployment, generate the
sanitized audit report.

```bash
./scripts/export-audit.sh
```

The generated report is stored at `audit/users.csv`.

The export process verifies IAM group memberships
and managed policy assignments against Terraform
outputs before replacing the existing report.

### 14.9 Local Dashboard Preview

The dashboard can be previewed locally using sample
data without provisioning an EC2 instance.

```bash
ansible-playbook -i 'localhost,' \
  ansible/test-dashboard.yml
```

The generated HTML preview is available at
`audit/preview.html`.

The live dashboard requires an authorized EC2 instance,
a verified audit report and a private Ansible inventory.

## 15. Testing and Verification

### 15.1 Testing Strategy

The project uses automated validation, isolated Terraform
tests, mock AWS responses and local Ansible execution
to verify functionality before live deployment.

### 15.2 CSV Validation Tests

| Test Scenario | Expected Result | Observed Result |
|---|---|---|
| Valid employee CSV | Accept | Passed |
| Valid example CSV | Accept | Passed |
| Duplicate username | Reject | Passed |
| Unknown group | Reject | Passed |
| Missing owner | Reject | Passed |
| Invalid status | Reject | Passed |
| No active CloudAdmins member | Reject | Passed |

### 15.3 Terraform Execution Safety Tests

| Test Scenario | Observed Result |
|---|---|
| Valid CSV reaches mock plan | Passed |
| Invalid CSV blocks plan | Passed |
| Invalid CSV blocks apply | Passed |
| Modified CSV or saved plan blocks apply | Passed |

### 15.4 IAM Lifecycle Safety Tests

| Test Scenario | Expected Result | Observed Result |
|---|---|---|
| Active administrator exists | Allow | Passed |
| Final administrator moved | Block | Passed |
| Final administrator deactivated | Block | Passed |
| Final administrator removed | Block | Passed |
| Another active administrator remains | Allow | Passed |

These tests were performed using isolated employee
datasets and mocked Terraform execution.

The original employee CSV remained unchanged.

### 15.5 Terraform Module Tests

| Test Category | Passed | Failed |
|---|---|---|
| IAM user membership | 1 | 0 |
| VPC and subnet configuration | 2 | 0 |
| EC2 security configuration | 3 | 0 |
| Dashboard integration | 2 | 0 |
| Total | 8 | 0 |

The dashboard infrastructure tests verified:

- VPC configuration
- Subnet configuration
- Secure EC2 configuration
- Rejection of public SSH access
- Rejection of broad SSH ranges
- Dashboard infrastructure disabled by default
- Dashboard infrastructure enabled when configured

### 15.6 Audit Export Verification

The audit export automation was tested using mocked
AWS responses and Terraform outputs.

| Verification | Result |
|---|---|
| Active employee filtering | Passed |
| Permitted field restriction | Passed |
| Group membership comparison | Passed |
| Managed policy comparison | Passed |
| Group membership mismatch detection | Passed |
| Policy mismatch detection | Passed |
| Previous report preservation | Passed |

### 15.7 Ansible Verification

The dashboard preview was executed twice to verify
repeatable configuration.

| Execution | Successful Tasks | Changed | Failed |
|---|---|---|---|
| First execution | 1 | 1 | 0 |
| Second execution | 1 | 0 | 0 |

The second execution produced no changes, demonstrating
idempotency for the local preview task.

The deployment playbook also passed syntax validation
and task listing.

Live server configuration and idempotency verification
remain pending.

### 15.8 Remote State Verification

The Terraform bootstrap infrastructure was deployed
and its state was migrated to Amazon S3.

| Verification | Result |
|---|---|
| Bootstrap resources provisioned | 5 |
| Resources retained after migration | 5 |
| Remote state encryption | AES256 |
| Bucket versioning | Enabled |
| Native state locking | Configured |
| Terraform configuration validation | Passed |
| Post-migration infrastructure changes | 0 |

### 15.9 Automated Test Commands

The following scripts provide automated verification
of the implemented safety controls.

```bash
./scripts/validate-users.sh

./scripts/test-terraform-gate.sh

./scripts/test-iam-safety.sh

./scripts/test-audit.sh
```

## 16. Live Demonstration Guide

The project demonstration is designed to explain
the complete employee access management workflow.

### 16.1 Demonstration Sequence

| Step | Demonstration Activity |
|---|---|
| 1 | Present repository structure and GitHub collaboration |
| 2 | Explain Terraform modules and remote state |
| 3 | Demonstrate employee CSV validation |
| 4 | Demonstrate rejection of invalid employee records |
| 5 | Explain IAM group policy assignments |
| 6 | Demonstrate a reviewed Terraform execution plan |
| 7 | Verify provisioned IAM resources |
| 8 | Demonstrate Joiner, Mover and Leaver scenarios |
| 9 | Demonstrate final administrator protection |
| 10 | Generate and verify the sanitized audit report |
| 11 | Present the Ansible audit dashboard |
| 12 | Explain infrastructure security controls |

### 16.2 Demonstration Safety

- Use authorized demonstration resources.
- Use dedicated demonstration employee accounts.
- Review infrastructure changes before execution.
- Preserve at least one active CloudAdmins member.
- Avoid displaying credentials and private state contents.
- Verify audit information before dashboard publication.
- Retain required demonstration resources until the viva.

Live deployment activities must be completed and
verified before presenting them as successful
demonstration results.

## 17. Resource Cleanup and Maintenance

### 17.1 Resource Retention

Project resources are maintained during implementation,
verification and the scheduled academic demonstration.

All required evidence must be collected before cleanup.
Chargeable resources must be removed promptly after
verification in accordance with the course requirements.

AWS resource usage and associated costs must be monitored
throughout the demonstration period.

### 17.2 Planned Post-Assessment Cleanup

The following activities are planned after completion
of the academic assessment.

1. Obtain authorization for resource removal.
2. Preserve required assessment evidence.
3. Verify Terraform state and resource ownership.
4. Review the proposed resource removal plan.
5. Remove approved dashboard infrastructure.
6. Remove project-specific IAM resources when authorized.
7. Verify that unnecessary AWS resources have been removed.
8. Retain or securely retire the remote state backend
   after all dependent infrastructure is removed.

### 17.3 Future Improvements

- Continuous integration for automated validation
- Automated pull request testing
- Scheduled IAM audit generation
- Centralized monitoring and alerting
- Enhanced access review workflows
- Integration with enterprise identity management systems

## 18. Troubleshooting and Recovery

### 18.1 Common Issues

| Issue | Resolution |
|---|---|
| AWS authentication failure | Renew the authorized AWS session |
| Terraform backend initialization error | Verify the private backend configuration and reinitialize Terraform |
| Duplicate username | Correct duplicate employee records |
| Invalid IAM group | Select a supported group |
| Final administrator removal | Retain an active CloudAdmins member |
| Saved plan integrity failure | Generate and review a fresh execution plan |
| Audit report mismatch | Compare AWS IAM resources with Terraform outputs |
| SSH connection failure | Verify the authorized source IP, security group and SSH key |
| Dashboard unavailable | Verify Nginx configuration, service status and SSH tunnel |
| Unexpected infrastructure changes | Investigate the execution plan before applying |

### 18.2 Rollback and Recovery

1. Identify the affected configuration or employee record.
2. Review Git history to locate the last known working version.
3. Create a dedicated recovery branch.
4. Restore the required configuration through a reviewed change.
5. Run CSV validation and Terraform configuration checks.
6. Generate and review a new Terraform execution plan.
7. Apply approved recovery changes through the execution wrapper.
8. Verify the resulting AWS resources.
9. Regenerate the sanitized audit report.

S3 bucket versioning supports recovery from accidental
Terraform state changes. State restoration must be
performed only after investigating the incident and
preserving the current state.

### 18.3 Known Limitations

- Employee records require the documented CSV format.
- Each employee is assigned one managed IAM group.
- Demonstration policies provide read-only permissions.
- The dashboard requires regeneration after access changes.
- Live infrastructure requires an authorized AWS session.
- Mock tests do not guarantee successful live deployment.