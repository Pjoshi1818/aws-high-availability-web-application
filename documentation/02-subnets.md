# Step 2: Multi-AZ Subnet Configuration

## Objective

Create public and private subnets across two Availability Zones to support high availability, network isolation, and secure application deployment.

## Subnet Configuration

| Subnet Name | Availability Zone | CIDR Block | Purpose |
|---|---|---|---|
| ha-public-subnet-a | ap-south-1a | 10.0.1.0/24 | ALB and NAT Gateway |
| ha-public-subnet-b | ap-south-1b | 10.0.2.0/24 | ALB |
| ha-private-subnet-a | ap-south-1a | 10.0.3.0/24 | EC2 Web Server |
| ha-private-subnet-b | ap-south-1b | 10.0.4.0/24 | EC2 Web Server |

## IP Address Allocation

Each subnet uses a /24 CIDR block, providing 256 IPv4 addresses. AWS reserves five addresses in each subnet, leaving 251 usable addresses.

## Implementation

1. Navigate to the AWS VPC console.
2. Select the custom VPC named ha-vpc.
3. Create two public-designated subnets across different Availability Zones.
4. Create two private-designated subnets across the same Availability Zones.
5. Disable automatic public IPv4 assignment for private subnets.
6. Verify subnet availability and CIDR allocations.

## Architecture Benefits

- Multi-AZ infrastructure deployment.
- Separation of public-facing and backend resources.
- Reduced exposure of application servers.
- Support for load balancing and automatic scaling.
- Improved application availability.

## Implementation Screenshot

![Multi-AZ Subnet Configuration](../screenshots/02-subnets-created.png)

## Next Step

Create and attach an Internet Gateway to the custom VPC, followed by NAT Gateway and route table configuration.