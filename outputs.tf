output "vpc_id" {
  description = "ID da VPC do banco (usado pela Lambda de autenticação)."
  value       = aws_vpc.this.id
}

output "subnet_ids" {
  description = "IDs das sub-redes privadas (para a Lambda entrar na VPC)."
  value       = aws_subnet.privada[*].id
}

output "db_security_group_id" {
  description = "Security group do RDS."
  value       = aws_security_group.db.id
}

output "db_endpoint" {
  description = "Endereço do RDS (sem porta)."
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Porta do PostgreSQL."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nome do banco."
  value       = aws_db_instance.this.db_name
}

output "db_secret_arn" {
  description = "ARN do secret com as credenciais (Secrets Manager)."
  value       = aws_secretsmanager_secret.db.arn
}
