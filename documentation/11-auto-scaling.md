# Step 11: Auto Scaling Group Configuration

## Objective

Deploy and automatically manage multiple EC2 web servers across two Availability Zones to achieve application availability and scalability.

## Configuration

| Parameter | Value |
|---|---|
| Auto Scaling Group | ha-asg |
| Launch Template | ha-launch-template |
| VPC | ha-vpc |
| Minimum Capacity | 2 |
| Desired Capacity | 2 |
| Maximum Capacity | 4 |
| Subnets | ha-private-subnet-a, ha-private-subnet-b |
| Target Group | ha-target-group |
| ELB Health Checks | Enabled |
| Health Check Grace Period | 300 seconds |

## Implementation

1. Create an Auto Scaling Group using the existing EC2 Launch Template.
2. Select both private subnets across different Availability Zones.
3. Attach the existing Application Load Balancer Target Group.
4. Enable Elastic Load Balancing health checks.
5. Configure minimum, desired and maximum capacity.
6. Create the Auto Scaling Group.
7. Verify EC2 provisioning and target registration.
8. Test application availability using the ALB DNS endpoint.

## Architecture Benefits

- Automated server provisioning.
- Multi-AZ application deployment.
- Automatic unhealthy instance replacement.
- Dynamic Target Group registration.
- Foundation for horizontal scaling.

## Implementation Screenshots

![Auto Scaling Group](../screenshots/11-auto-scaling-group.png)

![EC2 Instances](../screenshots/11-ec2-instances.png)

![Healthy Targets](../screenshots/11-healthy-targets.png)

![Application Dashboard](../screenshots/11-live-websiteb.png)

## Next Step

Configure a CloudWatch-based target tracking scaling policy and test automatic horizontal scaling.