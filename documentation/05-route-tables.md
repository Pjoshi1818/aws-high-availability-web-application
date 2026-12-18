# Step 5: Public and Private Route Table Configuration

## Objective

Configure routing for public and private subnets to enable controlled internet connectivity and internal VPC communication.

## Public Route Table

**Name:** ha-public-rt

| Destination | Target |
|---|---|
| 10.0.0.0/16 | local |
| 0.0.0.0/0 | ha-igw |

### Associated Subnets

- ha-public-subnet-a
- ha-public-subnet-b

## Private Route Table

**Name:** ha-private-rt

| Destination | Target |
|---|---|
| 10.0.0.0/16 | local |
| 0.0.0.0/0 | ha-nat-gateway |

### Associated Subnets

- ha-private-subnet-a
- ha-private-subnet-b

## Implementation

1. Create a custom public route table in ha-vpc.
2. Add a default IPv4 route targeting the Internet Gateway.
3. Associate both public subnets.
4. Create a custom private route table in ha-vpc.
5. Add a default IPv4 route targeting the NAT Gateway.
6. Associate both private subnets.
7. Verify route status and subnet associations.
8. Preserve the main route table with local routing.

## Architecture Benefits

- Separation of public and private network traffic.
- Outbound internet connectivity for private application servers.
- Support for internal communication across Availability Zones.
- Controlled network routing.
- Reduced direct exposure of backend infrastructure.

## Implementation Screenshots

### Public Route Table

![Public Route Table](../screenshots/05-public-route-table.png)

### Private Route Table

![Private Route Table](../screenshots/05-private-route-table.png)

## Validation

Verify that both route tables contain active local and default routes and that the correct subnets are explicitly associated.

End-to-end connectivity will be tested after deploying EC2 instances.

## Next Step

Configure Security Groups for the Application Load Balancer and private EC2 instances.