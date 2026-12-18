## Automatic Scaling Test Results

**Test Date:** 18 December 2026

**Scaling Policy:** Target Tracking — Average CPU Utilization (50%)

### Observed Results

| Test | Initial Capacity | Final Desired Capacity | Result |
|---|---:|---:|---|
| Scale Out | 2 | 4 | Successful |
| Scale In | 4 | 3 | Triggered successfully |
| Further Scale In | 3 | 2 | Triggered successfully |

During controlled CPU load testing, the CloudWatch high-utilization alarm triggered the Auto Scaling policy, increasing the desired capacity from two to four EC2 instances.

After the CPU load decreased, the low-utilization alarm triggered automatic scale-in operations, reducing the desired capacity from four to three and subsequently to two instances.

The Auto Scaling Group initiated graceful instance termination through ELB connection draining.

The test demonstrated dynamic horizontal scaling, automated capacity management, and load-based resource optimization.