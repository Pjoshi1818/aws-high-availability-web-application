# Step 4: NAT Gateway Configuration

## Objective

Provide secure outbound internet connectivity to EC2 instances deployed in private subnets without assigning public IPv4 addresses to the instances.

## Configuration

| Parameter | Value |
|---|---|
| NAT Gateway Name | ha-nat-gateway |
| VPC | ha-vpc |
| Availability Mode | Zonal |
| Subnet | ha-public-subnet-a |
| Connectivity Type | Public |
| Elastic IP | Newly allocated |
| Expected State | Available |

## Implementation

1. Navigate to the AWS VPC console.
2. Open the NAT Gateways section.
3. Create a NAT Gateway named ha-nat-gateway.
4. Select Zonal availability mode.
5. Select ha-public-subnet-a.
6. Select Public connectivity type.
7. Allocate and associate an Elastic IP address.
8. Create the NAT Gateway.
9. Verify that the gateway state becomes Available.

## Network Traffic Flow

Private EC2 → Private Route Table → NAT Gateway → Public Subnet Routing → Internet Gateway → Internet

Response traffic follows the reverse path.

## Benefits

- Outbound internet access for private EC2 instances.
- No public IP addresses required on application servers.
- Supports software installation and application updates.
- AWS-managed NAT infrastructure.

## Architectural Trade-offs

A single zonal NAT Gateway is used to reduce learning project costs. This introduces a single-AZ dependency for outbound internet connectivity.

For production deployments, consider a Regional NAT Gateway or separate NAT Gateways for each Availability Zone.

## Cost Considerations

NAT Gateway usage, data processing, public IPv4 addresses and applicable data transfer charges must be considered.

## Implementation Screenshot

![NAT Gateway Configuration](../screenshots/04-nat-gateway.png)

## Next Step

Configure public and private route tables to establish the required network connectivity.