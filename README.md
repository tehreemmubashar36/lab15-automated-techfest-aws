# Lab 15 – Automated Tech Fest Website Deployment on AWS

## Project Overview

In this lab, we deployed a Tech Fest website on AWS using Terraform, Ansible and Nginx. Terraform created the infrastructure, while Ansible configured the servers and deployed the website.

## Architecture

- One VPC with two public subnets in different Availability Zones.
- Two EC2 web servers hosting the website.
- One EC2 instance acting as an Nginx load balancer.
- An S3 bucket for remote Terraform state storage.

## Project Files

- `terraform/` – Creates the AWS infrastructure.
- `techfest.yml` – Configures the web servers.
- `loadbalancer.yml` – Configures the load balancer.
- `inventory.ini` – Stores server connection details.
- `index.html` – Contains the website.
- `nginx-lb.conf.j2` – Contains the load balancer template.

## Design Decisions

We used separate Availability Zones to distribute the web servers. Nginx was chosen because it supports both web hosting and load balancing. Small EC2 instances were used to keep costs low.

## Deployment Steps

1. Configure AWS credentials, SSH keys and the S3 backend.
2. Run Terraform init, plan and apply.
3. Update the Ansible inventory with the new server IPs.
4. Run both Ansible playbooks.
5. Open the load balancer's public IP in the browser.

## Testing and Cleanup

We tested the website through the load balancer and verified that requests reached both web servers. We also checked Ansible idempotency and confirmed that Terraform showed no further changes.

SSH access was restricted to the deployment IP, and private keys and state files were excluded from GitHub.

After testing, we destroyed the infrastructure using Terraform and verified that the EC2 instances were terminated.
