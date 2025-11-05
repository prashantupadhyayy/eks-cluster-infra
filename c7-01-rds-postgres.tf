
resource "aws_db_subnet_group" "rds_subnets" {
  name       = "${local.name}-rds-subnet-group"
  subnet_ids = module.vpc.database_subnets   # ✅ use subnet IDs, not CIDRs
  tags       = local.common_tags
}


resource "aws_db_instance" "postgres" {
  identifier           = "${local.name}-postgres"
  engine               = "postgres"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "mydatabase"
  username             = "postgres"
  password             = var.db_password
  db_subnet_group_name = aws_db_subnet_group.rds_subnets.name
  multi_az             = true
  publicly_accessible  = false
  storage_encrypted    = true

  # 👇 Add these
  skip_final_snapshot      = true
  final_snapshot_identifier = "${local.name}-postgres-final-snapshot"

  tags = local.common_tags
}



