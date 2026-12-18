# Step 10: EC2 Launch Template Configuration

## Objective

Create a reusable EC2 Launch Template to automate the provisioning of consistently configured Apache web servers through an Auto Scaling Group.

## Configuration

| Parameter | Value |
|---|---|
| Launch Template Name | ha-launch-template |
| Version | 1 |
| Operating System | Amazon Linux 2023 |
| Architecture | x86_64 |
| Instance Type | t3.micro |
| Security Group | ha-ec2-sg |
| IAM Instance Profile | ha-ec2-role |
| Storage | 8 GiB gp3 |
| Public IP | Disabled |
| Key Pair | Not Required |
| Metadata Version | IMDSv2 |

## Network Configuration

Subnet selection is delegated to the Auto Scaling Group to support instance deployment across two private subnets in different Availability Zones.

## Automated Server Provisioning

The User Data script automatically performs the following tasks:

- Installs the Apache HTTP server.
- Generates an instance-specific application page.
- Enables Apache to start automatically after reboot.
- Starts the Apache service.

Bootstrap script: [user-data.sh](../scripts/user-data.sh)

## Security Configuration

- No public IPv4 address.
- No inbound SSH access.
- HTTP traffic allowed only from the ALB Security Group.
- Administrative access through AWS Systems Manager.
- IAM-based temporary credentials.
- IMDSv2 enabled.

## Benefits

- Automated infrastructure provisioning.
- Consistent instance configuration.
- Support for horizontal scaling.
- Reusable and version-controlled configurations.
- Reduced manual administration.

## Implementation Screenshot

![Launch Template Configuration](../screenshots/10-launch-template.png)

## Validation

Verify the Launch Template configuration and version. Application installation and instance connectivity will be tested after creating the Auto Scaling Group.

## Next Step

Create an Auto Scaling Group across two private subnets with a minimum capacity of two instances, desired capacity of two instances, and maximum capacity of four instances.