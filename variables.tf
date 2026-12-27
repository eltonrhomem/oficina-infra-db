variable "aws_region" {
  description = "Região da AWS. No Academy, use us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "nome" {
  description = "Nome base dos recursos."
  type        = string
  default     = "oficina"
}

variable "vpc_cidr" {
  description = "CIDR da VPC do banco."
  type        = string
  default     = "10.20.0.0/16"
}

variable "subnet_cidrs" {
  description = "CIDRs das sub-redes privadas (uma por AZ, mínimo 2 para o RDS)."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "db_name" {
  description = "Nome do banco criado no RDS."
  type        = string
  default     = "oficina"
}

variable "db_username" {
  description = "Usuário master do RDS."
  type        = string
  default     = "oficina_admin"
}

variable "db_instance_class" {
  description = "Classe da instância RDS."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Armazenamento inicial em GB."
  type        = number
  default     = 20
}

variable "db_engine_version" {
  description = "Versão do PostgreSQL no RDS."
  type        = string
  default     = "16.16"
}

variable "allowed_cidrs" {
  description = <<-EOT
    CIDRs que podem acessar a porta 5432 além da própria VPC.
    Deixe vazio em produção. Para testes locais via túnel/VPN, informe seu IP/32.
  EOT
  type        = list(string)
  default     = []
}
