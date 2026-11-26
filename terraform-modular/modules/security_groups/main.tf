# 1. Security Group Shells
resource "aws_security_group" "alb_sg" {
  name        = "alb-sg"
  description = "Allows public web inbound traffic"
  vpc_id      = var.vpc_id
  tags        = { Name = "alb-sg" }
}

resource "aws_security_group" "eice_sg" {
  name        = "eice-sg"
  description = "Allows administrative proxy traffic"
  vpc_id      = var.vpc_id
  tags        = { Name = "eice-sg" }
}

resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "Shields isolated private applications"
  vpc_id      = var.vpc_id
  tags        = { Name = "app-sg" }
}

# 2. ALB Rules
resource "aws_vpc_security_group_ingress_rule" "alb_in" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_out" {
  security_group_id            = aws_security_group.alb_sg.id
  referenced_security_group_id = aws_security_group.app_sg.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# 3. EICE Rules
resource "aws_vpc_security_group_egress_rule" "eice_to_app_out" {
  security_group_id            = aws_security_group.eice_sg.id
  referenced_security_group_id = aws_security_group.app_sg.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# 4. App Server Rules
resource "aws_vpc_security_group_ingress_rule" "app_from_eice_in" {
  security_group_id            = aws_security_group.app_sg.id
  referenced_security_group_id = aws_security_group.eice_sg.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb_in" {
  security_group_id            = aws_security_group.app_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_all_out" {
  security_group_id = aws_security_group.app_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}