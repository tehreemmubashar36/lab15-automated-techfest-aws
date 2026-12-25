# Lab 15 – Automated Tech Fest Website Deployment on AWS

## Project Overview

In this lab, we deployed a Tech Fest website on AWS using Terraform, Ansible and Nginx. Terraform was used to create the AWS resources, while Ansible handled server configuration and website deployment.

The website runs on two EC2 instances, with a separate Nginx load balancer to distribute incoming requests between them.

## Architecture

- One VPC with two public subnets in different Availability Zones.
- Two EC2 instances hosting the website.
- One EC2 instance working as an Nginx load balancer.
- An Internet Gateway and route table for internet access.
- An S3 bucket for storing Terraform state remotely.

## Technologies Used

- AWS (EC2, VPC, S3)
- Terraform
- Ansible
- Nginx
- GitHub

## Project Structure

- `terraform/` – Contains files for creating AWS infrastructure.
- `ansible/` – Contains inventory, playbooks and Nginx configuration.
- `index.html` – Contains the Tech Fest website.
- `.gitignore` – Excludes unnecessary and sensitive files.

## Design Decisions

We used two public subnets in different Availability Zones to distribute the web servers. Nginx was selected for hosting the website and handling load balancing. Terraform and Ansible were used to automate infrastructure creation and server configuration. Small EC2 instances helped keep costs low.

## Deployment Steps

1. Configure AWS credentials and the required SSH key.
2. Make sure the S3 backend bucket is available.
3. Run Terraform init, plan and apply.
4. Update `ansible/inventory.ini` with the new EC2 public IP addresses and private IPs.
5. Run the web server playbook:

   `ansible-playbook -i ansible/inventory.ini ansible/techfest.yml`

6. Run the load balancer playbook:

   `ansible-playbook -i ansible/inventory.ini ansible/loadbalancer.yml`

7. Open the load balancer's public IP address in the browser.

## Testing and Cleanup

We tested the website through the load balancer and checked that requests reached both web servers. We also verified Ansible idempotency and confirmed that Terraform showed no further changes.

SSH access was restricted to the deployment IP, and private keys and Terraform state files were excluded from GitHub.

After testing, `terraform destroy` was used to remove the AWS resources. The EC2 instances were also checked in the AWS Console.
