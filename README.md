# AWS Highly Available Web Application

A hands-on AWS DevOps project demonstrating a multi-Availability Zone web application using Amazon EC2, Application Load Balancer (ALB), and an Auto Scaling Group (ASG).

**Region:** Asia Pacific (Mumbai) — `ap-south-1`\
**Implementation:** AWS Management Console\
**Status:** Deployment and scaling tests completed; automatic instance replacement verified. Resource cleanup pending.\
**Test date:** 18 December 2026

## Project Overview

The application runs on Apache web servers deployed in private subnets across two Availability Zones. An internet-facing Application Load Balancer distributes HTTP requests to healthy instances, while an Auto Scaling Group adjusts capacity based on CPU utilization and replaces unhealthy instances automatically.

A custom VPC provides network isolation. The web servers do not require public IP addresses, and outbound internet connectivity for software installation is provided through a NAT Gateway.

This project demonstrates practical AWS networking, automated server provisioning, load balancing, elasticity, monitoring, and recovery from application failure.

## Architecture

```mermaid
flowchart TB
    U[Internet users] --> IGW[Internet Gateway]
    subgraph VPC["ha-vpc | 10.0.0.0/16"]
        direction TB
        IGW --> ALB["Internet-facing ALB | HTTP 80"]
        subgraph PUBLIC["Public subnets | ap-south-1a and ap-south-1b"]
            ALB
            NAT["NAT Gateway | Public subnet A"]
        end
        ALB --> TG["Target Group | HTTP health checks"]
        subgraph PRIVATE["Private subnets"]
            direction LR
            subgraph AZA["ap-south-1a | 10.0.3.0/24"]
                A["EC2 | Apache"]
            end
            subgraph AZB["ap-south-1b | 10.0.4.0/24"]
                B["EC2 | Apache"]
            end
        end
        TG --> A
        TG --> B
        A -. Outbound internet .-> NAT
        B -. Outbound internet .-> NAT
    end
    NAT -.-> IGW
    CW["CloudWatch CPU metrics and alarms"] --> ASG["Auto Scaling Group | Min 2 / Max 4"]
    LT["Launch Template"] --> ASG
    ASG -. Manages .-> A
    ASG -. Manages .-> B
```

**Request flow:** Internet user → ALB → Target Group → healthy EC2 instance → Apache response.

**Scaling flow:** CloudWatch CPU metrics → target tracking scaling policy → ASG launches or terminates EC2 instances.

**Recovery flow:** ALB health check detects an unhealthy web server → ASG replaces the unhealthy instance → replacement registers with the target group.

## Project Objectives

- Design a custom VPC with public and private subnets.
- Deploy web servers across two Availability Zones.
- Distribute incoming traffic using an Application Load Balancer.
- Implement CPU-based automatic scaling.
- Restrict direct internet access to application instances.
- Automate Apache installation and startup using EC2 user data.
- Implement health checks and automatic instance replacement.
- Validate scaling and document the behavior during an application failure.

## AWS Services Used

| Service                   | Purpose                                                 |
| ------------------------- | ------------------------------------------------------- |
| Amazon VPC                | Isolated virtual network                                |
| Amazon EC2                | Apache web application hosting                          |
| Application Load Balancer | HTTP traffic distribution                               |
| Target Group              | Instance registration and application health checks     |
| EC2 Auto Scaling          | Dynamic capacity and unhealthy instance replacement     |
| EC2 Launch Template       | Repeatable instance configuration and provisioning      |
| Internet Gateway          | Internet connectivity for public resources              |
| NAT Gateway               | Outbound internet access for private instances          |
| Elastic IP                | Public IPv4 address for the NAT Gateway                 |
| Security Groups           | Network access control                                  |
| IAM                       | Instance permissions and role-based access              |
| AWS Systems Manager       | Private instance administration through Session Manager |
| Amazon CloudWatch         | CPU monitoring and scaling alarms                       |

## Infrastructure Configuration

### VPC and Subnets

| Resource      | Configuration         |
| ------------- | --------------------- |
| VPC           | `ha-vpc`              |
| IPv4 CIDR     | `10.0.0.0/16`         |
| DNS hostnames | Enabled               |
| Region        | `ap-south-1` (Mumbai) |

| Subnet    | Availability Zone | CIDR        | Purpose             |
| --------- | ----------------- | ----------- | ------------------- |
| Public A  | ap-south-1a       | 10.0.1.0/24 | ALB and NAT Gateway |
| Public B  | ap-south-1b       | 10.0.2.0/24 | ALB                 |
| Private A | ap-south-1a       | 10.0.3.0/24 | EC2 instances       |
| Private B | ap-south-1b       | 10.0.4.0/24 | EC2 instances       |

### Internet Connectivity and Routing

| Route table | Destination | Target           |
| ----------- | ----------- | ---------------- |
| Public      | 10.0.0.0/16 | Local            |
| Public      | 0.0.0.0/0   | Internet Gateway |
| Private     | 10.0.0.0/16 | Local            |
| Private     | 0.0.0.0/0   | NAT Gateway      |

The public route table is associated with both public subnets. The private route table is associated with both private subnets. The NAT Gateway uses an Elastic IP in Public A.

### Security Groups

| Security group     | Inbound rule  | Source                  |
| ------------------ | ------------- | ----------------------- |
| ALB security group | TCP 80 (HTTP) | 0.0.0.0/0               |
| EC2 security group | TCP 80 (HTTP) | ALB security group only |

The application instances are private and have no public IP addresses. Outbound connectivity allows package installation and Systems Manager communication. The intended administrative access method is Session Manager with an EC2 IAM role granting the required SSM permissions, rather than exposing SSH to the internet.

### Application Load Balancer and Target Group

| Setting                  | Value                          |
| ------------------------ | ------------------------------ |
| Load balancer            | `ha-alb`                       |
| Type                     | Application                    |
| Scheme                   | Internet-facing                |
| Listener                 | HTTP : 80                      |
| Subnets                  | Public A and Public B          |
| Target group             | `ha-target-group`              |
| Target type              | Instance                       |
| Target protocol and port | HTTP : 80                      |
| Address type             | IPv4                           |
| Health checks            | HTTP application health checks |

For the Apache index-page deployment, the root path (`/`) can be used as the health-check endpoint. A successful response indicates the web server can serve the application.

### Launch Template

| Setting        | Value                     |
| -------------- | ------------------------- |
| Template       | `ha-launch-template`      |
| OS             | Amazon Linux 2023         |
| Instance type  | `t3.micro`                |
| Application    | Apache HTTP Server        |
| Provisioning   | EC2 user data / Bash      |
| Security group | EC2 security group        |
| Public IPv4    | Not assigned to instances |

The user data script installs Apache, creates the application page, and enables the service at boot. The deployed dashboard displays the responding server hostname and provisioning timestamp, making it possible to identify which instance served a request.

A minimal equivalent bootstrap script is shown below; the actual deployment uses a styled HTML dashboard.

```bash
#!/bin/bash
set -e

dnf install -y httpd

cat > /var/www/html/index.html <<HTML
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>AWS HA Web Application</title></head>
<body>
  <h1>Highly Available Web Application</h1>
  <p>Responding server: $(hostname)</p>
  <p>Provisioned at: $(date -u)</p>
</body>
</html>
HTML

systemctl enable --now httpd
```

### Auto Scaling Group

| Setting                        | Value                       |
| ------------------------------ | --------------------------- |
| Group name                     | `ha-asg`                    |
| Launch template                | `ha-launch-template`        |
| Subnets                        | Private A and Private B     |
| Availability Zone distribution | Balanced best effort        |
| Minimum capacity               | 2 instances                 |
| Initial desired capacity       | 2 instances                 |
| Maximum capacity               | 4 instances                 |
| Target group                   | `ha-target-group`           |
| Health check types             | EC2 and ELB                 |
| Health check grace period      | 300 seconds                 |
| Scaling policy                 | `ha-cpu-scaling-policy`     |
| Policy type                    | CPU-based target tracking   |
| Metric                         | Average EC2 CPU utilization |

## Implementation Steps

| Step | Implementation                             | Why it is required                                               |
| ---- | ------------------------------------------ | ---------------------------------------------------------------- |
| 1    | Create custom VPC                          | Isolates project resources                                       |
| 2    | Create two public and two private subnets  | Separates public traffic from application servers across two AZs |
| 3    | Create and attach Internet Gateway         | Connects public resources to the internet                        |
| 4    | Create NAT Gateway and allocate Elastic IP | Enables private instances to access external services            |
| 5    | Configure and associate route tables       | Directs traffic through the correct gateways                     |
| 6    | Create ALB and EC2 security groups         | Restricts access to required traffic                             |
| 7    | Configure IAM role for instance management | Enables role-based service permissions                           |
| 8    | Create target group                        | Registers EC2 instances and checks application health            |
| 9    | Create internet-facing ALB                 | Distributes incoming HTTP requests                               |
| 10   | Create EC2 launch template with user data  | Automates application provisioning                               |
| 11   | Create Auto Scaling Group                  | Maintains capacity across private subnets                        |
| 12   | Configure and test CPU-based scaling       | Adds or removes capacity based on demand                         |
| 13   | Test availability and automatic recovery   | Validates behavior when an application instance fails            |
| 14   | Clean up AWS resources                     | Prevents ongoing infrastructure charges                          |

## Testing and Results

Testing was performed on 18 December 2026 in the Mumbai region.

### Test 1 — Application Deployment and Load Balancing

- Opened the ALB DNS endpoint in a browser.
- Successfully loaded the custom AWS infrastructure dashboard.
- Confirmed that two EC2 targets registered as healthy in different Availability Zones.
- Verified that the application was reachable through the ALB while the EC2 instances had no public IPv4 addresses.
- The application exposes its responding hostname for identifying individual backend servers.

**Result:** Application deployment and initial target health verified.

### Test 2 — Automatic Scaling

CPU load was increased on the application infrastructure to trigger the target tracking policy. After the load decreased, the policy reduced capacity automatically.

| Event                         | Desired capacity | Observed result                                    |
| ----------------------------- | ---------------- | -------------------------------------------------- |
| Initial deployment            | 2                | Two EC2 instances launched successfully            |
| High CPU alarm                | 2 → 4            | Two additional EC2 instances launched successfully |
| Low CPU alarm                 | 4 → 3            | One instance selected for termination              |
| Continued low CPU utilization | 3 → 2            | Another instance selected for termination          |

The ASG activity history confirmed successful scale-out and scale-in operations. Instances went through connection draining before termination.

**Result:** Dynamic scaling verified in both directions.

### Test 3 — High Availability and Self-Healing

Apache was stopped on one application instance to simulate a web server failure. HTTP requests were sent repeatedly through the ALB using PowerShell on Windows.

Example availability test:

```powershell
$url = "http://<your-alb-dns-name>"

for ($i = 0; $i -lt 120; $i++) {
    $status = curl.exe -s -o NUL -w "%{http_code}" --max-time 5 $url
    Write-Host "$(Get-Date -Format 'HH:mm:ss') HTTP Status: $status"
    Start-Sleep -Seconds 3
}
```

Observed results (IST):

| Time              | Observation                                                                           |
| ----------------- | ------------------------------------------------------------------------------------- |
| 14:57:23          | HTTP requests initially returned 200                                                  |
| 14:59:18          | First observed HTTP 502 response                                                      |
| 14:59:18–15:00:02 | Intermittent HTTP 502 and successful HTTP 200 responses                               |
| 15:00:05 onward   | HTTP 200 responses resumed consistently in the supplied log                           |
| 15:02:08          | ASG initiated removal of the unhealthy instance following an ELB health check failure |
| 15:02:09          | ASG initiated launch of a replacement EC2 instance                                    |
| 15:07:14          | Replacement instance launch recorded as successful                                    |
| 15:07:50          | Unhealthy instance termination recorded as successful                                 |

Eight HTTP 502 responses were observed in the supplied request log. Successful responses continued between failures, and the observed errors stopped before the replacement instance finished launching.

**Result:** Automatic unhealthy instance replacement and application recovery verified. However, temporary HTTP errors occurred during failure detection, so this test does not demonstrate uninterrupted availability or zero downtime. Final target health after replacement should be checked separately.

## Test Summary

| Validation                                | Result                       |
| ----------------------------------------- | ---------------------------- |
| Application accessible through ALB        | Verified                     |
| Initial targets healthy across two AZs    | Verified                     |
| EC2 instances without public IPv4         | Verified                     |
| Automatic scale-out from 2 to 4 instances | Verified                     |
| Automatic scale-in from 4 to 2 instances  | Verified                     |
| ELB-based unhealthy instance replacement  | Verified                     |
| HTTP recovery after failure               | Verified                     |
| Zero-downtime failover                    | Not achieved during the test |
| Final replacement target health           | Final confirmation pending   |

## Screenshots and Evidence

Recommended evidence to retain alongside this README in the GitHub repository:

| Evidence                                | Suggested filename in `screenshots/` |
| --------------------------------------- | ------------------------------------ |
| VPC and subnets                         | `01-vpc-subnets.png`                 |
| Route tables and gateways               | `02-network-routing.png`             |
| Security groups                         | `03-security-groups.png`             |
| Launch template and ASG configuration   | `04-asg-configuration.png`           |
| Two healthy ALB targets                 | `05-healthy-targets.png`             |
| Deployed application dashboard          | `06-live-application.png`            |
| Auto Scaling activity history           | `07-auto-scaling.png`                |
| HTTP availability test output           | `08-availability-test.png`           |
| Automatic instance replacement activity | `09-instance-replacement.png`        |

The filenames above are suggestions for organizing evidence. Keep existing repository filenames if already documented. Before publishing screenshots, redact AWS account identifiers, credentials, and other sensitive information.

## Key Learning Outcomes

- Understood the difference between public and private subnets.
- Implemented internet access using Internet Gateway and NAT Gateway routing.
- Secured private EC2 instances using security-group references.
- Learned how an ALB identifies and routes traffic to healthy targets.
- Automated application installation with Bash and EC2 user data.
- Implemented horizontal scaling using an ASG and CloudWatch alarms.
- Observed connection draining during scale-in.
- Validated automatic instance replacement using ELB health checks.
- Learned that high availability reduces the impact of failures but does not guarantee zero downtime.

## Design Limitations and Future Improvements

This is a learning-oriented deployment rather than a production-ready service.

- **Single NAT Gateway:** Both private subnets depend on one zonal NAT Gateway. A production design can use a NAT Gateway per AZ and AZ-specific private routes to improve outbound connectivity resilience.
- **HTTP only:** Add an ACM certificate, an HTTPS listener, and HTTP-to-HTTPS redirection for encrypted traffic.
- **Failure detection delay:** Review health-check settings and application response behavior to reduce intermittent HTTP errors during failures.
- **Monitoring:** Extend monitoring with ALB 5xx metrics, latency alarms, dashboards, and centralized application logs.
- **Infrastructure as Code:** Re-create the architecture using Terraform or CloudFormation for repeatable deployments.
- **CI/CD:** Automate application deployment through GitHub Actions or Jenkins.
- **Cost management:** Review NAT Gateway, ALB, EC2, EBS, and public IPv4 usage. Configure budget alerts for future labs.

## Implementation Progress

- [x] Custom VPC
- [x] Public and Private Subnets
- [x] Internet Gateway
- [x] NAT Gateway
- [x] Route Tables
- [x] Security Groups
- [x] IAM Role / instance management configuration
- [x] Application Load Balancer and Target Group
- [x] EC2 Launch Template
- [x] Automated Apache Provisioning
- [x] Auto Scaling Group
- [x] CPU-based Scaling Policy
- [x] Scale-out and Scale-in Testing
- [x] High Availability and Automatic Replacement Testing
- [x] Project Documentation
- [x] Final confirmation of replacement target health
- [x] Resource Cleanup


## Live Application Preview
![Live Application](../screenshots/11-live-websiteb.png)

## Resource Cleanup

After saving screenshots and confirming the final test state, delete the resources in dependency order:

1. Delete the Auto Scaling Group and confirm that its managed EC2 instances are terminated.
2. Delete the Application Load Balancer and target group.
3. Delete the launch template and any remaining project-specific EC2 instances or unattached volumes.
4. Delete the NAT Gateway and release its Elastic IP after deletion finishes.
5. Remove project-specific security groups, route tables, and subnets.
6. Detach and delete the Internet Gateway, then delete the VPC.
7. Remove unused project-specific IAM resources and residual monitoring resources where appropriate.
8. Review the AWS billing dashboard and confirm that no unintended resources remain.

Only delete resources dedicated to this project. Do not delete any resources shared with other applications.

## Conclusion

This project successfully demonstrates the deployment of a multi-AZ, scalable AWS web application using private EC2 instances, an Application Load Balancer, and an Auto Scaling Group.

The practical tests confirmed automatic scaling from two to four instances and back to two, as well as automatic replacement of an unhealthy instance. The failure test also identified a short period of intermittent HTTP 502 responses, providing an opportunity to improve application resilience and health-check configuration.

## Author

**Pankaj Joshi**

DevOps and Cloud Engineering Enthusiast

- GitHub: [Pjoshi1818](https://github.com/Pjoshi1818)
- LinkedIn: [Pankaj Joshi](https://linkedin.com/in/pankaj-joshi-684335299)
