# Step 3: Internet Gateway Configuration

## Objective

Create and attach an Internet Gateway to enable internet connectivity for the public-facing components of the high availability architecture.

## Configuration

| Parameter | Value |
|---|---|
| Internet Gateway Name | ha-igw |
| VPC Name | ha-vpc |
| VPC CIDR | 10.0.0.0/16 |
| Expected State | Attached |

## Implementation

1. Navigate to the AWS VPC console.
2. Open the Internet Gateways section.
3. Create an Internet Gateway named ha-igw.
4. Select the newly created Internet Gateway.
5. Attach it to the ha-vpc VPC.
6. Verify the attachment status.

## Purpose

The Internet Gateway provides internet connectivity for the public-facing infrastructure, including the Application Load Balancer and public NAT Gateway.

## Architecture Benefits

- AWS-managed high availability.
- Supports multiple Availability Zones.
- Provides a route target for internet traffic.
- No additional Internet Gateway hourly charges.

## Implementation Screenshot

![Internet Gateway Configuration](../screenshots/03-internet-gateway.png)

## Important Note

Attaching an Internet Gateway alone does not provide internet access. Appropriate route table entries and network security configurations are also required.

## Next Step

Create a public NAT Gateway to enable outbound internet connectivity for EC2 instances deployed in private subnets.