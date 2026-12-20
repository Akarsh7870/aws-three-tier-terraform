# AWS Three-Tier Infrastructure as Code — Terraform
A three-tier cloud architecture (public web tier, private data tier) provisioned entirely as code with Terraform, built during MSc Cloud Computing studies.

**What it builds:** VPC with public/private subnets, security groups, an EC2 web instance, an RDS MySQL database in the private tier, and a CloudWatch alarm on CPU. State and variables are separated; the database password is a sensitive variable, never committed.

**Stack:** Terraform, AWS (VPC, EC2, RDS, CloudWatch), eu-west-1.
**Key ideas:** infrastructure as code, network segmentation, least-privilege security groups, monitoring from day one.
