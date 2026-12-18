# Step 6: Security Group Configuration

## Objective

Implement network-level security by allowing public HTTP access to the Application Load Balancer while restricting private EC2 instances to traffic from the load balancer.

## ALB Security Group

**Name:** ha-alb-sg

**VPC:** ha-vpc

### Inbound Rules

| Type | Protocol | Port | Source |
|---|---|---|---|
| HTTP | TCP | 80 | 0.0.0.0/0 |

### Outbound Rules

| Type | Destination |
|---|---|
| All Traffic | 0.0.0.0/0 |

## EC2 Security Group

**Name:** ha-ec2-sg

**VPC:** ha-vpc

### Inbound Rules

| Type | Protocol | Port | Source |
|---|---|---|---|
| HTTP | TCP | 80 | ha-alb-sg |

### Outbound Rules

| Type | Destination |
|---|---|
| All Traffic | 0.0.0.0/0 |

## Security Architecture

Internet Users → Application Load Balancer → Private EC2 Instances

Security Group referencing ensures that backend instances accept HTTP traffic only from resources associated with the ALB Security Group.

## Security Benefits

- Separation of public-facing and backend infrastructure.
- No direct public access to application servers.
- No inbound SSH port required for planned SSM access.
- Stateful traffic filtering.
- Dynamic Security Group referencing.

## Design Considerations

HTTP is used for demonstration purposes. Production deployments should implement HTTPS with TLS certificates and more restrictive outbound rules where appropriate.

## Implementation Screenshots

###  Security Group

![Security Group](../screenshots/06-security.png)

## Next Step

Configure an IAM role for EC2 instances to enable secure access using AWS Systems Manager Session Manager.