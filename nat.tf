
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "DevOps-NAT-EIP"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "DevOps-NAT-Gateway"
  }

  depends_on = [
    aws_internet_gateway.igw
  ]
}
