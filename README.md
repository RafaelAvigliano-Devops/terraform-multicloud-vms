# Terraform Multi-Cloud VMs Project

## Visão Geral
Projeto Terraform para provisionamento de VMs Windows e Linux em múltiplas clouds (Azure, AWS, GCP, Oracle), com suporte para ambientes DEV e PROD.

## Estrutura do Projeto

```
terraform-multicloud-vms/
├── .gitignore                    # Arquivos ignorados pelo Git
├── README.md                     # Documentação principal
├── azure/                        # Provider Azure
│   ├── README.md                 # Documentação Azure
│   ├── main.tf                   # Recursos principais
│   ├── variables.tf              # Variáveis
│   ├── outputs.tf                # Outputs
│   ├── providers.tf              # Configuração do provider
│   └── versions.tf               # Versões dos providers
├── aws/                          # Provider AWS
│   ├── README.md
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── versions.tf
├── gcp/                          # Provider GCP
│   ├── README.md
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── versions.tf
└── oracle/                       # Provider Oracle
    ├── README.md
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── providers.tf
    └── versions.tf
```

## Como Usar

### 1. Configurar Credenciais
Cada cloud possui sua forma de autenticação. Consulte a documentação específica em cada pasta.

### 2. Executar Terraform
```bash
# Para cada provider, entre na pasta e execute:
terraform init
terraform plan
terraform apply
```

## Features
- VMs Windows e Linux
- Ambientes DEV e PROD
- Backups com retenção de 7 dias
- Desligamento automático (opcional)
- Discos básicos
- Melhores práticas de segurança