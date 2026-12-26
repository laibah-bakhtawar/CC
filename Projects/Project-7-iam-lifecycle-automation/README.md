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

### Planned Workflow

1. Update the employee CSV file on a feature branch.
2. Validate the request using a Bash script.
3. Generate and review the Terraform execution plan.
4. Create a pull request for independent review.
5. Obtain approval and merge the reviewed changes.
6. Apply the approved Terraform configuration.
7. Verify the resulting IAM resources using AWS CLI.
8. Generate and publish a sanitized audit report.

## 8. IAM Group Structure

| Group | Intended Purpose |
|---|---|
| CloudAdmins | Authorized cloud administration activities |
| Developers | Approved development-related activities |
| Auditors | Restricted auditing and inspection activities |

The approved AWS-managed policies will be documented
before policy attachment and deployment.

## 9. Infrastructure Design

The planned AWS infrastructure includes:

- Custom Virtual Private Cloud (VPC)
- Public subnet
- Internet Gateway
- Route table and route table association
- Restricted security group
- EC2 instance
- IAM users and groups
- IAM policy attachments
- Private Amazon S3 backend
- Nginx audit dashboard

Infrastructure resources will be provisioned using
Terraform and organized into reusable modules.

## 10. Security Considerations

The project is designed to implement the following
security controls:

- Private and encrypted Terraform remote state storage
- S3 Block Public Access
- Restricted EC2 security group rules
- Review and approval before infrastructure changes
- Validation of employee access requests
- Protection of the final CloudAdmins member
- Exclusion of credentials and state files from Git
- Sanitized audit reporting without sensitive information

## 11. Audit Dashboard

The audit dashboard will display only the following
information:

- IAM username
- Group membership
- User creation date

Passwords, access keys, authentication tokens and
Terraform state information will be excluded from
the published dashboard.

## 12. Project Status

| Phase | Status |
|---|---|
| Environment Setup | Completed |
| Repository Structure | Completed |
| Git Workflow | In Progress |
| Terraform Infrastructure | Pending |
| Bash Automation | Pending |
| Ansible Configuration | Pending |
| Lifecycle Testing | Pending |
| Security Verification | Pending |
| Resource Cleanup | Pending |
| Final Documentation | Pending |