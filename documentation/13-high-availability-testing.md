# Step 13: High Availability and Self-Healing Testing

## Objective

Validate application failure detection, traffic recovery,
and automatic replacement of unhealthy EC2 instances.

## Failure Simulation

Apache was intentionally stopped on one EC2 instance:

    sudo systemctl stop httpd

Continuous HTTP requests were sent to the ALB endpoint
using a PowerShell monitoring script.

## Actual HTTP Test Results

| Metric | Observed Result |
|---|---|
| Recorded Requests | 97 |
| Successful HTTP 200 Responses | 89 |
| HTTP 502 Responses | 8 |
| Request Success Rate | 91.75% |
| Observed Traffic Recovery Window | 47 seconds |

## Recovery Timeline

| Time (IST) | Event |
|---|---|
| 14:57:23 | HTTP monitoring started |
| 14:59:18 | First HTTP 502 response |
| 15:00:05 | Stable HTTP 200 responses resumed |
| 15:02:08 | Unhealthy EC2 selected for termination |
| 15:02:09 | Replacement EC2 launch initiated |
| 15:07:14 | Replacement launch completed successfully |
| 15:07:50 | Unhealthy instance termination completed |

## Observations

- ALB detected the application-level failure.
- Some requests failed during the health check detection window.
- Traffic recovered through the remaining healthy backend.
- ELB health check failure triggered automatic instance replacement.
- The ASG successfully launched a replacement EC2 instance.
- No manual replacement server was required.

## Screenshot

![Self-Healing Activity](../screenshots/13-self-healing-activity.png)

## Lessons Learned

High availability reduces the impact of infrastructure failures
but does not necessarily guarantee zero downtime.

Health check intervals and thresholds influence failure
detection and recovery speed.

## Conclusion

The deployment successfully demonstrated application failure
detection, traffic recovery, and automatic instance replacement.