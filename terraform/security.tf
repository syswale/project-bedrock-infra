# EKS Cluster Security Group
resource "aws_security_group" "eks_cluster_sg" {
    name        = "bedrock-eks-cluster-sg"
    description = "Security group for EKS cluster"
    vpc_id      = aws_vpc.main.id

    tags = {
        Name = "bedrock-eks-cluster-sg"
    }
}

# Database Security Group
resource "aws_security_group" "db_sg" {
    name        = "bedrock-database-sg"
    description = "Allow inbound traffic from EKS"
    vpc_id      = aws_vpc.main.id

    ingress {
        description      = "Allow MySQL traffic from EKS"
        from_port        = 3306
        to_port          = 3306
        protocol         = "tcp"
        security_groups  = [aws_eks_cluster.main.vpc_config[0].cluster_security_group_id]
    }

    ingress {
        description      = "PostgreSQL access from EKS"
        from_port        = 5432
        to_port          = 5432
        protocol         = "tcp"
        security_groups  = [aws_eks_cluster.main.vpc_config[0].cluster_security_group_id]
    }

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "bedrock-database-sg"
    }
}