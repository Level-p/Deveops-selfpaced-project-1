locals {
  name = "steven-project1"
}

provider "aws" {
  region = "eu-west-3" # Paris region
}

# Create VPC
resource "aws_vpc" "vpc" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"

  tags = {
    Name = "${local.name}-vpc"
  }
}

# Create keypair

resource "tls_private_key" "key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}


resource "local_file" "key" {
  content         = tls_private_key.key.private_key_pem
  filename        = "${local.name}.pem"
  file_permission = "600"
}

resource "aws_key_pair" "keypair" {
  key_name   = "${local.name}-pub-key"
  public_key = tls_private_key.key.public_key_openssh
}

# Creating public subnet 1
resource "aws_subnet" "public-subnet-1" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.public_subnet1_cidr
  availability_zone = var.az1
  tags = {
    Name = "${local.name}-Public subnet1"
  }
}

# Creating public subnet 2
resource "aws_subnet" "public-subnet-2" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.public_subnet2_cidr
  availability_zone = var.az2
  tags = {
    Name = "${local.name}-Public subnet2"
  }
}

# Creating private subnet 1
resource "aws_subnet" "private-subnet-1" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.private_subnet1_cidr
  availability_zone = var.az1
  tags = {
    Name = "${local.name}-Private subnet1"
  }
}

# Creating private subnet 2
resource "aws_subnet" "private-subnet-2" {
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.private_subnet2_cidr
  availability_zone = var.az2
  tags = {
    Name = "${local.name}-Private subnet2"
  }
}

# Creating internet gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${local.name}-igw"
  }
}

# Create elastic ip
resource "aws_eip" "eip" {
  domain = "vpc"

  tags = {
    Name = "${local.name}-eip"
  }
}

#create a nat gateway
resource "aws_nat_gateway" "ngw" {
  allocation_id = aws_eip.eip.id
  subnet_id     = aws_subnet.public-subnet-1.id
  depends_on    = [aws_internet_gateway.igw]
  tags = {
    Name = "${local.name}-ngw"
  }
}

# Create Route Table
# Public Route Table
resource "aws_route_table" "eu-2-publicRT" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Private Route Table
resource "aws_route_table" "eu-2-privateRT" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.ngw.id
  }
}

# Create Public Subnet Route Table Association PUB01
resource "aws_route_table_association" "public_subnet_rt-ASC01" {
  subnet_id      = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.eu-2-publicRT.id
}

# Create Public Subnet Route Table Association PUB02
resource "aws_route_table_association" "public_subnet_rt-ASC02" {
  subnet_id      = aws_subnet.public-subnet-2.id
  route_table_id = aws_route_table.eu-2-publicRT.id
}

# Create Private Subnet Route Table Association PRIV01
resource "aws_route_table_association" "private_subnet_rt-ASC01" {
  subnet_id      = aws_subnet.private-subnet-1.id
  route_table_id = aws_route_table.eu-2-privateRT.id
}

# Create Private Subnet Route Table Association PRIV02
resource "aws_route_table_association" "private_subnet_rt-ASC02" {
  subnet_id      = aws_subnet.private-subnet-2.id
  route_table_id = aws_route_table.eu-2-privateRT.id
}

# Create Security_Groups Team2-Automated-CapstoneProject_FrontEnd
resource "aws_security_group" "Team2-capstone-sg-frontend" {
  name        = "capstone-sg-frontend"
  description = "frontend_security_group"
  vpc_id      = aws_vpc.vpc.id

  ingress {
    description = "SSH from VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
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
    name = "${local.name}-sg-frontend"
  }
}

# Create Security_Groups Team2-Automated-CapstoneProject_BackEnd
resource "aws_security_group" "capstone-sg-backend" {
  name        = "capstone-sg-backend"
  description = "backend_security_group"
  vpc_id      = aws_vpc.vpc.id

  ingress {
    description     = "mysql access"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.Team2-capstone-sg-frontend.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    name = "${local.name}-sg-backend"
  }
}

# Create wordpress webserver
resource "aws_instance" "wordpress_webserver" {
  ami                         = var.ami_webserver_redhart # amazon linux # paris region
  instance_type               = var.instance_type
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.public-subnet-1.id
  key_name                    = aws_key_pair.keypair.key_name
  vpc_security_group_ids      = [aws_security_group.Team2-capstone-sg-frontend.id]
  user_data                   = <<-EOF
#!/bin/bash
sudo yum update -y
sudo yum upgrade -y
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo yum install unzip -y
unzip awscliv2.zip
sudo ./aws/install
sudo amazon-linux-extras enable php8.2
sudo yum clean metadata
sudo yum install httpd php php-mysqlnd -y
cd /var/www/html
touch indextest.html
echo "Hello World - this is a wordpress test file" > indextest.html
sudo yum install wget -y
wget https://wordpress.org/wordpress-6.1.1.tar.gz
tar -xzf wordpress-6.1.1.tar.gz
cp -r wordpress/* /var/www/html/
rm -rf wordpress
rm -rf wordpress-6.1.1.tar.gz
chmod -R 755 wp-content
chown -R apache:apache wp-content
cd /var/www/html && mv wp-config-sample.php wp-config.php
sed -i "s@define( 'DB_NAME', 'database_name_here' )@define( 'DB_NAME', '${var.db_name}' )@g" /var/www/html/wp-config.php
sed -i "s@define( 'DB_USER', 'username_here' )@define( 'DB_USER', '${var.db_username}' )@g" /var/www/html/wp-config.php
sed -i "s@define( 'DB_PASSWORD', 'password_here' )@define( 'DB_PASSWORD', '${var.db_password}' )@g" /var/www/html/wp-config.php
sed -i "s@define( 'DB_HOST', 'localhost' )@define( 'DB_HOST', '${element(split(":", aws_db_instance.wordpress-db.endpoint), 0)}')@g" /var/www/html/wp-config.php
sudo chkconfig httpd on
sudo service httpd start
sudo setenforce 0
sudo hostnamectl set-hostname webserver 
EOF
  tags = {
    Name = "${local.name}-webserver"
  }
}

#creating database subnet group
resource "aws_db_subnet_group" "team2_capstone_db_subnet_group" {
  name       = "team2_capstone_db_subnet_group"
  subnet_ids = [aws_subnet.private-subnet-1.id, aws_subnet.private-subnet-2.id]

  tags = {
    Name = "${local.name}-DB subnet group"
  }
}

# Creating Mysql wordpress database 
resource "aws_db_instance" "wordpress-db" {
  identifier              = "wordpress-db"
  db_subnet_group_name    = aws_db_subnet_group.team2_capstone_db_subnet_group.id
  vpc_security_group_ids  = [aws_security_group.capstone-sg-backend.id]
  allocated_storage       = 10
  backup_retention_period = 7
  db_name                 = var.db_name
  engine                  = "mysql"
  engine_version          = "5.7"
  instance_class          = "db.t3.micro"
  username                = var.db_username
  password                = var.db_password
  parameter_group_name    = "default.mysql5.7"
  skip_final_snapshot     = true
  publicly_accessible     = false
  storage_type            = "gp2"
}