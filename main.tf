terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }
}
provider "aws" { region = var.region }
variable "region" { default = "eu-west-1" }

resource "aws_vpc" "main" { cidr_block = "10.0.0.0/16" }
resource "aws_subnet" "public"  { vpc_id = aws_vpc.main.id, cidr_block = "10.0.1.0/24", map_public_ip_on_launch = true }
resource "aws_subnet" "private" { vpc_id = aws_vpc.main.id, cidr_block = "10.0.2.0/24" }
resource "aws_security_group" "web" {
  vpc_id = aws_vpc.main.id
  ingress { from_port = 80, to_port = 80, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  egress  { from_port = 0,  to_port = 0,  protocol = "-1",  cidr_blocks = ["0.0.0.0/0"] }
}
resource "aws_instance" "web" {
  ami = "ami-0c55b159cbfafe1f0" # Amazon Linux, eu-west-1 (example)
  instance_type = "t3.micro"
  subnet_id = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]
  tags = { Name = "three-tier-web" }
}
resource "aws_db_instance" "app" {
  allocated_storage = 20
  engine = "mysql"
  instance_class = "db.t3.micro"
  username = "admin"
  password = var.db_password
  skip_final_snapshot = true
}
variable "db_password" { sensitive = true }
resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name = "web-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods = 2
  metric_name = "CPUUtilization"
  namespace = "AWS/EC2"
  period = 300
  statistic = "Average"
  threshold = 80
  dimensions = { InstanceId = aws_instance.web.id }
}
