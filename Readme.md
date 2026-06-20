# Plataforma Enterprise de E-commerce — Arquitetura Microsoft Azure

Repositório com a arquitetura que projetei para o Desafio Final do Bootcamp Arquiteto(a) de Soluções da XP Educação. O cenário é uma plataforma de e-commerce que precisa ficar no ar 24/7, suportar picos de demanda e sobreviver a falhas de zona ou até de região inteira, usando Microsoft Azure como provedor.

Autor: Kauan Magaldi

---

## Sobre o projeto

A ideia aqui não foi só desenhar um diagrama bonito, mas pensar a arquitetura do jeito que eu realmente projetaria para um cliente: com nome de recurso real, decisão justificada, e código de Terraform que implementa exatamente o que está desenhado.

O diagrama foi dividido em quatro visões diferentes, porque uma arquitetura desse tamanho não cabe (e não deveria caber) numa única página se você quer que tanto um C-Level quanto um engenheiro entendam o que estão vendo.

---

## Diagrama de arquitetura

O arquivo `arquitetura_azure_enterprise.drawio` tem quatro páginas. Para navegar entre elas, é só abrir o arquivo em [app.diagrams.net](https://app.diagrams.net) e usar as abas que ficam no rodapé da tela (P1 Executive Architecture, P2 Solution Architecture, P3 Security and IAM, P4 DR and Observability) — não é um arquivo por página, é tudo no mesmo `.drawio`.

Abaixo está cada página com uma explicação rápida do que ela mostra.

### P1 — Executive Architecture

<<<<<<< HEAD
![P1 Executive Architecture](P1_Executive_Architecture.jpg)
=======
![P1 Executive Architecture]([arquitetura_kauan_magaldi_trabalho_final-P1_Executive_Architecture.jpg](https://github.com/kauanmagaldi29/Projeto_Final_Arq_de_Solucoes_Xp_Kauan_Magaldi/blob/main/arquitetura%20kauan%20magaldi%20trabalho%20final-P1%20Executive%20Architecture.jpg))
>>>>>>> c89076dbc889269d6b8c73a46f90569b99302e59

Visão resumida pra quem precisa entender a arquitetura em poucos minutos. Mostra o caminho do usuário até o banco de dados, as três zonas de disponibilidade, a região de disaster recovery e a legenda de cores. Sem detalhe técnico em excesso — é a página que eu mostraria numa reunião com stakeholders de negócio.

### P2 — Solution Architecture

![P2 Solution Architecture](P2_Solution_Architecture.jpg)

Aqui entra o nível de detalhe técnico. Cada caixa tem o nome real do recurso (`agw-ecommerce-prod`, `vmss-ecommerce-prod`, `sql-ecommerce-prod`...), o serviço Azure usado, a função dele na arquitetura e a zona/região onde fica. É a página que um arquiteto ou engenheiro usaria pra implementar a solução sem precisar me perguntar nada.

### P3 — Security and IAM

![P3 Security and IAM](P3_Security_and_IAM.jpg)

As quatro camadas de segurança da solução: borda e rede global, segmentação de rede, identidade/IAM e proteção de dados. Tem também o fluxo de autenticação Zero Trust passo a passo, mostrando como a VM se autentica no banco sem usar senha em nenhum momento.

### P4 — DR and Observability

![P4 DR and Observability](P4_DR_and_Observability.jpg)

Disaster recovery e observabilidade. Tem os quatro cenários de falha que mapeei (falha de VM, falha de zona, falha de região inteira, corrupção de dados) com a resposta automática esperada em cada um, além dos pilares de observabilidade (Azure Monitor, Log Analytics, Application Insights) e os alertas configurados por severidade.

---

## Checklist de aderência ao enunciado

| Requisito do desafio | Onde está atendido |
|---|---|
| Múltiplas zonas de disponibilidade | P1/P2 — 3 Availability Zones em Brazil South · `terraform/compute.tf` |
| Balanceamento de carga | Application Gateway WAF v2 · `terraform/appgateway.tf` |
| Escalonamento automático de 3 a 6 VMs Linux | VMSS Ubuntu 22.04 com autoscale por CPU · `terraform/compute.tf` |
| Banco de dados gerenciado (PaaS) com alta disponibilidade | Azure SQL Database Business Critical Zone-Redundant · `terraform/database.tf` |
| Controle de acesso (IAM) das VMs ao banco | Managed Identity + RBAC · `terraform/database.tf` e `scripts/grant_managed_identity_sql_access.sql` |
| Replicação multi-regional e backup automático | Auto-Failover Group + Geo-Replication · `terraform/database.tf` |
| Firewall / controle de origem | Network Security Group · `terraform/network.tf` |
| Logs e monitoramento | Azure Monitor + Log Analytics + Application Insights + Alertas · `terraform/monitoring.tf` |

---

## Estrutura do repositório

```
.
├── README.md
├── diagramas/
│   └── arquitetura_azure_enterprise.drawio
├── documentacao/
│   └── Documentacao_Arquitetura_Azure.docx
└── terraform/
    ├── providers.tf
    ├── variables.tf
    ├── main.tf
    ├── network.tf
    ├── appgateway.tf
    ├── compute.tf
    ├── keyvault.tf
    ├── database.tf
    ├── monitoring.tf
    ├── outputs.tf
    ├── terraform.tfvars.example
    └── scripts/
        └── grant_managed_identity_sql_access.sql
```

---

## Sobre o provisionamento real

Decidi não rodar essa infraestrutura de fato em produção porque ela usa serviços de nível enterprise que não cabem no free tier da Azure — Application Gateway WAF v2, SQL Database Business Critical e DDoS Protection Standard são pagos desde o primeiro minuto. Preferi manter a arquitetura no nível que eu realmente recomendaria pra um cenário de e-commerce de produção, em vez de simplificar só pra caber num crédito gratuito. Os detalhes dessa decisão e uma alternativa de prova de conceito mais barata estão documentados no Word (`documentacao/Documentacao_Arquitetura_Azure.docx`, seção 10).

---

## Terraform — implementando na Azure

O código em `terraform/` implementa, recurso por recurso, exatamente o que está desenhado na página P2. Não é um esqueleto genérico — os nomes dos recursos são os mesmos que aparecem no diagrama.

### Aviso de custo

Essa infraestrutura provisiona serviços pagos desde o primeiro minuto:

| Serviço | Custo aproximado |
|---|---|
| Application Gateway WAF v2 | USD 250–400/mês |
| VM Scale Set (3x Standard_D2s_v3) | USD 200–350/mês |
| Azure SQL Database Business Critical | USD 600–900/mês |
| Azure DDoS Protection Standard | USD 2.944/mês |
| Servidor SQL secundário (DR) | proporcional ao tier |

Não deixe isso rodando sem necessidade. No final dos testes, rode `terraform destroy`.

### Pré-requisitos

1. Terraform >= 1.7.0
2. Azure CLI instalado e autenticado
3. Permissão de Contributor (ou superior) na subscription
4. Uma chave SSH pública (`ssh-keygen -t rsa -b 4096`)
5. O Object ID do usuário/grupo Azure AD que vai administrar o SQL Server

```bash
az login
az account set --subscription "<nome-ou-id-da-subscription>"
az ad signed-in-user show --query id -o tsv
```

### Passo a passo

**1. Configurar as variáveis**

```bash
cp terraform.tfvars.example terraform.tfvars
# edite com os valores reais do ambiente
```

Defina a senha do SQL Server fora do `.tfvars` (nunca commitar senha):

```bash
export TF_VAR_sql_admin_password="SuaSenhaForteAqui!2026"
```

### 2. Inicializar

```bash
terraform init
```

Se for usar backend remoto, descomente o bloco `backend "azurerm"` em `providers.tf` antes disso.

### 3. Revisar o plano

```bash
terraform plan -out=plano.tfplan
```

### 4. Aplicar

```bash
terraform apply plano.tfplan
```

O provisionamento completo leva entre 20 e 35 minutos, principalmente pelo SQL Database Business Critical e pelo Application Gateway.

### 5. Passo manual obrigatório — acesso da Managed Identity ao banco

O Terraform não consegue atribuir os papéis internos do T-SQL (`db_datareader`/`db_datawriter`) — isso é uma limitação do provider `azurerm`, já que esses papéis existem dentro do próprio banco, não no plano de controle do Azure. Depois do `apply`, execute o script a partir de uma máquina com acesso à VNet:

```bash
sqlcmd -S <fqdn-do-failover-group> -d VendasDB \
       -G -U "<seu-usuario-azure-ad>" \
       -i scripts/grant_managed_identity_sql_access.sql
```

O script completo, com os comentários explicando cada passo, está em `scripts/grant_managed_identity_sql_access.sql`.

### 6. Certificado TLS do Application Gateway

O listener HTTPS espera o certificado via variável, não via arquivo no repositório:

```bash
export TF_VAR_appgw_ssl_certificate_base64="$(base64 -i seu-certificado.pfx | tr -d '\n')"
export TF_VAR_appgw_ssl_certificate_password="SenhaDoSeuCertificado"
```

Pra produção de verdade, o caminho recomendado é integrar o Application Gateway direto com o Key Vault via `key_vault_secret_id`, em vez de manusear o `.pfx`.

### 7. Saídas

```bash
terraform output
terraform output -raw application_gateway_public_ip
```

### Validação pós-deploy

| Verificação | Como checar |
|---|---|
| Application Gateway respondendo | `curl -v https://<ip-publico-do-appgw>/health` |
| VMSS com 3 instâncias ativas | `az vmss list-instances -g rg-ecommerce-prod -n vmss-ecommerce-prod -o table` |
| SQL Database acessível via Private Endpoint | testar conexão a partir de uma VM dentro da VNet |
| Failover Group ativo | `az sql failover-group show -g rg-ecommerce-prod -s sql-ecommerce-prod -n fg-ecommerce-prod` |
| Alertas configurados | Portal Azure > Monitor > Alerts |

### Testando o autoscale

```bash
sudo apt-get install -y stress
stress --cpu 2 --timeout 600
```

E acompanhar em Portal Azure > VMSS > Scaling o número de instâncias subindo de 3 pra 6 conforme a CPU média passa de 70%.

### Destruindo a infraestrutura

```bash
terraform destroy
```

O Key Vault tem `purge_protection_enabled = true`, então fica em soft-delete por 90 dias. Se precisar remover de vez:

```bash
az keyvault purge --name <nome-do-key-vault> --location "Brazil South"
```

### Limitações e próximos passos

- Certificado TLS do Application Gateway está como placeholder — integrar com Key Vault antes de qualquer produção real.
- O Azure Front Door Premium aparece no diagrama executivo mas não está neste Terraform por simplicidade; pode ser adicionado com os recursos `azurerm_cdn_frontdoor_*`.
- A VMSS de DR (South Central US), que no diagrama aparece pré-provisionada com 0 instâncias, ainda não está neste código — hoje o cenário de DR cobre só o banco de dados via Failover Group. Adicionar compute na região de DR é o próximo passo natural.
- Para múltiplos ambientes (dev/staging/prod), vale considerar Terraform Workspaces ou diretórios separados.
