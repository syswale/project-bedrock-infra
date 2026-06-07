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
  tags       = { Name = "bedrock-db-subnet-group" }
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
}

# 6. AWS Systems Manager (SSM) - Storing Credentials Securely
resource "aws_ssm_parameter" "mysql_password" {
  name  = "/bedrock/mysql/password"
  type  = "SecureString"
  value = random_password.mysql_password.result
}

resource "aws_ssm_parameter" "postgres_password" {
  name  = "/bedrock/postgres/password"
  type  = "SecureString"
  value = random_password.postgres_password.result
}