# 1. Random Password Generators for Databases
resource "random_password" "mysql_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "random_password" "postgres_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 2. Database Subnet Group (Ensures RDS is placed in the Private Subnets)
resource "aws_db_subnet_group" "private_db_subnet" {
  name       = "bedrock-db-subnet-group"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  tags = {
    Name    = "bedrock-db-subnet-group"
    Project = "karatu-2025-capstone"
  }
}

# 3. Amazon RDS - MySQL (For the Catalog Service)
resource "aws_db_instance" "mysql" {
  identifier             = "bedrock-catalog-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "catalog"
  username               = "dbadmin"
  password               = random_password.mysql_password.result
  db_subnet_group_name   = aws_db_subnet_group.private_db_subnet.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false

  tags = {
    Project = "karatu-2025-capstone"
  }
}

# 4. Amazon RDS - PostgreSQL (For the Orders Service)
resource "aws_db_instance" "postgres" {
  identifier             = "bedrock-orders-db"
  engine                 = "postgres"
  engine_version         = "15"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  db_name                = "orders"
  username               = "dbadmin"
  password               = random_password.postgres_password.result
  db_subnet_group_name   = aws_db_subnet_group.private_db_subnet.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false

  tags = {
    Project = "karatu-2025-capstone"
  }
}

# 5. Amazon DynamoDB (For the Carts Service)
resource "aws_dynamodb_table" "carts" {
  name           = "bedrock-carts"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Project = "karatu-2025-capstone"
  }
}

# 6. AWS Secrets Manager - Store RDS Credentials Securely
resource "aws_secretsmanager_secret" "mysql_creds" {
  name                    = "bedrock/mysql-credentials"
  recovery_window_in_days = 7
  force_overwrite_replica_secret = true

  tags = {
    Project = "karatu-2025-capstone"
  }
}

resource "aws_secretsmanager_secret_version" "mysql_creds" {
  secret_id = aws_secretsmanager_secret.mysql_creds.id
  secret_string = jsonencode({
    username = aws_db_instance.mysql.username
    password = aws_db_instance.mysql.password
    endpoint = aws_db_instance.mysql.address
    port     = aws_db_instance.mysql.port
    dbname   = aws_db_instance.mysql.db_name
  })
}

resource "aws_secretsmanager_secret" "postgres_creds" {
  name                    = "bedrock/postgres-credentials"
  recovery_window_in_days = 7
  force_overwrite_replica_secret = true

  tags = {
    Project = "karatu-2025-capstone"
  }
}

resource "aws_secretsmanager_secret_version" "postgres_creds" {
  secret_id = aws_secretsmanager_secret.postgres_creds.id
  secret_string = jsonencode({
    username = aws_db_instance.postgres.username
    password = aws_db_instance.postgres.password
    endpoint = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
    dbname   = aws_db_instance.postgres.db_name
  })
}

# 7. AWS Systems Manager (SSM) - Alternative secure storage (optional fallback)
resource "aws_ssm_parameter" "mysql_password" {
  name  = "/bedrock/mysql/password"
  type  = "SecureString"
  value = random_password.mysql_password.result

  tags = {
    Project = "karatu-2025-capstone"
  }
}

resource "aws_ssm_parameter" "postgres_password" {
  name  = "/bedrock/postgres/password"
  type  = "SecureString"
  value = random_password.postgres_password.result

  tags = {
    Project = "karatu-2025-capstone"
  }
}
