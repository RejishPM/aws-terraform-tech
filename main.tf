# main.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# Route Table Association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Security Group for Linux Instance
resource "aws_security_group" "linux_sg" {
  name        = "${var.project_name}-linux-sg"
  description = "Security group for Linux web server"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-linux-sg"
  }
}

# Security Group for Windows Instance
resource "aws_security_group" "windows_sg" {
  name        = "${var.project_name}-windows-sg"
  description = "Security group for Windows web server"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "RDP"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  tags = {
    Name = "${var.project_name}-windows-sg"
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Data source for latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Data source for latest Windows Server 2022 AMI
data "aws_ami" "windows" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Key Pair (you should create this or use existing)
resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = file(var.public_key_path)
}

# Linux EC2 Instance with Apache
resource "aws_instance" "linux_web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.main.key_name
  vpc_security_group_ids = [aws_security_group.linux_sg.id]
  subnet_id              = aws_subnet.public.id

  user_data = <<-EOF
              #!/bin/bash
              # Update system
              yum update -y
              
              # Install Apache
              yum install -y httpd
              
              # Start and enable Apache
              systemctl start httpd
              systemctl enable httpd
              
              # Create a simple web page
              cat > /var/www/html/index.html <<'HTML'
              <!DOCTYPE html>
              <html>
              <head>
                  <title>Linux Web Server</title>
                  <style>
                      body {
                          font-family: Arial, sans-serif;
                          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                          display: flex;
                          justify-content: center;
                          align-items: center;
                          height: 100vh;
                          margin: 0;
                      }
                      .container {
                          background: white;
                          padding: 40px;
                          border-radius: 10px;
                          box-shadow: 0 10px 25px rgba(0,0,0,0.2);
                          text-align: center;
                      }
                      h1 { color: #667eea; }
                      .info { margin: 20px 0; }
                  </style>
              </head>
              <body>
                  <div class="container">
                      <h1>🐧 Linux Web Server</h1>
                      <div class="info">
                          <p><strong>Server:</strong> Apache HTTP Server</p>
                          <p><strong>OS:</strong> Amazon Linux 2023</p>
                          <p><strong>Status:</strong> Running</p>
                      </div>
                      <p>Deployed via Terraform with Bootstrap</p>
                  </div>
              </body>
              </html>
              HTML
              
              # Set permissions
              chmod 644 /var/www/html/index.html
              EOF

  tags = {
    Name = "${var.project_name}-linux-web"
  }
}

# Windows EC2 Instance with IIS
resource "aws_instance" "windows_web" {
  ami                    = data.aws_ami.windows.id
  instance_type          = var.windows_instance_type
  key_name               = aws_key_pair.main.key_name
  vpc_security_group_ids = [aws_security_group.windows_sg.id]
  subnet_id              = aws_subnet.public.id

  user_data = <<-EOF
              <powershell>
              # Install IIS
              Install-WindowsFeature -name Web-Server -IncludeManagementTools
              
              # Create a custom web page
              $htmlContent = @"
              <!DOCTYPE html>
              <html>
              <head>
                  <title>Windows Web Server</title>
                  <style>
                      body {
                          font-family: Arial, sans-serif;
                          background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
                          display: flex;
                          justify-content: center;
                          align-items: center;
                          height: 100vh;
                          margin: 0;
                      }
                      .container {
                          background: white;
                          padding: 40px;
                          border-radius: 10px;
                          box-shadow: 0 10px 25px rgba(0,0,0,0.2);
                          text-align: center;
                      }
                      h1 { color: #f5576c; }
                      .info { margin: 20px 0; }
                  </style>
              </head>
              <body>
                  <div class="container">
                      <h1>🪟 Windows Web Server</h1>
                      <p>Deployed via Terraform with Bootstrap</p>
                  </div>
              </body>
              </html>
"@
              
              # Write the HTML file
              $htmlContent | Out-File -FilePath C:\inetpub\wwwroot\index.html -Encoding utf8
              
              # Restart IIS to apply changes
              iisreset
              </powershell>
              EOF

  tags = {
    Name = "${var.project_name}-windows-web"
  }
}