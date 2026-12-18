# Step 8: Target Group Configuration

## Objective

Create a Target Group for distributing application traffic to healthy EC2 instances and monitoring their application availability.

## Configuration

| Parameter | Value |
|---|---|
| Target Group Name | ha-target-group |
| Target Type | Instances |
| Protocol | HTTP |
| Port | 80 |
| IP Address Type | IPv4 |
| VPC | ha-vpc |
| Protocol Version | HTTP1 |

## Health Check Configuration

| Parameter | Value |
|---|---|
| Protocol | HTTP |
| Path | / |
| Port | Traffic Port |
| Healthy Threshold | 2 |
| Unhealthy Threshold | 2 |
| Timeout | 5 seconds |
| Interval | 30 seconds |
| Success Codes | 200 |

## Implementation

1. Navigate to the EC2 console.
2. Open Target Groups under Load Balancing.
3. Create an instance-type Target Group.
4. Configure HTTP protocol and port 80.
5. Select the custom ha-vpc.
6. Configure application health checks.
7. Create the Target Group without manually registering instances.

## Design Decision

EC2 instances will be automatically registered and deregistered through the Auto Scaling Group. Manual instance registration is not required.

## Benefits

- Application-level health monitoring.
- Traffic distribution among healthy targets.
- Integration with Application Load Balancer.
- Automatic target registration through Auto Scaling.
- Improved application availability.

## Implementation Screenshot

![Target Group Configuration](../screenshots/08-target-group.png)

## Validation

Verify the Target Group configuration and health check settings. Target health will be validated after deploying EC2 instances and associating the Application Load Balancer.

## Next Step

Create an internet-facing Application Load Balancer across two public subnets.