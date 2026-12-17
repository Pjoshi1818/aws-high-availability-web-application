# Step 1: Custom VPC Configuration

## Objective

Create a logically isolated virtual network for deploying a highly available web application across multiple Availability Zones.

## Configuration

| Parameter | Value |
|---|---|
| VPC Name | ha-vpc |
| IPv4 CIDR | 10.0.0.0/16 |
| Region | ap-south-1 |
| DNS Resolution | Enabled |
| DNS Hostnames | Enabled |
| Tenancy | Default |

## Implementation

1. Navigate to the AWS VPC Console.
2. Select Create VPC and choose VPC only.
3. Configure the VPC name and IPv4 CIDR block.
4. Create the VPC.
5. Enable DNS resolution and DNS hostnames.
6. Verify that the VPC state is Available.

## Purpose

The custom VPC provides network isolation, controlled IP address allocation, flexible routing, and a foundation for secure multi-AZ application deployment.

## Validation

Verify the VPC state, CIDR block, and DNS settings before creating subnets.