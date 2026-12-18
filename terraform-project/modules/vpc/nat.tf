resource "aws_eip" "nat" {

  for_each = aws_subnet.public

  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nat-eip-${each.key}"
  }
}

resource "aws_nat_gateway" "nat" {

  for_each = aws_subnet.public

  allocation_id = aws_eip.nat[each.key].id

  subnet_id = each.value.id

  depends_on = [
    aws_internet_gateway.igw
  ]

  tags = {
    Name = "${var.project_name}-nat-${each.key}"
  }
}


resource "aws_route" "private_nat" {

  for_each = aws_route_table.private

  route_table_id = each.value.id

  destination_cidr_block = "0.0.0.0/0"

  nat_gateway_id = aws_nat_gateway.nat[each.key].id
}