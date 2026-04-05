resource "aws_vpc" "primary_vpc" {
  cidr_block       = "10.0.0.0/16"
  provider = aws.primary
  // in order to use the vpc peering the vpc must have dns support and hostnames enabled
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy = "default"

  tags = {
    Name = "primary-vpc-${var.aws_region_primary}"
  }
}
resource "aws_vpc" "secondary_vpc" {
  cidr_block       = "10.1.0.0/16"
  provider = aws.secondary
  // in order to use the vpc peering the vpc must have dns support and hostnames enabled
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy = "default"

  tags = {
    Name = "secondary-vpc-${var.aws_region_secondary}"
  }
}
resource "aws_subnet" "primary_subnet" {
  provider = aws.primary
  vpc_id     = aws_vpc.primary_vpc.id
  availability_zone = data.aws_availability_zones.primary_azs.names[0] // use the first available AZ in the primary region  
  cidr_block = var.primary_vpc_cidr
  map_public_ip_on_launch = true // this gives the instances in this subnet a public IP address

  tags = {
    Name = "primary-subnet-${var.aws_region_primary}"
    
  }
}
resource "aws_subnet" "secondary_subnet" {
  provider = aws.secondary
  vpc_id     = aws_vpc.secondary_vpc.id
  availability_zone = data.aws_availability_zones.secondary_azs.names[0] // we use the first available AZ in the secondary region
  cidr_block = var.secondary_vpc_cidr
  map_public_ip_on_launch = true // this gives the instances in this subnet a public IP address

  tags = {
    Name = "secondary-subnet-${var.aws_region_secondary}"
    
  }
}

resource "aws_internet_gateway" "Primarygw" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id
  
  tags = {
    Name = "primary IGW"
  }
}
resource "aws_internet_gateway" "Secondarygw" {
  provider = aws.secondary
  vpc_id = aws_vpc.secondary_vpc.id
  tags = {
    Name = "secondary IGW"
  }
}

resource "aws_route_table" "primary_route_table" {
  vpc_id = aws_vpc.primary_vpc.id
  provider = aws.primary
  route {
    cidr_block = "0.0.0.0/0" //outgoing traffic
    gateway_id = aws_internet_gateway.Primarygw.id // route to the internet gateway for outbound traffic
  }
  route {
    cidr_block = var.secondary_vpc_cidr //route to the secondary VPC CIDR block
    vpc_peering_connection_id = aws_vpc_peering_connection.peering_connection.id // route through the VPC peering connection
}

    tags = {
        Name = "primary-route-table-${var.aws_region_primary}"
    }
  
}
resource "aws_route_table" "secondary_route_table" {
  vpc_id = aws_vpc.secondary_vpc.id
  provider = aws.secondary
  route {
    cidr_block = "0.0.0.0/0" 
    gateway_id = aws_internet_gateway.Secondarygw.id
     
  }

route {
    cidr_block = var.primary_vpc_cidr // route to the primary VPC CIDR block
    vpc_peering_connection_id = aws_vpc_peering_connection.peering_connection.id // route through the VPC peering connection
}
    tags = {
        Name = "secondary-route-table-${var.aws_region_secondary}"
    }
  
}

resource "aws_route_table_association" "primary_route_table_association" {
  provider = aws.primary
  subnet_id      = aws_subnet.primary_subnet.id
  route_table_id = aws_route_table.primary_route_table.id
}
resource "aws_route_table_association" "secondary_route_table_association" {
  provider = aws.secondary
  subnet_id      = aws_subnet.secondary_subnet.id
  route_table_id = aws_route_table.secondary_route_table.id
}
resource "aws_vpc_peering_connection" "peering_connection" {
  provider = aws.primary
  vpc_id        = aws_vpc.primary_vpc.id //  the ID of the requester VPC
  peer_vpc_id   = aws_vpc.secondary_vpc.id // the id of the accepter vpc
  peer_region   = var.aws_region_secondary // choose the destination region for the peering connection
  auto_accept   = false

  tags = {
    Name = "VPC Peering between primary to secondary"
  }
}
resource "aws_vpc_peering_connection_accepter" "accepter" {
  provider                  = aws.secondary
  vpc_peering_connection_id = aws_vpc_peering_connection.peering_connection.id
  auto_accept               = true

  tags = {
    Side = "Accepter"
  }
}

resource "aws_security_group" "primary_sg" {
  provider    = aws.primary
  name        = "primary-vpc-sg"
  description = "Security group for Primary VPC instance"
  vpc_id      = aws_vpc.primary_vpc.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Secondary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.secondary_vpc_cidr]
  }

  ingress {
    description = "All traffic from Secondary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.secondary_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Primary-VPC-SG"

  }
}

resource "aws_security_group" "secondary_sg" {
  provider    = aws.secondary
  name        = "secondary-vpc-sg"
  description = "Security group for Secondary VPC instance"
  vpc_id      = aws_vpc.secondary_vpc.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Primary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  ingress {
    description = "All traffic from Primary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Secondary-VPC-SG"
  }
}









resource "aws_instance" "primary_instance" {
  ami           = data.aws_ami.primary_ami.id
  provider      = aws.primary
  subnet_id     = aws_subnet.primary_subnet.id
  instance_type = var.instance_type
  key_name = var.primary_key_name
  security_groups = [aws_security_group.primary_sg.id]
  user_data = local.primary_user_data

  tags = {
    Name        = "Primary-VPC-Instance"
    Region      = var.aws_region_primary
  }

  depends_on = [aws_vpc_peering_connection_accepter.accepter]
}

resource "aws_instance" "secondary_instance" {
  ami           = data.aws_ami.secondary_ami.id
  provider      = aws.secondary
  subnet_id     = aws_subnet.secondary_subnet.id
  instance_type = var.instance_type
  security_groups = [aws_security_group.secondary_sg.id]
  key_name = var.secondary_key_name
  
  user_data = local.secondary_user_data

  tags = {
    Name        = "Secondary-VPC-Instance"
    Region      = var.aws_region_secondary
  }

  depends_on = [aws_vpc_peering_connection_accepter.accepter]
}


