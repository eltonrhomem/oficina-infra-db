data "aws_availability_zones" "disponiveis" {
  state = "available"
}

# ---------------------------------------------------------------------------
# Rede: VPC com sub-redes privadas (sem NAT, sem acesso público)
# ---------------------------------------------------------------------------
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = { Name = "${var.nome}-vpc" }
}

resource "aws_subnet" "privada" {
  count             = length(var.subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.disponiveis.names[count.index]

  tags = { Name = "${var.nome}-privada-${count.index + 1}" }
}

resource "aws_route_table" "privada" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.nome}-rt-privada" }
}

resource "aws_route_table_association" "privada" {
  count          = length(aws_subnet.privada)
  subnet_id      = aws_subnet.privada[count.index].id
  route_table_id = aws_route_table.privada.id
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.nome}-db-subnets"
  subnet_ids = aws_subnet.privada[*].id

  tags = { Name = "${var.nome}-db-subnets" }
}

# ---------------------------------------------------------------------------
# Segurança: porta 5432 liberada só para dentro da VPC (e CIDRs explícitos)
# ---------------------------------------------------------------------------
resource "aws_security_group" "db" {
  name        = "${var.nome}-db-sg"
  description = "Acesso PostgreSQL restrito a clientes da VPC"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "PostgreSQL dentro da VPC"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  dynamic "ingress" {
    for_each = length(var.allowed_cidrs) > 0 ? [1] : []
    content {
      description = "PostgreSQL para CIDRs autorizados"
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidrs
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.nome}-db-sg" }
}

# ---------------------------------------------------------------------------
# Senha: gerada pelo Terraform e guardada no Secrets Manager (nunca em .tf)
# ---------------------------------------------------------------------------
resource "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>?"
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.nome}/db-credentials"
  description             = "Credenciais do PostgreSQL do projeto oficina"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db.result
    dbname   = var.db_name
    host     = aws_db_instance.this.address
    port     = aws_db_instance.this.port
  })
}

# ---------------------------------------------------------------------------
# RDS PostgreSQL gerenciado
# ---------------------------------------------------------------------------
resource "aws_db_instance" "this" {
  identifier     = "${var.nome}-postgres"
  engine         = "postgres"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = false

  backup_retention_period    = 7
  skip_final_snapshot        = true
  deletion_protection        = false
  copy_tags_to_snapshot      = true
  auto_minor_version_upgrade = true

  performance_insights_enabled = false

  tags = { Name = "${var.nome}-postgres" }
}
