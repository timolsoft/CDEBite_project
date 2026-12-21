resource "aws_security_group" "airflow" {
  name        = "${local.name_prefix}-airflow-sg"
  description = "airflow EC2: no inbound (access via SSM), outbound to internet and VPC"
  vpc_id      = module.vpc.vpc_id
  tags = { Name = "${local.name_prefix}-airflow-sg"

  }
}

resource "aws_vpc_security_group_egress_rule" "airflow_all_outbound" {
  security_group_id = aws_security_group.airflow.id
  description       = "All outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

