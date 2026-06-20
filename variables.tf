# VARIÁVEIS GERAIS

variable "project_name" {
  description = "Nome Final PRoj"
  type        = string
  default     = "ecommerce"
}

variable "environment" {
  description = "Ambiente de implantação (prod, staging, dev)."
  type        = string
  default     = "prod"
}

variable "location_primary" {
  description = "Região primária do Azure (formato de display name)."
  type        = string
  default     = "Brazil South"
}

variable "location_dr" {
  description = "Região de Disaster Recovery — deve ser a região pareada da primária."
  type        = string
  default     = "South Central US"
}

variable "tags" {
  description = "Tags aplicadas a todos os recursos."
  type        = map(string)
  default = {
    Projeto     = "Plataforma Enterprise de E-commerce"
    Ambiente    = "Producao"
    GerenciadoPor = "Terraform"
    Autor       = "Kauan Magaldi"
  }
}

variable "vnet_address_space" {
  description = "Espaço de endereçamento da Virtual Network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_app_prefix" {
  description = "CIDR da subnet da aplicação (VMSS)."
  type        = string
  default     = "10.0.1.0/24"
}

variable "subnet_db_prefix" {
  description = "CIDR da subnet de dados (Private Endpoint do SQL)."
  type        = string
  default     = "10.0.2.0/24"
}

variable "subnet_appgw_prefix" {
  description = "CIDR da subnet dedicada ao Application Gateway."
  type        = string
  default     = "10.0.3.0/24"
}


variable "vmss_sku" {
  description = "SKU da VM utilizada nas instâncias do Scale Set."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "vmss_instance_min" {
  description = "Número mínimo de instâncias do VMSS (uma por zona)."
  type        = number
  default     = 3
}

variable "vmss_instance_max" {
  description = "Número máximo de instâncias do VMSS."
  type        = number
  default     = 6
}

variable "vmss_admin_username" {
  description = "Usuário administrador local das VMs Linux."
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key" {
  description = "Chave pública SSH para acesso administrativo às VMs."
  type        = string
  # Substitua pelo conteúdo real da sua chave pública (ex: cat ~/.ssh/id_rsa.pub)
  default = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC... substitua-pela-sua-chave-publica"
}

# BANCO DE DADOS (Azure SQL Database)
variable "sql_admin_login" {
  description = "Login do administrador do servidor SQL (usado apenas no bootstrap; autenticação de app é via Azure AD/Managed Identity)."
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  description = "Senha do administrador do servidor SQL. Forneça via TF_VAR_sql_admin_password ou terraform.tfvars (NUNCA commitar)."
  type        = string
  sensitive   = true
}

variable "sql_database_sku" {
  description = "SKU do Azure SQL Database (tier Business Critical)."
  type        = string
  default     = "BC_Gen5_4"
}

variable "sql_database_max_size_gb" {
  description = "Tamanho máximo do banco de dados em GB."
  type        = number
  default     = 250
}

variable "aad_admin_object_id" {
  description = "Object ID do usuário ou grupo do Azure AD que será administrador do SQL Server (autenticação Azure AD only)."
  type        = string
}

variable "aad_admin_login_name" {
  description = "Nome de login (UPN ou nome do grupo) do administrador Azure AD do SQL Server."
  type        = string
}

variable "alert_email_address" {
  description = "E-mail que receberá os alertas críticos do Azure Monitor."
  type        = string
  default     = "ops-team@empresa.com"
}

variable "appgw_ssl_certificate_base64" {
  description = "Certificado TLS (.pfx) codificado em Base64 para o listener HTTPS do Application Gateway. Gere com: base64 -i seu-certificado.pfx | tr -d '\\n'"
  type        = string
  sensitive   = true
  default     = ""
}

variable "appgw_ssl_certificate_password" {
  description = "Senha do certificado .pfx. Forneça via TF_VAR_appgw_ssl_certificate_password."
  type        = string
  sensitive   = true
  default     = ""
}
